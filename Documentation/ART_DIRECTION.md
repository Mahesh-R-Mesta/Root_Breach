# NEURAL COLLAPSE — Art Direction Bible

Every sprite, tile, prop, background layer, shader, and UI element in **NEURAL COLLAPSE** must adhere to this document. No production asset may be generated or imported without passing these constraints.

---

## 1. Visual Identity & Aesthetic Direction

- **Style:** Detailed, atmospheric **16-bit / modern indie pixel art** with crisp readable silhouettes, deliberate pixel clusters, and selective dynamic 2D lighting.
- **Mood:** Rain-slicked, post-collapse technological melancholy—vast abandoned infrastructure reclaimed by mist, rust, and humming server racks.
- **Controlled Neon Rule:** Never drown the screen in rainbow cyberpunk noise. **80% of every frame** uses muted, desaturated dark architectural tones (charcoal, slate, wet concrete, deep navy, oxidized steel); **15%** uses mid-tone structural highlights; **5%** uses high-contrast emissive accents (cyan = player/hacking, crimson = hostile AI, amber = hazards/industrial).

---

## 2. Technical Visual Frame (Locked)

| Parameter | Locked Value | Rationale |
|-----------|--------------|-----------|
| **Native Base Resolution** | `480 × 270 px` (16:9) | Exact 4× integer scale to 1080p, 8× to 4K; crisp pixel density on Android phones & Windows monitors |
| **Tile Grid Size** | `16 × 16 px` | Standard Metroidvania granularity (`30 × 17` tiles per screen) |
| **Texture Filtering** | `NEAREST` (no linear blur, no mipmaps) | Crisp pixel edges at all scales |
| **Pixel Snapping** | `snap_2d_transforms_to_pixel = true` | Eliminates sub-pixel shimmer on camera pan |
| **Outline Style** | Selective tinted dark outlines (`#0A0E17`–`#161D2B`), never pure `#000000` everywhere; lighter interior edge highlights on metallic rims | Separates foreground actors cleanly from atmospheric backgrounds |
| **Light Direction** | Primary top-left (`~30°`) rim light + localized emissive 2D point lights (lamps, terminals, sparks) | Consistent shading across all sprites and tiles |

---

## 3. Master Color Palette (HEX Codes)

### Core Neutrals & Shadows (Architecture & Ground)
- **Abyssal Void (Deep BG):** `#090C12`
- **Obsidian Slate (Foreground Solids):** `#141923`
- **Wet Concrete Dark:** `#222A38`
- **Brushed Steel Mid:** `#3B475C`
- **Weathered Alloy Light:** `#64748B`
- **Cold Highlight:** `#A8B8CC`

### Gameplay Functional Accents (Emissive / High-Read)
- **Splicer Cyan (Player Tech / Hackable / EMP):** `#2AF5FF` (Glow: `#00A8C6`)
- **AEGIS Crimson (Hostile Optics / Lasers / Danger):** `#FF3B5C` (Dark: `#9E1932`)
- **Hazard Amber (Industrial Heat / Lock-On / Caution):** `#FFB347` (Rust: `#B85D19`)
- **Terminal Emerald (Safe Relays / Health / Data):** `#34D399` (Deep: `#0F766E`)

### Regional Color Accents (Tinting the 80% Neutral Base)
1. **Forgotten District:** Cold Slate Blue (`#1E293B`) + Rain Mist (`#475569`) + Warm Streetlamp Amber (`#F59E0B`)
2. **Industrial Core:** Oxidized Iron (`#3A2622`) + Molten Slag Orange (`#EA580C`) + Steam Grey (`#78716C`)
3. **Neural Research Facility:** Sterile Graphite (`#181C24`) + Lab White-Blue (`#CBD5E1`) + Server Cyan (`#06B6D4`)
4. **Submerged Network:** Abyssal Teal (`#071A24`) + Deep Sea Blue (`#0E3A4D`) + Bioluminescent Aqua (`#22D3EE`)
5. **Autonomous Warzone:** Ash Charcoal (`#1C1917`) + Searchlight Ochre (`#D97706`) + Alert Crimson (`#DC2626`)
6. **The Neural Nexus:** Pure Obsidian (`#07080D`) + Data Gold (`#FACC15`) + Lattice Cyan (`#38BDF8`)

---

## 4. Depth Separation & Parallax Layers

To keep gameplay instantly readable even on smaller Android screens, layers obey strict value/contrast separation:

| Layer | Parallax Scroll | Value Range | Purpose |
|-------|-----------------|-------------|---------|
| **BG-0 (Sky / Far Void)** | `0.05×` | Darkest (`#090C12`–`#161E2E`) | Distant skyline silhouettes, monoliths, atmospheric gradient |
| **BG-1 (Mid Architecture)** | `0.25×` | Low-contrast muted tones | Ruined towers, giant cooling pipes, distant cranes |
| **BG-2 (Near Interior Wall)** | `0.60×` | Medium-dark, desaturated | Room back-walls, cabling, windows, posters |
| **Playable Tilemap** | `1.00×` | High-contrast top edges + dark solid fills | Walkable floors, walls, platforms, interactive nodes |
| **Actors (Player & Enemies)** | `1.00×` | Highest contrast + bright emissive focal points | Instant silhouette readability against all BG layers |
| **Foreground / Weather** | `1.15×`–`1.25×` | Translucent / dark framing silhouettes | Rain streaks, drifting dust/sparks, foreground girders (never obscuring hazards) |

---

## 5. Sprite & Environment Asset Dimensions

- **Player (`Kael Vance`):** `48 × 48 px` frame canvas (character body occupies `~16 × 30 px`, anchored bottom-center at `(24, 46)` so melee arcs and coat motion never clip).
- **Small Enemies (Drone, Turret):** `32 × 32 px` canvas.
- **Medium Enemies (Combat Android, Hunter Scout, Manta-Bot):** `48 × 48 px` canvas.
- **Large Enemies (Heavy Enforcer, Neural Guardian):** `64 × 64 px` canvas.
- **Bosses:** `96 × 96 px` to `160 × 128 px` (or modular multi-part rigs for Factory Overseer & Abyssal Core).
- **Tilesets:** `16 × 16 px` modular autotile sheets (`256 × 256 px` per region atlas = 256 tile slots including solid fills, edges, slopes, one-way catwalks, and decorative trims).
- **Interactive Props (Terminals, Doors, Crates, Turret Mounts):** `16 × 32 px` to `48 × 48 px` snapped to the 16 px grid.

---

## 6. UI Visual Language

- **Style:** Minimalist military-terminal pixel UI—thin `1 px` crisp borders (`#3B475C`), translucent dark panels (`#090C12` at `85%` alpha), electric cyan (`#2AF5FF`) active focus indicators, and crisp pixel typography (e.g., `Press Start` / `Silkscreen` / custom clean `8 px` bitmap font).
- **World-Space Prompts:** Small floating cyan key/touch glyphs directly above hackable nodes—never intrusive text boxes during combat.
