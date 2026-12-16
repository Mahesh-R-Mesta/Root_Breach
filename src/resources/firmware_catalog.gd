class_name FirmwareCatalog
extends RefCounted
## Lightweight catalog of the 8 passive Firmware Modules (PROGRESSION_DESIGN.md).

const MAX_SLOTS := 3

const MODULES: Dictionary = {
	&"arc_deflect": {
		"name": "ARC DEFLECT",
		"desc": "Melee swings destroy/reflect light enemy bolts.",
	},
	&"extended_tether": {
		"name": "EXTENDED TETHER",
		"desc": "+40% hack range and 25% faster breach speed.",
	},
	&"emp_echo": {
		"name": "EMP ECHO",
		"desc": "EMP Burst deals +5 bonus shock damage.",
	},
	&"kinetic_siphon": {
		"name": "KINETIC SIPHON",
		"desc": "Melee hits generate +35% more Capacitor Charge.",
	},
	&"phase_stabilizer": {
		"name": "PHASE STABILIZER",
		"desc": "Reduces Cyber Dash cooldown from 0.55s to 0.40s.",
	},
	&"hull_nanites": {
		"name": "HULL NANITES",
		"desc": "Passive slow charge regen +50%.",
	},
	&"thermal_optic": {
		"name": "THERMAL OPTIC",
		"desc": "Highlights hidden Ghost-Wire conduits.",
	},
	&"overclocked_hijack": {
		"name": "OVERCLOCKED HIJACK",
		"desc": "Hijacked bots last +5s longer.",
	},
}
