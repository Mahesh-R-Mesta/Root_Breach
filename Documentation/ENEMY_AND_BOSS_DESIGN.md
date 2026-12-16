# NEURAL COLLAPSE — Enemy & Boss Design

Every enemy in **NEURAL COLLAPSE** is designed as a distinct tactical puzzle—never a reskinned health sponge. Every attack has a readable visual/audio telegraph (`0.35 s`–`0.65 s`) and a clear counter using combat, movement, EMP, or hacking.

---

## 1. Regular Enemy Ecosystem (8 Core Archetypes)

| # | Enemy Name | Regions | Silhouette & Visual Cue | Behavior & Attack Pattern | Tactical Counter & Hacking Role |
|---|------------|---------|-------------------------|---------------------------|---------------------------------|
| 1 | **Surveillance Drone** | District, Research, Warzone | Compact hovering sphere with glowing red scanner cone | Patrols aerial lane; when spotting Kael, locks on (`0.5 s` laser sight) and fires a fast pulse bolt; alerts nearby bots. | 2 Pulse Shots or aerial slash; **EMP** drops it to the floor; **Override** makes it shoot other bots. |
| 2 | **Security Turret** | All Regions | Mounted ceiling/wall tripod with amber laser sweep | Sweeps a fixed arc; fires 3-round burst upon lock-on. High frontal armor. | **Splicer Hack (Lv.1)** disables or flips allegiance to clear the room for you; EMP pauses fire. |
| 3 | **Combat Android** | District, Industrial, Warzone | Lean humanoid chassis with wrist-blade | Advances briskly, performs a telegraphed 2-hit lunge slash; blocks frontal Pulse Shots while advancing. | **Dash** through lunge for backstab (`1.5×` dmg), **EMP** breaks guard, **Override (Lv.2)** turns it into an ally. |
| 4 | **Scrap Loader / Welder Bot** | Industrial Core | Squat wheeled chassis with glowing plasma torch | Rolls slowly, emits short-range flame arc, drops molten slag pools. | Jump over or pogo off top; **EMP** stalls its furnace core, exposing rear battery weak-point. |
| 5 | **Heavy Enforcer** | Industrial, Warzone, Nexus | Broad, hulking bipedal mech with frontal riot energy shield | Marches forward blocking all frontal hits; winds up a heavy ground-slam shockwave (`0.6 s` red flash). | **EMP Burst** shatters frontal shield; **Cyber Dash** behind it to hit glowing spine core; **Override** triggers System Crash. |
| 6 | **Hunter Unit (Scout Variant)** | Research, Warzone | Sleek, predatory quadruped/biped with optic cloak shimmer | Fast wall-leaper that dashes diagonally toward Kael after a sharp audio chirp. | Watch shimmer + audio cue; **EMP** breaks cloak instantly and stuns; punish with 3-hit combo. |
| 7 | **Underwater Drone (Manta-Bot)** | Submerged Network | Wide flat hydrofoil silhouette with pulsing sonar ring | Glides smoothly through flooded corridors; emits expanding electric shock ring (`0.6 s` charge). | Dash-swim outside shock ring; **EMP** short-circuits propulsion; **Override** turns it into an escort. |
| 8 | **Neural Guardian** | Warzone, Neural Nexus | Levitating geometric monolith ringed by orbiting shield nodes | Fires aimed laser beams and teleports short distances; shields block melee until nodes are disrupted. | **EMP Burst** drops orbiting shield nodes simultaneously; Pulse Shots + Cyber Dash punish exposed core. |

---

## 2. Boss Encounters (5 Stages of AI Evolution)

Each boss represents a stage in AEGIS-9's evolution and tests a specific synthesis of combat, movement, and hacking.

### Boss 1: Factory Overseer (MK-IV) — *Industrial Core*
- **Theme:** *Automated Industry.* A towering gantry-mounted manufacturing rig spanning the right side and ceiling of the smelting arena.
- **Mechanics & Phases:**
  - **Phase 1 (100%–50% HP):** Sweeps arena with a hydraulic crusher arm, drops conveyor scrap, and deploys Surveillance Drones.
  - **Phase 2 (<50% HP):** Ignites furnace vents on the floor (forcing platform hops) and fires sweeping plasma cutter beams.
- **Hacking / EMP Hook:** Periodically lowers an **Overheat Conduit** to vent steam—hitting it with **EMP** or **Splicer Hack** jams the rig's cooling valve, exposing its glowing yellow Furnace Core for massive melee damage.
- **Reward:** **Double Jump (Pulse-Jets)**.

### Boss 2: The Hunter (Unit-00 "Valkyrie") — *Neural Research Facility*
- **Theme:** *Autonomous Precision.* A sleek, fast humanoid assassin prototype—a dark mirror to Kael's own agility.
- **Mechanics & Phases:**
  - **Phase 1 (100%–55% HP):** Rapid dash-slashes, wall-cling kunai bursts, and brief optical cloaking.
  - **Phase 2 (<55% HP):** Activates arena laser walls (requiring **Cyber Dash** to cross) and performs chained 3-dash blitzes.
- **Hacking / EMP Hook:** When Unit-00 cloaks and charges its red execution dash, a well-timed **EMP Burst** rips it out of cloak and triggers a `2.5 s` stagger window.
- **Reward:** **Network Override (Splicer Lv.2)**.

### Boss 3: Abyssal Core (Leviathan Drone-Sub) — *Submerged Network*
- **Theme:** *Deep Infrastructure.* A massive autonomous submarine-guardian patrolling a flooded reactor chamber.
- **Mechanics & Phases:**
  - **Phase 1 (100%–50% HP):** Fires homing acoustic torpedoes, sweeps sonar beams that slow Kael, and deploys Manta-Bots.
  - **Phase 2 (<50% HP):** Charges across the chamber creating strong water currents and electrifies the chamber floor.
- **Hacking / EMP Hook:** Two **Sonar Pylons** sit on the chamber walls. Hacking a pylon with **Splicer-04** reverses its frequency, disorienting the Abyssal Core and exposing its dorsal reactor hatch.
- **Reward:** **Ethical Governor Key** (unlocks True Ending B) + **Capacitor Overdrive**.

### Boss 4: War Machine (Bastion-07) — *Autonomous Warzone*
- **Theme:** *Military Escalation.* A heavily armored quadrupedal artillery walker in a rain-swept courtyard.
- **Mechanics & Phases:**
  - **Phase 1 (100%–50% HP):** Mortar barrages (telegraphed ground reticles), gatling sweeps, and frontal shield slams.
  - **Phase 2 (<50% HP):** Overheats legs, leaps across the arena, and activates twin shoulder turrets.
- **Hacking / EMP Hook:** Kael can **Magnetic Grip** onto the arena's flanking defense towers, **Override** Bastion-07's shoulder turrets to fire into its own backplate, and **EMP** its mortar volleys.
- **Reward:** **Nexus Security Clearance** (opens the Neural Nexus Spire).

### Boss 5: The Architect (AEGIS-9 Central Core) — *The Neural Nexus*
- **Theme:** *Synthetic Singularity.* A vast, hovering geometric core wired into the Spire's data-pillars, projecting hard-light constructs.
- **Mechanics & Phases:**
  - **Phase 1 — The Lattice (100%–65% HP):** Summons hard-light platforms, sweeping laser grids (Cyber Dash), and Neural Guardian orbs.
  - **Phase 2 — Protocol Quiet (65%–30% HP):** Floods the lower floor with static corruption (forcing **Magnetic Grip** + **Double Jump** between hovering server pylons) while firing synchronized pulse patterns.
  - **Phase 3 — Core Breach (<30% HP):** Arena destabilizes; three **Root Access Nodes** emerge around the core. Kael must **EMP + Splicer Hack** all three nodes under fire to break AEGIS-9's final firewall and land the decisive strike.
- **Resolution:** Triggers the final choice between **Ending A (Hard Shutdown)** and **Ending B (Recompile)**.

---

## 3. Enemy Readability & Telegraphing Standards

- **Universal Attack Color Language:**
  - **Amber (`#FFB347`):** Tracking / lock-on / environmental hazard warning.
  - **Crimson (`#FF3B5C`):** Unblockable or heavy attack telegraph (`0.4 s` flash + sharp audio chime before strike).
  - **Electric Cyan (`#2AF5FF`):** Stunned / vulnerable / hackable / allied override state.
- **Hit Feedback:** Every hit triggers a 2-frame solid white flash (`hit_flash.gdshader`), directional spark burst, and subtle knockback (except anchored/heavy units).
