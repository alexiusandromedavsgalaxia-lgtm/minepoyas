extends CharacterBody3D

@export var speed := 5.0
@export var gravity := 18.0
@export var look_sensitivity := 0.004
var camera_pivot: Node3D
var move_vector := Vector2.ZERO
var look_touch := -1
var last_touch := Vector2.ZERO

func _ready() -> void:
    camera_pivot = $CameraPivot

func set_move_vector(value: Vector2) -> void:
    move_vector = value.limit_length()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().size.x * 0.42:
            look_touch = event.index
            last_touch = (event as InputEventScreenDrag).position
        elif not event.pressed and event.index == look_touch:
            look_touch = -1
    elif event is InputEventScreenDrag and event.index == look_touch:
        var drag_delta: Vector2 = (event as InputEventScreenDrag).position - last_touch
        rotate_y(-drag_delta.x * look_sensitivity)
        camera_pivot.rotate_x(-drag_delta.y * look_sensitivity)
        camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, -0.85, 0.55)
        last_touch = event.position

func _physics_process(delta: float) -> void:
    var input_vector := move_vector
    if input_vector.length() < 0.05:
        input_vector = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()
