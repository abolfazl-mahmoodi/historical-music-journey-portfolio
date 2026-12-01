class ResonantInk {
  final JSONArray marks;
  final float u, v;
  final int ink, glint;

  ResonantInk(JSONObject data) {
    JSONArray center = data.getJSONArray("anchor");
    u = center.getFloat(0);
    v = center.getFloat(1);
    marks = data.getJSONArray("strokes");
    ink = unhex(data.getString("ink"));
    glint = unhex(data.getString("glint"));
  }

  float screenX(ArtLayer layer, float localX) { return layer.x - camera + localX * layer.w; }
  float screenY(ArtLayer layer, float localY) { return layer.y + localY * layer.h; }

  void draw(ArtLayer layer) {
    float x = screenX(layer,u), y = screenY(layer,v);
    if (x < 38 || x > width - 38 || y < 32 || y > height - 24) return;
    float phase = sceneTime * .29f;
    float breath = .5f + .5f * sin(phase * TWO_PI);
    pushStyle();
    noFill();
    stroke(glint, 118 + 68 * breath);
    strokeWeight(1.15f);
    for (int i = 0; i < marks.size(); i++) {
      JSONArray path = marks.getJSONArray(i);
      beginShape();
      for (int j = 0; j < path.size(); j += 2) {
        vertex(screenX(layer, path.getFloat(j)), screenY(layer, path.getFloat(j + 1)));
      }
      endShape();
    }
    strokeWeight(.8f);
    for (int i = 0; i < 2; i++) {
      float pulse = (phase + i * .31f) % 1;
      float radius = 10 + 21 * pulse;
      stroke(ink, 132 * sin(pulse * PI));
      arc(x, y, radius * 2, radius * 1.15f, -.73f, .73f);
      stroke(glint, 119 * sin(pulse * PI));
      arc(x - 1, y - 1, radius * 2, radius * 1.15f, -.73f, .73f);
    }

    popStyle();
  }
}
