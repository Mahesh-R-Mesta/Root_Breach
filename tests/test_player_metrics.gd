@tool
extends McpTestSuite
## Verifies the player's movement constants against the design targets
## (GAMEPLAY_SYSTEMS.md) by replaying the controller's integrator at 60 Hz.

const DT := 1.0 / 60.0


func suite_name() -> String:
	return "player_metrics"


## Mirrors Player._move(): velocity first, then position (semi-implicit Euler).
func _simulate_jump(release_after_ticks: int) -> Dictionary:
	var y := 0.0
	var vy := Player.JUMP_VELOCITY
	var peak := 0.0
	var ticks_to_apex := 0
	var tick := 0
	var released := false
	while tick < 600:
		tick += 1
		if release_after_ticks >= 0 and tick == release_after_ticks and not released:
			released = true
			if vy < 0.0:
				vy *= Player.JUMP_CUT
		var g := Player.FALL_GRAVITY if vy > 0.0 else Player.RISE_GRAVITY
		if release_after_ticks < 0 and absf(vy) < Player.APEX_THRESHOLD:
			g *= Player.APEX_HANG   # jump held: apex hang
		vy = minf(vy + g * DT, Player.MAX_FALL)
		y += vy * DT
		if -y > peak:
			peak = -y
			ticks_to_apex = tick
		if y >= 0.0:
			return {"peak": peak, "apex_time": ticks_to_apex * DT, "air_time": tick * DT}
	return {"peak": peak, "apex_time": ticks_to_apex * DT, "air_time": tick * DT}


func test_full_jump_height_near_target() -> void:
	var r := _simulate_jump(-1)
	# Held jump includes apex hang, so it rises slightly above the 56 px target.
	assert_true(r["peak"] > 50.0 and r["peak"] < 64.0, "full jump peak %.1f px outside 50-64" % r["peak"])
	# Critical-path ledges are 3 tiles (48 px): must be clearable with margin.
	assert_true(r["peak"] >= 48.0 + 4.0, "peak %.1f px leaves no margin over a 3-tile step" % r["peak"])


func test_time_to_apex() -> void:
	var r := _simulate_jump(-1)
	assert_true(absf(r["apex_time"] - Player.APEX_TIME) < 0.06, "apex time %.3f s vs %.2f target" % [r["apex_time"], Player.APEX_TIME])


func test_tap_hop_is_short() -> void:
	var full := _simulate_jump(-1)
	var tap := _simulate_jump(1)
	var ratio: float = tap["peak"] / full["peak"]
	assert_true(ratio > 0.10 and ratio < 0.35, "tap hop ratio %.2f outside 0.10-0.35" % ratio)


func test_safe_gap_matches_room_pits() -> void:
	var r := _simulate_jump(-1)
	var reach: float = float(r["air_time"]) * Player.RUN_SPEED
	var pit_px := 3.0 * 16.0
	assert_true(pit_px <= reach * 0.7, "3-tile pit (%.0f px) exceeds 70%% of reach %.0f px" % [pit_px, reach])


func test_fall_speed_cannot_tunnel() -> void:
	# Less than half a tile per physics tick.
	assert_true(Player.MAX_FALL * DT < 8.0, "terminal speed moves %.2f px/tick" % (Player.MAX_FALL * DT))


func test_grace_windows_in_ticks() -> void:
	assert_eq(Player.COYOTE_TICKS, 6)
	assert_eq(Player.BUFFER_TICKS, 7)
	assert_true(Player.COYOTE_TICKS * DT >= 0.09 and Player.COYOTE_TICKS * DT <= 0.11)
