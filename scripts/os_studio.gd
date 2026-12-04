extends Node
## Node-based visual OS designer with validation and material-cost accounting.
signal project_changed(project_id: String)
signal project_compiled(project_id: String, manifest: Dictionary)

const COMPONENTS := {
    "home_screen": {"cost": {"glass": 1, "circuit": 1}, "category": "interface"},
    "app_grid": {"cost": {"circuit": 1}, "category": "interface"},
    "settings": {"cost": {"circuit": 1, "plastic": 1}, "category": "system"},
    "file_manager": {"cost": {"circuit": 2, "storage_chip": 1}, "category": "system"},
    "browser": {"cost": {"circuit": 2, "glass": 1}, "category": "network"},
    "app_store": {"cost": {"circuit": 2, "server_part": 1}, "category": "distribution"},
    "notifications": {"cost": {"circuit": 1}, "category": "system"},
    "power_manager": {"cost": {"circuit": 1, "battery": 1}, "category": "system"},
    "accessibility": {"cost": {"circuit": 1}, "category": "accessibility"}
}
var projects: Dictionary = {}

func create_project(id: String, title: String, target_device: String = "phone") -> void:
    projects[id] = {"title": title, "target": target_device, "nodes": [], "connections": [], "version": 1}
    project_changed.emit(id)

func add_component(project_id: String, component_id: String, position: Vector2, inventory: Dictionary) -> bool:
    if not projects.has(project_id) or not COMPONENTS.has(component_id):
        return false
    for item in COMPONENTS[component_id].cost:
        if int(inventory.get(item, 0)) < int(COMPONENTS[component_id].cost[item]):
            return false
    for item in COMPONENTS[component_id].cost:
        inventory[item] = int(inventory[item]) - int(COMPONENTS[component_id].cost[item])
    var node_id := "%s_%d" % [component_id, projects[project_id].nodes.size()]
    projects[project_id].nodes.append({"id": node_id, "type": component_id, "position": [position.x, position.y], "config": {}})
    project_changed.emit(project_id)
    return true

func connect_components(project_id: String, from_id: String, to_id: String) -> bool:
    if not projects.has(project_id):
        return false
    var nodes: Array = projects[project_id].nodes
    var found_from := false
    var found_to := false
    for node in nodes:
        found_from = found_from or node.id == from_id
        found_to = found_to or node.id == to_id
    if not found_from or not found_to or from_id == to_id:
        return false
    projects[project_id].connections.append({"from": from_id, "to": to_id})
    project_changed.emit(project_id)
    return true

func compile_project(project_id: String) -> Dictionary:
    if not projects.has(project_id):
        return {"ok": false, "error": "project_missing"}
    var project: Dictionary = projects[project_id]
    if project.nodes.is_empty():
        return {"ok": false, "error": "empty_project"}
    var manifest := {"name": project.title, "target": project.target, "version": project.version, "components": project.nodes, "connections": project.connections}
    project_compiled.emit(project_id, manifest)
    return {"ok": true, "manifest": manifest}
