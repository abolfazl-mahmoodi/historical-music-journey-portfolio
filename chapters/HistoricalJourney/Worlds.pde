volatile int worldIndex=0;boolean credits=false;Chapter[] worlds=new Chapter[3];WorldTransition portal=new WorldTransition();
class Chapter{
 String title;ArtLayer background;ArtLayer[] sections;Discovery[] discoveries;PImage foreground;boolean[] visits=new boolean[3];
 Chapter(String t,ArtLayer b,ArtLayer[] s,Discovery[] d){title=t;background=b;sections=s;discoveries=d;}
}
void loadScene(){
 presentation=loadJSONObject("presentation.json");SPEED=presentation.getFloat("walkingSpeed");help=presentation.getBoolean("helpOnStart");debugSpeedToggle=presentation.getBoolean("debugSpeedToggle");
 lessonData=loadJSONObject("learning.json");
 loadReviewGreekScene();worlds[0]=new Chapter("Greece — Delphi, c.128 BCE",mountains,sections,discoveries);worlds[0].visits=visited;
 JSONArray data=loadJSONArray("persia/discoveries.json");ArtLayer[] layers=new ArtLayer[3];Discovery[] objects=new Discovery[3];
 for(int i=0;i<3;i++){JSONObject d=data.getJSONObject(i);float w=i==0?630:i==1?640:1100,h=w*9/16f;
  float x=stops[i]-d.getFloat("focusX")*w+(i<2?115:0);layers[i]=new ArtLayer(d.getString("artwork"),x,583-h*.93f,w,h,1);if(i==0)applyPersianWorkshop(layers[i]);if(i==2)applyReviewPersianLegacy(layers[i],d);objects[i]=new Discovery(d,layers[i],stops[i]);}
 ArtLayer far=new ArtLayer("final-art/persian-valley.png",0,-285,1990,1120,.19f);
 worlds[1]=new Chapter("Persia — Safavid Isfahan, c.1650",far,layers,objects);worlds[1].foreground=loadImage("persia/foliage.png");
 worlds[2]=loadAugsburg();portal.load();
}
void useWorld(int index,float x){
 if(index<0||index>=worlds.length||worlds[index]==null)return;
 worldIndex=index;Chapter c=worlds[index];mountains=c.background;sections=c.sections;discoveries=c.discoveries;visited=c.visits;

 if(soundscape!=null)soundscape.stopListeningPreview();
 active=-1;leftHeld=rightHeld=false;neutral=false;sceneTime=0;if(steps!=null)steps.clear();if(actor!=null)actor.reset(x);else{traveler=x;camera=x-ANCHOR;}
 freezeUntilInput=false;
}
void drawPersianForeground(){
 noTint();for(float x:new float[]{0,1500,3200,4800,6400})image(worlds[1].foreground,x-camera*1.32f,presentation.getFloat("persianForegroundY"),1000,562.5f);
}
PImage makePersianText(String value,int w,int h){
 java.awt.image.BufferedImage b=new java.awt.image.BufferedImage(w,h,java.awt.image.BufferedImage.TYPE_INT_ARGB);
 java.awt.Graphics2D g=b.createGraphics();g.setRenderingHint(java.awt.RenderingHints.KEY_TEXT_ANTIALIASING,java.awt.RenderingHints.VALUE_TEXT_ANTIALIAS_ON);
 java.awt.Font font=new java.awt.Font("Geeza Pro",java.awt.Font.PLAIN,14);g.setColor(new java.awt.Color(229,202,158));
 java.text.AttributedString text=new java.text.AttributedString(value);text.addAttribute(java.awt.font.TextAttribute.FONT,font);
 java.awt.font.LineBreakMeasurer lines=new java.awt.font.LineBreakMeasurer(text.getIterator(),g.getFontRenderContext());float y=0;
 while(lines.getPosition()<value.length()){java.awt.font.TextLayout line=lines.nextLayout(w);y+=line.getAscent();line.draw(g,w-line.getAdvance(),y);y+=line.getDescent()+line.getLeading()+4;}
 g.dispose();
 PImage image=new PImage(w,h,ARGB);b.getRGB(0,0,w,h,image.pixels,0,w);image.updatePixels();return image;
}
void drawCredits(){drawCredits(true);}
void drawCredits(boolean showNavigation){
 pushStyle();noStroke();fill(18,22,25,250);rect(75,74,950,476,5);
 fill(231,205,160);textAlign(LEFT);textSize(16);text("Music and historical sources",105,109);
 textSize(12);textLeading(20);
 text("Greece: First Delphic Hymn, Rnabet MIDI, existing nylon/harp rendering.\n"
  +"Persia: Segah-Setar, Leyth (2011), CC BY-SA 3.0. Modern setar recording.\n"
  +"commons.wikimedia.org/wiki/File:Segah-Setar.ogg  /  creativecommons.org/licenses/by-sa/3.0/\n"
  +"Painting: Seated princess, c.1600, probably Bukhara. Smithsonian S1986.304.\n\n"
  +"Germany: Dittersdorf, Hocus Pocus overture (1790), Kaila Rochelle / Kenneth Babb.\n"
  +"Pianoteq Walter model, recorded 2009. Later illustration, not a 1777 performance.\n"
  +"commons.wikimedia.org/wiki/File:PianoTeq_Walter_Ditters_Ouverture_09_0822_alt.ogg\n"
  +"CC BY-SA 4.0 / creativecommons.org/licenses/by-sa/4.0/\n"
  +"Adaptation: excerpt, mono conversion, loop overlap, spatial processing and portal fades.\n"
  +"Keys and cutaway: original educational synthesis and illustration.\n"
  +"Historical reference: Berlin Musical Instrument Museum, Stein, Augsburg 1775, cat. 5013.\n\n"
  +"Footsteps: Kenney Impact Sounds, CC0. See Notes for source and license details.\n"
  +(showNavigation?"C: close.  G: return to Greece.  R: restart the current chapter.":"AI-assisted illustrations and references: see the bundled Notes and PROVENANCE."),
  105,137,889,410);
 popStyle();
}
