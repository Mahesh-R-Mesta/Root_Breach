# NEURAL COLLAPSE — Progression & Ability Design

## 1. Critical Path & Ability Acquisition Order

Every core ability serves **both traversal (unlocking new map gates) and combat/hacking (expanding tactical options)**. The acquisition order is validated against the world graph so no soft-locks can occur.

| Order | Ability | Region Found | Traversal Gate Unlocked | Combat / Hacking Utility |
|-------|---------|--------------|-------------------------|--------------------------|
| **0 (Start)** | **Arc-Baton, Pulse Sidearm & Splicer-04 (Lv.1)** | Start (Shelter) | Lv.1 electronic doors, basic terminals, lifts | 3-hit melee combo, ranged bolt, turret & crane hacking |
| **1** | **EMP Burst** | Forgotten District | **Blue EMP Barriers**, dormant fuse boxes, hidden Ghost-Wire walls | Interrupts red enemy attacks, strips shields, stuns nearby bots (`2.5 s`) |
| **2** | **Double Jump (Pulse-Jets)** | Industrial Core (Post-Overseer) | High ledges (`> 3.5 tiles`), upper District shortcuts, Research Facility entrance | Aerial combo extension, dodging ground shockwaves |
| **3** | **Cyber Dash** | Neural Research Facility (Mid-Lab) | **Red Security Laser Grids**, wide `4–6 tile` chasms, District↔Research shortcut | `0.14 s` i-frame dodge through attacks & projectiles |
| **4** | **Network Override (Splicer Lv.2)** | Neural Research Facility (Post-Hunter) | **Lv.2 Encrypted Bulkheads** (Warzone gate, secret vaults) | Hijacks stunned Drones/Androids as temporary allies (`10 s`); crashes Heavy Enforcer armor |
| **5** | **Hydro-Thruster** | Submerged Network (Airlock) | **Flooded Shafts & Deep Water** (Submerged Network, sunken District subway) | Smooth 360° underwater propulsion & dash-swim |
| **6** | **Magnetic Grip** | Autonomous Warzone | **Magnetized Metal Walls** (vertical shafts into the Neural Nexus & high-altitude secrets) | Wall-cling & wall-jump during aerial boss phases |

---

## 2. Soft-Lock & Reachability Validation

Let's trace the critical path flood-fill from **Start**:
1. `Start` → explore Forgotten District (`Start Gear`) → obtain **EMP Burst**.
2. `EMP Burst` → open Industrial Core gate → navigate foundry → defeat **Factory Overseer** → obtain **Double Jump**.
3. `Double Jump` → ascend Industrial freight lift into Neural Research Facility → reach prototype lab → obtain **Cyber Dash**.
4. `Cyber Dash` → clear laser corridors in Research Facility → defeat **The Hunter** → obtain **Network Override (Lv.2)**.
   - *Branch A (Optional / True Ending):* Descend into Submerged Network airlock → obtain **Hydro-Thruster** → clear flooded network → defeat **Abyssal Core** → recover **Ethical Governor Key** (unlocks Ending B + deep shortcut to Warzone).
   - *Branch B (Critical Path):* Open **Lv.2 Encrypted Bulkhead** into Autonomous Warzone → obtain **Magnetic Grip** → defeat **War Machine**.
5. `EMP + Double Jump + Cyber Dash + Override + Magnetic Grip` → climb the magnetized Spire into **The Neural Nexus** → defeat **The Architect** → Ending A (or Ending B if Ethical Governor Key held).

> **Design Strength:** Making the **Submerged Network** a rich, high-reward optional-or-midgame branch (unlocking Ending B, major upgrades, and a Warzone flank shortcut) gives players genuine Metroidvania agency while also keeping the critical path brisk! *(Alternatively, we can require the Submerged Sub-Core to unlock the Nexus—flagged in our Approval Checkpoint for your preference.)*

---

## 3. Passive Upgrades & Collectibles

To avoid bloated RPG inventory spreadsheets, upgrades are crisp, tangible, and easy to balance:

### Permanent Stat Upgrades
- **Hull Cells (8 total):** Each increases Kael's Max HP from `5` segments up to `13` segments.
- **Capacitor Nodes (6 total):** Each increases Max Capacitor Charge (`100` → `160`) and passive recharge rate.
- **Baton Overclock (2 upgrades, bought/crafted with Data Shards at Mira's Relay):** Increases melee damage (`+25%` per tier) and widens Arc-Baton hit arcs slightly.

### Firmware Modules (Equippable Passive Chips — 3 Slots)
Players find **8 Firmware Modules** through exploration and equip up to **3** at any Relay Terminal:
1. **Arc Deflect:** Timed Arc-Baton swings reflect light energy bolts back at enemies.
2. **Extended Tether:** Increases Splicer-04 hack range by `+40%` and speeds up breach time by `25%`.
3. **EMP Echo:** EMP Burst leaves a brief static field that deals light damage over time.
4. **Kinetic Siphon:** Melee hits generate `+35%` more Capacitor Charge.
5. **Phase Stabilizer:** Reduces Cyber Dash cooldown from `0.55 s` to `0.40 s`.
6. **Hull Nanites:** Slowly restores 1 HP segment after standing still at full Charge for `4 s` (costs `40` Charge).
7. **Thermal Optic:** Automatically highlights hidden Ghost-Wire walls within screen view.
8. **Overclocked Hijack:** Hijacked enemies last `+5 s` longer and explode with an EMP shockwave on self-destruct.

---

## 4. Pacing & Playtime Budget (2.5–4 Hours)

| Segment | Target Playtime | Key Milestone |
|---------|-----------------|---------------|
| Forgotten District | 25–35 min | Learn combat/hacking, earn EMP Burst |
| Industrial Core | 35–45 min | Defeat Factory Overseer, earn Double Jump |
| Neural Research Facility | 40–50 min | Earn Cyber Dash, defeat The Hunter, earn Network Override |
| Submerged Network | 30–40 min | Earn Hydro-Thruster, defeat Abyssal Core, find Ethical Key |
| Autonomous Warzone | 30–40 min | Earn Magnetic Grip, defeat War Machine |
| Neural Nexus + Backtracking | 25–40 min | Final ascent, secrets, defeat The Architect |
| **Total** | **~3h – 4h** | Tight, zero-filler Metroidvania campaign |
