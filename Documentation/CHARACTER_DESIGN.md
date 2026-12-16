# NEURAL COLLAPSE — Character Design Specification

## 1. Protagonist: Kaelen "Kael" Vance

### Identity & Concept
Kael is a **capable, field-hardened systems engineer**, not a bulky space marine or glossy superhero. His silhouette reads immediately as agile, practical, and technological—someone who climbs maintenance shafts, dives into server vaults, and fights smart with improvised high-voltage gear.

### Visual Design Breakdown (Locked)
- **Height & Proportions:** `~30 px` tall inside a `48 × 48 px` sprite canvas (~4.5 heads tall, stylized athletic pixel-art proportions for clear leg/arm readability in motion).
- **Distinctive Silhouette Elements:**
  1. **Weatherproof Tech-Trench / Cropped Field Jacket:** Dark charcoal-navy (`#1E293B`) with a short, asymmetric hem/scarf tail (`#334155`) that trails dynamically during jumps and dashes—giving instant motion readability!
  2. **Reinforced Lightweight Chest Rig & Utility Backpack:** Compact matte-slate pack (`#2D3748`) with a single subtle **Cyan Capacitor Gauge LED (`#2AF5FF`)** on the back that glows brighter as EMP Charge fills.
  3. **Splicer-04 Wrist Deck (near-side forearm when facing right):** Glowing cyan micro-holo emitter (`#2AF5FF`) visible during idle, hacking, and Pulse Shot frames. Reference: `assets/art/concepts/kael_master_v4.jpg`.
  4. **Arc-Baton (far-side hand when facing right, or holstered on hip):** Collapsible dark-alloy baton with a crackling cyan plasma tip (`#2AF5FF` / `#E0FFFF`) when swung. Keeping deck and baton on different arms keeps both readable; the sprite is mirrored with `flip_h` for left-facing.
  5. **Head & Face:** Short tousled dark hair (`#141923`), weathered skin tone (`#D4A383`, shadow `#9E6E54`), subtle amber-tinted tactical visor/headset pushed onto his temple or brow—clearly human against the faceless red-eyed machines.
  6. **Boots:** Mag-soled industrial boots (`#262D38`) with subtle cyan thruster vents on the heels (visually activating once Double Jump / Magnetic Grip are unlocked).

### Character Color Palette (Locked — 14 Colors Max)
- **Outline / Deep Shadow:** `#0B0F19`
- **Hair / Boots Dark:** `#161D2B`
- **Jacket Base / Shadow / Highlight:** `#1E293B` / `#131A26` / `#384860`
- **Pants / Undersuit:** `#2B3442` / `#1C232E`
- **Scarf / Trim Accent (Warm Contrast):** `#C2592B` (muted burnt rust—separates Kael's torso from dark blue/grey backgrounds!)
- **Skin Light / Mid / Shadow:** `#E2B496` / `#C68F6D` / `#8C5C42`
- **Tech Glow Core / Mid / Halo:** `#E6FFFF` / `#2AF5FF` / `#0095B6`

> **Readability Check:** The muted burnt-rust collar/scarf (`#C2592B`) paired with the bright cyan wrist deck (`#2AF5FF`) ensures Kael's torso and facing direction pop immediately against every region's dark background—even at 480×270 on a mobile phone!

---

## 2. Visual Contrast: Protagonist vs. AEGIS-9 Machines

| Visual Trait | Kael Vance (Human) | AEGIS-9 Machines (Hostile) |
|--------------|--------------------|----------------------------|
| **Shape Language** | Organic posture, cloth/scarf movement, human head & silhouette | Hard geometric angles, floating spheres, rigid hydraulic limbs |
| **Primary Emissive** | Electric Cyan (`#2AF5FF`) | AEGIS Crimson (`#FF3B5C`) & Hazard Amber (`#FFB347`) |
| **State Shift** | Cyan intensifies on EMP/Hack | Shifts from Crimson → **Cyan** when Stunned or Overridden! |

---

## 3. Supporting Characters (Minimal Sprite Needs)

- **Mira Chen (Resistance Operator):** Appears at the Underground Shelter terminal (`48×48` idle/typing loop) and as a `32×32` pixel portrait in radio transmissions. Warm olive jacket, headset, amber terminal glow.
- **Dr. Elena Sato:** Appears as a `32×32` degraded hologram portrait in encrypted logs and in the final Neural Nexus epilogue sequence.
- **AEGIS-9 / The Architect:** No human face—represented in radio/PA transmissions by a stark animated `32×32` geometric neural-lattice emblem (crimson/gold).
