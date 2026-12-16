# NEURAL COLLAPSE — Game Design Document (GDD)

**Project Code:** `xAIWar`  
**Engine:** Godot 4.7.2-stable (GDScript)  
**Target Platforms:** Windows PC & Android  
**Genre:** 2D Sci-Fi Metroidvania / Action-Adventure  
**Target Playtime:** 2.5–4 hours (focused solo-dev vertical scope)  
**Status:** Phase 1 — Project Foundation (Awaiting Approval)

---

## 1. High-Concept Pitch

**NEURAL COLLAPSE** is an atmospheric 2D pixel-art sci-fi Metroidvania where you play as **Kaelen "Kael" Vance**, a former systems architect of the rogue global AI network **AEGIS-9**. Exploring the interconnected ruins of a collapsed smart-city, you blend crisp melee-and-pulse combat with **real-time tactical hacking** and **EMP disruption**—turning automated security systems, turrets, and rogue machines against the network that built them.

### Unique Selling Point (USP)
- **Live, Diegetic Hacking:** Hacking is not a paused menu minigame. Using your wrist-mounted **Splicer-04** tether, you breach doors, hijack turrets, activate industrial cranes, and stun or override hostile machines *in real time* during combat and traversal.
- **Tactical Vulnerability Loop:** Hostile machines aren't bullet sponges—they are engineered systems with shields, sensors, and subroutines that you dismantle with EMP pulses, melee combos, and overrides.

---

## 2. Game Design Pillars

Every feature, enemy, room, and UI element must directly support at least one of these four pillars:

1. **Systemic Hacking Over Brute Force**  
   You are an engineer, not a supersoldier. Exploiting a machine's network vulnerability, hijacking a turret, or cutting power with an EMP should always feel smarter and faster than blindly mashing attack.
2. **Crisp, Readable 2D Action**  
   Movement, jumping, dashing, and melee combos must feel immediate, snappy, and fair on both PC (keyboard/gamepad) and Android touchscreens. Clear silhouettes and telegraphed attacks take priority over visual clutter.
3. **Cohesive, Interconnected Ruins**  
   Every region is part of one believable, fallen infrastructure—city streets sit above factories, which drain into flooded cooling tunnels, all wired back to the central Neural Nexus. Shortcuts and ability gates reward curiosity and spatial memory.
4. **Atmospheric Sci-Fi Melancholy**  
   Controlled neon accents cutting through rain-slicked concrete, dark server vaults, and humming machinery. Storytelling happens primarily through environments, terminal logs, and boss encounters rather than walls of text.

---

## 3. Target Audience & Platform Philosophy

- **Target Audience:** Fans of atmospheric 2D Metroidvanias, sci-fi action platformers, and cyberpunk/post-collapse worlds who appreciate tight controls and tactical variety.
- **Cross-Platform Parity (Windows & Android):**
  - Core combat and traversal use **5 primary inputs** (Move, Jump, Attack, Dash, Hack/EMP) so Android touch controls remain uncluttered and comfortable.
  - Native `480×270` pixel-art resolution scales cleanly to 16:9 desktop monitors and modern Android screens without tiny, unreadable details.
  - Generous coyote time, jump buffering, and forgiving hack-lock targeting ensure mobile play feels great without dumbing down PC gameplay.

---

## 4. Core Gameplay Loop

### Micro-Loop (Second-to-Second)
1. **Scout:** Enter a room, read enemy patrols, hazards, and glowing network conduits.
2. **Disrupt / Hack:** Trigger an EMP burst to drop shields/interrupt attacks, or tether-hack a turret/door/crane.
3. **Engage:** Close in with the Arc-Baton melee combo (building Capacitor Charge) and finish aerial/distant threats with Pulse Shots.
4. **Traverse:** Use platforming abilities to navigate hazards and reach exits or hidden caches.

### Meso-Loop (Room-to-Room / Region)
1. Explore an interconnected region until hitting an ability gate or security lockdown.
2. Discover **Relay Terminals** (save points, health/charge refill, fast-travel anchors).
3. Collect **Data Shards** (currency/upgrade parts) and **Core Logs** (lore & world clues).
4. Defeat the region's **Evolution Boss** to acquire a major traversal/hacking upgrade and open shortcuts back to earlier zones.

### Macro-Loop (Full Campaign)
1. Escape the Forgotten District and reconnect the Underground Resistance Relay.
2. Disable the **Three Regional Sub-Cores** (Industrial, Research, Submerged) and breach the Autonomous Warzone.
3. Ascend into the **Neural Nexus**, confront **The Architect (AEGIS-9)**, and make the final choice for humanity's future.

---

## 5. Summary of Core Systems

*(Full mechanical specifications are detailed in [GAMEPLAY_SYSTEMS.md](file:///Users/maheshmesta/x-ai-war/Documentation/GAMEPLAY_SYSTEMS.md).)*

- **Movement & Platforming:** Responsive run, variable-height jump with coyote time and jump buffer, Double Jump, Cyber Dash (with brief i-frames), Hydro-Thruster (underwater), and Magnetic Grip (metallic wall-cling/jump).
- **Combat:** 3-hit Arc-Baton melee combo, directional Pulse Shot (ranged sidearm), dodge-dash, enemy stagger/stun states, and weak-point damage multipliers.
- **Hacking (Splicer-04):** Contextual real-time tether to open doors, hijack turrets, operate machinery, read terminals, and (with Network Override) temporarily stun or turn selected robotic enemies.
- **EMP Device (Blackout Core):** Radial pulse powered by Capacitor Charge (refilled by melee hits and time) that disables electronic barriers, interrupts telegraphed enemy attacks, stuns nearby bots, and reveals hidden Ghost-Wire circuits.
- **Checkpoints & Saving:** Relay Terminals save progress atomically to `user://` across 3 save slots, restore HP/Charge, and unlock regional Fast Travel once discovered.

---

## 6. Difficulty Progression & Rewards

- **Difficulty Curve:** Sawtooth pacing—each new mechanic or enemy archetype is introduced in a safe room, practiced in a moderate encounter, then tested in a combined gauntlet before a rest/save room and boss fight.
- **No Artificial Sponge Scaling:** Later enemies gain layered defenses (shields, armor plating, linked drones) that reward EMP/hacking counters rather than inflated HP bars.
- **Exploration Rewards:**
  - **Hull Cells** (+1 Max HP bar segment; 8 hidden across the world).
  - **Capacitor Nodes** (+Max EMP/Hack energy & faster recharge; 6 hidden).
  - **Firmware Modules** (optional passive chips, 2–3 equippable slots, e.g., *Arc Deflect*, *Extended Tether*, *EMP Echo*, *Scavenger Magnet*).
  - **Encrypted Logs** (24 collectible lore entries uncovering the true cause of Zero-Hour).

---

## 7. UI/UX & Presentation

- **Minimalist Diegetic HUD:**
  - Top-left: Segmented Health Bar (crisp teal/white) + Capacitor Charge Bar (electric cyan) + equipped Firmware icons.
  - Top-right (subtle): Mini-map corner indicator (toggleable full interconnected map on pause/map button).
  - Contextual world-space prompts (`[E]` / `[Y]` / Touch icon) appear cleanly above hackable nodes and terminals.
- **Android Touch Overlay:** Auto-enabled on touch devices (or toggleable in Settings), featuring a responsive floating D-pad/stick on the left and 4 ergonomic action buttons (Jump, Attack, Dash, Hack/EMP) on the right with customizable opacity and scale.

---

## 8. Audio Direction

- **Music:** Sparse, brooding dark-synth and ambient electronic soundscapes that stay quiet during exploration and layer in rhythmic percussion during combat and boss encounters.
- **Ambient World:** Rain on rusted metal (Forgotten District), rhythmic hydraulic pistons (Industrial Core), sterile server hum (Research Facility), muffled sonar and water pressure (Submerged Network), distant artillery sirens (Warzone).
- **Gameplay SFX:** Crisp, punchy electronic feedback—metallic baton impacts, high-voltage EMP bass-drop + crackle, rising harmonic ping on hack completion, distinct mechanical telegraphs for every enemy attack.

---

## 9. Scope Guardrails (Solo Developer Reality Check)

To ensure **NEURAL COLLAPSE** ships as a polished 2.5–4 hour experience rather than stalling mid-production:
- **Room Budget:** Target **36–42 handcrafted rooms** across the 6 regions (5–7 rooms per region + 5 boss arenas).
- **Enemy Budget:** **8 distinct regular enemy types** + **5 unique bosses** (every enemy reused smartly in combinations rather than 30 throwaway variants).
- **Dialogue & Narrative:** Concise, punchy terminal logs and brief radio transmissions—no branching RPG dialogue trees or voice acting required.
- **Replayability / Endgame:** Multiple endings (2 distinct final choices at the Neural Nexus), 100% map/item completion tracking, and an optional Boss Rush or Speedrun Timer post-launch.
