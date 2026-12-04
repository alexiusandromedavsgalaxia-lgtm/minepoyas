extends Node
## Shared navigation helpers for autonomous residents.
signal route_requested(actor: Node, destination: Vector3)
signal route_failed(actor: Node)

var path_cache: Dictionary = {}

func request_path(actor: Node3D, destination: Vector3, navigation_map: RID = RID()) -> PackedVector3Array:
    var map := navigation_map
    if not map.is_valid():
        map = get_world_3d().navigation_map if get_tree().current_scene != null and get_tree().current_scene is Node3D else RID()
    if not map.is_valid():
        route_failed.emit(actor)
        return PackedVector3Array()
    var path := NavigationServer3D.map_get_path(map, actor.global_position, destination, true)
    if path.is_empty():
        route_failed.emit(actor)
    else:
        route_requested.emit(actor, destination)
    return path

func next_waypoint(path: PackedVector3Array, current_position: Vector3, reach_distance: float = 0.8) -> Vector3:
    for point in path:
        if current_position.distance_to(point) > reach_distance:
            return point
    return current_position

func choose_daily_destination(resident: Node, home: Vector3, workplace: Vector3, shop: Vector3, hour: int) -> Vector3:
    if hour >= 8 and hour < 17:
        return workplace
    if hour >= 17 and hour < 19:
        return shop
    return home

func clear_actor_cache(actor_id: int) -> void:
    path_cache.erase(actor_id)
