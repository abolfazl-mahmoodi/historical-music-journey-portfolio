# v8 sources, rights and interpretation

## Exact user-selected music

[Wikimedia Commons: 1st delphic hymn.mid](https://commons.wikimedia.org/wiki/File:1st_delphic_hymn.mid)
by **Rnabet**, transcribed with Midigraphy 1.4.2, format 0. Retrieved 18 November
2026; current file history entry 21 December 2012 14:03 UTC. The author declares
**public domain worldwide**, with an unrestricted-use fallback statement. The
saved file page records that declaration. Original binary is retained under
`sources/1st_delphic_hymn.mid` (1,917 bytes), SHA256:
`7f32f75adcac4cc386d15f609c2db9550376391bc3d6455bb1e43dd2c16b1ffb`.

The entire MIDI is used, not a newly composed excerpt. Its event duration is
**64.8 seconds**, 480 ticks/quarter. It contains two simultaneous melodic channels:
nylon acoustic guitar (program 24, zero-based) and orchestral harp (46). All 220
note attacks (110 per channel), pitch order, channel, velocities, note-off times
and tempo-derived timing are retained at 48 kHz sample resolution. The render
adds 3 seconds for release after the MIDI end; the 67.8-second loop returns after
the full passage/tail. There is no time stretching, transposition, added aulos,
chorus, orchestral arrangement, electric guitar, synthetic pad or substitute
24-second test score. The workshop has a quieter nylon-only rendering of the
same notes; it introduces no new tune.

The initial 15-second audition was accepted in this Codex chat on 18 November
2026. That accepts using the original nylon/harp pairing for this proposal; the
**complete location mix remains subject to review**. The two single-patch
alternatives are listening studies, not new approved arrangements. MIDI does not
contain an immutable recording: different sampled renderers sound different.

### Rendering/sample rights

- **GeneralUser GS 2.0.3**, S. Christian Collins,
  [official source](https://github.com/mrbumpy409/GeneralUser-GS),
  [author's page](https://schristiancollins.com/generaluser).
  GeneralUser GS License v2.0 expressly permits private/commercial music creation
  and recordings. The complete license is retained in `sources/GeneralUser-GS-LICENSE.txt`.
  Soundfont SHA256 `9575028c7a1f589f5770fccc8cff2734566af40cd26ed836944e9a5152688cfe`.
  The author's license also discloses incomplete historical provenance for some
  contributed samples; this is retained verbatim rather than claiming an audit
  of every source recording. Only rendered audio is in the runnable package;
  the font is a generation tool, not a runtime download/dependency.
- **TinySoundFont**, Bernhard Schelling and contributors,
  [upstream](https://github.com/schellingb/TinySoundFont), **MIT**. The vendored
  header and complete copyright/license are in `tools/vendor/`. `render_hymn.c`
  uses its sample playback engine offline. The Processing runtime only plays PCM.
- No Michael Levy or other copyrighted modern performance is used. No commercial
  recording or third-party score arrangement is embedded. This is a sampled
  interpretation of the selected transcription, not a historically authentic
  kithara recording, ancient tuning reconstruction or duplication of Commons'
  server-side playback timbre. Original MIDI patch/channel choices are preserved;
  controller/reverb processing is supplied by this renderer/location mixer.

### Musical validation

`sources/midi-note-verification.json` retains parsed original metadata/events and
all render-event frames. The C renderer's event transport is checked for exact
pitch/channel/note-time equality. `sources/rendered-pitch-check.json` independently
checks 110 distinct attacks in the output: median absolute fundamental deviation
about 1.15 cents, maximum about 8.23 cents (sample/FFT resolution). This diagnostic
does not establish historic tuning or artistic merit. PCM checks verify loop
seam continuity; the first/last values differ by less than .001 full scale.
The complete passage and release are preserved instead of crossfading away notes.

## New character artwork and black treatment

All A/B/C/D designs are rejected for final art and are retained only in historical
versions. E/F are newly generated production concepts informed by the supplied
shadow-theatre GIF and the user's teenager/guitar requirements. No Limbo sprite,
photograph, prior C/D contour or third-party character drawing was traced.

The imagegen skill/tool generated the concept and two separate cutout atlases;
these original outputs are retained here. The user said the character design was
good but requested black shadows. The production SVGs therefore use near-black
silhouettes with sparse cool dark seam detail and a restrained neutral edge for
figure/ground separation. No light skin or brown fill from the concept remains.
Generated art is research/proposal artwork, not claimed as the user's hand drawing.

`tools/build_issue4_characters.py` records atlas extraction, threshold tracing,
proportions and all pivots. Each body/limb/shoe/head/guitar contour is an editable
SVG path; JSON holds joint lengths, scale, guitar angle and real button locations.
E is short utility-jacket/windswept hair; F is shaggy-haired hooded overshirt,
relaxed trousers and canvas shoes. E/F selection and the integrated appearance
remain unapproved. Source-rig geometry uses the same torso frame for guitar and
strap. There is no floating independently animated instrument.

### Honest limits

The generated parts are traced cut-paper shapes with authored pivots, not a full
hand-drawn frame-by-frame production animation. Texture is simplified into vector
seams. Side views mirror for left travel, without a separate turn-around animation;
clothing/hair detail is mostly rigid within each cutout. The shoe plants flat on
the ground after a lifted swing; a fully articulated heel/toe shoe deformation is
not implemented. Fast reversal stress cases still need artistic review even when
contacts remain mathematically planted. Historical stage figures remain flattened
and static. The fine edge separates the black traveler from the black procession;
no scenery PNG, stage placement or thick glowing character halo is introduced.
