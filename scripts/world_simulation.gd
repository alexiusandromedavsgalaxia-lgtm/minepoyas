extends Node
class_name WorldSimulation

signal world_changed
signal notification_sent(message: String)

enum GameMode { CREATIVE, SURVIVAL }

var mode: GameMode = GameMode.CREATIVE
var world_day := 1
var world_hour := 8.0
var simulation_speed := 60.0
var player_money := 250.0
var inventory: Dictionary = {
    "wood": 12, "stone": 24, "sand": 8, "water": 10,
    "gypsum": 0, "metal": 0, "food": 5
}
var population: Array[Dictionary] = []
var companies: Array[Dictionary] = []
var market_prices: Dictionary = {
    "wood": 3.0, "stone": 2.0, "sand": 1.0,
    "water": 0.5, "gypsum": 2.5, "metal": 8.0, "food": 4.0
}

func set_mode(new_mode: GameMode) -> void:
    mode = new_mode
    if mode == GameMode.SURVIVAL:
        player_money = 25.0
        inventory = {"wood": 0, "stone": 0, "sand": 0, "water": 0, "gypsum": 0, "metal": 0, "food": 0}
        notification_sent.emit("Has empezado desde cero. El mundo no te regalará materiales.")
    else:
        player_money = 250.0
        inventory = {"wood": 12, "stone": 24, "sand": 8, "water": 10, "gypsum": 0, "metal": 0, "food": 5}
        notification_sent.emit("Modo creativo activado.")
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
            notification_sent.emit("No tienes suficientes recursos.")
            return false
        player_money += total
    world_changed.emit()
    return true

func _process(delta: float) -> void:
    var previous_day := world_day
    world_hour += delta * simulation_speed / 3600.0
    while world_hour >= 24.0:
        world_hour -= 24.0
        world_day += 1
    if world_day != previous_day:
        world_changed.emit()
