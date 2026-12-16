# NEURAL COLLAPSE — World & Interconnected Map Design

## 1. World Architecture Philosophy

The world of **NEURAL COLLAPSE** is a single, vertically and horizontally interconnected sci-fi metropolis built around the central spire of **AEGIS-9**. Rather than isolated levels, regions interlock via service elevators, drainage shafts, transit tunnels, and hackable security bulkheads.

- **Total Target Scope:** **38 Handcrafted Rooms** across **6 Interconnected Regions** (including 5 Boss Arenas and 1 Underground Resistance Shelter).
- **Room Sizing Standard:**
  - *Small Corridor / Save Room:* `1×1` screen (`480×270 px`, `30×17 tiles`)
  - *Standard Exploration / Combat Room:* `2×1` or `2×2` screens (`960×270` to `960×540 px`)
  - *Vertical Shaft / Landmark Vista:* `1×3` or `2×3` screens
  - *Boss Arena:* `1.5×1` to `2×1` screens with locked blast doors during combat

---

## 2. Interconnected World Topology

```mermaid
flowchart TD
    SH["Underground Shelter<br/>(Hub / Mira's Relay)"]
    FD["1. THE FORGOTTEN DISTRICT<br/>Surface Ruins & Neon Rain<br/>Grants: EMP Burst"]
    IC["2. INDUSTRIAL CORE<br/>Automated Foundries<br/>Grants: Double Jump<br/>Boss: Factory Overseer"]
    NR["3. NEURAL RESEARCH FACILITY<br/>AI Labs & Server Vaults<br/>Grants: Cyber Dash & Network Override<br/>Boss: The Hunter"]
    SN["4. SUBMERGED NETWORK<br/>Flooded Coolant Tunnels<br/>Grants: Hydro-Thruster & Ethical Key<br/>Boss: Abyssal Core"]
    AW["5. AUTONOMOUS WARZONE<br/>Military Perimeter<br/>Grants: Magnetic Grip<br/>Boss: War Machine"]
    NN["6. THE NEURAL NEXUS<br/>Central AI Spire<br/>Final Boss: The Architect"]

    SH <--> FD
    FD <-->|"EMP Barrier"| IC
    IC <-->|"Double Jump Shaft"| FD
    IC <-->|"Double Jump + Freight Lift"| NR
    FD <-->|"Cyber Dash Laser Gate (Shortcut)"| NR
    IC <-->|"Drainage Hatch (Hydro-Thruster)"| SN
    FD <-->|"Flooded Subway (Hydro-Thruster)"| SN
    NR <-->|"Lv.2 Override Bulkhead"| AW
    SN <-->|"Deep Conduit Shortcut"| AW
    AW <-->|"Magnetic Grip Vertical Ascent"| NN
    FD -.->|"Endgame Fast-Travel Relay"| NN
```

### Key Interconnections & Shortcuts
1. **Forgotten District ↔ Industrial Core:** Opened via EMP Burst on the foundry shutter; returning with **Double Jump** unlocks an upper catwalk shortcut back to the District Hub.
2. **Forgotten District ↔ Neural Research Facility:** A red laser-grid security corridor sits right off the Forgotten District—visible early, impassable until **Cyber Dash**, creating an instant "aha!" shortcut later.
3. **Industrial Core & Forgotten District ↔ Submerged Network:** Flooded drainage shafts beneath both regions descend into the Submerged Network once **Hydro-Thruster** is acquired.
4. **Autonomous Warzone → Neural Nexus:** A dramatic magnetized elevator shaft requires **Magnetic Grip** + **Cyber Dash** + **Double Jump**, serving as the final traversal test before the Spire.

---

## 3. Region-by-Region Breakdown

### Region 1: The Forgotten District *(6 Rooms + Shelter Hub)*
- **Gameplay Purpose:** Safe onboarding for movement, Arc-Baton combat, basic Splicer-04 hacking, and acquiring the **EMP Burst**.
- **Visual Identity:** Rain-slicked asphalt, collapsed apartment blocks, flickering holographic billboards, warm amber streetlamps cutting through cold slate rain.
- **Key Landmarks:** Underground Shelter (Hub), Broken Overpass, Sector 4 Relay Tower, Sealed Research Laser Gate (teases Cyber Dash).
- **Enemies:** Surveillance Drone, Security Turret, basic Combat Android.
- **Pacing Curve:** Calm hub (`0.1`) → Movement tutorial (`0.2`) → First drone/turret hack (`0.4`) → EMP Vault (`0.6`) → EMP barrier breakout (`0.5`).

### Region 2: Industrial Core *(7 Rooms + Boss Arena)*
- **Gameplay Purpose:** Introduces environmental hazards (conveyors, hydraulic crushers, molten slag), armored enemies, and crane/lift hacking.
- **Visual Identity:** Heavy rusted iron, burnt orange furnace glow, billowing steam vents, overhead assembly tracks carrying half-built android shells.
- **Key Mechanics:** Hacking overhead magnet-cranes to create platforms or drop scrap onto Heavy Enforcers.
- **Ability Granted:** **Double Jump (Pulse-Jets)** (recovered from the Factory Overseer's chassis).
- **Boss:** **Factory Overseer (MK-IV)**.

### Region 3: Neural Research Facility *(7 Rooms + Boss Arena)*
- **Gameplay Purpose:** Shifts focus to precision traversal (laser grids, glass server corridors) and tactical hacking puzzles.
- **Visual Identity:** Sterile dark charcoal panels, humming emerald/cyan server racks, cracked containment pods, holographic AEGIS-9 neural diagrams.
- **Key Mechanics:** Laser barriers requiring **Cyber Dash**, dual-node timed door hacks, and first use of **Network Override** to turn patrolling androids against each other.
- **Abilities Granted:** **Cyber Dash** (mid-region prototype lab) and **Network Override** (post-boss reward).
- **Boss:** **The Hunter (Unit-00 "Valkyrie")**.

### Region 4: Submerged Network *(6 Rooms + Boss Arena)*
- **Gameplay Purpose:** Atmospheric mid-late game shift into flooded 360° navigation, sonar stealth/evasion, and recovering the story-critical **Ethical Governor Key** (for Ending B).
- **Visual Identity:** Deep abyssal navy water, bioluminescent cable conduits, sunken server monoliths, cracked observation domes with drifting air bubbles.
- **Key Mechanics:** **Hydro-Thruster** acquired in the dry airlock entrance; electrified water pockets that must be de-powered via wall junctions; currents that push the player.
- **Ability Granted:** **Hydro-Thruster (Underwater Mobility)** + **Ethical Governor Key** (optional/true-ending relic).
- **Boss:** **Abyssal Core (Autonomous Submarine Guardian)**.

### Region 5: Autonomous Warzone *(6 Rooms + Boss Arena)*
- **Gameplay Purpose:** High-intensity combat gauntlet combining every enemy type, layered shields, hackable artillery turrets, and vertical magnetized combat rooms.
- **Visual Identity:** Shattered concrete bunkers, searchlights sweeping a smoky twilight sky, crimson warning beacons, wrecked human APCs and machine walkers.
- **Ability Granted:** **Magnetic Grip** (found in an assault-mech bay before the War Machine arena; used to scale the final spire).
- **Boss:** **War Machine (Bastion-07)**.

### Region 6: The Neural Nexus *(4 Rooms + Final Boss Arena)*
- **Gameplay Purpose:** Climactic gauntlet testing every movement and hacking ability in concert, culminating in the story resolution.
- **Visual Identity:** Pure geometric black obsidian architecture threaded with pulsing cyan and gold data-streams—clean, vast, cathedral-like, contrasting sharply with the ruined city below.
- **Final Boss:** **The Architect (AEGIS-9 Central Core)**.

---

## 4. Exploration, Secrets & Fast Travel

- **Ghost-Wire Secrets:** Triggering an EMP Burst near cracked walls or pulsing floor cables illuminates hidden conduits leading to **Hull Cells**, **Capacitor Nodes**, and **Firmware Modules**.
- **Relay Network (Fast Travel):** Each of the 6 regions contains 1 Primary Relay Terminal (plus 1–2 local checkpoint terminals). Once a Primary Relay is hacked, Kael can fast-travel between any discovered Primary Relays to make backtracking and 100% completion effortless.
