extends RefCounted
## Versioned, local-only prototype progress. No network or paid services.
const SAVE_PATH := "user://metamorph_progress.cfg"
const SAVE_VERSION := 1

static func load_progress() -> Dictionary:
	var data := {"parasite": false, "checkpoint": 0, "boss_defeated": false, "parasite_xp": 0, "world_complete": false, "windup": false, "dollmaker_defeated": false, "ocean_checkpoint": 0, "skywhale_defeated": false, "leviathan": false, "spore": false, "spore_checkpoint": 0, "spore_queen_defeated": false, "gravity": false, "gravity_checkpoint": 0, "inverted_monarch_defeated": false, "ink": false, "library_checkpoint": 0, "unwritten_author_defeated": false, "library_secret_found": false, "chrono": false, "clockwork_checkpoint": 0, "last_clockkeeper_defeated": false, "mirror": false, "mirror_checkpoint": 0, "other_self_defeated": false}
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return data
	if int(config.get_value("save", "version", -1)) != SAVE_VERSION:
		return data
	data["parasite"] = bool(config.get_value("save", "parasite", false))
	data["checkpoint"] = clampi(int(config.get_value("save", "checkpoint", 0)), 0, 2)
	data["boss_defeated"] = bool(config.get_value("save", "boss_defeated", false))
	data["parasite_xp"] = clampi(int(config.get_value("save", "parasite_xp", 0)), 0, 9999)
	data["world_complete"] = bool(config.get_value("save", "world_complete", false))
	data["windup"] = bool(config.get_value("save", "windup", false))
	data["dollmaker_defeated"] = bool(config.get_value("save", "dollmaker_defeated", false))
	data["ocean_checkpoint"] = clampi(int(config.get_value("save", "ocean_checkpoint", 0)), 0, 2)
	data["skywhale_defeated"] = bool(config.get_value("save", "skywhale_defeated", false))
	data["leviathan"] = bool(config.get_value("save", "leviathan", false))
	data["spore"] = bool(config.get_value("save", "spore", false))
	data["spore_checkpoint"] = clampi(int(config.get_value("save", "spore_checkpoint", 0)),0,2)
	data["spore_queen_defeated"] = bool(config.get_value("save", "spore_queen_defeated", false))
	data["gravity"] = bool(config.get_value("save", "gravity", false))
	data["gravity_checkpoint"] = clampi(int(config.get_value("save", "gravity_checkpoint", 0)),0,2)
	data["inverted_monarch_defeated"] = bool(config.get_value("save", "inverted_monarch_defeated", false))
	data["ink"] = bool(config.get_value("save", "ink", false))
	data["library_checkpoint"] = clampi(int(config.get_value("save", "library_checkpoint", 0)),0,2)
	data["unwritten_author_defeated"] = bool(config.get_value("save", "unwritten_author_defeated", false))
	data["library_secret_found"] = bool(config.get_value("save", "library_secret_found", false))
	data["chrono"] = bool(config.get_value("save", "chrono", false))
	data["clockwork_checkpoint"] = clampi(int(config.get_value("save", "clockwork_checkpoint", 0)),0,2)
	data["last_clockkeeper_defeated"] = bool(config.get_value("save", "last_clockkeeper_defeated", false))
	data["mirror"] = bool(config.get_value("save", "mirror", false))
	data["mirror_checkpoint"] = clampi(int(config.get_value("save", "mirror_checkpoint", 0)),0,2)
	data["other_self_defeated"] = bool(config.get_value("save", "other_self_defeated", false))
	return data

static func save_progress(data: Dictionary) -> Error:
	var config := ConfigFile.new()
	config.set_value("save", "version", SAVE_VERSION)
	config.set_value("save", "parasite", bool(data.get("parasite", false)))
	config.set_value("save", "checkpoint", clampi(int(data.get("checkpoint", 0)), 0, 2))
	config.set_value("save", "boss_defeated", bool(data.get("boss_defeated", false)))
	config.set_value("save", "parasite_xp", clampi(int(data.get("parasite_xp", 0)), 0, 9999))
	config.set_value("save", "world_complete", bool(data.get("world_complete", false)))
	config.set_value("save", "windup", bool(data.get("windup", false)))
	config.set_value("save", "dollmaker_defeated", bool(data.get("dollmaker_defeated", false)))
	config.set_value("save", "ocean_checkpoint", clampi(int(data.get("ocean_checkpoint", 0)), 0, 2))
	config.set_value("save", "skywhale_defeated", bool(data.get("skywhale_defeated", false)))
	config.set_value("save", "leviathan", bool(data.get("leviathan", false)))
	config.set_value("save", "spore", bool(data.get("spore", false)))
	config.set_value("save", "spore_checkpoint", clampi(int(data.get("spore_checkpoint", 0)),0,2))
	config.set_value("save", "spore_queen_defeated", bool(data.get("spore_queen_defeated", false)))
	config.set_value("save", "gravity", bool(data.get("gravity", false)))
	config.set_value("save", "gravity_checkpoint", clampi(int(data.get("gravity_checkpoint", 0)),0,2))
	config.set_value("save", "inverted_monarch_defeated", bool(data.get("inverted_monarch_defeated", false)))
	config.set_value("save", "ink", bool(data.get("ink", false)))
	config.set_value("save", "library_checkpoint", clampi(int(data.get("library_checkpoint", 0)),0,2))
	config.set_value("save", "unwritten_author_defeated", bool(data.get("unwritten_author_defeated", false)))
	config.set_value("save", "library_secret_found", bool(data.get("library_secret_found", false)))
	config.set_value("save", "chrono", bool(data.get("chrono", false)))
	config.set_value("save", "clockwork_checkpoint", clampi(int(data.get("clockwork_checkpoint", 0)),0,2))
	config.set_value("save", "last_clockkeeper_defeated", bool(data.get("last_clockkeeper_defeated", false)))
	config.set_value("save", "mirror", bool(data.get("mirror", false)))
	config.set_value("save", "mirror_checkpoint", clampi(int(data.get("mirror_checkpoint", 0)),0,2))
	config.set_value("save", "other_self_defeated", bool(data.get("other_self_defeated", false)))
	return config.save(SAVE_PATH)
