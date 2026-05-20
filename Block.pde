class Block {
  float x, y, w, h;
  color c;
  int hits;
  int initialHits;

  Block(float x, float y, float w, float h, color c, int hits) {
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
    this.c = c;
    this.hits = hits;
    this.initialHits = hits;
  }

  void draw() {
    if (c == SILVER && hits < initialHits) {
      fill(100,100,100);
      rect(this.x, this.y, this.w, this.h, 5);
    } else if (c == GOLD && hits < initialHits) {
      fill(184, 134, 11);
      rect(this.x, this.y, this.w, this.h, 5);
    } else {
      fill(this.c);
      rect(this.x, this.y, this.w, this.h, 5);
    }
  }
}
