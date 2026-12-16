extends Node
## Atomic JSON saves under user:// (res:// is read-only in exports).
## Write order: temp file -> keep previous as .bak -> rename temp into place.

const SAVE_DIR := "user://saves"


func slot_path(slot: int) -> String:
	return "%s/slot_%d.json" % [SAVE_DIR, slot]


func has_save(slot: int = 1) -> bool:
	return FileAccess.file_exists(slot_path(slot)) or FileAccess.file_exists(slot_path(slot) + ".bak")


func save_game(slot: int = 1) -> bool:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var final_path := slot_path(slot)
	var tmp_path := final_path + ".tmp"
	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		push_error("SaveManager: cannot write %s (%s)" % [tmp_path, error_string(FileAccess.get_open_error())])
		return false
	f.store_string(JSON.stringify(GameState.to_dict()))
	f.flush()
	f.close()
	if FileAccess.file_exists(final_path):
		DirAccess.rename_absolute(final_path, final_path + ".bak")
	var err := DirAccess.rename_absolute(tmp_path, final_path)
	if err != OK:
		push_error("SaveManager: rename failed (%s)" % error_string(err))
		return false
	return true


func load_game(slot: int = 1) -> bool:
	var base := slot_path(slot)
	for candidate in [base, base + ".bak"]:
		if not FileAccess.file_exists(candidate):
			continue
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(candidate))
		if parsed is Dictionary and GameState.from_dict(parsed):
			return true
		push_warning("SaveManager: %s unreadable, trying fallback" % candidate)
	return false


func delete_save(slot: int = 1) -> void:
	var base := slot_path(slot)
	for p in [base, base + ".bak", base + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
