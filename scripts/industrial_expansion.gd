extends Node
## Recipe graph and production queues for a wider industrial economy.
signal production_started(factory_id: String, recipe_id: String)
signal production_completed(factory_id: String, recipe_id: String)

const RECIPES := {
    "cement": {"inputs": {"limestone": 3, "coal": 1}, "outputs": {"cement": 2}, "seconds": 45.0},
    "steel": {"inputs": {"iron_ore": 3, "coal": 2}, "outputs": {"steel": 2}, "seconds": 70.0},
    "copper_wire": {"inputs": {"copper_ore": 2}, "outputs": {"copper_wire": 4}, "seconds": 30.0},
    "plastic": {"inputs": {"oil": 3}, "outputs": {"plastic": 2}, "seconds": 55.0},
    "solar_panel": {"inputs": {"glass": 2, "silicon": 3, "copper_wire": 2}, "outputs": {"solar_panel": 1}, "seconds": 110.0},
    "motor": {"inputs": {"steel": 2, "copper_wire": 3}, "outputs": {"motor": 1}, "seconds": 80.0},
    "bus": {"inputs": {"steel": 8, "glass": 4, "motor": 2, "plastic": 5}, "outputs": {"bus": 1}, "seconds": 240.0}
}
var queues: Dictionary = {}

func start_job(factory_id: String, recipe_id: String, inventory: Dictionary) -> bool:
    if not RECIPES.has(recipe_id):
        return false
    var recipe: Dictionary = RECIPES[recipe_id]
    for item in recipe.inputs:
        if int(inventory.get(item, 0)) < int(recipe.inputs[item]):
            return false
    for item in recipe.inputs:
        inventory[item] = int(inventory[item]) - int(recipe.inputs[item])
    if not queues.has(factory_id):
        queues[factory_id] = []
    queues[factory_id].append({"recipe": recipe_id, "remaining": float(recipe.seconds)})
    production_started.emit(factory_id, recipe_id)
    return true

func tick(delta: float, inventories: Dictionary) -> void:
    for factory_id in queues:
        var queue: Array = queues[factory_id]
        if queue.is_empty():
            continue
        queue[0].remaining = float(queue[0].remaining) - delta
        if float(queue[0].remaining) <= 0.0:
            var recipe_id: String = queue[0].recipe
            var recipe: Dictionary = RECIPES[recipe_id]
            var inventory: Dictionary = inventories.get(factory_id, {})
            for item in recipe.outputs:
                inventory[item] = int(inventory.get(item, 0)) + int(recipe.outputs[item])
            queue.pop_front()
            production_completed.emit(factory_id, recipe_id)
        queues[factory_id] = queue
