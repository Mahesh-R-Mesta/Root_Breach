# NEURAL COLLAPSE — Gameplay Systems Specification

This document specifies every core gameplay system, control scheme, state machine, and edge case to ensure tight, responsive feel on both **Windows PC** and **Android**.

---

## 1. Input Architecture (5-Action Core)

Keeping core gameplay to **5 primary actions** ensures clean controller/keyboard play and comfortable Android touchscreen ergonomics:

| Action Name | Keyboard (Default) | Gamepad | Android Touch | Behavior |
|-------------|--------------------|---------|---------------|----------|
| `move_left` / `move_right` / `move_up` / `move_down` | `A/D/W/S` or Arrows | Left Stick / D-Pad | Left Floating D-Pad / Stick | 2D movement, aim direction, ladder/underwater steering |
| `jump` | `Space` / `Z` | `A` (South) | Right-Bottom Primary Button | Variable-height jump, Double Jump, Wall Jump |
| `attack` | `J` / `X` / Left Click | `X` (West) | Right-Left Primary Button | Tap: Arc-Baton melee; Hold/Directional or dedicated sub-input: Pulse Shot |
| `dash` | `Shift` / `K` / `C` | `B` (East) / `RB` | Right-Top Button | Cyber Dash (evasive burst / laser phase-through) |
| `tech` (Hack / EMP) | `E` / `L` / Right Click | `Y` (North) / `LB` | Right-Upper-Left Button | **Tap:** Contextual Hack Tether; **Hold (0.35s):** Radial EMP Burst |
| `shoot` *(Optional Dedicated)* | `U` / Right Click | `RT` | Small secondary button near Attack | Fires Pulse Shot directly (also accessible via quick-tap/aim) |
| `map` / `pause` | `Tab` / `Esc` | `Select` / `Start` | Top-right HUD icons | Opens interconnected Map / Firmware & Settings menu |

> **Android Design Rule:** No simultaneous 3-button chords are ever required. Holding `tech` for EMP or tapping `tech` to Hack auto-locks the nearest valid target in range/facing direction.

---

## 2. Movement & Platforming System

Derived from `platformer` skill best practices (`16×16 px` tile grid, `60 Hz` fixed physics tick):

### Core Metrics (Locked Before Level Blockout)
- **Tile Size:** `16 px`
- **Player Hitbox:** `12 × 26 px` (capsule/rounded box to prevent tile-seam snagging)
- **Run Speed:** `135 px/s` (~8.4 tiles/s); Ground acceleration to top speed in `0.07 s`; Air control `0.70×`
- **Full Jump Height:** `56 px` (`3.5 tiles`), Time to Apex `0.34 s`
- **Tap Hop:** ~35% of full jump height (`JUMP_CUT = 0.45` on early release)
- **Fall Gravity:** `1.8×` rise gravity, capped at `320 px/s` (`20 tiles/s`, `< 0.5 tile/tick` to prevent tunneling)
- **Apex Hang:** `0.5×` gravity while jump held and `abs(velocity.y) < 40 px/s`
- **Coyote Time:** `6 ticks` (`0.10 s`) — refreshed only while `is_on_floor() and velocity.y >= 0`
- **Jump Buffer:** `7 ticks` (`0.12 s`) — tick-stamped so early presses fire cleanly on landing
- **Ceiling Corner Correction:** Nudges player horizontally up to `5 px` if clipping the outer corner of an overhead block

### Unlockable Movement Abilities
1. **Double Jump (Pulse-Jets):** One mid-air jump (`3.0 tiles` height), resets on landing or wall-cling.
2. **Cyber Dash:** `0.16 s` horizontal burst at `360 px/s` (`~3.6 tiles` distance), `0.55 s` cooldown (resets on ground), grants `0.14 s` invulnerability frames and phases through **Red Security Laser Grids**.
3. **Hydro-Thruster (Underwater Mobility):** Automatically activates when entering water volumes. Grants smooth 360° swimming (`110 px/s`), boosted dash-swim (`240 px/s`), and removes water drag/pressure damage.
4. **Magnetic Grip:** Holding toward a **Magnetized Metal Wall** latches Kael with zero downward slide; pressing `jump` executes a crisp wall-jump (`0.14 s` steering lock).

### Player State Machine
`IDLE` ↔ `RUN` ↔ `JUMP_RISE` → `JUMP_FALL` → `LAND`  
Interrupts: `DASH`, `ATTACK_1/2/3`, `HACK_TETHER`, `EMP_CHARGE`, `WALL_GRIP`, `SWIM`, `HURT`, `DEAD`.

---

## 3. Combat System

### Arc-Baton (Primary Melee)
- **3-Hit Combo:**
  1. Quick horizontal slash (`10 dmg`, `0.18 s` active, `+8` Capacitor Charge)
  2. Reverse upward slash (`12 dmg`, `0.20 s` active, `+10` Charge)
  3. Overcharged forward thrust (`18 dmg`, slight knockback, `0.26 s` active, `+14` Charge)
- **Air Slash & Down-Pogo:** Single crisp slash in mid-air; downward strike bounces Kael slightly off robotic heads/hazards.
- **Game Feel:** `45 ms` hit-stop on heavy hits, `1–2 px` micro screen-shake, directional spark particles, brief white hit-flash shader on enemy.

### Pulse Sidearm (Ranged)
- Fires a fast cyan plasma bolt (`340 px/s`, `8 dmg`, costs `8` Capacitor Charge).
- Primarily used to tag Surveillance Drones, trigger distant switches, and maintain pressure while kiting bosses.

### Stagger & Weak-Point Rules
- **Shielded / Armored Enemies** take `50%` reduced frontal melee damage until stunned by **EMP Burst**, struck from behind, or hit in their glowing **Weak Point** (`1.5×` critical damage).
- **Stunned State (`2.5 s`):** Enemy drops guard, sparks with cyan arcs, takes `1.5×` damage, and becomes eligible for **Network Override**.

---

## 4. Hacking System (Splicer-04)

Hacking is **diegetic, spatial, and real-time**—no full-screen menus or game-pausing puzzles.

### How It Works
1. **Auto-Scan Radius (`96 px` / `6 tiles`):** Valid hackable targets in range display a subtle cyan bracket icon (`[HACK]`) over them.
2. **Initiate Tether:** Tap `tech`. Kael's wrist deck projects a glowing cyan data-beam to the target.
3. **Breach Pulse (`0.6 s`–`1.2 s`):**
   - Kael can still move slowly (`50%` speed) while tethered; moving out of `128 px` range or taking damage breaks the tether.
   - A diegetic ring around the target fills cleanly; upon completion, an audible harmonic chime plays and the hack executes.
4. **Tiered Security Levels:**
   - **Lv. 1 (Start):** Electronic doors, Relay Terminals, environmental switches, Security Turrets (disables or flips allegiance for `12 s`), industrial cranes/elevators.
   - **Lv. 2 (Requires Network Override):** Encrypted security gates, heavy machinery, and **Stunned Robotic Enemies** (Combat Androids, Drones, Heavy Enforcers).

### Enemy Override Behavior (Scoped & Balanced)
- Instead of complex full-player possession (which doubles animation/camera/collision complexity), **Network Override** on a stunned robot triggers a **Tactical Hijack**:
  - **Turret:** Permanently flips allegiance in the current room and shoots nearby hostile bots.
  - **Drone / Android:** Enters `OVERCLOCKED_ALLY` state for `10 s`—attacks nearest enemy bots with glowing cyan optics, then short-circuits for `40%` self-damage.
  - **Heavy Enforcer / Boss:** Cannot be turned into an ally; instead triggers **System Crash** (strips armor for `5 s` + burst damage).

---

## 5. EMP Device (Blackout Core)

### Resource: Capacitor Charge (`0–100`, expandable to `160`)
- Passive trickle regeneration: `+4 / sec` (slow, prevents soft-locks on EMP puzzles).
- Active combat regeneration: `+8 to +14` per Arc-Baton hit (rewards aggressive play).

### EMP Burst (`Hold tech` for `0.35 s`, costs `40` Charge, `2.5 s` cooldown)
- Expands an electric cyan shockwave ring (`72 px` / `4.5 tiles` radius).
- **Effects:**
  1. **Enemies:** Interrupts telegraphed red attacks, strips energy shields, deals `10` shock damage, and inflicts `STUNNED` (`2.5 s`).
  2. **Environment:** Disables **Blue EMP Barriers** for `6 s` (or permanently if hitting their junction box), powers dormant ancient fuses, and briefly illuminates hidden **Ghost-Wire** secret pathways (`5 s`).

---

## 6. Checkpoints, Saving & Edge Cases

- **Relay Terminals:** Standing at a Relay and pressing `Up` / `tech` restores full HP and Capacitor Charge, updates the active respawn point, and performs an atomic save (`user://saves/slot_N.json` via write-temp-then-rename).
- **Death Penalty:** Respawns Kael at the last Relay Terminal with full HP; defeated non-boss enemies respawn; opened shortcuts, collected abilities, logs, and defeated bosses remain permanently saved.
- **Soft-Lock Prevention:**
  - Capacitor Charge always passively regenerates so the player can never be trapped behind an EMP door without energy.
  - Every boss arena has a Relay Terminal within 1–2 rooms prior.
  - One-way drops are always visually signposted with warning chevrons and have an alternate return route or fast-travel relay ahead.
