========================================================================
  CARD GAME FRAMES — 4-SET ITCH.IO ASSET PACK (51 ASSETS)
========================================================================

Designed for indie deckbuilders, TCGs, roguelikes, RPGs, Tabletop
Simulator mods, and home print-and-play prototypes.

------------------------------------------------------------------------
  SHARED CARD TEMPLATE
------------------------------------------------------------------------

Every frame and card back in all 4 sets uses the same canvas, so one
Godot / Unity / Unreal card prefab can swap any frame or back:

  - Canvas Size:          750 x 1050 px (2.5" x 3.5" at 300 ppi,
                          trim size, no print bleed included)
  - Art Placement Area:   x: 80..670 (590 px), y: 96..586 (490 px)
                          Size your card art to this box and place it
                          behind the frame. Every frame's art window
                          opening lies inside it, so no gaps show on
                          any frame.
  - Art Safe Area:        x: 112..638 (526 px), y: 140..547 (407 px)
                          Visible through every frame. Keep faces,
                          focal points and key details inside it.
  - Card Backs:           Fit inside x: 10..741, y: 14..1038.

Window openings differ a little per design (arched tops, rounded
corners), and ornaments such as corner gems, thorns and leaves reach
further out on some frames. The text panel sits in the lower part of
every frame.

------------------------------------------------------------------------
  INCLUDED SETS (27 CARD FRAMES + 24 CARD BACKS = 51 ASSETS)
------------------------------------------------------------------------

1. 01_HandPainted_Fantasy/ (7 Frames + 6 Card Backs)
   Gouache & acrylic painterly fantasy style
   Frames:
   - handpainted_common         (Carved oak & aged iron)
   - handpainted_uncommon       (Mossy forest wood & emerald ivy)
   - handpainted_rare           (Royal sapphire & brushed silver)
   - handpainted_legendary      (Gilded gold, ruby & dragon filigree)
   - handpainted_arcane_spell   (Runestone, wax-seal orb & crystals)
   - handpainted_frost_relic    (Glacial ice & frosted birchwood)
   - handpainted_infernal_boss  (Volcanic basalt, forge-iron & magma)
   Card Backs:
   - handpainted_card_back          (Sapphire & gold compass)
   - handpainted_card_back_emerald  (Mossy wood & emerald oak-wreath)
   - handpainted_card_back_crimson  (Crimson velvet & gold crest)
   - handpainted_card_back_arcane   (Royal violet & amethyst star)
   - handpainted_card_back_frost    (Glacial blue & snowflake crystal)
   - handpainted_card_back_infernal (Obsidian & molten sun-forge)

2. 02_Dark_Gothic/ (7 Frames + 6 Card Backs)
   Moody dark fantasy / eldritch roguelike deckbuilder style
   Frames:
   - dark_gothic_common         (Weathered wrought iron & slate)
   - dark_gothic_uncommon       (Verdigris bronze & spectral emerald)
   - dark_gothic_rare           (Tarnished silver & amethyst tracery)
   - dark_gothic_legendary      (Blood-gold obsidian cathedral)
   - dark_gothic_bone_necromancy (Ossuary bone, black iron & soul-flame)
   - dark_gothic_crimson_curse  (Barbed black iron, blood-moon & roses)
   - dark_gothic_eldritch_tome  (Cracked obsidian, brass & amber eye)
   Card Backs:
   - dark_gothic_card_back          (Crimson stained-glass rose window)
   - dark_gothic_card_back_iron     (Wrought iron & lancet seal)
   - dark_gothic_card_back_spectral (Verdigris bone & teal lantern)
   - dark_gothic_card_back_amethyst (Tarnished silver quatrefoil)
   - dark_gothic_card_back_briar    (Barbed iron, roses & blood-moon)
   - dark_gothic_card_back_eldritch (Obsidian & brass astrolabe)

3. 03_SciFi_CyberHUD/ (7 Frames + 6 Card Backs)
   Sleek futuristic tactical cyberpunk / sci-fi HUD style
   Frames:
   - scifi_hud_common           (Brushed gunmetal titanium & carbon)
   - scifi_hud_uncommon         (Tactical olive exo-armor & emerald)
   - scifi_hud_rare             (Anodized cobalt & cyan holo-trim)
   - scifi_hud_legendary        (Obsidian-gold & plasma conduits)
   - scifi_hud_stealth_ops      (Stealth-black carbon & red lasers)
   - scifi_hud_hazard_mech      (Industrial yellow/black hazard mech)
   - scifi_hud_cyberpunk_neon   (Night-purple chrome & magenta/cyan)
   Card Backs:
   - scifi_hud_card_back         (Titanium & cyan/gold hex core)
   - scifi_hud_card_back_emerald (Olive armor & emerald bio-circuit)
   - scifi_hud_card_back_stealth (Jet-black stealth & red reticle)
   - scifi_hud_card_back_hazard  (Yellow/black hazard & orange turbine)
   - scifi_hud_card_back_neon    (Purple chrome & magenta/cyan prism)
   - scifi_hud_card_back_gold    (Obsidian-gold plasma reactor)

4. 04_Celestial_Tarot/ (6 Frames + 6 Card Backs)
   Art Nouveau celestial, alchemical & tarot card style
   Frames:
   - celestial_tarot_moonlit    (Antique brass, ivory & pearl moons)
   - celestial_tarot_alchemist  (Copper filigree, sage-teal & jade)
   - celestial_tarot_astral     (Midnight indigo, silver & star charts)
   - celestial_tarot_solar      (Gilded sunburst gold & royal navy)
   - celestial_tarot_eclipse    (Obsidian, rose-gold & solar eclipse)
   - celestial_tarot_seraphic   (Alabaster marble, wings & opal)
   Card Backs:
   - celestial_tarot_card_back           (Navy & gold sunburst mandala)
   - celestial_tarot_card_back_moonlit   (Brass, ivory & double crescent)
   - celestial_tarot_card_back_alchemist (Copper, sage-teal & jade star)
   - celestial_tarot_card_back_astral    (Indigo, silver & star astrolabe)
   - celestial_tarot_card_back_eclipse   (Rose-gold & solar eclipse ring)
   - celestial_tarot_card_back_seraphic  (Marble, wings & opal halo-star)

------------------------------------------------------------------------
  FILE FORMATS PER ASSET
------------------------------------------------------------------------

- Card Frames (27 total):
    *_frame_transparent.png   Transparent outer background + transparent
                              interior art window (drop art behind!)
    *_frame_full.png          Transparent outer background + dark art
                              window backdrop included
    *.psd                     Layered Photoshop / GIMP / Affinity source
                              (Card_Frame with the art window as a
                              vector mask + Art_Window_Backdrop layer)
- Card Backs (24 total):
    *.png                     Transparent outer background (750 x 1050)
    *.psd                     Layered PSD source
========================================================================

------------------------------------------------------------------------
  LICENSE
------------------------------------------------------------------------

See LICENSE.txt: use the frames and backs in any number of your own
projects, commercial or not. Don't resell or redistribute the files
on their own.
