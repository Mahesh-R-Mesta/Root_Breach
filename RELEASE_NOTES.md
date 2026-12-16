# ROOT BREACH — Release Notes (v1.0.0)

**Engine:** Godot 4.7.2-stable (GDScript, `gl_compatibility` renderer)
**Targets:** Windows PC (`x86_64`) & Android (`arm64-v8a` / `armeabi-v7a`)

---

## Highlights
- **6 Interconnected Regions (23 Rooms):**
  1. *The Forgotten District* & Underground Shelter Hub (`shelter_hub`, `district_01..03`)
  2. *Industrial Core* (`industrial_01..03`, `industrial_boss`)
  3. *Neural Research Facility* (`research_01..03`, `research_boss`)
  4. *Submerged Network* (`submerged_01..03`, `submerged_boss`)
  5. *Autonomous Warzone* (`warzone_01..03`, `warzone_boss`)
  6. *The Neural Nexus* (`nexus_01..02`, `nexus_boss`)
- **5 Multi-Phase Bosses:** Factory Overseer (MK-IV), The Hunter (Unit-00 "Valkyrie"), Abyssal Core (Leviathan Drone-Sub), War Machine (Bastion-07), and **The Architect (AEGIS-9 Central Core)**.
- **6 Metroidvania Abilities & 8 Firmware Passive Chips:** `EMP Burst`, `Double Jump`, `Cyber Dash`, `Network Override`, `Hydro-Thruster`, and `Magnetic Grip`, plus 3 equippable Firmware slots.
- **2 Endings:** Ending A (*Hard Shutdown*) and Ending B (*Recompile*, unlocked via the Ethical Governor Key from Abyssal Core).
- **Audio, Feel & Accessibility:** 4-bus audio architecture (`Master`/`Music`/`SFX`/`UI`), 17 synthesized retro-cyberpunk SFX, 6 regional dark-synth loops + boss theme with A/B crossfades & music ducking, trauma-based screen shake with `0–100%` slider, WCAG 2.3.1 `Reduce Flashing` toggle, and Android safe-area touch controls with customizable opacity.

---

## Controls
| Action | Keyboard | Gamepad | Android Touch |
|---|---|---|---|
| Move / Aim | `A` / `D` / `W` / `S` or Arrow Keys | Left Stick / D-Pad | Left Virtual Stick |
| Jump / Double Jump / Wall Jump | `Space` / `Z` | South (`A` / Cross) | `JMP` |
| Arc-Baton 3-Hit Melee | `J` / `X` | West (`X` / Square) | `ATK` |
| Pulse Shot | `U` | — | `PLS` |
| Cyber Dash | `Shift` / `K` | East (`B` / Circle) | `DSH` |
| Hack (Tap) / EMP Burst (Hold) | `E` / `L` | North (`Y` / Triangle) | `TEC` |
| Map / Firmware / Settings | `Tab` / `Esc` (`Shift`/`K` switches tab) | Start / Select | `MAP` (top-right) |

---

## Exporting Builds (Godot 4.7.2)
Export presets are pre-configured in [export_presets.cfg](file:///Users/maheshmesta/x-ai-war/export_presets.cfg) (excluding `tests/`, `Documentation/`, and `addons/godot_ai/`):
1. In Godot 4.7.2, open **Editor → Manage Export Templates** and install the `4.7.2.stable` templates for Windows and/or Android.
2. Create output folders: `mkdir -p build/windows build/android`
3. Export via **Project → Export** (or CLI):
   - **Windows Desktop:** `godot --headless --export-release "Windows Desktop" build/windows/NeuralCollapse.exe`
   - **Android APK:** Configure Android SDK & release keystore in **Editor → Editor Settings → Export → Android**, then run `godot --headless --export-release "Android" build/android/NeuralCollapse.apk`
   *(Keep `.godot/export_credentials.cfg` out of version control.)*
