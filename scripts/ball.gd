extends RigidBody2D

# Start offsets skip leading silence in each GarageBand recording (~3ms before transient)
const PING_SOUNDS = [
	{"stream": preload("res://Assets/Sound/A.ogg"), "offset": 0.090},
	{"stream": preload("res://Assets/Sound/D.ogg"), "offset": 0.027},
	{"stream": preload("res://Assets/Sound/F.ogg"), "offset": 0.042},
]

const AUDIO_POOL_SIZE: int = 4
const PING_VOLUME_DB: float = -8.0
const SAME_PIN_COOLDOWN_MS: int = 80
const MIN_PING_INTERVAL_MS: int = 18

var _audio_players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _last_pin_id: int = 0
var _last_ping_ms: int = -1000
var _stall_time: float = 0.0

func _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 16
	can_sleep = false
	for i in AUDIO_POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.volume_db = PING_VOLUME_DB
		add_child(player)
		_audio_players.append(player)

func _physics_process(delta: float) -> void:
	if position.y >= 800.0:
		can_sleep = true
		set_physics_process(false)
		return
	if position.y > 0.0 and position.y < 770.0 and linear_velocity.length_squared() < 25.0:
		_stall_time += delta
		if _stall_time > 0.2:
			_stall_time = 0.0
			var dir: float = -1.0 if randf() < 0.5 else 1.0
			apply_central_impulse(Vector2(dir * 18.0, 0.0))
	else:
		_stall_time = 0.0

func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("pin"):
		return
	var now_ms: int = Time.get_ticks_msec()
	var body_id: int = body.get_instance_id()
	if body_id == _last_pin_id and (now_ms - _last_ping_ms) < SAME_PIN_COOLDOWN_MS:
		return
	if (now_ms - _last_ping_ms) < MIN_PING_INTERVAL_MS:
		return
	_last_pin_id = body_id
	_last_ping_ms = now_ms
	_play_random_ping()

func _play_random_ping() -> void:
	var entry: Dictionary = PING_SOUNDS.pick_random()
	var player: AudioStreamPlayer = _audio_players[_next_player]
	_next_player = (_next_player + 1) % AUDIO_POOL_SIZE
	player.stream = entry["stream"]
	player.play(entry["offset"])
