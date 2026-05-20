import java.util.ArrayList;
import gifAnimation.*;
import processing.sound.*;

final int WIDTH = 700;
final int HEIGHT = 800;
final int YELLOW = color(255, 200, 0);
final int BLUE = color(0, 0, 255);
final int GREEN = color(0, 255, 0);
final int RED = color(200, 0, 0);
final int WHITE = color(255);
final int SILVER = color(192, 192, 192);
final int GOLD = color(255, 215, 0);
final int ORANGE = color(255, 165, 0);
final int CYAN = color(0, 255, 255);
final int PURPLE = color(128, 0, 128);

int score = 0;
int lives = 3;
String message = "Level 1";
int messageTime = 180;
boolean L = false;
int currentLevel = 1;
boolean victorySoundPlayed = false;
boolean gameOverSoundPlayed = false;

Pad p;
ArrayList<Ball> balls = new ArrayList<Ball>();
ArrayList<PowerUp> powerUps = new ArrayList<PowerUp>();
Block[][] blocks;

Gif backgroundGif, powerUpMGif, powerUpFGif, fireTrailGif, menuGif;
PImage pad;
PImage ballImg, ballFireImg;
PFont customFont;
SoundFile music;
SoundFile blockBreakSound;
SoundFile breakHit;
SoundFile gameover;
SoundFile downlives;
SoundFile padbounce;
SoundFile levelup;
SoundFile victory;

enum GameState {
  MENU, INSTRUCTIONS, GAME, GAME_OVER, VICTORY
}

GameState gameState = GameState.MENU;

void settings() {
  size(WIDTH, HEIGHT);
}

void setup() {
  surface.setTitle("UALGANOID BEACH 🏝️");
  backgroundGif = new Gif(this, "background.gif");
  backgroundGif.loop();
  powerUpMGif = new Gif(this, "powerup_m.gif");
  powerUpMGif.loop();
  powerUpFGif = new Gif(this, "powerup_f.gif");
  powerUpFGif.loop();
  fireTrailGif = new Gif(this, "fire_trail.gif");
  fireTrailGif.loop();
  pad = loadImage("pad.png");
  ballImg = loadImage("ball.png");
  ballFireImg = loadImage("ball_fire.png");
  menuGif = new Gif(this, "menu.gif");
  menuGif.loop();
  customFont = createFont("font.ttf", 32); // Ajuste o nome e o tamanho da fonte conforme necessário
  textFont(customFont);
  music = new SoundFile(this, "game.mp3");
  music.loop();
  blockBreakSound = new SoundFile(this, "break.mp3");
  breakHit = new SoundFile(this, "hitbreak.mp3");
  gameover = new SoundFile(this, "gameover.mp3");
  downlives = new SoundFile(this,"downlives.mp3");
  padbounce = new SoundFile(this,"pad_bounce.mp3");
  levelup = new SoundFile(this,"levelup.mp3");
  victory = new SoundFile(this,"victory.mp3");
  p = new Pad(100, 750, 100,25 );
  blocks = new Block[15][13];
}

void draw() {
  switch (gameState) {
    case MENU:
      drawMenu();
      break;
    case INSTRUCTIONS:
      drawInstructions();
      break;
    case GAME:
      runGame();
      break;
    case GAME_OVER:
      drawGameOver();
      break;
    case VICTORY:
      drawVictory();
      break;
  }
}

void drawMenu() {
  image(menuGif,0,0,WIDTH,HEIGHT);
  textAlign(CENTER);
  textSize(50);
  fill(0);
  text("UALGANOID BEACH", width / 2, height / 5 + 50);
  textSize(32);
  text("1. Start Game", width / 2, height / 2 +100);
  text("2. Instructions", width / 2, height / 2 + 150);
  text("3. Exit", width / 2, height / 2 + 200);
}

void drawInstructions() {
  image(menuGif,0,0,WIDTH,HEIGHT);
  textAlign(CENTER);
  textSize(32);
  fill(0);
  text("Instructions:", width / 2, 100);
  textSize(20);
  text("Use the arrow keys to move the pad.", width / 2, 200);
  text("Press space to launch the ball.", width / 2, 250);
  text("Press 'm' for multiplication power-up.", width / 2, 500);
  text("Press 'f' for fire power-up.", width / 2, 550);
  text("Press '1-5' to go to a specific level.", width/2,600);
  text("If you pass the level, ur lives reset.", width/2,650);
  text("Press 'b' to go back to menu.", width / 2, 700);
}

void drawGameOver() {
  image(menuGif,0,0,WIDTH,HEIGHT);
  textAlign(CENTER);
  textSize(50);
  fill(0);
  text("Game Over!", width / 2, height / 5 + 50);
  textSize(20);
  text("Press 'm' to return to menu", width / 2, 500);
}

void drawVictory() {
  image(menuGif,0,0,WIDTH,HEIGHT);
  textAlign(CENTER);
  textSize(50);
  fill(0);
  text("Victory!", width / 2, height / 5 + 50);
  textSize(20);
  text("Press 'm' to return to menu", width / 2, 500);
}

void runGame() {
  image(backgroundGif, 0, 0, WIDTH, HEIGHT);
  drawWalls();
  p.update();
  p.draw();
  updateBalls();
  drawBlocks();
  drawHUD();
  if (messageTime > 0) {
    fill(WHITE);
    textSize(32);
    textAlign(CENTER, CENTER);
    textFont(customFont); 
    text(message, WIDTH / 2, 500);
    messageTime--;
  }
  updatePowerUps();
  checkLevelCompletion();
}

void drawWalls() {
  noStroke();
  fill(WHITE,128);
  rect(25, 70, 650, 25);
  rect(0, 70, 25, 800);
  rect(675, 70, 25, 800);
}

void drawHUD() {
  fill(WHITE);
  textSize(20);
  textAlign(LEFT);
  text("Score: " + score, 30, 50);
  textAlign(RIGHT);
  text("Lives: " + lives, WIDTH - 30, 50);
  textAlign(CENTER);
  text("UALGANOID", WIDTH / 2, 50);
}

void drawBlocks() {
  stroke(0);
  strokeWeight(1);
  for (int i = 0; i < blocks.length; i++) {
    for (int j = 0; j < blocks[i].length; j++) {
      if (blocks[i][j] != null) {
        blocks[i][j].draw();
      }
    }
  }
}

void loadLevel(String filename) {
  String[] lines = loadStrings(filename);
  for (int i = 0; i < lines.length; i++) {
    String[] values = lines[i].split(",");
    for (int j = 0; j < values.length; j++) {
      int blockType = int(values[j]);
      color blockColor;
      int hits;
      switch (blockType) {
        case 1:
          blockColor = WHITE;
          hits = 1;
          break;
        case 2:
          blockColor = ORANGE;
          hits = 1;
          break;
        case 3:
          blockColor = CYAN;
          hits = 1;
          break;
        case 4:
          blockColor = GREEN;
          hits = 1;
          break;
        case 5:
          blockColor = RED;
          hits = 1;
          break;
        case 6:
          blockColor = BLUE;
          hits = 1;
          break;
        case 7:
          blockColor = PURPLE;
          hits = 1;
          break;
        case 8:
          blockColor = SILVER;
          hits = 2;
          break;
        case 9:
          blockColor = GOLD;
          hits = 2; 
          break;
        default:
          blockColor = color(0);
          hits = 0;
      }
      if (blockType != 0) {
        blocks[i][j] = new Block(j * 50 + 27, i * 25 + 100, 46, 23, blockColor, hits);
      } else {
        blocks[i][j] = null;
      }
    }
  }
  clearPadAndBall();
  score = 0;
  lives = 3;
  message = "LeveL " + filename.charAt(6);
  messageTime = 180;
  L = false;
}

void clearPadAndBall() {
  p.x = WIDTH / 2 - p.w / 2;
  balls.clear();
  balls.add(new Ball(10, BLUE));
  powerUps.clear();
}

void resetGame() {
  score = 0;
  lives = 3;
  message = "Level 1";
  messageTime = 180;
  currentLevel = 1;
  victorySoundPlayed = false;
  gameOverSoundPlayed = false;
  L = false;
  p = new Pad(100, 750, 100, 25);
  blocks = new Block[15][13];
  balls.clear();
  balls.add(new Ball(10, BLUE));
  powerUps.clear();
}

void updateBalls() {
  for (int i = balls.size() - 1; i >= 0; i--) {
    Ball b = balls.get(i);
    b.update();
    b.draw();
    if (b.y - b.r > HEIGHT) {
      balls.remove(i);
    }
  }
  if (balls.isEmpty()&& !L) {
    loseLife();
  }
}

void updatePowerUps() {
  for (int i = powerUps.size() - 1; i >= 0; i--) {
    PowerUp pu = powerUps.get(i);
    pu.update();
    pu.draw();
    if (pu.y > HEIGHT) {
      powerUps.remove(i);
    } else if (pu.y + 20 >= p.y && pu.x >= p.x && pu.x <= p.x + p.w) {
      applyPowerUp(pu.type);
      powerUps.remove(i);
    }
  }
}

void applyPowerUp(char type) {
  if (type == 'm') {
    ArrayList<Ball> newBalls = new ArrayList<Ball>();
    for (Ball b : balls) {
      if (b.launched) {
        for (int i = 0; i < 2; i++) {
          Ball newBall = new Ball(b.r, b.c);
          newBall.x = b.x;
          newBall.y = b.y;
          newBall.vx = b.vx * cos(random(TWO_PI));
          newBall.vy = sqrt(sq(b.vx) + sq(b.vy) - sq(newBall.vx));
          newBall.launched = true;
          newBall.onFire = b.onFire;
          newBall.fireTime = b.fireTime;
          newBalls.add(newBall);
        }
      }
    }
    balls.addAll(newBalls);
  } else if (type == 'f') {
    for (Ball b : balls) {
      if (b.launched) {
        b.onFire = true;
        b.fireTime = 600; 
      }
    }
  }
}

void checkLevelCompletion() {
  boolean levelComplete = true;
  for (int i = 0; i < blocks.length; i++) {
    for (int j = 0; j < blocks[i].length; j++) {
      if (blocks[i][j] != null && blocks[i][j].c != GOLD) {
        levelComplete = false;
        break;
      }
    }
  }
  if (levelComplete) {
    if (currentLevel < 5) {
      currentLevel++;
      loadLevel("level_" + currentLevel + ".lvl");
      levelup.play();
    } else {
      if(!victorySoundPlayed){
        victory.play();
        victorySoundPlayed = true;
      }
      gameState = GameState.VICTORY;
    }
  }
}

void loseLife() {
  lives--;
  if (lives > 0) {
    clearPadAndBall();
    downlives.play();
    message = "Life lost";
    messageTime = 180;
  } else {
    lives = 0;
    if (!gameOverSoundPlayed) {
      gameover.play();
      gameOverSoundPlayed = true;
    }
    gameState = GameState.GAME_OVER;
  }
}

void keyPressed() {
  if (gameState == GameState.MENU) {
    if (key == '1') {
      resetGame();
      gameState = GameState.GAME;
      loadLevel("level_1.lvl");
    } else if (key == '2') {
      gameState = GameState.INSTRUCTIONS;
    } else if (key == '3') {
      exit();
    }
  } else if (gameState == GameState.INSTRUCTIONS) {
    if (key == 'b') {
      gameState = GameState.MENU;
    }
  } else if (gameState == GameState.GAME_OVER || gameState == GameState.VICTORY) {
    if (key == 'm') {
      gameState = GameState.MENU;
    }
  } else if (gameState == GameState.GAME) {
    if (keyCode == LEFT) {
      p.v = -p.maxv;
    } else if (keyCode == RIGHT) {
      p.v = p.maxv;
    }

    if (!L && key == ' ' && balls.get(0).vx == 0 && balls.get(0).vy == 0) {
      balls.get(0).launch();
    }
    if (Character.isDigit(key)) {
      int level = key - '0';
      if (level >= 1 && level <= 5) {
        currentLevel = level;
        loadLevel("level_" + level + ".lvl");
      }
    }
    if (key == 'm') {
      PowerUp pu = new PowerUp(p.x + p.w / 2, HEIGHT / 2, 'm', powerUpMGif);
      pu.startGif();
      powerUps.add(pu);
    } else if (key == 'f') {
      PowerUp pu = new PowerUp(p.x + p.w / 2, HEIGHT / 2, 'f', powerUpFGif);
      pu.startGif();
      powerUps.add(pu);
    }
  }
}

void keyReleased() {
  if (keyCode == LEFT || keyCode == RIGHT) {
    p.v = 0;
  }
}
