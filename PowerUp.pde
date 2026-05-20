class PowerUp {
  float x, y, vy = 2;
  char type;
  Gif gif;

  PowerUp(float x, float y, char type, Gif gif) {
    this.x = x;
    this.y = y;
    this.type = type;
    this.gif = gif;
  }

  void startGif() {
    gif.play();
  }

  void draw() {
    image(gif, this.x, this.y, 20, 20);
  }

  void update() {
    this.y += vy;
  }
}
