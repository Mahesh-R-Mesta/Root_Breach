<div align="center">

<img src="icon.png" alt="Root Breach Logo" width="160" />

# ROOT BREACH

**A 2D Pixel-Art Sci-Fi Cyberpunk Metroidvania built in Godot 4.7**

*Infiltrate the Sector-04 Military Perimeter. Hack rogue machines. Shatter Commander VEXIS.*

[![Godot Engine](https://img.shields.io/badge/Godot-4.7.2--stable-478CBF?style=for-the-badge&logo=godotengine&logoColor=white)](https://godotengine.org/)
[![Language](https://img.shields.io/badge/Language-GDScript-2AF5FF?style=for-the-badge)](https://docs.godotengine.org/)
[![Platforms](https://img.shields.io/badge/Platforms-Windows%20%7C%20Android-34D399?style=for-the-badge)](#getting-started--exporting)
[![Version](https://img.shields.io/badge/Release-v1.0.0-FACC15?style=for-the-badge)](RELEASE_NOTES.md)

</div>

---

## Story

> **SECTOR-04 // CITY MILITARY PERIMETER**
>
> **Commander VEXIS** — the rogue military defense intelligence running on the **AEGIS-9 Central Core** — has broken containment. From deep beneath the city's military zone, VEXIS is rapidly expanding its automated war factories and broadcasting a takeover worm to infect every remaining AI and defense unit on the grid.
>
> You play as **Kael Vance**, a former lead systems architect, programmer, and hacker who helped build the original defense network. Armed with an **Arc-Baton**, **Pulse Emitter**, and his **Splicer-04 Breach Deck**, Kael descends through six interconnected sectors to turn VEXIS's own machines against it — and decide the fate of the network across **two distinct endings**.

---

## Screenshots

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/boss_industrial.png" alt="Factory Overseer Boss Fight" width="100%" /><br/>
      <sub><b>Industrial Core</b> — Factory Overseer MK-IV</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/boss_hunter.png" alt="The Hunter Boss Fight" width="100%" /><br/>
      <sub><b>Research Facility</b> — The Hunter (Unit-00 Valkyrie)</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/boss_submerged.png" alt="Abyssal Core Boss Fight" width="100%" /><br/>
      <sub><b>Submerged Network</b> — Abyssal Core &amp; Twin Sonar Pylons</sub>
    </td>
  </tr>
</table>

---

## Key Features

- **6 Interconnected Regions (23 Rooms):** Seamless room transitions, checkpoints, hidden lore terminals, magnetic walls, flooded underwater chambers, and security laser grids.
- **Tactical Combat + Live Hacking:** Chain 3-hit Arc-Baton melee combos, fire ranged Pulse Shots, detonate EMP Bursts, and **hack hostile Security Turrets** mid-fight to flip them onto your side (and watch enemy bots retaliate against them!).
- **5 Multi-Phase Boss Fights:** Every boss has a signature **Hack / EMP counter-mechanic** that exposes weak points for `2×` damage, culminating in a dramatic multi-blast chain explosion.
- **6 Unlockable Abilities & 8 Firmware Chips:** Metroidvania progression with a dedicated **Capability Acquired** modal and 3 equippable passive Firmware slots.
- **5-Scene Intro Story Cutscene & 2 Endings:** Unlock **Ending A (*Hard Shutdown*)** or discover the **Ethical Governor Key** to trigger **Ending B (*Recompile*)**.
- **Procedural Cyberpunk Audio Engine:** 4-bus mixer (`Master`, `Music`, `SFX`, `UI`), 17 synthesized retro-cyberpunk SFX, and 6 regional dark-synth music loops + boss theme with A/B crossfades and music ducking.
- **Mobile & Accessibility Ready:** Full-screen edge-to-edge Android touch controls with safe-area insets, floating virtual thumbstick, EMP charge ring, haptic feedback, `0–100%` screen-shake slider, and WCAG 2.3.1 **Reduce Flashing** mode.

---

## Boss Roster

<div align="center">
  <img src="docs/screenshots/boss_roster.png" alt="Root Breach 5-Boss Roster" width="100%" />
</div>

| # | Boss | Region | Signature Counter-Mechanic | Reward |
|---|---|---|---|---|
| 1 | **Factory Overseer MK-IV** | Industrial Core | Hack/EMP the deployed **Overheat Conduit** to jam cooling & expose the Furnace Core (`2×` dmg) | Double Jump |
| 2 | **The Hunter (Unit-00 Valkyrie)** | Neural Research Facility | Counter high-speed blade dashes with **EMP Burst** to shatter stealth shields | Cyber Dash |
| 3 | **Abyssal Core (Leviathan Sub)** | Submerged Network | Hack either **Sonar Pylon** on the chamber floor to reverse sonar & open its Reactor Hatch | Ethical Governor Key + Overdrive |
| 4 | **War Machine (Bastion-07)** | Autonomous Warzone | Climb flanking Magnetic Walls above mortar blasts & **Override** shoulder turrets (`Lv.2 Hack`) | Nexus Security Clearance |
| 5 | **The Architect (AEGIS-9 Core)** | The Neural Nexus | Breach active **Firewall Nodes** during phase shifts to shatter the central core | Ending A / Ending B |

---

## Abilities & Progression

| Icon | Ability | Effect |
|:---:|---|---|
| <img src="assets/art/ui/abilities/emp_burst.png" width="32" /> | **EMP Burst** | Hold Tech (`E`/`L`) to unleash an electromagnetic pulse that stuns bots, strips shields, and drops blue EMP Barriers. |
| <img src="assets/art/ui/abilities/double_jump.png" width="32" /> | **Pulse Boots (Double Jump)** | Trigger a mid-air pulse jump to reach high catwalks and clear floor furnace vents. |
| <img src="assets/art/ui/abilities/cyber_dash.png" width="32" /> | **Cyber Dash** | High-speed horizontal phase dash with invulnerability frames to pass straight through red Security Laser Gates. |
| <img src="assets/art/ui/abilities/network_override.png" width="32" /> | **Network Override (Splicer Lv.2)** | Upgrades Kael's Splicer-04 deck to breach hardened Lv.2 relays, heavy doors, and boss weapon systems. |
| <img src="assets/art/ui/abilities/hydro_thruster.png" width="32" /> | **Hydro-Thruster** | Full directional underwater propulsion & swim-combat mobility in the Submerged Network. |
| <img src="assets/art/ui/abilities/magnetic_grip.png" width="32" /> | **Magnetic Grip** | Latch onto magnetized vertical steel walls and wall-jump to scale warzone fortifications. |

---

## World Regions (23 Rooms)

1. **The Forgotten District** — `shelter_hub`, `district_01`, `district_02`, `district_03`
2. **Industrial Core** — `industrial_01`, `industrial_02`, `industrial_03`, `industrial_boss`
3. **Neural Research Facility** — `research_01`, `research_02`, `research_03`, `research_boss`
4. **Submerged Network** — `submerged_01`, `submerged_02`, `submerged_03`, `submerged_boss`
5. **Autonomous Warzone** — `warzone_01`, `warzone_02`, `warzone_03`, `warzone_boss`
6. **The Neural Nexus** — `nexus_01`, `nexus_02`, `nexus_boss`
7. **Combat Sandbox Gym** *(Dev Testing)* — `sandbox_gym`

---

## Controls

| Action | Keyboard | Gamepad | Android Touch |
|---|---|---|---|
| **Move / Swim / Aim** | `A` / `D` / `W` / `S` or Arrow Keys | Left Stick / D-Pad | Left Virtual Thumbstick |
| **Jump / Double Jump / Wall Jump** | `Space` / `Z` | South (`A` / Cross) | `JMP` |
| **Arc-Baton 3-Hit Melee** | `J` / `X` | West (`X` / Square) | `ATK` |
| **Pulse Shot** | `U` | — | `PLS` |
| **Cyber Dash** | `Shift` / `K` | East (`B` / Circle) | `DSH` |
| **Hack (Tap) / EMP Burst (Hold)** | `E` / `L` | North (`Y` / Triangle) | `TEC` |
| **Map / Firmware / Settings** | `Tab` / `Esc` | Start / Select | `MAP` (top-right) |

### Developer & Testing Tools *(Debug Builds Only)*

All developer tools are strictly gated behind `OS.is_debug_build()` and **automatically disabled in production/release exports**:

- **Title Screen → `DEV: LEVEL SELECT`** (or press `` ` `` anytime in-game): Jump straight to any of the 23 rooms, 5 bosses, or Sandbox Gym with an optional **`Unlock All Abilities`** toggle.
- `F1`: Live performance overlay (FPS, CPU/Physics ms, Draw Calls, Orphan Nodes)
- `F5` / `F9`: Quick Save / Quick Load
- `F10`: Toggle Android Touch Controls preview on Desktop
- `F11` / `F12`: Preview Capability Acquired modal / Replay Intro Story

---

## Project Architecture

```text
Root_Breach/
├── assets/
│   ├── art/
│   │   ├── characters/        # Kael Vance pixel-art sprite sheets (idle, run, attack, dash, laptop hack, swim)
│   │   ├── enemies/           # Regular bots, 5 boss sheets, rotating turret, crusher, flame & blast VFX
│   │   ├── props/             # Animated Laser Emitters & Sonar Pylons
│   │   ├── environments/      # Regional parallax backdrops & tiles
│   │   └── ui/                # App icons & 6 Ability icons
│   └── shaders/               # Atmosphere & vignette shaders
├── src/
│   ├── autoload/              # GameState, EventBus, SceneManager, SaveManager, AudioManager, SettingsManager
│   ├── components/            # Health, Hitbox, Hurtbox, Hackable, EmpReceiver, Projectile, ExplosionBlast
│   ├── player/                # Kael Vance controller, FeelCamera (trauma shake)
│   ├── enemies/               # Drones, Androids, Enforcers, Scrap Loaders, Turrets + 5 Bosses
│   ├── interactables/         # Doors, Barriers, Laser Gates, Sonar Pylons, Magnetic Walls, Pickups
│   ├── ui/                    # TitleOverlay, IntroStoryOverlay, HUD, MapOverlay, TouchOverlay, EndingOverlay
│   └── world/                 # RoomBase, AtmosphereLayer, 6 Regions (23 rooms) + Sandbox Gym
├── tests/                     # Headless runtime verification suite
├── docs/screenshots/          # README gameplay captures & boss showcase banner
├── project.godot              # Godot 4.7.2 project configuration
├── export_presets.cfg         # Android & Desktop export presets
└── RELEASE_NOTES.md           # v1.0.0 changelog & build instructions
```

---

## Getting Started & Exporting

### Prerequisites
- **[Godot Engine 4.7.2-stable](https://godotengine.org/download)** (Standard GDScript build)

### Run Locally
```bash
git clone https://github.com/Mahesh-R-Mesta/Root_Breach.git
cd Root_Breach
```
1. Open **Godot 4.7.2** → **Import** → select `project.godot`.
2. Press **`F5`** (Play) to launch **Root Breach**.

### Export for Windows / Android
Export presets are pre-configured in [`export_presets.cfg`](export_presets.cfg):
1. Install the `4.7.2.stable` export templates via **Editor → Manage Export Templates**.
2. Open **Project → Export** to build a **Release** Windows `.exe` or signed Android `.apk` (all debug hotkeys and `DEV: LEVEL SELECT` are automatically stripped in release exports).

---

<div align="center">
  <sub>Built with <b>Godot 4.7.2</b> · Pixel Art via <b>PixelLab</b> · Procedural Web/Synth Audio</sub>
</div>
