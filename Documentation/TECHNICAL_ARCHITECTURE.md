# NEURAL COLLAPSE — Technical Architecture (Godot 4.7)

## 1. Existing Project Audit & Required Configuration Adjustments

Inspection of `/Users/maheshmesta/x-ai-war/project.godot` revealed:
- **Engine:** Godot `4.7.2-stable (official)` (GDScript)
- **Active Plugin:** `addons/godot_ai` (`v4.3.1`, `_mcp_game_helper` autoload enabled)
- **Current Renderer Risk:** `project.godot` is currently configured with `Forward Plus` (`d3d12` on Windows). For a **2D pixel-art game targeting Windows PC + Android**, `Forward Plus` is unnecessarily heavy and can cause Vulkan driver issues on mid/low-end Android devices.
- **Recommended Changes (To Be Applied Upon Phase 1 Approval):**
  1. Switch renderer to **Compatibility (`gl_compatibility`)** for guaranteed 60 FPS Windows/Android parity, lower battery/thermal load, and predictable 2D shader behavior.
  2. Set viewport base resolution to `480 × 270` (`window/size/viewport_width = 480`, `viewport_height = 270`, test override `1280 × 720`).
  3. Set `window/stretch/mode = "viewport"` (or `"canvas_items"` with integer camera zoom), `aspect = "keep"`, `rendering/textures/canvas_textures/default_texture_filter = 0` (`NEAREST`), and `rendering/2d/snap/snap_2d_transforms_to_pixel = true`.
  4. Enable `input_devices/pointing/emulate_touch_from_mouse = false` in production (toggleable in debug) and configure Android safe-area margins for punch-hole/notch screens.

---

## 2. Project Folder Structure (Solo-Dev Maintainable)

```text
res://
├── addons/
│   └── godot_ai/                  # Existing Godot AI MCP plugin (do not modify)
├── Documentation/                 # All 13 studio design & technical docs
├── assets/
│   ├── art/
│   │   ├── characters/            # Kael sprites, Mira, portraits
│   │   ├── enemies/               # Regular enemy & boss sprite sheets
│   │   ├── tilesets/              # 16x16 regional tileset PNGs & .tres
│   │   ├── props/                 # Terminals, doors, turrets, hazards
│   │   ├── backgrounds/           # Parallax layers per region
│   │   ├── vfx/                   # EMP rings, hit sparks, rain, lasers
│   │   └── ui/                    # HUD frames, icons, touch controls, fonts
│   ├── audio/
│   │   ├── music/                 # OGG Vorbis looping stems
│   │   ├── ambience/              # Regional background loops
│   │   └── sfx/                   # WAV/OGG crisp gameplay SFX
│   └── shaders/                   # hit_flash.gdshader, emp_ring.gdshader, water_tint.gdshader
├── src/
│   ├── autoload/                  # Global singletons (minimal & focused)
│   │   ├── event_bus.gd           # Typed cross-scene signals
│   │   ├── game_state.gd          # Player flags, abilities, map discovery, shards
│   │   ├── save_manager.gd        # Atomic JSON/Resource save to user://
│   │   ├── scene_manager.gd       # Smooth room transitions & fade
│   │   └── audio_manager.gd       # Music crossfade, bus ducking, SFX pool
│   ├── components/                # Reusable composition nodes (no deep inheritance!)
│   │   ├── health_component.gd
│   │   ├── hitbox_component.gd
│   │   ├── hurtbox_component.gd
│   │   ├── hackable_component.gd  # Unified Splicer-04 interface for doors/turrets/enemies
│   │   ├── emp_receiver_component.gd
│   │   └── state_machine.gd       # Lightweight node-based FSM
│   ├── resources/                 # Custom Resource data definitions (.gd + .tres)
│   │   ├── enemy_config.gd        # Stats, resistances, loot, hack level
│   │   ├── firmware_data.gd       # Passive chip definitions
│   │   └── lore_log_data.gd       # Collectible terminal entries
│   ├── player/                    # Kael scene, controller, states, weapon/tether nodes
│   ├── enemies/                   # Base enemy template + 8 archetypes + 5 bosses
│   ├── interactables/             # Doors, turrets, Relay Terminals, EMP barriers, cranes
│   ├── world/
│   │   ├── regions/               # Subfolders per region with room .tscn files
│   │   └── room_base.gd           # Room bounds, camera limits, spawn doors, ambience
│   └── ui/                        # HUD, Map screen, Firmware menu, Android TouchOverlay
└── tests/                         # Headless GDScript verification tests
```

---

## 3. Core Architectural Patterns

### Composition Over Inheritance
- Every damageable, hackable, or EMP-sensitive entity composes lightweight child components (`HealthComponent`, `HurtboxComponent`, `HackableComponent`, `EmpReceiverComponent`) rather than deep class hierarchies.
- **Example:** A `SecurityTurret`, an `ElectronicDoor`, and a `CombatAndroid` all attach `HackableComponent` with exported `hack_level: int`, `breach_duration: float`, and emit `hack_completed(actor)`. Kael's Splicer-04 never needs `if target is Turret elif target is Door` spaghetti!

### Decoupled Communication (`EventBus` + Local Signals)
- **Downward calls, upward signals:** Children emit signals to parents; cross-system events (e.g., `player_hp_changed`, `ability_unlocked`, `room_entered`, `boss_defeated`, `save_requested`) flow through `EventBus` autoload so UI, Audio, and Save systems stay completely decoupled from gameplay scenes.

### Physics Collision Layers (Locked Bitmask)
| Layer | Name | Purpose |
|-------|------|---------|
| 1 | `world_solid` | `TileMapLayer` walls, floors, solid doors |
| 2 | `world_oneway` | One-way catwalks / drop-through platforms |
| 3 | `player` | Kael's `CharacterBody2D` |
| 4 | `enemies` | Hostile robot `CharacterBody2D`s |
| 5 | `player_hitbox` | Arc-Baton, Pulse Shot, EMP Area |
| 6 | `enemy_hitbox` | Enemy melee, enemy projectiles |
| 7 | `interactables` | Hackable nodes, Relay Terminals, pickups, room transition triggers |
| 8 | `hazards` | Laser grids (disabled on Cyber Dash), spikes, electrified water |
| 9 | `magnetic_wall` | Magnetized metallic wall surfaces for Magnetic Grip |
| 10 | `water_volume` | Flooded areas triggering Hydro-Thruster swim mode |

### Room Transitions & Metroidvania Persistence
- Each room is a self-contained `.tscn` using Godot 4.7 **`TileMapLayer`** nodes (`BackgroundLayer`, `SolidLayer`, `OneWayLayer`, `ForegroundLayer`, `HazardLayer`).
- Room exits use `DoorTrigger` `Area2D` nodes carrying `target_room_path` and `target_spawn_id`.
- `SceneManager` fades cleanly (`0.18 s`), swaps the active room inside a persistent `WorldContainer` (keeping `Player` and `HUD` alive without reloading them), snaps `Camera2D` limits to the new room's `RoomBounds`, and marks the room discovered on `GameState.visited_rooms`.

### Save System (`SaveManager`)
- Saves to `user://saves/slot_<1..3>.json` (never `res://`, which is read-only on Windows/Android exports).
- Atomic write: writes to `slot_N.json.tmp`, flushes, and renames to `slot_N.json` to prevent corruption on mobile app kill or power loss.
- Includes `schema_version = 1` for forward-compatible patch migrations.

### Android & Mobile Engineering Guardrails
- **Touch Controls:** `TouchOverlay` (`CanvasLayer`) uses `TouchScreenButton` / custom multi-touch handler wired directly into Godot's `InputMap` actions (`Input.action_press` / `action_release`) so gameplay code never branches on `if is_android`.
- **Performance Budget:** Target steady **60 FPS** on mid-range Android devices (`< 16.6 ms` frame time, `< 80` draw calls per room, `CPUParticles2D` for lightweight sparks/rain, texture atlases to batch sprites).
- **Audio Buses:** `Master` → `Music`, `Ambience`, `SFX`, `UI` (with subtle sidechain ducking on Music during EMP bursts and boss telegraphs).
