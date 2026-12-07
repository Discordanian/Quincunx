extends Node2D

var pin_scene = preload("res://scenes/pin.tscn")
var ball_scene = preload("res://scenes/ball.tscn")
var seperator_scene = preload("res://scenes/seperator.tscn")

@export var num_of_pins_per_row: int = 11
@export var num_of_pin_rows: int = 20
@export var distance_between_rows: int = 31
@export var seconds_per_ball: float = 1.4
var total_delta: float = 0.0
@export var buckets: int = 11

@export var ball_count: int = 140

const game_width: int = 720
const game_height: int = 1280

const midpoint: float = game_width / 2.0


func make_buckets() -> void:
    var seperator_y: float = float(game_height) * 0.6
    var bucket_width: float = float(game_width) / float(buckets)
    for bucket in (buckets - 1):
        var seperator = seperator_scene.instantiate()
        seperator.position = Vector2(float(bucket + 1) * bucket_width, seperator_y)
        add_child(seperator)


func create_pin_board() -> void:
    print("create_pin_board(", game_width, ")")
    # Align horizontal pin pitch directly with bucket width so columns match dividers 1-to-1
    var distance_between_pins: float = float(game_width) / float(buckets)
    print("Distance between pins: ", distance_between_pins)
    var pinx_offset: float = 0.0
    var max_steps: int = buckets + 1
    for row in num_of_pin_rows:
        if row % 2 == 0:
            pinx_offset = midpoint
        else:
            pinx_offset = midpoint + distance_between_pins / 2.0

        var piny: int = distance_between_rows * (4 + row)
        if pinx_offset >= -1.0 and pinx_offset <= float(game_width) + 1.0:
            var midpin = pin_scene.instantiate()
            midpin.position = Vector2(pinx_offset, piny)
            add_child(midpin)

        # Start in the middle and work out symmetrically within the board bounds
        for x in max_steps:
            var x_delta: float = float(x + 1) * distance_between_pins
            var pin_pos_x: float = pinx_offset + x_delta
            var pin_neg_x: float = pinx_offset - x_delta
            if pin_pos_x <= float(game_width) + 1.0:
                var pinA = pin_scene.instantiate()
                pinA.position = Vector2(pin_pos_x, piny)
                add_child(pinA)
            if pin_neg_x >= -1.0:
                var pinB = pin_scene.instantiate()
                pinB.position = Vector2(pin_neg_x, piny)
                add_child(pinB)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    # Seed random numbers
    randomize()
    $CountDown.text = str(ball_count)
    add_camera()

    print("_ready create pin board")
    create_pin_board()

    print("_ready make buckets")
    make_buckets()
    if ball_count > 0:
        ball_count -= 1
        $CountDown.text = str(ball_count)
        drop_ball(0.0)

func drop_ball(_delta: float = 0.0) -> void:
    var ball = ball_scene.instantiate()
    var bally: int = -50

    var dir: float = -1.0 if randf() < 0.5 else 1.0
    var fuzz: float = dir * randf_range(0.08, 1.0)
    ball.position = Vector2(midpoint + fuzz, bally)
    ball.angular_velocity = randf_range(-1.5, 1.5)
    add_child(ball)

func add_camera() -> void:
    var cam = Camera2D.new()
    # cam.current = true
    cam.position = Vector2(360, 640) # Center of 720x1280
    add_child(cam)

    var screen_size = get_viewport().size
    cam.zoom = Vector2(game_width, game_height) / Vector2(screen_size)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
    if ball_count > 0:
        total_delta += delta
        if total_delta > seconds_per_ball:
            total_delta = 0.0
            ball_count -= 1
            $CountDown.text = str(ball_count)
            drop_ball(delta)
