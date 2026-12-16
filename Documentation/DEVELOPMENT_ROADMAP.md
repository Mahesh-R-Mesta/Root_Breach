# NEURAL COLLAPSE — Development Roadmap

Development is divided into **8 incremental, validation-gated phases**. Each phase ends with a playable or verifiable milestone and requires approval before moving forward.

---

## Phase 1 — Project Foundation *(Completed & Approved)*
- Inspect existing Godot 4.7 project, addons, MCP server, and installed skills.
- Establish creative vision, story, mechanics, world map, art direction, and architecture.
- Author all 13 design and technical documents under `Documentation/`.
- **Gate:** Approved.

## Phase 2 — Visual Development & Project Setup *(Completed — Hero Targets Approved, Placeholder Tileset/Parallax In-Engine)*
- Applied `project.godot` settings (`gl_compatibility`, `480×270`, `NEAREST` filtering, pixel snapping, `InputMap`, 10 named physics layers, folder skeleton).
- Generated and approved hero visual targets: **Kael Vance v4** (`kael_master_v4.jpg`), **Surveillance Drone** (`drone_master.jpg`), and **Forgotten District** (`forgotten_district_bg.jpg`).
- Built placeholder Forgotten District tileset (`district_placeholder.png`) and parallax far layer (`district_far_480x270.png`), validated at native `480×270` in Godot.
- *Note:* Production sprite sheets (e.g. Kael 8-frame run cycle) remain queued until paid Gemini/xAI image quota is active or drawn via `codeart2d`.

## Phase 3 — Core Gameplay Prototype (Vertical Slice Greybox) *(Completed — Awaiting Approval)*
- Built core autoloads (`EventBus`, `GameState`, `SaveManager`, `SceneManager`) and reusable components (`HealthComponent`, `HitboxComponent`, `HurtboxComponent`, `HackableComponent`, `EmpReceiverComponent`, `HitFlashComponent`, `Projectile`).
- Implemented `Player` (`CharacterBody2D`) with tuned movement (6-tick coyote, 7-tick jump buffer, variable height, apex hang, ceiling corner correction), 3-hit Arc-Baton melee, Pulse Shot, **Splicer-04 real-time Hack Tether**, and **EMP Burst**.
- Built 3 interconnected greybox rooms (`district_01`, `district_02`, `district_03`) with `SurveillanceDrone`, `SecurityTurret`, `ElectronicDoor`, `EmpBarrier`, `EmpCorePickup`, `RelayTerminal`, `Hud`, and `TouchOverlay`.
- Verified with **14/14 editor tests** (`player_metrics`, `world_graph`), **28/28 runtime checks** (`tests/runtime_checks.tscn`), and a live `src/main.tscn` playtest with **0 errors**.
- **Gate:** Awaiting user approval to proceed to **Phase 4 — Core Systems, Abilities & Enemy Ecosystem**.

## Phase 4 — Core Systems, Abilities & Enemy Ecosystem *(Completed — Awaiting Approval)*
- Implemented all 5 remaining unlockable abilities in `src/player/player.gd`: **Double Jump**, **Cyber Dash** (with i-frames, ghost trail, and `LaserGate` phase-through), **Network Override** (Lv.2 Tactical Hijack on stunned bots + System Crash on Heavy Enforcers), **Hydro-Thruster** (360° underwater swim inside `WaterVolume`), and **Magnetic Grip** (wall-cling & wall-jump on `MagneticWall`).
- Added `EnemyConfig` resource, `FirmwareCatalog` (8 passive chips, 3 equippable slots, persisted in `GameState` / `SaveManager`), and all 6 remaining regular enemy archetypes (`CombatAndroid`, `HeavyEnforcer`, `HunterScout`, `ScrapLoader`, `UnderwaterDrone`, `NeuralGuardian`).
- Built World Map & Firmware Overlay UI (`src/ui/map_overlay.gd`, `Tab`/`Esc`) and Phase 4 Sandbox Gym (`src/world/sandbox_gym.tscn`, `F8` in debug builds).
- Verified with **14/14 editor tests**, **40/40 runtime checks**, and live Godot screenshots of both the Sandbox Gym and Lattice Map & Firmware UI (**0 errors**).
- **Gate:** Awaiting user approval to begin **Phase 5 — World & Boss Production (Region-by-Region, starting with 5A: Forgotten District & Shelter Hub)**.

## Phase 5 — World & Boss Production (Incremental Region-by-Region)
Build, blockout, test, and dress **one region at a time** (never all 6 simultaneously):
- **5A (Completed):** The Forgotten District + Underground Shelter Hub (`shelter_hub`, `district_01..03`, `LoreTerminal`, `Kinetic Siphon` Firmware cache, EMP Core & EMP Barrier).
- **5B (Completed):** Industrial Core (`industrial_01..03`, `industrial_boss`, `Arc Deflect` Firmware cache, Foundry Lore Terminal) + **Factory Overseer (MK-IV)** 2-phase boss with Overheat Conduit EMP/Hack mechanic, Boss HP HUD bar, and **Double Jump** reward.
- **5C (Completed):** Neural Research Facility (`research_01..03`, `research_boss`, *Project Pale Horse* Lore Terminal, `Cyber Dash` prototype pickup, `Extended Tether` & `Phase Stabilizer` Firmware caches) + **The Hunter (Unit-00 "Valkyrie")** 2-phase boss (EMP cloak-break stagger + **Network Override** reward).
- **5D (Completed & Verified):** Submerged Network (`submerged_01..03`, `submerged_boss`, `Hydro-Thruster` airlock pickup, Dr. Sato Cold-Storage Lore Terminal, `Overclocked Hijack` & `Hull Nanites` Firmware caches) + **Abyssal Core (Leviathan Drone-Sub)** 2-phase underwater boss with twin hackable Sonar Pylons and **Ethical Governor Key** + Capacitor Overdrive reward.
- **5E (Completed & Verified):** Autonomous Warzone (`warzone_01..03`, `warzone_boss`, Lv.2 Encrypted Bulkhead, **Magnetic Grip** pickup & climb towers, `NeuralGuardian` introduction, `EMP Echo` & `Thermal Optic` Firmware caches) + **War Machine (Bastion-07)** 2-phase artillery walker boss with hackable shoulder turrets and **Nexus Security Clearance** reward.
- **5F (Completed & Approved):** The Neural Nexus (`nexus_01`, `nexus_02`, `nexus_boss`, Spire Ascent gauntlet, Core Threshold breather & final AEGIS-9 Lore Terminal) + **The Architect (AEGIS-9 Central Core)** 3-phase final boss (radial pulses, floor Static Corruption, Phase-3 Final Firewall with 3 hackable/EMP-able Root Access Nodes) + **EndingOverlay** choice & epilogue screen (Ending A: Hard Shutdown vs. Ending B: Recompile gated on `ethical_governor_key`, plus Campaign Summary & New Run).
- **Gate:** Approved.

## Phase 6 — Visual & Audio Polish *(Completed & Verified — Awaiting Approval)*
- **Audio Bus Architecture & Synth Engine:** Added [default_bus_layout.tres](file:///Users/maheshmesta/x-ai-war/default_bus_layout.tres) (`Master`, `Music`, `SFX`, `UI`) and `AudioManager` autoload (`src/autoload/audio_manager.gd`) with 17 procedural retro-cyberpunk SFX (`max_polyphony = 6`, pitch variation), 6 looping regional dark-synth beds + `boss_theme` with smooth A/B crossfades, mute-at-zero bus volume API, and automatic music ducking on EMP/damage/pickups.
- **Game Feel & Camera Polish:** Added `FeelCamera` (`src/player/feel_camera.gd`) with trauma-based real-time-decay screen shake (`trauma^2`, summed sines) and frame-rate independent horizontal look-ahead; upgraded `Player` with overlap-safe real-time hit-stop, jump/land squash-and-stretch, one-shot `VfxBurst` (`src/components/vfx_burst.gd`) pixel sparks/dust, and full SFX wiring across combat, movement, tech, and UI overlays.
- **Regional Atmosphere & Shaders:** Added `AtmosphereLayer` (`src/world/atmosphere_layer.gd`) for all 6 regions (acid rain, forge embers, lab dust, underwater bubbles, warzone ash, neural data-lattice streaks) plus `assets/shaders/atmosphere_vignette.gdshader` on a dedicated `CanvasLayer` below the HUD.
- **Verification:** **14/14 editor tests**, **72/72 runtime checks** (including 10 new Phase 6 audio/feel/atmosphere checks), live Godot screenshots of Forgotten District rain and Neural Nexus data-lattice + Architect arena, **0 errors**.
- **Gate:** Approved.

## Phase 7 — Testing, Balancing & Platform Optimization *(Completed & Verified — Awaiting Approval)*
- **Settings & Accessibility Persistence:** Added `SettingsManager` autoload (`src/autoload/settings_manager.gd`, saved to `user://settings.cfg`) controlling Master/Music/SFX/UI volumes, `screen_shake_strength` (wired to `FeelCamera`), `reduce_flashing` (WCAG 2.3.1 flash cap in `HitFlashComponent`), and Android `touch_opacity` / `touch_scale`; exposed in-game via the new **Audio & Accessibility Settings Tab** (`[SHIFT/K]` inside `MapOverlay`).
- **Android Touch Safe Areas & App Lifecycle:** Upgraded `TouchOverlay` (`src/ui/touch_overlay.gd`) to inset controls inside `DisplayServer.get_display_safe_area()`, auto-reveal on first screen touch, add a top-right `MAP` touch button, and clear all virtual inputs via `release_all()`. Added `NOTIFICATION_APPLICATION_PAUSED` / `NOTIFICATION_APPLICATION_FOCUS_OUT` auto-pause and `NOTIFICATION_WM_CLOSE_REQUEST` autosave in `src/main.gd`.
- **Measured Performance Profile (`nexus_boss` in-editor debug play via `F1`):** **60 FPS**, **1.98 ms** physics tick, **12 draw calls** (budget `< 60`), **0 orphan nodes**, **0 runtime errors**.
- **Automated QA Suite:** **14/14 editor tests**, **81/81 runtime checks** (including all 23 room scene load integrity checks, `SettingsManager` round-trip, zero-shake compliance, multi-touch release cleanup, and performance budgets).
- **Gate:** Approved.

## Phase 8 — Release Preparation *(Completed & Verified — v1.0.0 Ready)*
- **Title Screen & Credits:** Added [title_overlay.gd](file:///Users/maheshmesta/x-ai-war/src/ui/title_overlay.gd) wired into `src/main.tscn` & `src/main.gd` with **Continue** (auto-shown when Save Slot 1 exists), **New Game**, **Settings** (opens Audio & Accessibility tab directly), **Credits & Controls**, and **Quit** (desktop), supporting keyboard, gamepad, mouse, and touch.
- **Branding & Export Presets:** Replaced `icon.svg` with a custom NEURAL COLLAPSE vector emblem, configured `config/version="1.0.0"` and dark boot splash in `project.godot`, and created [export_presets.cfg](file:///Users/maheshmesta/x-ai-war/export_presets.cfg) for **Windows Desktop** (`x86_64`, embedded PCK) and **Android** (`arm64-v8a` + `armeabi-v7a`, immersive landscape, `com.xaiwar.neuralcollapse`), excluding `tests/`, `Documentation/`, and editor-only addons.
- **Documentation & Verification:** Authored [RELEASE_NOTES.md](file:///Users/maheshmesta/x-ai-war/RELEASE_NOTES.md) and verified **14/14 editor tests**, **86/86 runtime checks**, live Title Screen screenshot, and **0 runtime errors**.
