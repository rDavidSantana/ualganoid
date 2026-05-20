class Ball {
  float x, y, vx, vy, r;
  color c;
  boolean launched = false;
  boolean onFire = false;
  int fireTime = 0;
  PImage ballImage;
  PImage fireImage;
  Gif trailGif;

  Ball(float r, color c) {
    this.x = width / 2;
    this.y = p.y - r;
    this.r = r;
    this.c = c;
    this.vx = 0;
    this.vy = 0;
    this.ballImage = ballImg;
    this.fireImage = ballFireImg;
    this.trailGif = fireTrailGif;
  }

  void draw() {
    if (onFire) {
      image(fireImage, this.x - r, this.y - r, r * 2, r * 2);
      drawFireTrail();
    } else {
      image(ballImage, this.x - r, this.y - r, r * 2, r * 2);
    }
  }

  void drawFireTrail() {
    pushMatrix();
    translate(this.x, this.y);
    float angle = atan2(vy, vx) + PI;
    rotate(angle);
    float scaleFactor = 0.25; 
    image(trailGif, -trailGif.width * scaleFactor / 2 + 52, -trailGif.height * scaleFactor / 2 - 7, trailGif.width * scaleFactor, trailGif.height * scaleFactor);
    popMatrix();
  }

  void update() {
    if (vx == 0 && vy == 0) {
      x = p.x + p.w / 2;
    } else {
      x += vx;
      y += vy;
    }
    Collisions();
    if (onFire && fireTime > 0) {
      fireTime--;
      if (fireTime == 0) {
        onFire = false;
      }
    }
  }

  void launch() {
    launched = true;
    float angle = 90;
    if (p.v < 0) {
      angle = 135;
    } else if (p.v > 0) {
      angle = 45;
    }
    y = p.y - r;
    vx = 7 * cos(radians(angle));
    vy = -7 * sin(radians(angle));
  }

  void Collisions() {
    if (x - r <= 25) {
      x = 25 + r;
      vx = -vx;
    }
    if (x + r >= WIDTH - 25) {
      x = WIDTH - 25 - r;
      vx = -vx;
    }
    if (y - r <= 95) {
      y = 95 + r;
      vy = -vy;
    }
    if (y + r >= HEIGHT) {
      balls.remove(this);
      if (balls.isEmpty()) {
        loseLife();
      }
    }
    if (launched) {
      PadCollision();
      BlockCollision();
    }
  }

  void PadCollision() {
    if (y + r >= p.y && vy > 0) { 
        float projX = x;
        if (projX < p.x) projX = p.x; 
        if (projX > p.x + p.w) projX = p.x + p.w; 
        float dist = dist(x, y, projX, p.y);
        if (dist <= r) { 
            float relHit = (projX - p.x) / p.w - 0.5; 
            float angle = 90 - relHit * 90; 
            vx = 7 * cos(radians(angle)); 
            vy = -7 * sin(radians(angle)); 
            padbounce.play(); 
        }
    }
}


  void BlockCollision() {
    for (int i = 0; i < blocks.length; i++) {
      for (int j = 0; j < blocks[i].length; j++) {
        Block block = blocks[i][j];
        if (block != null && collidesWithBlock(block)) {
          handleBlockCollision(block, i, j);
          break;
        }
      }
    }
  }

  boolean collidesWithBlock(Block block) {
    float nearestX = constrain(x, block.x, block.x + block.w);
    float nearestY = constrain(y, block.y, block.y + block.h);
    float deltaX = x - nearestX;
    float deltaY = y - nearestY;
    return (deltaX * deltaX + deltaY * deltaY) < (r * r);
  }
  
  float constrain(float value, float min, float max) {
      if (value < min) return min;
      if (value > max) return max;
      return value;
  }

  void handleBlockCollision(Block block, int i, int j) {
    if (block.hits > 0) {
      if (onFire) {
        if (block.c == GOLD) {
          if (block.hits == block.initialHits) {
            breakHit.play();
          } else {
            blockBreakSound.play();
          }
          block.hits--;
          if (block.hits == 0) {
            blocks[i][j] = null;
            upScore(block);
            blockBreakSound.play();
          }
        } else if (block.c == SILVER || block.c != GOLD) {
          blocks[i][j] = null;
          upScore(block);
          blockBreakSound.play();
        }
      } else if (block.c != GOLD) {
        block.hits--;
        if (block.hits == 0) {
          blocks[i][j] = null;
          upScore(block);
          blockBreakSound.play();
        } else if (block.c == SILVER) {
          breakHit.play();
        }
        if (block.hits == 0 && random(1) < 0.05) {
          char type = random(1) < 0.5 ? 'm' : 'f';
          Gif gif = type == 'm' ? powerUpMGif : powerUpFGif;
          PowerUp pu = new PowerUp(block.x, block.y, type, gif);
          pu.startGif();
          powerUps.add(pu);
        }
      }
    }

    if (!onFire || block.c == GOLD) {
      float nearestX = constrain(x, block.x, block.x + block.w);
      float nearestY = constrain(y, block.y, block.y + block.h);
      float deltaX = x - nearestX;
      float deltaY = y - nearestY;

      if (Math.abs(deltaX) > Math.abs(deltaY)) {
        vx = -vx;
      } else {
        vy = -vy;
      }
    }
  }

  void upScore(Block block) {
    if (block.c == WHITE) score += 50;
    else if (block.c == ORANGE) score += 60;
    else if (block.c == CYAN) score += 70;
    else if (block.c == GREEN) score += 80;
    else if (block.c == RED) score += 90;
    else if (block.c == BLUE) score += 100;
    else if (block.c == PURPLE) score += 110;
    else if (block.c == SILVER) score += 200;
    else if (block.c == GOLD) score += 1000;
  }
}
