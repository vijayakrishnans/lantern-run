## One run: the ground, the gaps, the spikes, the fireflies and the runner
## with its lantern. Generated ahead of the camera and freed behind it.
extends Node2D

signal died(reason: String)
signal collected

const TILE := 18
const GROUND_Y := 288.0
const GRAVITY := 980.0
const JUMP_V := -340.0
const JUMP_CUT := -120.0
const START_SPEED := 130.0
const MAX_SPEED := 280.0
const COYOTE := 0.08
const BUFFER := 0.12
const OIL_MAX := 100.0
const OIL_PER_FIREFLY := 25.0
const ART := "res://assets/kenney/pixel-platformer/"

## When true the world plays itself (the title screen and the smoke test),
## and the lantern never runs dry.
var autopilot := false
var speed := START_SPEED
var oil := OIL_MAX
var distance := 0.0
var fireflies := 0
var alive := true

var runner: CharacterBody2D
var sprite: AnimatedSprite2D
var lantern: PointLight2D
var camera: Camera2D
var rng := RandomNumberGenerator.new()
var _gen_x := 0.0
var _start_x := 60.0
var _hazards: Array[Vector3] = [] # x0, x1, kind (0 gap, 1 spike)
var _since_floor := 0.0
var _buffered := 0.0
var _holding := false
var _light_tex: Texture2D
var _sfx := {}


func _ready() -> void:
	rng.randomize()
	_light_tex = _radial_texture(256, Color(1, 1, 1, 1))
	var dark := CanvasModulate.new()
	dark.color = Color(0.09, 0.1, 0.2)
	add_child(dark)
	_build_sky()
	_build_runner()
	camera = Camera2D.new()
	add_child(camera)
	camera.make_current()
	_sfx["jump"] = _player("res://assets/kenney/digital-audio/phaseJump1.mp3", -8.0)
	_sfx["pick"] = _player("res://assets/kenney/digital-audio/powerUp2.mp3", -6.0)
	_sfx["die"] = _player("res://assets/kenney/digital-audio/lowDown.mp3", -4.0)
	_ground(-200.0, 900.0, false)
	_gen_x = 700.0
	_generate()
	_follow()


func score() -> int:
	return metres() + fireflies * 10


func metres() -> int:
	return int(distance / TILE)


func difficulty() -> float:
	return clampf(distance / 3600.0, 0.0, 1.0)


func _physics_process(delta: float) -> void:
	if not alive:
		return
	speed = lerpf(START_SPEED, MAX_SPEED, difficulty())
	var pressed := false
	var held := false
	if autopilot:
		pressed = _autopilot_wants_jump()
		held = pressed or (_holding and runner.velocity.y < 0.0)
	else:
		pressed = Input.is_action_just_pressed("jump")
		held = Input.is_action_pressed("jump")
	if pressed:
		_buffered = BUFFER
	_buffered = maxf(_buffered - delta, 0.0)
	if runner.is_on_floor():
		_since_floor = 0.0
	else:
		_since_floor += delta
		runner.velocity.y += GRAVITY * delta
	if _buffered > 0.0 and _since_floor <= COYOTE:
		runner.velocity.y = JUMP_V
		_buffered = 0.0
		_since_floor = COYOTE + 1.0
		_holding = true
		_play("jump")
	if not held and runner.velocity.y < JUMP_CUT:
		runner.velocity.y = JUMP_CUT
	if runner.velocity.y >= 0.0:
		_holding = false
	runner.velocity.x = speed
	runner.move_and_slide()
	distance = maxf(distance, runner.position.x - _start_x)
	sprite.play("run" if runner.is_on_floor() else "jump")

	if not autopilot:
		oil -= (6.0 + 3.0 * difficulty()) * delta
	lantern.texture_scale = lerpf(0.4, 1.4, clampf(oil / OIL_MAX, 0.0, 1.0))
	lantern.energy = 0.95 + 0.06 * sin(Time.get_ticks_msec() / 90.0)

	if runner.position.y > GROUND_Y + 140.0:
		_die("fell")
	elif oil <= 0.0:
		oil = 0.0
		_die("dark")
	_follow()
	_generate()
	_cleanup()


func _follow() -> void:
	camera.position = Vector2(runner.position.x + 150.0, 180.0)


func _die(reason: String) -> void:
	if not alive:
		return
	alive = false
	sprite.stop()
	_play("die")
	died.emit(reason)


# --- generation -------------------------------------------------------------

func _generate() -> void:
	while _gen_x < camera.position.x + 700.0:
		var d := difficulty()
		var run_tiles := rng.randi_range(int(lerpf(8, 5, d)), int(lerpf(16, 10, d)))
		var w := run_tiles * TILE
		_ground(_gen_x, w, true)
		if run_tiles >= 6 and rng.randf() < 0.35 + 0.35 * d:
			var t := rng.randi_range(3, run_tiles - 3)
			_spike(_gen_x + t * TILE)
		if rng.randf() < 0.6:
			var n := rng.randi_range(1, 3)
			var fx := _gen_x + rng.randi_range(2, maxi(2, run_tiles - n - 1)) * TILE
			var high := rng.randf() < 0.5
			for i in n:
				_firefly(Vector2(fx + i * 22.0, GROUND_Y - (62.0 if high else 26.0)))
		_gen_x += w
		var gap_tiles := rng.randi_range(2, 2 + int(round(2.0 * d)))
		var gw := gap_tiles * TILE
		_hazards.append(Vector3(_gen_x, _gen_x + gw, 0))
		if rng.randf() < 0.4:
			_firefly(Vector2(_gen_x + gw * 0.5, GROUND_Y - 70.0))
		_gen_x += gw


func _ground(x: float, w: float, decorate: bool) -> void:
	var body := StaticBody2D.new()
	body.position = Vector2(x, GROUND_Y)
	body.add_to_group("chunk")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(w, 220.0)
	shape.shape = rect
	shape.position = Vector2(w * 0.5, 110.0)
	body.add_child(shape)
	body.add_child(_strip("tile_0002.png", w, TILE, Vector2.ZERO))
	body.add_child(_strip("tile_0122.png", w, TILE * 5, Vector2(0, TILE)))
	if decorate:
		var plants := ["tile_0124.png", "tile_0125.png", "tile_0126.png"]
		for i in rng.randi_range(0, 2):
			var p := Sprite2D.new()
			p.texture = load(ART + plants[rng.randi() % plants.size()])
			p.centered = false
			p.position = Vector2(rng.randi_range(1, maxi(1, int(w / TILE) - 2)) * TILE, -TILE)
			p.modulate = Color(1, 1, 1, 0.9)
			body.add_child(p)
	add_child(body)


func _strip(file: String, w: float, h: float, at: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(ART + file)
	s.centered = false
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.region_enabled = true
	s.region_rect = Rect2(0, 0, w, h)
	s.position = at
	return s


func _spike(x: float) -> void:
	var area := Area2D.new()
	area.position = Vector2(x, GROUND_Y - TILE)
	area.add_to_group("chunk")
	var s := Sprite2D.new()
	s.texture = load(ART + "tile_0068.png")
	s.centered = false
	area.add_child(s)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(12, 7)
	shape.shape = rect
	shape.position = Vector2(9, 14)
	area.add_child(shape)
	area.body_entered.connect(func(_b: Node) -> void: _die("spikes"))
	add_child(area)
	_hazards.append(Vector3(x, x + TILE, 1))


func _firefly(at: Vector2) -> void:
	var area := Area2D.new()
	area.position = at
	area.add_to_group("chunk")
	var frames := SpriteFrames.new()
	frames.add_animation("spin")
	frames.set_animation_speed("spin", 6.0)
	frames.add_frame("spin", load(ART + "tile_0151.png"))
	frames.add_frame("spin", load(ART + "tile_0152.png"))
	var s := AnimatedSprite2D.new()
	s.sprite_frames = frames
	s.scale = Vector2(0.7, 0.7)
	s.play("spin")
	area.add_child(s)
	var glow := PointLight2D.new()
	glow.texture = _light_tex
	glow.texture_scale = 0.28
	glow.color = Color(1.0, 0.9, 0.35)
	glow.energy = 0.9
	area.add_child(glow)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 8.0
	shape.shape = circle
	area.add_child(shape)
	var tw := area.create_tween().set_loops()
	tw.tween_property(s, "position:y", -3.0, 0.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(s, "position:y", 3.0, 0.6).set_trans(Tween.TRANS_SINE)
	area.body_entered.connect(func(_b: Node) -> void:
		if not alive:
			return
		fireflies += 1
		oil = minf(oil + OIL_PER_FIREFLY, OIL_MAX)
		_play("pick")
		collected.emit()
		area.queue_free())
	add_child(area)


func _cleanup() -> void:
	var edge := camera.position.x - 520.0
	for n in get_tree().get_nodes_in_group("chunk"):
		if n is Node2D and n.position.x + 400.0 < edge:
			n.queue_free()
	while not _hazards.is_empty() and _hazards[0].y < runner.position.x - 40.0:
		_hazards.pop_front()


# --- the runner -------------------------------------------------------------

func _build_runner() -> void:
	runner = CharacterBody2D.new()
	runner.position = Vector2(_start_x, GROUND_Y - 12.0)
	var frames := SpriteFrames.new()
	frames.add_animation("run")
	frames.set_animation_speed("run", 9.0)
	frames.add_frame("run", load(ART + "runner_0.png"))
	frames.add_frame("run", load(ART + "runner_1.png"))
	frames.add_animation("jump")
	frames.add_frame("jump", load(ART + "runner_1.png"))
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.position = Vector2(0, 0)
	runner.add_child(sprite)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(14, 20)
	shape.shape = rect
	shape.position = Vector2(0, 2)
	runner.add_child(shape)
	lantern = PointLight2D.new()
	lantern.texture = _light_tex
	lantern.color = Color(1.0, 0.82, 0.5)
	lantern.position = Vector2(10, -2)
	runner.add_child(lantern)
	add_child(runner)


func _autopilot_wants_jump() -> bool:
	if not runner.is_on_floor():
		return false
	var lead := 14.0 + speed * 0.12
	for h in _hazards:
		var ahead: float = h.x - (runner.position.x + 7.0)
		if ahead < -2.0:
			continue
		var reach := lead if h.z == 0 else lead + 10.0
		return ahead <= reach
	return false


# --- sky and helpers --------------------------------------------------------

func _build_sky() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -10
	var sky := TextureRect.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(0.02, 0.03, 0.09))
	grad.set_color(1, Color(0.1, 0.09, 0.22))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	tex.width = 8
	tex.height = 128
	sky.texture = tex
	sky.stretch_mode = TextureRect.STRETCH_SCALE
	sky.size = Vector2(640, 360)
	layer.add_child(sky)
	var stars := Node2D.new()
	for i in 60:
		var p := Polygon2D.new()
		var r := rng.randf_range(0.5, 1.2)
		p.polygon = PackedVector2Array([Vector2(-r, 0), Vector2(0, -r), Vector2(r, 0), Vector2(0, r)])
		p.color = Color(1, 1, 0.9, rng.randf_range(0.3, 0.9))
		p.position = Vector2(rng.randf_range(0, 640), rng.randf_range(0, 220))
		stars.add_child(p)
	layer.add_child(stars)
	var moon := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 24:
		pts.append(Vector2.from_angle(TAU * i / 24.0) * 16.0)
	moon.polygon = pts
	moon.color = Color(0.95, 0.93, 0.8, 0.85)
	moon.position = Vector2(540, 64)
	layer.add_child(moon)
	add_child(layer)


func _radial_texture(size: int, c: Color) -> Texture2D:
	# Built pixel by pixel: a soft disc that fades to black at its rim.
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var half := size * 0.5
	for y in size:
		for x in size:
			var d := Vector2(x + 0.5 - half, y + 0.5 - half).length() / half
			var k := clampf(1.0 - d, 0.0, 1.0)
			k = k * k * (3.0 - 2.0 * k)
			img.set_pixel(x, y, Color(c.r * k, c.g * k, c.b * k, 1.0))
	return ImageTexture.create_from_image(img)


func _player(path: String, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = load(path)
	p.volume_db = db
	add_child(p)
	return p


func _play(name: String) -> void:
	if autopilot:
		return
	var p: AudioStreamPlayer = _sfx.get(name)
	if p:
		p.play()
