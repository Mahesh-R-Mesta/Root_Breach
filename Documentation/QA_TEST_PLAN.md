# NEURAL COLLAPSE — QA & Test Plan

Quality assurance runs continuously from Phase 3 onward—mixing **automated Godot headless GDScript tests** with **manual Windows & Android playtesting**.

---

## 1. Automated Headless Verification (CI / CLI)

Using Godot 4.7 headless mode (`godot --headless --path .`) and `godot-ai` MCP `test_run`:

1. **Project Integrity Check:** Verify zero broken `res://` paths, missing `.uid`s, or malformed `.tscn` / `.tres` files after every structural change.
2. **Zero Script Errors Gate:** Every smoke run must emit **0** `SCRIPT ERROR:` or `ERROR:` lines in logs.
3. **Physics & Jump Metrics Test:** Verify Kael's simulated apex height (`3.5 tiles ±5%`), time to apex (`0.34 s ±5%`), coyote window (`6 ticks`), jump buffer (`7 ticks`), tap-hop cut, and ceiling corner correction.
4. **World Graph Reachability Test:** Automated flood-fill over room exit definitions to prove the critical path and all ability gates cannot soft-lock.
5. **Save/Load Round-Trip Test:** Verify atomic serialization to `user://`, reload fidelity (abilities, visited rooms, bosses defeated, HP/Charge), and corruption fallback.
6. **Component Unit Tests:** Verify `HealthComponent` damage/invulnerability, `HackableComponent` level gating, and `EmpReceiverComponent` stun duration.

---

## 2. Manual Gameplay & Edge-Case Checklist

### Movement & Collision
- [ ] No snagging on flat `TileMapLayer` floor seams while running.
- [ ] Jumping into overhead corners nudges cleanly around edges without stalling.
- [ ] Cyber Dash passes cleanly through Red Laser Grids without taking damage, and cannot clip Kael inside solid walls.
- [ ] Entering and exiting water with/without Hydro-Thruster transitions animations and physics cleanly without getting stuck at the water surface.
- [ ] Magnetic Grip latches only onto designated metallic walls and resets air-jump cleanly.

### Combat, Hacking & EMP
- [ ] Arc-Baton 3-hit combo chains smoothly and refills Capacitor Charge on hit.
- [ ] Tapping `tech` hacks the nearest valid target in range; moving out of tether range or taking damage cleanly cancels the tether without locking Kael's state.
- [ ] Holding `tech` triggers EMP Burst, interrupting enemy red telegraphs, stripping Heavy Enforcer shields, and opening Blue EMP Barriers.
- [ ] Overridden Turrets/Androids target hostile bots, never damage Kael, and clean up properly on room exit.

### Bosses & Progression
- [ ] Boss arena blast doors lock on entry, unlock on victory, and reset cleanly if Kael dies.
- [ ] Defeating a boss permanently saves progression and does not re-trigger on revisit.
- [ ] Both Ending A (Hard Shutdown) and Ending B (Recompile with Ethical Governor Key) trigger cleanly and reach Credits.

---

## 3. Platform Compatibility & Performance Targets

### Windows PC
- [ ] Keyboard + Mouse and Xbox/PlayStation/Switch Gamepad hot-swap seamlessly.
- [ ] Windowed, Borderless, and Fullscreen modes scale `480×270` cleanly without aspect distortion or blurry filtering.
- [ ] Stable `60 FPS` (or monitor refresh) with zero shader-compile stutter.

### Android
- [ ] Touch controls auto-appear on touch input, stay inside screen safe areas (notches/rounded corners), and support simultaneous Move + Jump/Attack/Dash multi-touch.
- [ ] App pause/backgrounding (`NOTIFICATION_APPLICATION_PAUSED`) auto-pauses gameplay cleanly and preserves audio/state on resume.
- [ ] Sustained `60 FPS` on mid-range Android hardware (`< 16.6 ms` frame time, low thermal throttling).
- [ ] Save files persist across app restarts and updates in `user://`.
