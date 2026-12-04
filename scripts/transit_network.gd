extends Node
## Stops, routes and fares for town transport.
signal route_registered(route_id: String)
signal passenger_boarded(route_id: String, passenger: Node)
signal passenger_arrived(route_id: String, passenger: Node)

var stops: Dictionary = {}
var routes: Dictionary = {}
var vehicles: Dictionary = {}

func add_stop(stop_id: String, world_position: Vector3) -> void:
    stops[stop_id] = world_position

func create_route(route_id: String, stop_ids: Array[String], fare: float = 2.0, interval_minutes: float = 12.0) -> bool:
    if stop_ids.size() < 2:
        return false
    for stop_id in stop_ids:
        if not stops.has(stop_id):
            return false
    routes[route_id] = {"stops": stop_ids.duplicate(), "fare": maxf(0.0, fare), "interval": maxf(1.0, interval_minutes)}
    vehicles[route_id] = {"position": 0.0, "elapsed": 0.0, "passengers": []}
    route_registered.emit(route_id)
    return true

func get_route_position(route_id: String, progress: float) -> Vector3:
    if not routes.has(route_id):
        return Vector3.ZERO
    var ids: Array = routes[route_id].stops
    var segment := clampi(floori(progress), 0, ids.size() - 2)
    var a: Vector3 = stops[ids[segment]]
    var b: Vector3 = stops[ids[segment + 1]]
    return a.lerp(b, clampf(progress - float(segment), 0.0, 1.0))

func board(route_id: String, passenger: Node) -> bool:
    if not vehicles.has(route_id) or not is_instance_valid(passenger):
        return false
    vehicles[route_id].passengers.append(weakref(passenger))
    passenger_boarded.emit(route_id, passenger)
    return true

func advance_route(route_id: String, delta: float, speed: float = 0.08) -> void:
    if not vehicles.has(route_id):
        return
    var vehicle: Dictionary = vehicles[route_id]
    var count: int = routes[route_id].stops.size() - 1
    vehicle.position = fposmod(float(vehicle.position) + delta * speed, float(count))
    vehicles[route_id] = vehicle
