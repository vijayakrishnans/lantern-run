## Screens and flow: title, run, game over, credits. The world behind the
## title plays itself; Play starts a real run.
extends Node

const World := preload("res://scripts/world.gd")
const FONT_PATH := "res://assets/kenney/fonts/kenpixel_mini_square.ttf"
const TITLE_FONT_PATH := "res://assets/kenney/fonts/kenvector_future.ttf"
const KENNEY_URL := "https://kenney.nl"
const WARM := Color(1.0, 0.84, 0.45)
const SOFT := Color(0.86, 0.88, 1.0)

var version := "0.0.0"
var best := 0
var world: Node2D
var ui: CanvasLayer
var screen: Control
var hud_distance: Label
var hud_fireflies: Label
var hud_oil: ProgressBar
var theme_ui: Theme
var title_font: Font
var click: AudioStreamPlayer
var _over_at := 0
var _smoke := false
var _shot := ""


func _ready() -> void:
	var raw := FileAccess.get_file_as_string("res://version.txt").strip_edges()
	version = raw if raw != "" else "0.0.0"
	DisplayServer.window_set_title("Lantern Run v%s" % version)
	_setup_input()
	best = Save.load_best()
	_build_theme()
	ui = CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	click = AudioStreamPlayer.new()
	click.stream = load("res://assets/kenney/interface-sounds/switch_005.ogg")
	click.volume_db = -6.0
	add_child(click)
	var args := OS.get_cmdline_user_args() + OS.get_cmdline_args()
	_smoke = args.has("--smoke")
	var shot_at := args.find("--shot")
	if shot_at >= 0 and shot_at + 1 < args.size():
		_shot = args[shot_at + 1]
	show_title()
	if _smoke:
		_run_smoke()
	elif _shot != "":
		_take_shot()


func _setup_input() -> void:
	if not InputMap.has_action("jump"):
		InputMap.add_action("jump")
	for key in [KEY_SPACE, KEY_UP, KEY_W]:
		var e := InputEventKey.new()
		e.physical_keycode = key
		InputMap.action_add_event("jump", e)
	var m := InputEventMouseButton.new()
	m.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("jump", m)
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_A
	InputMap.action_add_event("jump", pad)


func _build_theme() -> void:
	theme_ui = Theme.new()
	theme_ui.default_font = load(FONT_PATH)
	theme_ui.default_font_size = 16
	title_font = load(TITLE_FONT_PATH)
	theme_ui.set_color("font_color", "Label", SOFT)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.12, 0.12, 0.25, 0.9)
	normal.border_color = WARM
	normal.set_border_width_all(1)
	normal.set_content_margin_all(6)
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	var hover := normal.duplicate()
	hover.bg_color = Color(0.3, 0.24, 0.1, 0.95)
	theme_ui.set_stylebox("normal", "Button", normal)
	theme_ui.set_stylebox("hover", "Button", hover)
	theme_ui.set_stylebox("focus", "Button", hover)
	theme_ui.set_stylebox("pressed", "Button", hover)
	theme_ui.set_color("font_color", "Button", SOFT)
	theme_ui.set_color("font_hover_color", "Button", WARM)
	theme_ui.set_color("font_focus_color", "Button", WARM)


# --- screens ----------------------------------------------------------------

func show_title() -> void:
	_new_world(true)
	var box := _screen()
	box.add_child(_title("LANTERN RUN", 40))
	box.add_child(_label("Keep the light. Keep running.", 16, WARM))
	box.add_child(_gap(10))
	var play := _button("Play", start_run)
	box.add_child(play)
	box.add_child(_button("Credits", show_credits))
	if not OS.has_feature("web"):
		box.add_child(_button("Quit", func() -> void: get_tree().quit()))
	box.add_child(_gap(10))
	box.add_child(_label("Space, click or tap to jump. Hold to jump higher.", 12, SOFT))
	box.add_child(_label("Collect fireflies to keep your lantern lit.", 12, SOFT))
	_corner_label("v%s" % version, true).name = "Version"
	if best > 0:
		_corner_label("Best: %d" % best, false)
	play.grab_focus.call_deferred()


func start_run() -> void:
	_new_world(false)
	var root := _screen(false)
	var top := HBoxContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE, Control.PRESET_MODE_MINSIZE, 10)
	top.add_theme_constant_override("separation", 16)
	root.add_child(top)
	hud_distance = _label("0 m", 16, SOFT)
	top.add_child(hud_distance)
	hud_fireflies = _label("x 0", 16, WARM)
	top.add_child(hud_fireflies)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	top.add_child(_label("LANTERN", 12, WARM))
	hud_oil = ProgressBar.new()
	hud_oil.custom_minimum_size = Vector2(120, 10)
	hud_oil.show_percentage = false
	hud_oil.max_value = World.OIL_MAX
	var fill := StyleBoxFlat.new()
	fill.bg_color = WARM
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.1, 0.1, 0.2, 0.9)
	bg.border_color = WARM
	bg.set_border_width_all(1)
	hud_oil.add_theme_stylebox_override("fill", fill)
	hud_oil.add_theme_stylebox_override("background", bg)
	top.add_child(hud_oil)


func show_game_over(reason: String) -> void:
	var score: int = world.score()
	var is_best := score > best
	if is_best:
		best = score
		Save.store_best(best)
	_over_at = Time.get_ticks_msec()
	var box := _screen()
	var why := {
		"dark": "Your lantern went out.",
		"fell": "You fell into the dark.",
		"spikes": "Ouch, spikes!",
	}
	box.add_child(_title("GAME OVER", 32))
	box.add_child(_label(why.get(reason, "The run is over."), 16, WARM))
	box.add_child(_gap(6))
	box.add_child(_label("%d m  +  %d fireflies  =  %d" % [world.metres(), world.fireflies, score], 16, SOFT))
	box.add_child(_label("NEW BEST!" if is_best else "Best: %d" % best, 16, WARM if is_best else SOFT))
	box.add_child(_gap(8))
	var again := _button("Run again", start_run)
	box.add_child(again)
	box.add_child(_button("Title", show_title))
	again.grab_focus.call_deferred()


func show_credits() -> void:
	var box := _screen()
	box.add_child(_title("CREDITS", 32))
	box.add_child(_gap(4))
	box.add_child(_label("Art, sound and fonts by", 14, SOFT))
	box.add_child(_title("KENNEY", 28, WARM))
	box.add_child(_label("kenney.nl", 16, WARM))
	box.add_child(_label("Pixel Platformer  ·  Kenney Fonts  ·  Interface Sounds  ·  Digital SFX", 12, SOFT))
	box.add_child(_label("Thank you, Kenney, for the free CC0 assets that made this game possible!", 12, SOFT))
	box.add_child(_gap(6))
	box.add_child(_label("Made with the Godot Engine  ·  godotengine.org", 12, SOFT))
	box.add_child(_label("Lantern Run v%s" % version, 12, SOFT))
	box.add_child(_gap(6))
	box.add_child(_button("Visit kenney.nl", func() -> void: OS.shell_open(KENNEY_URL)))
	var back := _button("Back", show_title)
	box.add_child(back)
	back.grab_focus.call_deferred()


func _process(_delta: float) -> void:
	if world == null:
		return
	if hud_distance and is_instance_valid(hud_distance) and world.alive:
		hud_distance.text = "%d m" % world.metres()
		hud_fireflies.text = "x %d" % world.fireflies
		hud_oil.value = world.oil
	if Input.is_action_just_pressed("ui_cancel") and not world.autopilot:
		show_title()


# --- plumbing ---------------------------------------------------------------

func _new_world(auto: bool) -> void:
	if world:
		world.queue_free()
	world = World.new()
	world.autopilot = auto
	world.died.connect(_on_died)
	add_child(world)
	move_child(world, 0)


func _on_died(reason: String) -> void:
	if world.autopilot:
		show_title.call_deferred()
	else:
		show_game_over.call_deferred(reason)


func _screen(centered := true) -> Control:
	if screen:
		screen.queue_free()
	hud_distance = null
	screen = Control.new()
	screen.theme = theme_ui
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(screen)
	if not centered:
		return screen
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(center)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 4)
	center.add_child(box)
	return box


func _title(text: String, size: int, color := Color(1, 0.93, 0.7)) -> Label:
	var l := _label(text, size, color)
	l.add_theme_font_override("font", title_font)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


func _button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(160, 0)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func() -> void:
		click.play()
		action.call())
	return b


func _gap(h: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c


func _corner_label(text: String, right: bool) -> Label:
	var l := _label(text, 12, SOFT)
	l.set_anchors_and_offsets_preset(
		Control.PRESET_BOTTOM_RIGHT if right else Control.PRESET_BOTTOM_LEFT,
		Control.PRESET_MODE_MINSIZE, 8)
	screen.add_child(l)
	return l


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump") and world and not world.alive \
			and Time.get_ticks_msec() - _over_at > 600 and screen \
			and get_viewport().gui_get_focus_owner() == null:
		start_run()


# --- checks -----------------------------------------------------------------

## `--smoke`: walk every screen and let the autopilot run, then print
## SMOKE OK and exit 0, or SMOKE FAIL and exit 1.
func _run_smoke() -> void:
	var fails: Array[String] = []
	var tree := get_tree()
	var version_label := screen.find_child("Version", true, false) as Label
	if version_label == null or version_label.text != "v%s" % version:
		fails.append("title has no version label")
	show_credits()
	await tree.process_frame
	var text := _all_text(screen)
	if not ("KENNEY" in text and "kenney.nl" in text):
		fails.append("credits do not name Kenney")
	start_run()
	world.autopilot = true
	await tree.create_timer(4.0).timeout
	var ran := int(world.distance)
	if ran <= 100:
		fails.append("the run did not move (%d px)" % ran)
	show_title()
	await tree.process_frame
	if fails.is_empty():
		print("SMOKE OK v%s distance=%d" % [version, ran])
		tree.quit(0)
	else:
		printerr("SMOKE FAIL: " + "; ".join(fails))
		tree.quit(1)


func _all_text(n: Node) -> String:
	var s := ""
	if n is Label:
		s += (n as Label).text + "\n"
	for c in n.get_children():
		s += _all_text(c)
	return s


## `--shot <path> [--screen run|credits]`: save a screenshot after it settles.
func _take_shot() -> void:
	var args := OS.get_cmdline_user_args()
	var which := args.find("--screen")
	if which >= 0 and which + 1 < args.size():
		match args[which + 1]:
			"credits":
				show_credits()
			"run":
				start_run()
				world.autopilot = true
	await get_tree().create_timer(2.5).timeout
	get_viewport().get_texture().get_image().save_png(_shot)
	print("SHOT ", _shot)
	get_tree().quit(0)
