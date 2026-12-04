extends Node
class_name WorldSimulation

signal world_changed
signal day_changed(day_number: int)
signal notification_sent(message: String)

enum GameMode { CREATIVE, SURVIVAL }

var mode: GameMode = GameMode.CREATIVE
var world_day := 1
var world_hour := 8.0
var simulation_speed := 120.0
var player_money := 250.0
var inventory: Dictionary = {
    "wood": 12, "stone": 24, "sand": 8, "water": 10,
    "gypsum": 0, "metal": 0, "food": 5,
    "silicon": 0, "copper": 0, "planks": 0, "glass": 0,
    "metal_parts": 0, "circuit": 0, "battery": 0, "smartphone": 0,
    "limestone": 0, "coal": 0, "iron_ore": 0, "copper_ore": 0, "oil": 0,
    "steel": 0, "copper_wire": 0, "plastic": 0, "cement": 0, "solar_panel": 0, "motor": 0, "bus": 0
}
var market_prices: Dictionary = {
    "wood": 3.0, "stone": 2.0, "sand": 1.0,
    "water": 0.5, "gypsum": 2.5, "metal": 8.0, "food": 4.0,
    "silicon": 7.0, "copper": 6.0, "planks": 5.0, "glass": 4.0,
    "metal_parts": 12.0, "circuit": 35.0, "battery": 18.0, "smartphone": 180.0, "limestone": 2.0, "coal": 3.0, "iron_ore": 6.0,
    "copper_ore": 5.0, "oil": 7.0, "steel": 14.0, "copper_wire": 9.0,
    "plastic": 4.0, "cement": 8.0, "solar_panel": 65.0, "motor": 42.0, "bus": 900.0
}
var day_accumulator := 0.0

func set_mode(new_mode: int) -> void:
    mode = GameMode.CREATIVE if new_mode == GameMode.CREATIVE else GameMode.SURVIVAL
    if mode == GameMode.SURVIVAL:
        player_money = 25.0
        inventory = {"wood": 0, "stone": 0, "sand": 0, "water": 0, "gypsum": 0, "metal": 0, "food": 0,
            "silicon": 0, "copper": 0, "planks": 0, "glass": 0,
            "metal_parts": 0, "circuit": 0, "battery": 0, "smartphone": 0,
            "limestone": 0, "coal": 0, "iron_ore": 0, "copper_ore": 0, "oil": 0,
            "steel": 0, "copper_wire": 0, "plastic": 0, "cement": 0, "solar_panel": 0, "motor": 0, "bus": 0}
        notification_sent.emit("Empiezas desde cero. Reúne recursos para progresar.")
    else:
        player_money = 250.0
        inventory = {"wood": 12, "stone": 24, "sand": 8, "water": 10, "gypsum": 0, "metal": 0, "food": 5,
            "silicon": 0, "copper": 0, "planks": 0, "glass": 0,
            "metal_parts": 0, "circuit": 0, "battery": 0, "smartphone": 0,
            "limestone": 0, "coal": 0, "iron_ore": 0, "copper_ore": 0, "oil": 0,
            "steel": 0, "copper_wire": 0, "plastic": 0, "cement": 0, "solar_panel": 0, "motor": 0, "bus": 0}
        notification_sent.emit("Modo creativo: materiales disponibles.")
    world_changed.emit()

func add_resource(resource_id: String, amount: int) -> void:
    if amount <= 0:
        return
    inventory[resource_id] = int(inventory.get(resource_id, 0)) + amount
    world_changed.emit()

func consume_resource(resource_id: String, amount: int) -> bool:
    if amount <= 0 or int(inventory.get(resource_id, 0)) < amount:
        return false
    inventory[resource_id] = int(inventory.get(resource_id, 0)) - amount
    world_changed.emit()
    return true

func transact(resource_id: String, amount: int, buying: bool) -> bool:
    if amount <= 0 or not market_prices.has(resource_id):
        return false
    var total: float = float(market_prices[resource_id]) * amount
    if buying:
        if player_money < total:
            notification_sent.emit("No tienes dinero suficiente.")
            return false
        player_money -= total
        add_resource(resource_id, amount)
    else:
        if not consume_resource(resource_id, amount):
            notification_sent.emit("No tienes recursos suficientes.")
            return false
        player_money += total
    world_changed.emit()
    return true

func _process(delta: float) -> void:
    day_accumulator += delta * simulation_speed
    world_hour += delta * simulation_speed / 3600.0
    while world_hour >= 24.0:
        world_hour -= 24.0
        world_day += 1
        notification_sent.emit("Ha comenzado el día %s." % world_day)
        day_changed.emit(world_day)
        world_changed.emit()
