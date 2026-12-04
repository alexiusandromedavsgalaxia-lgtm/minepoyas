extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const HUD_SCENE := preload("res://scenes/hud.tscn")
const WORLD_SIMULATION_SCRIPT := preload("res://scripts/world_simulation.gd")
const POPULATION_SYSTEM_SCRIPT := preload("res://scripts/population_system.gd")
const SAVE_SYSTEM_SCRIPT := preload("res://scripts/save_system.gd")
const FACTORY_SYSTEM_SCRIPT := preload("res://scripts/factory_system.gd")
const TECHNOLOGY_SYSTEM_SCRIPT := preload("res://scripts/technology_system.gd")
const RESIDENT_SCENE := preload("res://scenes/resident_actor.tscn")

var player: CharacterBody3D
var hud
var world_root: Node3D
var simulation
var population
var save_system
var factory_system
var technology_system
var active_os_project_id := -1
var active_company_id := -1
var resource_nodes: Array[Dictionary] = []
var resident_actors: Dictionary = {}
var player_placed_nodes: Array[Node3D] = []
var family_home_nodes: Dictionary = {}
var creative_mode := true
var selected_material := "stone"
var bus_actor: Node3D
var bus_progress := 0.0
var active_visual_os_id := ""

func _ready() -> void:
    simulation = WORLD_SIMULATION_SCRIPT.new()
    simulation.name = "WorldSimulation"
    add_child(simulation)
    population = POPULATION_SYSTEM_SCRIPT.new()
    population.name = "PopulationSystem"
    add_child(population)
    save_system = SAVE_SYSTEM_SCRIPT.new()
    save_system.name = "SaveSystem"
    add_child(save_system)
    factory_system = FACTORY_SYSTEM_SCRIPT.new()
    factory_system.name = "FactorySystem"
    add_child(factory_system)
    factory_system.configure(simulation)
    technology_system = TECHNOLOGY_SYSTEM_SCRIPT.new()
    technology_system.name = "TechnologySystem"
    add_child(technology_system)
    technology_system.configure(simulation)
    population.population_changed.connect(_sync_residents)

    _build_world()
    player = PLAYER_SCENE.instantiate()
    add_child(player)
    player.add_to_group("player")
    var terrain: Node3D = world_root.get_node("ProceduralTerrain")
    player.global_position = Vector3(0, float(terrain.call("height_at", 0.0, 5.0)) + 1.5, 5)

    hud = HUD_SCENE.instantiate()
    add_child(hud)
    hud.mode_changed.connect(_on_mode_changed)
    hud.build_requested.connect(_on_build_requested)
    hud.inventory_requested.connect(_on_inventory_requested)
    hud.collect_requested.connect(_on_collect_requested)
    hud.creative_add_requested.connect(_on_creative_add_requested)
    hud.save_requested.connect(_on_save_requested)
    hud.load_requested.connect(_on_load_requested)
    simulation.world_changed.connect(_refresh_hud)
    simulation.day_changed.connect(_on_new_day)
    simulation.notification_sent.connect(hud.show_message)
    hud.family_create_requested.connect(_on_family_create_requested)
    hud.market_buy_requested.connect(_on_market_buy_requested)
    hud.market_sell_requested.connect(_on_market_sell_requested)
    hud.resource_selected.connect(_on_resource_selected)
    hud.creative_money_changed.connect(_on_creative_money_changed)
    hud.production_requested.connect(_on_production_requested)
    hud.company_create_requested.connect(_on_company_create_requested)
    hud.hire_worker_requested.connect(_on_hire_worker_requested)
    hud.os_create_requested.connect(_on_os_create_requested)
    hud.os_component_requested.connect(_on_os_component_requested)
    hud.os_compile_requested.connect(_on_os_compile_requested)
    hud.os_update_requested.connect(_on_os_update_requested)
    hud.os_connection_requested.connect(_on_os_connection_requested)
    _create_resource_deposits()
    _refresh_hud()

func _build_world() -> void:
    world_root = Node3D.new()
    world_root.name = "World"
    add_child(world_root)

    var environment := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.72, 0.78, 0.88)
    env.ambient_light_energy = 0.8
    environment.environment = env
    add_child(environment)

    var sunlight := DirectionalLight3D.new()
    sunlight.rotation_degrees = Vector3(-48, -32, 0)
    sunlight.light_energy = 1.15
    add_child(sunlight)

    var terrain_script = load("res://scripts/chunk_world.gd")
    var terrain: Node3D = terrain_script.new()
    terrain.name = "ProceduralTerrain"
    terrain.add_to_group("procedural_terrain")
    world_root.add_child(terrain)
    _create_factory_building()
    _create_service_buildings()

func _create_factory_building() -> void:
    var factory := StaticBody3D.new()
    factory.name = "TownFactory"
    var terrain: Node3D = world_root.get_node("ProceduralTerrain")
    factory.position = Vector3(4, float(terrain.call("height_at", 4.0, -4.0)), -4)
    world_root.add_child(factory)

    var building := MeshInstance3D.new()
    var building_mesh := BoxMesh.new()
    building_mesh.size = Vector3(5.0, 2.4, 4.0)
    building.mesh = building_mesh
    building.position = Vector3(0, 1.2, 0)
    var building_material := StandardMaterial3D.new()
    building_material.albedo_color = Color(0.42, 0.46, 0.50)
    building.material_override = building_material
    factory.add_child(building)

    var collision := CollisionShape3D.new()
    var collision_shape := BoxShape3D.new()
    collision_shape.size = building_mesh.size
    collision.position = building.position
    collision.shape = collision_shape
    factory.add_child(collision)

    var roof := MeshInstance3D.new()
    var roof_mesh := BoxMesh.new()
    roof_mesh.size = Vector3(5.5, 0.3, 4.5)
    roof.mesh = roof_mesh
    roof.position = Vector3(0, 2.55, 0)
    var roof_material := StandardMaterial3D.new()
    roof_material.albedo_color = Color(0.18, 0.22, 0.27)
    roof.material_override = roof_material
    factory.add_child(roof)

    var chimney := MeshInstance3D.new()
    var chimney_mesh := CylinderMesh.new()
    chimney_mesh.top_radius = 0.35
    chimney_mesh.bottom_radius = 0.42
    chimney_mesh.height = 2.0
    chimney.mesh = chimney_mesh
    chimney.position = Vector3(1.5, 3.6, -0.8)
    var chimney_material := StandardMaterial3D.new()
    chimney_material.albedo_color = Color(0.55, 0.25, 0.19)
    chimney.material_override = chimney_material
    factory.add_child(chimney)

    var sign := Label3D.new()
    sign.text = "FÁBRICA"
    sign.position = Vector3(0, 2.0, -2.08)
    sign.font_size = 34
    sign.outline_size = 7
    sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    factory.add_child(sign)

func _create_service_buildings() -> void:
    var terrain: Node3D = world_root.get_node("ProceduralTerrain")
    ElectricityGrid.register_generator("town_solar_array", 4.0)
    ElectricityGrid.register_battery("town_backup_battery", 18.0, 9.0, 2.0)
    BuildingServices.register_building("town_factory", "workplace", Vector3(4, float(terrain.call("height_at", 4.0, -4.0)), -4), 1.5)
    _create_shop("market_grocery", "ALIMENTACIÓN", Vector3(-10, 0, -10), Color(0.72, 0.55, 0.28))
    _create_shop("market_hardware", "FERRETERÍA", Vector3(12, 0, 10), Color(0.42, 0.58, 0.68))
    _create_public_building("town_school", "COLEGIO", Vector3(-2, 0, 16), Color(0.68, 0.52, 0.34), "school", 1.0)
    _create_public_building("town_park", "PARQUE", Vector3(20, 0, -4), Color(0.26, 0.52, 0.30), "park", 0.0)
    BuildingServices.stock_shop("market_grocery", "food", 40, 4.0)
    BuildingServices.stock_shop("market_grocery", "water", 60, 0.5)
    BuildingServices.stock_shop("market_hardware", "wood", 30, 3.0)
    BuildingServices.stock_shop("market_hardware", "metal", 20, 8.0)
    TransitNetwork.add_stop("north", Vector3(-14, float(terrain.call("height_at", -14.0, 0.0)), 0))
    TransitNetwork.add_stop("market", Vector3(-10, float(terrain.call("height_at", -10.0, -10.0)), -10))
    TransitNetwork.add_stop("school", Vector3(-2, float(terrain.call("height_at", -2.0, 16.0)), 16))
    TransitNetwork.add_stop("south", Vector3(12, float(terrain.call("height_at", 12.0, 10.0)), 10))
    TransitNetwork.create_route("town_bus", ["north", "market", "school", "south"], 1.5, 12.0)
    bus_actor = Node3D.new()
    bus_actor.name = "TownBus"
    var bus_mesh := MeshInstance3D.new()
    var bus_shape := BoxMesh.new()
    bus_shape.size = Vector3(2.6, 1.2, 1.3)
    bus_mesh.mesh = bus_shape
    var bus_material := StandardMaterial3D.new()
    bus_material.albedo_color = Color(0.88, 0.72, 0.18)
    bus_mesh.material_override = bus_material
    bus_actor.add_child(bus_mesh)
    world_root.add_child(bus_actor)


func _create_public_building(building_id: String, sign_text: String, position: Vector3, tint: Color, kind: String, power_kw: float) -> void:
    var terrain: Node3D = world_root.get_node("ProceduralTerrain")
    position.y = float(terrain.call("height_at", position.x, position.z))
    BuildingServices.register_building(building_id, kind, position, power_kw)
    var structure := StaticBody3D.new()
    structure.name = building_id
    structure.position = position
    world_root.add_child(structure)
    var body := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(6.0, 2.8, 5.0)
    body.mesh = box
    body.position.y = 1.4
    var material := StandardMaterial3D.new()
    material.albedo_color = tint
    body.material_override = material
    structure.add_child(body)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = box.size
    collision.shape = shape
    collision.position.y = 1.4
    structure.add_child(collision)
    var sign := Label3D.new()
    sign.text = sign_text
    sign.position = Vector3(0, 3.0, -2.6)
    sign.font_size = 30
    sign.outline_size = 6
    sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    structure.add_child(sign)

func _create_shop(shop_id: String, sign_text: String, position: Vector3, tint: Color) -> void:
    var terrain: Node3D = world_root.get_node("ProceduralTerrain")
    position.y = float(terrain.call("height_at", position.x, position.z))
    BuildingServices.register_building(shop_id, "shop", position, 0.6)
    var shop := StaticBody3D.new()
    shop.name = shop_id
    shop.position = position
    world_root.add_child(shop)
    var body := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(5.0, 2.6, 4.0)
    body.mesh = box
    body.position.y = 1.3
    var material := StandardMaterial3D.new()
    material.albedo_color = tint
    body.material_override = material
    shop.add_child(body)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = box.size
    collision.shape = shape
    collision.position.y = 1.3
    shop.add_child(collision)
    var sign := Label3D.new()
    sign.text = sign_text
    sign.position = Vector3(0, 2.8, -2.1)
    sign.font_size = 30
    sign.outline_size = 6
    sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    shop.add_child(sign)

func _process(delta: float) -> void:
    ElectricityGrid.tick(delta / 3600.0)
    IndustrialExpansion.tick(delta, {"town_factory": simulation.inventory})
    if bus_actor != null and TransitNetwork.vehicles.has("town_bus"):
        TransitNetwork.advance_route("town_bus", delta, 0.025)
        bus_progress = float(TransitNetwork.vehicles["town_bus"].position)
        bus_actor.global_position = TransitNetwork.get_route_position("town_bus", bus_progress) + Vector3(0, 0.8, 0)

func _create_resource_deposits() -> void:
    _create_deposit(Vector3(7, 0.6, 2), "stone", Color(0.48, 0.49, 0.52), 8)
    _create_deposit(Vector3(-8, 0.6, -4), "wood", Color(0.36, 0.22, 0.11), 10)
    _create_deposit(Vector3(4, 0.6, -10), "sand", Color(0.78, 0.68, 0.43), 12)
    _create_deposit(Vector3(-10, 0.6, 8), "gypsum", Color(0.82, 0.80, 0.72), 5)
    _create_deposit(Vector3(12, 0.6, -8), "metal", Color(0.35, 0.38, 0.42), 9)
    _create_deposit(Vector3(-14, 0.6, -10), "silicon", Color(0.45, 0.58, 0.64), 7)
    _create_deposit(Vector3(14, 0.6, 12), "copper", Color(0.72, 0.38, 0.20), 8)
    _create_deposit(Vector3(-18, 0.6, 12), "limestone", Color(0.72, 0.70, 0.60), 14)
    _create_deposit(Vector3(18, 0.6, -16), "coal", Color(0.16, 0.17, 0.19), 12)
    _create_deposit(Vector3(-20, 0.6, -18), "iron_ore", Color(0.48, 0.35, 0.28), 12)
    _create_deposit(Vector3(22, 0.6, 18), "copper_ore", Color(0.72, 0.38, 0.20), 10)
    _create_deposit(Vector3(24, 0.6, -22), "oil", Color(0.12, 0.13, 0.16), 8)

func _create_deposit(pos: Vector3, resource_id: String, tint: Color, amount: int) -> void:
    var body := StaticBody3D.new()
    var terrain: Node3D = world_root.get_node("ProceduralTerrain")
    pos.y = float(terrain.call("height_at", pos.x, pos.z)) + 0.6
    body.position = pos
    body.set_meta("resource_id", resource_id)
    body.set_meta("amount", amount)
    world_root.add_child(body)
    var mesh := MeshInstance3D.new()
    var shape_mesh := SphereMesh.new()
    shape_mesh.radius = 0.55
    shape_mesh.height = 1.1
    mesh.mesh = shape_mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = tint
    mat.roughness = 0.92
    mesh.material_override = mat
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var collision_shape := SphereShape3D.new()
    collision_shape.radius = 0.6
    collision.shape = collision_shape
    body.add_child(collision)
    resource_nodes.append({"node": body, "resource": resource_id, "amount": amount})

func _make_block(pos: Vector3, tint: Color, removable: bool = true) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    world_root.add_child(body)
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3.ONE
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = tint
    mesh.material_override = mat
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var block_shape := BoxShape3D.new()
    block_shape.size = Vector3.ONE
    collision.shape = block_shape
    body.add_child(collision)
    body.set_meta("player_placed", removable)
    if removable:
        player_placed_nodes.append(body)

func _get_look_target() -> Dictionary:
    var camera: Camera3D = player.get_node("CameraPivot/Camera3D")
    var origin := camera.global_position
    var end := origin + (-camera.global_transform.basis.z * 6.0)
    var query := PhysicsRayQueryParameters3D.create(origin, end)
    query.exclude = [player.get_rid()]
    return get_world_3d().direct_space_state.intersect_ray(query)

func _sync_residents() -> void:
    var active_ids: Array[int] = []
    for resident in population.residents:
        var resident_id := int(resident["id"])
        active_ids.append(resident_id)
        var home_position := Vector3.ZERO
        for family in population.families:
            if int(family["id"]) == int(resident.get("family_id", 0)):
                home_position = Vector3(family["home_position"])
                var terrain: Node3D = world_root.get_node("ProceduralTerrain")
                home_position.y = float(terrain.call("height_at", home_position.x, home_position.z))
                break
        if not resident_actors.has(resident_id):
            var actor: CharacterBody3D = RESIDENT_SCENE.instantiate()
            world_root.add_child(actor)
            actor.global_position = home_position + Vector3(randf_range(-2.0, 2.0), 1.6, randf_range(-2.0, 2.0))
            actor.call("setup", resident)
            resident_actors[resident_id] = actor
        resident_actors[resident_id].call("set_wander_center", home_position)
        resident_actors[resident_id].call("set_activity", str(resident["activity"]))
    for resident_id in resident_actors.keys():
        if not active_ids.has(int(resident_id)):
            resident_actors[resident_id].queue_free()
            resident_actors.erase(resident_id)

func _create_family_home(family_id: int, family_name: String, home_position: Vector3) -> void:
    if family_home_nodes.has(family_id):
        return
    var terrain: Node3D = world_root.get_node("ProceduralTerrain")
    home_position.y = float(terrain.call("height_at", home_position.x, home_position.z))
    BuildingServices.register_building("family_home_%s" % family_id, "home", home_position, 0.0)
    var home := StaticBody3D.new()
    home.name = "FamilyHome_%s" % family_id
    home.position = home_position
    world_root.add_child(home)

    var walls := MeshInstance3D.new()
    var wall_mesh := BoxMesh.new()
    wall_mesh.size = Vector3(4.0, 2.4, 4.0)
    walls.mesh = wall_mesh
    walls.position = Vector3(0, 1.2, 0)
    var wall_material := StandardMaterial3D.new()
    wall_material.albedo_color = Color(0.78, 0.70, 0.56)
    walls.material_override = wall_material
    home.add_child(walls)

    var wall_collision := CollisionShape3D.new()
    var wall_shape := BoxShape3D.new()
    wall_shape.size = wall_mesh.size
    wall_collision.shape = wall_shape
    wall_collision.position = walls.position
    home.add_child(wall_collision)

    var roof := MeshInstance3D.new()
    var roof_mesh := BoxMesh.new()
    roof_mesh.size = Vector3(4.8, 0.35, 4.8)
    roof.mesh = roof_mesh
    roof.position = Vector3(0, 2.55, 0)
    var roof_material := StandardMaterial3D.new()
    roof_material.albedo_color = Color(0.38, 0.18, 0.14)
    roof.material_override = roof_material
    home.add_child(roof)

    var sign := Label3D.new()
    sign.text = "Casa " + family_name
    sign.position = Vector3(0, 3.1, -2.3)
    sign.font_size = 24
    sign.outline_size = 5
    sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    home.add_child(sign)
    family_home_nodes[family_id] = home

func _on_new_day(_day_number: int) -> void:
    population.advance_day()
    factory_system.process_daily_payroll(population)

func _on_family_create_requested(family_name: String, adult_one: String, adult_two: String, child_name: String) -> void:
    var family_id: int = int(population.create_family(family_name, adult_one, adult_two, child_name))
    for family in population.families:
        if int(family["id"]) == family_id:
            _create_family_home(family_id, family_name, Vector3(family["home_position"]))
            break
    _sync_residents()
    hud.show_message(population.get_population_summary())

func _on_market_buy_requested(resource_id: String, amount: int) -> void:
    var nearest_shop := ""
    var nearest_distance := 999999.0
    for shop_id in BuildingServices.buildings:
        var building: Dictionary = BuildingServices.buildings[shop_id]
        if building.kind != "shop":
            continue
        var distance: float = player.global_position.distance_to(building.position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest_shop = str(shop_id)
    if nearest_shop != "" and nearest_distance <= 18.0 and BuildingServices.shop_stock.get(nearest_shop, {}).has(resource_id):
        var wallet := {"money": simulation.player_money}
        if BuildingServices.buy(nearest_shop, resource_id, amount, wallet, simulation.inventory):
            simulation.player_money = float(wallet.money)
            simulation.world_changed.emit()
            hud.show_message("Compra local en %s: %s x%s." % [nearest_shop, resource_id, amount])
        else:
            hud.show_message("La tienda no tiene existencias o te falta dinero.")
        return
    if simulation.transact(resource_id, amount, true):
        hud.show_message("Compra realizada: %s x%s." % [resource_id, amount])

func _on_market_sell_requested(resource_id: String, amount: int) -> void:
    if simulation.transact(resource_id, amount, false):
        hud.show_message("Venta realizada: %s x%s." % [resource_id, amount])


func _on_company_create_requested(company_name: String) -> void:
    if company_name.strip_edges().is_empty():
        hud.show_message("Ponle un nombre a la empresa.")
        return
    active_company_id = factory_system.create_company(company_name.strip_edges(), 100.0)
    if active_company_id < 0:
        hud.show_message("Necesitas $100 para fundar una empresa.")
    else:
        hud.show_message("Empresa creada. Ya puedes contratar personal.")
        _refresh_hud()

func _on_hire_worker_requested() -> void:
    if active_company_id < 0:
        hud.show_message("Primero funda una empresa.")
        return
    for resident in population.residents:
        if int(resident["age"]) >= 18:
            if factory_system.hire_worker(active_company_id, int(resident["id"])):
                hud.show_message("%s ha sido contratado. Salario: $15/día." % resident["name"])
                return
    hud.show_message("No hay adultos disponibles para contratar.")

func _on_production_requested(recipe_id: String) -> void:
    var factory_node: Node3D = world_root.get_node("TownFactory")
    if player.global_position.distance_to(factory_node.global_position) > 16.0:
        hud.show_message("Acércate a la fábrica del pueblo para producir.")
        return
    if not bool(ElectricityGrid.powered.get("building:town_factory", false)):
        hud.show_message("La fábrica no tiene suministro eléctrico.")
        return
    if factory_system.recipes.has(recipe_id):
        factory_system.produce(recipe_id)
    elif IndustrialExpansion.RECIPES.has(recipe_id):
        if IndustrialExpansion.start_job("town_factory", recipe_id, simulation.inventory):
            hud.show_message("Nueva cadena industrial iniciada: %s." % recipe_id)
        else:
            hud.show_message("Faltan materias primas para esa cadena industrial.")

func _on_os_create_requested(project_name: String) -> void:
    active_os_project_id = technology_system.create_project(project_name)
    if active_os_project_id < 0:
        hud.show_message("Escribe un nombre para el sistema operativo.")
    else:
        active_visual_os_id = "os_%s" % active_os_project_id
        OSStudio.create_project(active_visual_os_id, project_name, "phone")
        hud.show_message("Proyecto OS creado. Añade componentes.")

func _on_os_component_requested(component_id: String) -> void:
    if active_os_project_id < 0:
        hud.show_message("Primero crea un proyecto OS.")
        return
    if technology_system.add_component(active_os_project_id, component_id):
        var designer_materials := {"glass": 999, "circuit": 999, "plastic": 999, "storage_chip": 999, "server_part": 999}
        OSStudio.add_component(active_visual_os_id, component_id, Vector2(80 + OSStudio.projects[active_visual_os_id].nodes.size() * 180, 100), designer_materials)
        hud.show_message("Componente añadido al diseño visual.")

func _on_os_compile_requested() -> void:
    if active_os_project_id < 0:
        hud.show_message("Primero crea un proyecto OS.")
        return
    var visual_result: Dictionary = OSStudio.compile_project(active_visual_os_id)
    if not bool(visual_result.get("ok", false)):
        hud.show_message("El diseñador visual no puede compilar un proyecto vacío.")
        return
    technology_system.compile_project(active_os_project_id)

func _on_os_connection_requested(from_node: String, to_node: String) -> void:
    if active_visual_os_id.is_empty():
        return
    if not OSStudio.connect_components(active_visual_os_id, from_node, to_node):
        hud.show_message("No se pudo conectar esos módulos.")

func _on_os_update_requested() -> void:
    if active_os_project_id < 0 or not technology_system.update_project(active_os_project_id):
        hud.show_message("No se pudo actualizar. Comprueba el proyecto y los circuitos.")
    else:
        hud.show_message("Actualización instalada.")

func _on_mode_changed(is_creative: bool) -> void:
    creative_mode = is_creative
    simulation.set_mode(0 if creative_mode else 1)
    hud.set_creative_tools_visible(creative_mode)

func _on_build_requested() -> void:
    if not creative_mode and not simulation.consume_resource(selected_material, 1):
        hud.show_message("No tienes " + selected_material + " suficiente.")
        return
    var hit := _get_look_target()
    var place_position: Vector3
    if hit:
        place_position = (hit.position + hit.normal * 0.52).snapped(Vector3.ONE)
    else:
        place_position = (player.global_position + -player.global_transform.basis.z * 3.0).snapped(Vector3.ONE)
        var terrain: Node3D = world_root.get_node("ProceduralTerrain")
        place_position.y = float(terrain.call("height_at", place_position.x, place_position.z)) + 0.5
    _make_block(place_position, Color(0.58, 0.60, 0.64))
    hud.show_message("Bloque colocado.")
    _refresh_hud()

func _on_collect_requested() -> void:
    var hit := _get_look_target()
    if not hit:
        hud.show_message("Acércate a un recurso y míralo.")
        return
    var target: Object = hit.collider
    if not target is Node or not target.has_meta("resource_id"):
        hud.show_message("No hay ningún recurso ahí.")
        return
    var resource_id := str(target.get_meta("resource_id"))
    var remaining := int(target.get_meta("amount"))
    if remaining <= 0:
        hud.show_message("Este depósito se ha agotado.")
        return
    var gathered := mini(3, remaining)
    target.set_meta("amount", remaining - gathered)
    simulation.add_resource(resource_id, gathered)
    if remaining - gathered <= 0:
        target.queue_free()
    hud.show_message("Has recogido %s de %s." % [gathered, resource_id])
    _refresh_hud()

func _on_creative_add_requested(resource_id: String, amount: int) -> void:
    if not creative_mode:
        hud.show_message("El panel de materiales solo existe en creativo.")
        return
    simulation.add_resource(resource_id, amount)
    hud.show_message("+%s %s" % [amount, resource_id])
    _refresh_hud()

func _on_resource_selected(resource_id: String) -> void:
    selected_material = resource_id

func _on_creative_money_changed(amount: float) -> void:
    if creative_mode:
        simulation.player_money = amount
        _refresh_hud()

func _on_inventory_requested() -> void:
    var lines: PackedStringArray = []
    for key in simulation.inventory:
        lines.append("%s: %s" % [key, simulation.inventory[key]])
    hud.show_message("  |  ".join(lines))

func _get_player_block_positions() -> Array[Vector3]:
    var positions: Array[Vector3] = []
    for node in player_placed_nodes:
        if is_instance_valid(node):
            positions.append(node.position)
    return positions

func _get_resource_deposit_data() -> Array[Dictionary]:
    var deposits: Array[Dictionary] = []
    for entry in resource_nodes:
        var node: Node3D = entry["node"]
        if is_instance_valid(node):
            deposits.append({
                "position": node.position,
                "resource": str(node.get_meta("resource_id")),
                "amount": int(node.get_meta("amount"))
            })
    return deposits

func _get_resident_positions() -> Dictionary:
    var positions: Dictionary = {}
    for resident_id in resident_actors:
        var actor: Node3D = resident_actors[resident_id]
        if is_instance_valid(actor):
            positions[resident_id] = actor.global_position
    return positions

func _on_save_requested() -> void:
    var data := {
        "mode": int(simulation.mode),
        "money": simulation.player_money,
        "inventory": simulation.inventory,
        "day": simulation.world_day,
        "hour": simulation.world_hour,
        "population": population.residents,
        "families": population.families,
        "next_resident_id": population.next_resident_id,
        "next_family_id": population.next_family_id,
        "companies": factory_system.companies,
        "next_company_id": factory_system.next_company_id,
        "technology_projects": technology_system.projects,
        "visual_os_projects": OSStudio.projects,
        "active_visual_os_id": active_visual_os_id,
        "next_project_id": technology_system.next_project_id,
        "active_os_project_id": active_os_project_id,
        "active_company_id": active_company_id,
        "player_position": player.global_position,
        "player_rotation": player.rotation,
        "player_blocks": _get_player_block_positions(),
        "resource_deposits": _get_resource_deposit_data(),
        "resident_positions": _get_resident_positions(),
        "active_factory_jobs": factory_system.active_jobs,
        "industrial_queues": IndustrialExpansion.queues,
        "electricity_batteries": ElectricityGrid.batteries,
        "transit_vehicles": TransitNetwork.vehicles,
        "shop_stock": BuildingServices.shop_stock
    }
    if save_system.save_world(data):
        hud.show_message("Mundo guardado en este dispositivo.")
    else:
        hud.show_message("No se pudo guardar el mundo.")

func _on_load_requested() -> void:
    var data: Dictionary = save_system.load_world()
    if data.is_empty():
        hud.show_message("Todavía no hay ninguna partida guardada.")
        return
    simulation.mode = int(data.get("mode", 0))
    simulation.player_money = float(data.get("money", 250.0))
    simulation.inventory = data.get("inventory", {})
    simulation.world_day = int(data.get("day", 1))
    simulation.world_hour = float(data.get("hour", 8.0))
    population.residents = data.get("population", [])
    population.families = data.get("families", [])
    population.next_resident_id = int(data.get("next_resident_id", population.residents.size() + 1))
    population.next_family_id = int(data.get("next_family_id", population.families.size() + 1))
    factory_system.companies = data.get("companies", [])
    factory_system.next_company_id = int(data.get("next_company_id", factory_system.companies.size() + 1))
    technology_system.projects = data.get("technology_projects", [])
    OSStudio.projects = data.get("visual_os_projects", {})
    active_visual_os_id = str(data.get("active_visual_os_id", ""))
    technology_system.next_project_id = int(data.get("next_project_id", technology_system.projects.size() + 1))
    active_os_project_id = int(data.get("active_os_project_id", -1))
    active_company_id = int(data.get("active_company_id", -1))
    factory_system.active_jobs = data.get("active_factory_jobs", [])
    IndustrialExpansion.queues = data.get("industrial_queues", {})
    ElectricityGrid.batteries = data.get("electricity_batteries", {})
    TransitNetwork.vehicles = data.get("transit_vehicles", TransitNetwork.vehicles)
    BuildingServices.shop_stock = data.get("shop_stock", BuildingServices.shop_stock)
    for block in player_placed_nodes:
        if is_instance_valid(block):
            block.queue_free()
    player_placed_nodes.clear()
    for block_position in data.get("player_blocks", []):
        _make_block(Vector3(block_position), Color(0.58, 0.60, 0.64))
    for entry in resource_nodes:
        var old_node: Node3D = entry["node"]
        if is_instance_valid(old_node):
            old_node.queue_free()
    resource_nodes.clear()
    for deposit in data.get("resource_deposits", []):
        if int(deposit.get("amount", 0)) > 0:
            _create_deposit(Vector3(deposit["position"]), str(deposit["resource"]), Color(0.6, 0.58, 0.52), int(deposit["amount"]))
    for resident_id in resident_actors:
        if is_instance_valid(resident_actors[resident_id]):
            resident_actors[resident_id].queue_free()
    resident_actors.clear()
    for family_id in family_home_nodes:
        if is_instance_valid(family_home_nodes[family_id]):
            family_home_nodes[family_id].queue_free()
    family_home_nodes.clear()
    for family in population.families:
        _create_family_home(int(family["id"]), str(family["surname"]), Vector3(family["home_position"]))
    _sync_residents()
    var saved_positions: Dictionary = data.get("resident_positions", {})
    for resident_id in saved_positions:
        if resident_actors.has(int(resident_id)):
            resident_actors[int(resident_id)].global_position = Vector3(saved_positions[resident_id])
    player.global_position = Vector3(data.get("player_position", Vector3(0, 2, 5)))
    player.rotation = Vector3(data.get("player_rotation", Vector3.ZERO))
    creative_mode = simulation.mode == 0
    hud.set_creative_tools_visible(creative_mode)
    simulation.world_changed.emit()
    hud.show_message("Partida cargada.")

func _refresh_hud() -> void:
    if hud:
        creative_mode = simulation.mode == 0
        hud.update_status(creative_mode, simulation.player_money, simulation.inventory)
