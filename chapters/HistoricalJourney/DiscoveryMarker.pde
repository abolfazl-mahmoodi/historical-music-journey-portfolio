final int MARKER_W=265, MARKER_H=40;

float discoveryMarkerX(Discovery d) {
  return constrain(d.resonance.screenX(d.layer,d.resonance.u)+d.markerOffset,12,width-MARKER_W-12);
}

float discoveryMarkerY(Discovery d) {
  return constrain(d.resonance.screenY(d.layer,d.resonance.v)-d.markerLift,35,height-MARKER_H-75);
}

boolean hitDiscoveryMarker(Discovery d,float x,float y) {
  float left=discoveryMarkerX(d), top=discoveryMarkerY(d);
  return x>=left && x<=left+MARKER_W && y>=top && y<=top+MARKER_H;
}

void drawDiscoveryMarker(Discovery d) {
  float x=discoveryMarkerX(d),y=discoveryMarkerY(d);
  float ax=d.resonance.screenX(d.layer,d.resonance.u);
  float ay=d.resonance.screenY(d.layer,d.resonance.v);
  int accent=d.resonance.glint,dark=worldIndex==0?color(34,24,30):worldIndex==1?color(19,43,42):color(30,44,65);
  float leaderX=x+(d.markerOffset<0?MARKER_W-17:17);
  drawDiscoverySeal(d,x,y,ax,ay,leaderX,accent,dark,d.lesson.getString("prompt"),d.lesson.getString("reason"));
}

void drawDiscoverySeal(Discovery d,float x,float y,float ax,float ay,float leaderX,
                       int accent,int dark,String prompt,String reason) {
  pushStyle();
  stroke(dark);strokeWeight(3);line(leaderX,y+MARKER_H,ax,ay);
  stroke(accent,195);strokeWeight(1);line(leaderX,y+MARKER_H,ax,ay);
  fill(dark);stroke(accent,208);rect(x,y,MARKER_W,MARKER_H,4);
  noFill();
  float cx=x+20,cy=y+20;
  stroke(accent,200+42*sin(sceneTime*3));
  if(d==null || worldIndex==0) ellipse(cx,cy,27,27);
  else {
    beginShape();
    for(int i=0;i<8;i++){float t=TWO_PI*i/8;vertex(cx+14*cos(t),cy+14*sin(t));}
    endShape(CLOSE);
  }
  if(d==null){
    for(int i=-1;i<=1;i++)line(cx+i*4,cy-7,cx+i*4,cy+7);
    line(cx-7,cy-7,cx+7,cy-7);line(cx-7,cy+7,cx+7,cy+7);
  } else discoveryGlyph(d,cx,cy);
  lessonText("E · "+prompt,x+42,y+4,216,20,12,accent);
  lessonText(reason,x+42,y+22,216,16,10,color(237,213,174));
  popStyle();
}

void discoveryGlyph(Discovery d,float x,float y) {
  pushMatrix();translate(x,y);noFill();strokeWeight(1.25f);
  if(d.id.equals("stein-workshop")) {
    rect(-8,-5,16,11,1);
    for(int i=-1;i<=1;i++)line(i*4,-5,i*4,6);
    line(-6,-5,-6,0);line(2,-5,2,0);line(6,-5,6,0);
  } else if(d.phase.equals("Make") && worldIndex==0) {
    arc(0,-2,14,19,.05f,PI-.05f);line(-7,-4,7,-4);
    for(int i=-1;i<=1;i++)line(i*3,-4,i*3,6);
  } else if(d.phase.equals("Make")) {
    ellipse(-3,4,8,9);line(-2,2,6,-7);line(4,-7,7,-5);
  } else if(d.phase.equals("Hear")) {
    for(int i=1;i<=3;i++)arc(-4,0,i*6,i*5,-PI*.36f,PI*.36f);
  } else if(worldIndex==0) {
    beginShape();vertex(-7,-4);vertex(0,-8);vertex(7,-4);endShape();
    line(-7,7,7,7);
    for(int i=-1;i<=1;i++)line(i*5,-3,i*5,6);
  } else {
    rect(-6,-7,12,14,1);line(-3,4,4,-4);ellipse(-3,4,3,3);
  }
  popMatrix();
}

void firstInteractionHint() {
  pushStyle();
  noStroke();fill(25,21,28,233);rect(16,height-39,402,23,3);
  lessonText("Watch for a discovery seal. Press E or click it.",25,height-36,392,21,11,color(246,218,166));
  popStyle();
}
