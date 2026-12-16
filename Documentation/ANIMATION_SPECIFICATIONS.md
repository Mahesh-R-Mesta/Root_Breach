# NEURAL COLLAPSE — Animation Specifications

All sprites use **integer pixel motion**, **consistent bottom-center anchoring**, and **crisp timing** tuned for `60 FPS` gameplay (`10–14 FPS` animation playback for snappy, readable pixel-art arcs).

---

## 1. Protagonist (`Kael Vance`) Animation Sheet Specification

- **Frame Canvas:** `48 × 48 px` per frame
- **Anchor / Pivot:** `(24, 46)` (bottom-center of feet, 2 px bottom margin)
- **Default Facing:** Right (`flip_h = true` for Left; keep weapon/wrist silhouette balanced so horizontal flip reads cleanly)
- **Export Format:** Horizontal PNG strips per state (or packed Aseprite/Godot `SpriteFrames` `.tres` atlas)

| State | Frames | FPS | Loop? | Key Poses & Gameplay Sync |
|-------|--------|-----|-------|---------------------------|
| `idle` | 6 | 8 | Yes | Subtle breathing, coat hem sway, Splicer-04 wrist LED blink |
| `run` | 8 | 12 | Yes | Leaning forward, crisp contact/passing/high-point strides, scarf trailing |
| `jump_rise` | 3 | 12 | No | Spring off toes → tucked ascent pose |
| `jump_apex` | 2 | 10 | No | Brief weightless hang frame bridging rise and fall |
| `jump_fall` | 3 | 10 | Yes | Jacket billowing upward, legs braced for landing |
| `land` | 2 | 14 | No | Quick knee compression + dust puff (`0.10 s`, cancelable) |
| `double_jump` | 4 | 14 | No | Heel thruster cyan flare + quick mid-air tuck |
| `dash` | 4 | 16 | No | Stretched horizontal cyan phase-blur + 3 ghost afterimages |
| `wall_grip` | 2 | 6 | Yes | Braced against magnetized metal wall, boot sparks |
| `swim_idle` | 4 | 8 | Yes | Treading water with subtle hydro-thruster bubbles |
| `swim_move` | 6 | 12 | Yes | Streamlined directional propulsion |
| `attack_1` | 5 | 16 | No | 1 anticipation, 2 wide horizontal cyan arc smear, 2 recovery |
| `attack_2` | 5 | 16 | No | Reverse upward slash with crisp cyan smear |
| `attack_3` | 6 | 16 | No | Overcharged forward thrust with brief spark burst |
| `attack_air` | 4 | 16 | No | Fast mid-air slash |
| `shoot` | 3 | 14 | No | Wrist emitter recoil + cyan muzzle flash |
| `hack_tether` | 4 | 10 | Yes | Left arm extended, holographic cyan ring spinning around wrist |
| `emp_burst` | 6 | 14 | No | Crouch-charge (2f) → explosive radial pulse release (4f) |
| `hurt` | 3 | 12 | No | Recoil knockback + white flash shader |
| `death` | 6 | 10 | No | Kneel, Splicer-04 flickers out, collapse |

**Total Protagonist Frames:** `~86 frames` (lean, achievable, high-polish Metroidvania set).

---

## 2. Enemy Animation Budgets (Scoped for Solo Production)

Every regular enemy stays within **14–22 frames total** to maintain studio polish without blowing the art budget:

| Enemy | Canvas | Animations (Frames) |
|-------|--------|---------------------|
| **Surveillance Drone** | `32×32` | `hover` (4), `lock_on` (3), `fire` (3), `stun` (2), `destroy` (4) |
| **Security Turret** | `32×32` | `idle_sweep` (4), `fire` (3), `hacked_ally` (2), `disabled` (2) |
| **Combat Android** | `48×48` | `idle` (4), `walk` (6), `telegraph` (2), `slash` (4), `stun` (2), `destroy` (4) |
| **Scrap Loader** | `48×48` | `roll` (4), `flame_attack` (4), `stun` (2), `destroy` (4) |
| **Heavy Enforcer** | `64×64` | `idle` (4), `march` (6), `slam_windup` (3), `slam` (4), `shield_break` (3), `destroy` (5) |
| **Hunter Scout** | `48×48` | `idle` (4), `leap_dash` (4), `slash` (4), `stun` (2), `destroy` (4) |
| **Underwater Drone** | `48×48` | `glide` (4), `shock_charge` (3), `shock_burst` (3), `stun` (2), `destroy` (4) |
| **Neural Guardian** | `64×64` | `float` (4), `beam_charge` (3), `beam_fire` (4), `stun` (2), `destroy` (5) |

---

## 3. Visual Effects (VFX) & Game Feel Specs

- **EMP Shockwave:** Shader-driven expanding ring + pixel-art electric arc overlay (`6` frames, `96×96 px`) — avoids massive sprite sheets while looking razor-sharp.
- **Hack Tether Beam:** Procedural `Line2D` with animated scrolling pixel-data texture + target lock-on reticle (`16×16 px`, `4` frames).
- **Sparks / Dust / Rain:** Lightweight `GPUParticles2D` / `CPUParticles2D` using `2×2 px` and `4×4 px` pixel textures (always `CPUParticles2D` fallback-tested on Android Compatibility renderer).
- **Hit Flash:** Lightweight `CanvasItem` shader (`hit_flash.gdshader`) with a single `flash_amount` float uniform toggled for `0.06 s` on damage.
