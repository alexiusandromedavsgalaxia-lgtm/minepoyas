extends Node
## Local power network: producers, batteries and consumers share one grid.
signal grid_updated(available_kw: float, demand_kw: float, supplied_kw: float)
signal consumer_power_changed(consumer_id: String, powered: bool)

var producers: Dictionary = {}
var consumers: Dictionary = {}
var batteries: Dictionary = {}
var powered: Dictionary = {}

func register_generator(id: String, output_kw: float) -> void:
    producers[id] = maxf(0.0, output_kw)

func register_battery(id: String, capacity_kwh: float, charge_kwh: float, max_output_kw: float) -> void:
    batteries[id] = {"capacity": maxf(0.0, capacity_kwh), "charge": clampf(charge_kwh, 0.0, capacity_kwh), "output": maxf(0.0, max_output_kw)}

func register_consumer(id: String, demand_kw: float, priority: int = 5) -> void:
    consumers[id] = {"demand": maxf(0.0, demand_kw), "priority": clampi(priority, 0, 10)}

func unregister(id: String) -> void:
    producers.erase(id)
    consumers.erase(id)
    batteries.erase(id)
    powered.erase(id)

func tick(delta_hours: float) -> void:
    var supply := 0.0
    for value in producers.values():
        supply += float(value)
    var demand := 0.0
    var ids: Array = consumers.keys()
    ids.sort_custom(func(a, b): return int(consumers[a].priority) > int(consumers[b].priority))
    for id in ids:
        demand += float(consumers[id].demand)
    var deficit := maxf(0.0, demand - supply)
    for battery_id in batteries:
        var battery: Dictionary = batteries[battery_id]
        var discharge := minf(deficit, minf(float(battery.output), float(battery.charge) / maxf(delta_hours, 0.001)))
        battery.charge = maxf(0.0, float(battery.charge) - discharge * delta_hours)
        batteries[battery_id] = battery
        supply += discharge
        deficit = maxf(0.0, demand - supply)
    var remaining := supply
    var served := 0.0
    for id in ids:
        var need := float(consumers[id].demand)
        var is_powered := remaining >= need
        if powered.get(id, false) != is_powered:
            consumer_power_changed.emit(str(id), is_powered)
        powered[id] = is_powered
        if is_powered:
            remaining -= need
            served += need
    for battery_id in batteries:
        var battery: Dictionary = batteries[battery_id]
        var room := maxf(0.0, float(battery.capacity) - float(battery.charge))
        var charge_rate := minf(room / maxf(delta_hours, 0.001), float(battery.output))
        var charging := minf(maxf(0.0, remaining), charge_rate)
        battery.charge = minf(float(battery.capacity), float(battery.charge) + charging * delta_hours)
        batteries[battery_id] = battery
        remaining -= charging
    grid_updated.emit(supply, demand, served)
