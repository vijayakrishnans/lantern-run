## The player's best score, kept on their own machine.
class_name Save
extends RefCounted

const PATH := "user://save.cfg"


static func load_best() -> int:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return 0
	return int(cfg.get_value("score", "best", 0))


static func store_best(best: int) -> void:
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	cfg.set_value("score", "best", best)
	cfg.save(PATH)
