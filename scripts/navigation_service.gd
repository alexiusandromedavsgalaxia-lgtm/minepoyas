extends Node
## A* resident routing over a shared town grid, with optional baked navigation-map support.
signal route_requested(actor: Node, destination: Vector3)
signal route_failed(actor: Node)

const CELL_SIZE := 2.0
const GRID_RADIUS := 64
var path_cache: Dictionary = {}

func find_path_grid(start: Vector3, destination: Vector3) -> PackedVector3Array:
    var grid := AStarGrid2D.new()
    grid.region = Rect2i(-GRID_RADIUS, -GRID_RADIUS, GRID_RADIUS * 2 + 1, GRID_RADIUS * 2 + 1)
    grid.cell_size = Vector2(CELL_SIZE, CELL_SIZE)
    grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_AT_LEAST_ONE_WALKABLE
    grid.update()
    var start_id := Vector2i(roundi(start.x / CELL_SIZE), roundi(start.z / CELL_SIZE))
    var end_id := Vector2i(roundi(destination.x / CELL_SIZE), roundi(destination.z / CELL_SIZE))
    start_id.x = clampi(start_id.x, -GRID_RADIUS, GRID_RADIUS)
    start_id.y = clampi(start_id.y, -GRID_RADIUS, GRID_RADIUS)
    end_id.x = clampi(end_id.x, -GRID_RADIUS, GRID_RADIUS)
    end_id.y = clampi(end_id.y, -GRID_RADIUS, GRID_RADIUS)
    _mark_building_obstacles(grid, start_id, end_id)
    var ids := grid.get_id_path(start_id, end_id, true)
    var result := PackedVector3Array()
    for id in ids:
        var point := Vector3(id.x * CELL_SIZE, 0.0, id.y * CELL_SIZE)
        var terrain := get_tree().get_first_node_in_group("procedural_terrain")
        if is_instance_valid(terrain):
            point.y = float(terrain.call("height_at", point.x, point.z))
        result.append(point)
    return result

func _mark_building_obstacles(grid: AStarGrid2D, start_id: Vector2i, end_id: Vector2i) -> void:
    if not is_instance_valid(BuildingServices):
        return
    for building_id in BuildingServices.buildings:
        var p: Vector3 = BuildingServices.buildings[building_id].position
        var center := Vector2i(roundi(p.x / CELL_SIZE), roundi(p.z / CELL_SIZE))
        if center.distance_to(start_id) <= 4.0 or center.distance_to(end_id) <= 4.0:
            continue
        for x in range(center.x - 2, center.x + 3):
            for z in range(center.y - 2, center.y + 3):
                var cell := Vector2i(x, z)
                if grid.is_in_bounds(cell.x, cell.y):
                    grid.set_point_solid(cell, true)

func request_path(actor: Node3D, destination: Vector3, navigation_map: RID = RID()) -> PackedVector3Array:
    var path := find_path_grid(actor.global_position, destination)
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
