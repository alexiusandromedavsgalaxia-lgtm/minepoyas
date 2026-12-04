extends CharacterBody3D
class_name ResidentActor

@export var walk_speed := 1.8
@export var gravity := 18.0
var resident_id := -1
var resident_name := "Habitante"
var resident_activity := "home"
var destination := Vector3.ZERO
var wander_center := Vector3.ZERO
var wander_radius := 18.0
var wait_time := 0.0
var name_tag: Label3D
var waypoints := PackedVector3Array()
var waypoint_index := 0

func _ready() -> void:
    name_tag = $NameTag
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.32
    capsule.height = 1.65
    $Body.mesh = capsule
    _apply_color()
    _choose_destination()

func setup(data: Dictionary) -> void:
    resident_id = int(data.get("id", -1))
    resident_name = str(data.get("name", "Habitante"))
    resident_activity = str(data.get("activity", "home"))
    name = "Resident_%s" % resident_id
    if name_tag:
        name_tag.text = resident_name

func set_wander_center(value: Vector3) -> void:
    wander_center = value
    _choose_destination()

func set_activity(value: String) -> void:
    resident_activity = value
    if name_tag:
        name_tag.text = "%s · %s" % [resident_name, _activity_label()]
    _apply_color()
    _choose_destination()

func _activity_label() -> String:
    match resident_activity:
        "school":
            return "Colegio"
        "working":
            return "Trabajando"
        "eating":
            return "Comiendo"
        "resting":
            return "Descansando"
        "leisure":
            return "Tiempo libre"
        _:
            return "En casa"

func _apply_color() -> void:
    var material := StandardMaterial3D.new()
    if resident_activity == "school":
        material.albedo_color = Color(0.35, 0.48, 0.78)
    else:
        material.albedo_color = Color(0.72, 0.48, 0.32)
    $Body.material_override = material

func _choose_destination() -> void:
    var target_center := wander_center
    var radius := wander_radius
    if resident_activity == "working" and BuildingServices.buildings.has("town_factory"):
        target_center = BuildingServices.buildings["town_factory"].position
        radius = 3.0
    elif resident_activity == "school" and BuildingServices.buildings.has("town_school"):
        target_center = BuildingServices.buildings["town_school"].position
        radius = 3.0
    elif resident_activity == "eating" and BuildingServices.buildings.has("market_grocery"):
        target_center = BuildingServices.buildings["market_grocery"].position
        radius = 2.5
    elif resident_activity == "leisure" and BuildingServices.buildings.has("town_park"):
        target_center = BuildingServices.buildings["town_park"].position
        radius = 5.0
    destination = target_center + Vector3(randf_range(-radius, radius), 0.0, randf_range(-radius, radius))
    if is_instance_valid(NavigationService):
        waypoints = NavigationService.find_path_grid(global_position, destination)
        waypoint_index = 0
    wait_time = randf_range(0.5, 2.5)

func _physics_process(delta: float) -> void:
    if wait_time > 0.0:
        wait_time -= delta
    while waypoint_index < waypoints.size() and Vector2(global_position.x, global_position.z).distance_to(Vector2(waypoints[waypoint_index].x, waypoints[waypoint_index].z)) < 0.9:
        waypoint_index += 1
    var target := waypoints[waypoint_index] if waypoint_index < waypoints.size() else destination
    var offset := target - global_position
    offset.y = 0.0
    if offset.length() < 0.9:
        if wait_time <= 0.0:
            _choose_destination()
        velocity.x = move_toward(velocity.x, 0.0, walk_speed * delta * 3.0)
        velocity.z = move_toward(velocity.z, 0.0, walk_speed * delta * 3.0)
    else:
        var direction := offset.normalized()
        velocity.x = direction.x * walk_speed
        velocity.z = direction.z * walk_speed
        look_at(global_position + direction, Vector3.UP)
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()
