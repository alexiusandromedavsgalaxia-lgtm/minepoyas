extends Node
class_name TechnologySystem

signal operating_system_created(project_name: String)

var world_simulation
var projects: Array[Dictionary] = []
var installed_devices: Array[Dictionary] = []
var next_project_id := 1

const OS_COMPONENTS := {
    "home_screen": {"label": "Pantalla de inicio", "cost": {"circuit": 1, "glass": 1}},
    "settings": {"label": "Ajustes", "cost": {"circuit": 1}},
    "app_store": {"label": "Tienda de aplicaciones", "cost": {"circuit": 2, "glass": 1}},
    "notifications": {"label": "Centro de notificaciones", "cost": {"circuit": 1}},
    "file_manager": {"label": "Gestor de archivos", "cost": {"circuit": 1, "metal_parts": 1}},
    "browser": {"label": "Navegador", "cost": {"circuit": 2, "glass": 1}},
    "app_grid": {"label": "Lanzador de aplicaciones", "cost": {"circuit": 1}},
    "power_manager": {"label": "Gestor de energía", "cost": {"circuit": 1, "battery": 1}},
    "accessibility": {"label": "Accesibilidad", "cost": {"circuit": 1}}
}

func configure(simulation: Node) -> void:
    world_simulation = simulation

func create_project(project_name: String) -> int:
    if project_name.strip_edges().is_empty():
        return -1
    var project_id := next_project_id
    next_project_id += 1
    projects.append({
        "id": project_id,
        "name": project_name.strip_edges(),
        "components": [],
        "version": "0.1.0",
        "compiled": false
    })
    return project_id

func add_component(project_id: int, component_id: String) -> bool:
    var index := _find_project_index(project_id)
    if index < 0 or not OS_COMPONENTS.has(component_id):
        return false
    var project: Dictionary = projects[index]
    var components: Array = project["components"]
    if components.has(component_id):
        return true
    components.append(component_id)
    project["components"] = components
    project["compiled"] = false
    projects[index] = project
    return true

func compile_project(project_id: int) -> bool:
    if world_simulation == null:
        return false
    var index := _find_project_index(project_id)
    if index < 0:
        return false
    var project: Dictionary = projects[index]
    var components: Array = project["components"]
    if components.is_empty():
        world_simulation.notification_sent.emit("Añade componentes antes de compilar el sistema.")
        return false
    var required: Dictionary = {}
    for component_id in components:
        var component: Dictionary = OS_COMPONENTS[component_id]
        for resource_id in component["cost"]:
            required[resource_id] = int(required.get(resource_id, 0)) + int(component["cost"][resource_id])
    for resource_id in required:
        if int(world_simulation.inventory.get(resource_id, 0)) < int(required[resource_id]):
            world_simulation.notification_sent.emit("Faltan componentes electrónicos para compilar.")
            return false
    for resource_id in required:
        world_simulation.consume_resource(resource_id, int(required[resource_id]))
    project["compiled"] = true
    project["version"] = "1.0.0"
    projects[index] = project
    operating_system_created.emit(str(project["name"]))
    world_simulation.notification_sent.emit("Sistema operativo compilado: " + str(project["name"]))
    return true

func update_project(project_id: int) -> bool:
    var index := _find_project_index(project_id)
    if index < 0:
        return false
    var project: Dictionary = projects[index]
    if not bool(project["compiled"]):
        return false
    if world_simulation == null:
        return false
    if not world_simulation.consume_resource("circuit", 1):
        world_simulation.notification_sent.emit("Necesitas un circuito para actualizar el sistema.")
        return false
    var parts := str(project["version"]).split(".")
    var minor := int(parts[1]) + 1
    project["version"] = "%s.%s.0" % [parts[0], minor]
    projects[index] = project
    return true

func _find_project_index(project_id: int) -> int:
    for index in range(projects.size()):
        if int(projects[index]["id"]) == project_id:
            return index
    return -1
