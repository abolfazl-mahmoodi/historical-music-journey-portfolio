PImage reviewFoliage, oliveBehindTraveler;
JSONObject reviewLayout;

class DelphiReviewBackdrop extends ArtLayer {
  final PImage twilight;

  DelphiReviewBackdrop() {
    super("art-review/landscape.png", 0, -286, 1990, 1120, .19f);
    twilight = loadImage("art-review/twilight.png");
  }

  void render(float offset) {
    super.render(offset);
    float blend = constrain((offset / (WORLD - width) - .57f) / .24f, 0, 1);
    tint(255, 255 * blend * blend * (3 - 2 * blend));
    image(twilight, x - offset * depth, y, w, h);
    noTint();
  }
}

void loadReviewGreekScene() {
  reviewLayout = loadJSONObject("art-review/layout.json");
  mountains = new DelphiReviewBackdrop();
  reviewFoliage = loadImage("final-art/olive-leaves.png");
  oliveBehindTraveler = loadImage("final-art/olive-tree.png");
  JSONArray entries = loadJSONArray("discoveries.json");
  String[] names = {"workshop", "sanctuary", "legacy"};
  for (int i = 0; i < names.length; i++) {
    JSONObject fact = entries.getJSONObject(i);
    JSONObject placement = reviewLayout.getJSONObject(names[i]);
    stops[i] = ANCHOR + fact.getFloat("progress") * (WORLD - width);
    float w = placement.getFloat("width");
    float x = stops[i] - fact.getFloat("focusX") * w + placement.getFloat("shift");
    String plate = i == 0 ? "final-art/greek-artisan.png" : "art-review/" + names[i] + ".png";
    ArtLayer group = new ArtLayer(plate, x, 0, w, 0, 1);
    group.h = w * group.art.height / group.art.width;
    group.y = 583 - group.h * placement.getFloat("base");
    sections[i] = group;
    fact.setJSONArray("zone", placement.getJSONArray("zone"));
    discoveries[i] = new Discovery(fact, group, stops[i]);
  }
}

void applyReviewPersianLegacy(ArtLayer legacy, JSONObject fact) {
  JSONObject placement = reviewLayout.getJSONObject("persia");
  PImage room = loadImage("art-review/persia.png");
  PImage original = legacy.art;
  float paintingWidth = room.width * placement.getFloat("paintingWidth");
  PGraphics composition = createGraphics(room.width, room.height);
  composition.beginDraw();
  composition.clear();
  composition.image(original, room.width * placement.getFloat("paintingX"),
    room.height * placement.getFloat("paintingY"), paintingWidth,
    paintingWidth * original.height / original.width);
  composition.image(room, 0, 0);
  composition.endDraw();

  legacy.art = composition.get();
  legacy.w = placement.getFloat("width");
  legacy.x = stops[2] - legacy.w * fact.getFloat("focusX") + placement.getFloat("shift");
  legacy.h = legacy.w * room.height / room.width;
  legacy.y = 583 - legacy.h * placement.getFloat("base");
  fact.setJSONArray("zone", placement.getJSONArray("zone"));
}

final int OLIVE_ROOT_ROW = 884;
final float OLIVE_DEPTH = 1.26f;
final float OLIVE_WIDTH = 960;
final float[] oliveOrigins = {510, 2040, 4270, 6030};

float oliveGround(float screenX) { return ground(camera + screenX); }

void drawGreekOlives(PImage layer, boolean roots) {
  pushStyle();
  for (float origin : oliveOrigins) {
    float x=origin-camera*OLIVE_DEPTH;
    if (x+OLIVE_WIDTH<0 || x>width) continue;

    float scale=OLIVE_WIDTH/layer.width;
    float base=oliveGround(x+layer.width*.27f*scale);
    if (roots) {
      noStroke();
      fill(52,29,26);
      beginShape();
      for (int i=0;i<=30;i++) {
        float u=i/30f, px=x+(110+1260*u)*scale;
        float rise=34*pow(sin(PI*u),1.7f);
        vertex(px,oliveGround(px)-rise);
      }
      vertex(x+1370*scale,height);
      vertex(x+110*scale,height);
      endShape(CLOSE);
      tint(255,232);
    } else noTint();
    image(layer,x,base-OLIVE_ROOT_ROW*scale,OLIVE_WIDTH,layer.height*scale);
  }
  popStyle();
}

void drawReviewGreekForeground() { drawGreekOlives(reviewFoliage,false); }
void drawGreekTreesBehindTraveler() { drawGreekOlives(oliveBehindTraveler,true); }
