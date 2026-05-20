class Pad {
  int x, y, w, h;
  float v;
  float maxv;

  Pad(int x, int y, int w, int h) {
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
    this.v = 0;
    this.maxv = 10;
  }

  void draw() {
    image(pad, this.x, this.y, this.w, this.h);
  }

  void update() {
    movePad();
  }

  void movePad() {
    x += v;
    if (x <= 25) {
      x = 25;
      v = 0;
    } else if (x + w >= 675) {
      x = 675 - w;
      v = 0;
    }
  }
}
