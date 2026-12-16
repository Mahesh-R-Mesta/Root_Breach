# NEURAL COLLAPSE — Asset Production Manifest

This manifest tracks every visual and audio asset required for **NEURAL COLLAPSE**.  
**Rule:** Production assets are generated/authored incrementally starting in **Phase 2** (after Phase 1 approval). Greybox placeholders are used during Phase 3 prototyping where assets are not yet ready.

---

## 0. Phase 2 Visual Targets (Concept References — Not Production Sprites)

Generated 2026-12-07 with the built-in image generator (Gemini Flash image model). Prompts are in the conversation scratch folder. These images set the style; final sprites will be redrawn or cleaned up on the 16 px grid.

| ID | File | Source Size | Native Test | Status |
|----|------|-------------|-------------|--------|
| `VT-01` | `assets/art/concepts/kael_master_v4.jpg` (+ `_v4_keyed.png`); v1 kept as `kael_master.jpg` | 1024×1024 | `kael_native_48.png` (48×48, ~30 px tall, from v4) | **Approved** 2026-12-07 |
| `VT-02` | `assets/art/concepts/drone_master.jpg` (+ `_keyed.png`) | 1024×1024 | `drone_native_32.png` (32×32) | **Approved** 2026-12-07 |
| `VT-03` | `assets/art/concepts/forgotten_district_bg.jpg` | 1376×768 | `forgotten_district_bg_480x270.png` | **Approved** 2026-12-07 (style board only) |
| `VT-04` | `assets/art/concepts/preview_native_480x270.png` | 480×270 | Kael + Drone composited on the District plate | **Approved** 2026-12-07 |
| `PH-01` | `assets/art/tilesets/district_placeholder.png` | 48×16 | 3-tile 16×16 placeholder atlas (fill, top edge, one-way) | **Active Placeholder** (Phase 3) |
| `PH-02` | `assets/art/backgrounds/district_far_480x270.png` | 480×270 | Parallax far plate (walkway blended to void) | **Active Placeholder** (Phase 3) |

**Known issues to fix before production:**
- Kael v1: three-quarter front pose, and the baton and wrist deck were on the same arm. **v4 fixes both**: the head is in right-facing profile, the deck is on the near arm and the baton is in the far hand. The torso is still slightly three-quarter, which is common in side-scroller sprites. v4 was generated from text only, because edits from the v1 image kept copying its pose. Its baked-in ground line was removed during keying.
- Kael at native size: the steel-blue edge light helps only a little, and the navy jacket still sits close to dark backgrounds. Plan: give the in-game sprite a lighter rim colour (`#64748B`) and/or a subtle cyan back-light from the backpack LED.
- District: the plate has foreground girders and a walkway baked in, so it must be split into separate parallax layers (BG-0 to BG-2) before use.
- All downscales have 245–291 colours (JPEG noise and area averaging). Production sprites need palette reduction to about 14 colours per character.

## 1. Characters & NPCs

| ID | Asset Name | Category | Dimensions | Format | Status |
|----|------------|----------|------------|--------|--------|
| `CHR-01` | Kael Vance — Idle Sheet (PixelLab) | Character | `240×48` (`5×48×48`) | PNG (RGBA) | **Live** (`assets/art/characters/kael_idle_48.png`) |
| `CHR-02` | Kael Vance — Movement Sheets: Run (8f), Jump (4f), Dash (4f) (PixelLab) | Character | `48×48` strips | PNG (RGBA) | **Live** (`kael_run_48.png`, `kael_jump_48.png`, `kael_dash_48.png`) |
| `CHR-03` | Kael Vance — Combat/Tech Sheets: Atk1 (4f), Atk2 (4f), Atk3 (6f), Tech (4f), Hurt (4f), Death (6f) (PixelLab) | Character | `48×48` strips | PNG (RGBA) | **Live** (`kael_attack1/2/3_48.png`, `kael_tech/hurt/death_48.png`) |
| `CHR-04` | Mira Chen — Shelter NPC & Radio Portrait | Character | `48×48` (4f) + `32×32` | PNG (RGBA) | Planned |
| `CHR-05` | Dr. Elena Sato & AEGIS-9 Radio Portraits | UI/Char | `32×32` each | PNG (RGBA) | Planned |

---

## 2. Regular Enemies (8 Archetypes)

| ID | Asset Name | Canvas | Est. Frames | Status |
|----|------------|--------|-------------|--------|
| `ENM-01` | Surveillance Drone (PixelLab `hover` 5f) | `32×32` | 5 | **Live** (`assets/art/enemies/drone_hover_32.png`) |
| `ENM-02` | Security Turret (Wall/Ceiling) | `32×32` | 11 | Queued (Next PixelLab refill) |
| `ENM-03` | Combat Android (PixelLab `walk` 6f) | `68×68` | 6 | **Live** (`assets/art/enemies/combat_android_walk.png`) |
| `ENM-04` | Scrap Loader / Welder Bot | `48×48` | 14 | Queued (Next PixelLab refill) |
| `ENM-05` | Heavy Enforcer (PixelLab `march` 6f) | `88×88` | 6 | **Live** (`assets/art/enemies/heavy_enforcer_march.png`) |
| `ENM-06` | Hunter Scout & Boss 2 Valkyrie (PixelLab `sprint` 6f) | `68×68` | 6 | **Live** (`assets/art/enemies/hunter_valkyrie_sprint.png`) |
| `ENM-07` | Underwater Drone (Manta-Bot) | `48×48` | 16 | Planned |
| `ENM-08` | Neural Guardian | `64×64` | 18 | Planned |

---

## 3. Bosses (5 Encounters)

| ID | Asset Name | Canvas / Rig | Status |
|----|------------|--------------|--------|
| `BOS-01` | Factory Overseer (MK-IV) — Modular Gantry & Core | `128×128` + arms | Planned |
| `BOS-02` | The Hunter (Unit-00 "Valkyrie") | `64×64` (~28f) | Planned |
| `BOS-03` | Abyssal Core (Leviathan Drone-Sub) | `144×80` (~18f) | Planned |
| `BOS-04` | War Machine (Bastion-07) | `128×96` (~24f) | Planned |
| `BOS-05` | The Architect (AEGIS-9 Central Core) | `128×128` + nodes | Planned |

---

## 4. Regional Tilesets & Parallax Backgrounds

| ID | Region | Tileset (`16×16` grid) | Parallax Layers (`480×270`) | Status |
|----|--------|------------------------|-----------------------------|--------|
| `ENV-01` | Forgotten District | `256×256` PNG | 3 layers (Skyline, Ruins, Street Wall) | Planned |
| `ENV-02` | Industrial Core | `256×256` PNG | 3 layers (Furnace, Pipes, Gantry) | Planned |
| `ENV-03` | Neural Research Facility | `256×256` PNG | 3 layers (Vault, Server Racks, Glass) | Planned |
| `ENV-04` | Submerged Network | `256×256` PNG | 3 layers (Abyss, Sunken Towers, Cables) | Planned |
| `ENV-05` | Autonomous Warzone | `256×256` PNG | 3 layers (Smoky Sky, Bunkers, Barricades) | Planned |
| `ENV-06` | The Neural Nexus | `256×256` PNG | 3 layers (Obsidian Spire, Data Streams) | Planned |

---

## 5. Interactive Props, VFX & UI

| ID | Asset Name | Dimensions | Status |
|----|------------|------------|--------|
| `PRP-01` | Relay Terminal (Save/Fast Travel) | `32×48` (4f) | Planned |
| `PRP-02` | Electronic Door (Lv.1 & Lv.2) & EMP Barrier | `16×48` (4f) | Planned |
| `PRP-03` | Red Security Laser Emitter & Beam | `16×16` + tileable beam | Planned |
| `PRP-04` | Industrial Crane, Elevator, Fuse Box, Lore Terminal | `16×16` to `48×32` | Planned |
| `PRP-05` | Pickups (Hull Cell, Capacitor Node, Firmware Chip, Data Shard) | `16×16` (4f each) | Planned |
| `VFX-01` | EMP Ring, Hit Sparks, Dash Trail, Hack Reticle, Water Bubbles | `16×16` to `96×96` | Planned |
| `UI-01` | HUD Bars, Map Tiles, Firmware Icons, Android Touch Controls | `16×16` to `64×64` | Planned |

---

## 6. Audio Manifest

| ID | Category | Count | Format | Status |
|----|----------|-------|--------|--------|
| `AUD-MUS` | Music Tracks (Title, 6 Regional Ambience/Loops, Boss Theme, Final Boss) | 9 | OGG Vorbis (looping) | Planned |
| `AUD-AMB` | Environmental Loops (Rain, Foundry, Servers, Underwater, Warzone) | 5 | OGG Vorbis | Planned |
| `AUD-SFX` | Player, Combat, Hacking, EMP, Enemy Telegraphs, UI | ~38 | WAV / OGG | Planned |
