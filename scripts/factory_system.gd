extends Node
class_name FactorySystem

signal production_completed(product_name: String, quantity: int)

var world_simulation: Node
var companies: Array[Dictionary] = []
var next_company_id := 1
var active_jobs: Array[Dictionary] = []
var recipes := {
    "planks": {
        "name": "Tablones",
        "inputs": {"wood": 2},
        "outputs": {"planks": 4},
        "duration": 8.0
    },
    "glass": {
        "name": "Vidrio",
        "inputs": {"sand": 3},
        "outputs": {"glass": 2},
        "duration": 12.0
    },
    "metal_parts": {
        "name": "Piezas metálicas",
        "inputs": {"metal": 2},
        "outputs": {"metal_parts": 3},
        "duration": 15.0
    },
    "circuit": {
        "name": "Circuito electrónico",
        "inputs": {"silicon": 2, "copper": 1, "metal_parts": 1},
        "outputs": {"circuit": 1},
        "duration": 25.0
    },
    "battery": {
        "name": "Batería",
        "inputs": {"metal": 1, "copper": 1},
        "outputs": {"battery": 1},
        "duration": 20.0
    },
    "smartphone": {
        "name": "Teléfono inteligente",
        "inputs": {"glass": 1, "circuit": 1, "battery": 1, "metal_parts": 1},
        "outputs": {"smartphone": 1},
        "duration": 45.0
    }
}

func configure(simulation: Node) -> void:
    world_simulation = simulation

func produce(recipe_id: String) -> bool:
    if world_simulation == null or not recipes.has(recipe_id):
        return false
    var recipe: Dictionary = recipes[recipe_id]
    var inputs: Dictionary = recipe["inputs"]
    for resource_id in inputs:
        if int(world_simulation.inventory.get(resource_id, 0)) < int(inputs[resource_id]):
            world_simulation.notification_sent.emit("Faltan materiales para fabricar: " + str(recipe["name"]))
            return false
    for resource_id in inputs:
        world_simulation.consume_resource(resource_id, int(inputs[resource_id]))
    active_jobs.append({
        "recipe_id": recipe_id,
        "remaining": float(recipe["duration"]),
        "outputs": recipe["outputs"],
        "name": recipe["name"]
    })
    world_simulation.notification_sent.emit("Producción iniciada: " + str(recipe["name"]))
    return true

func _process(delta: float) -> void:
    for index in range(active_jobs.size() - 1, -1, -1):
        var job: Dictionary = active_jobs[index]
        job["remaining"] = float(job["remaining"]) - delta
        if float(job["remaining"]) <= 0.0:
            var outputs: Dictionary = job["outputs"]
            for product_id in outputs:
                world_simulation.add_resource(product_id, int(outputs[product_id]))
            production_completed.emit(str(job["name"]), 1)
            world_simulation.notification_sent.emit("Fabricación completada: " + str(job["name"]))
            active_jobs.remove_at(index)
        else:
            active_jobs[index] = job

func create_company(company_name: String, starting_capital: float = 500.0) -> int:
    if world_simulation == null or starting_capital <= 0.0 or world_simulation.player_money < starting_capital:
        return -1
    world_simulation.player_money -= starting_capital
    var company_id := next_company_id
    next_company_id += 1
    companies.append({
        "id": company_id,
        "name": company_name,
        "capital": starting_capital,
        "employees": [],
        "active": true
    })
    world_simulation.world_changed.emit()
    return company_id

func hire_worker(company_id: int, resident_id: int, daily_wage: float = 15.0) -> bool:
    if daily_wage <= 0.0:
        return false
    var company_index := -1
    for index in range(companies.size()):
        if int(companies[index]["id"]) == company_id:
            company_index = index
            break
    if company_index < 0:
        return false
    var employees: Array = companies[company_index]["employees"]
    for employee in employees:
        if int(employee["resident_id"]) == resident_id:
            return false
    employees.append({"resident_id": resident_id, "daily_wage": daily_wage})
    companies[company_index]["employees"] = employees
    return true

func process_daily_payroll(population_system: Node) -> void:
    for company_index in range(companies.size()):
        var company: Dictionary = companies[company_index]
        if not bool(company.get("active", true)):
            continue
        var employees: Array = company.get("employees", [])
        for employee in employees:
            var wage := float(employee["daily_wage"])
            if float(company["capital"]) < wage:
                company["active"] = false
                world_simulation.notification_sent.emit("La empresa %s ha suspendido actividad por falta de fondos." % company["name"])
                break
            for resident_index in range(population_system.residents.size()):
                var resident: Dictionary = population_system.residents[resident_index]
                if int(resident["id"]) == int(employee["resident_id"]):
                    resident["money"] = float(resident.get("money", 0.0)) + wage
                    population_system.residents[resident_index] = resident
                    company["capital"] = float(company["capital"]) - wage
                    break
        companies[company_index] = company

func sell_product(resource_id: String, quantity: int) -> bool:
    if world_simulation == null:
        return false
    return world_simulation.transact(resource_id, quantity, false)

func get_recipe_ids() -> Array[String]:
    var result: Array[String] = []
    for key in recipes:
        result.append(str(key))
    return result
