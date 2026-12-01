ArtLayer persianStreet;
final float STREET_DEPTH = .85f;

void applyPersianWorkshop(ArtLayer workshop) {
  workshop.art = loadImage("issue8/workshop-setar.png");
  float join = (stops[0] - ANCHOR) * (1 - STREET_DEPTH);
  persianStreet = new ArtLayer("final-art/setar-arcade.png",
    workshop.x - join, workshop.y, workshop.w, workshop.h, STREET_DEPTH);
}

void drawPersianStreet() {
  pushStyle();
  noStroke();
  float[][] feet = {{1025,745,24},{1065,744,46},{1158,741,58},
    {1260,676,40},{1300,676,22},{1336,671,31},{1380,653,24},{1416,648,20},{1440,637,18}};
  for (float[] foot:feet) {
    float x=persianStreet.x-camera*persianStreet.depth+foot[0]*persianStreet.w/1600;
    float y=persianStreet.y+foot[1]*persianStreet.h/900;
    for (int ring=3;ring>0;ring--) {
      fill(44,34,22,24);
      ellipse(x,y,foot[2]*persianStreet.w/1600+ring*3,2+ring*1.5f);
    }
  }
  popStyle();
  persianStreet.render(camera);
}
