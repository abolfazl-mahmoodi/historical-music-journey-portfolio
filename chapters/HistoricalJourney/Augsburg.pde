ArtLayer augsburgLegacyRoom;

Chapter loadAugsburg() {
  JSONArray rows=loadJSONArray("germany/discoveries.json");
  ArtLayer[] sets=new ArtLayer[3];
  Discovery[] objects=new Discovery[3];
  for(int i=0;i<sets.length;i++) {
    JSONObject row=rows.getJSONObject(i);
    float focus=ANCHOR+row.getFloat("progress")*(WORLD-width);
    float w=row.getFloat("width");
    float x=focus-row.getFloat("focusX")*w;
    ArtLayer plate=new ArtLayer(row.getString("artwork"),x,0,w,1,1);
    plate.h=plate.w*plate.art.height/plate.art.width;
    plate.y=583-row.getFloat("base")*plate.h;
    sets[i]=plate;
    objects[i]=new Discovery(row,plate,focus);
  }
  Chapter chapter=new Chapter("Germany — Augsburg, 1777",
    new ArtLayer("germany/backdrop.png",0,-380,2000,1125,.19f),sets,objects);
  float focusCamera=rows.getJSONObject(2).getFloat("progress")*(WORLD-width);
  float depth=.94f, roomWidth=760;
  augsburgLegacyRoom=new ArtLayer("germany/legacy-room.png",
    ANCHOR+focusCamera*depth-190,0,roomWidth,1,depth);
  augsburgLegacyRoom.h=roomWidth*augsburgLegacyRoom.art.height/augsburgLegacyRoom.art.width;
  augsburgLegacyRoom.y=583-augsburgLegacyRoom.h*.97f;
  chapter.foreground=loadImage("germany/foreground.png");
  return chapter;
}

void drawAugsburgForeground() {
  PImage plate=worlds[2].foreground;
  float w=376,h=w*plate.height/plate.width;
  noTint();
  for(float x:new float[]{80,1770,3780,5550})
    image(plate,x-camera*1.22f,-39,w,h);
}
