extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const HUD_SCENE := preload("res://scenes/hud.tscn")
const WORLD_SIMULATION_SCRIPT := preload("res://scripts/world_simulation.gd")
const POPULATION_SYSTEM_SCRIPT := preload("res://scripts/population_system.gd")

var player: CharacterBody3D
var hud: CanvasLayer
var world_root: Node3D
var simulation: Node
var population: Node
var creative_mode := true

func _ready() -> void:
    simulation = WORLD_SIMULATION_SCRIPT.new()
    simulation.name = "WorldSimulation"
    add_child(simulation)
    population = POPULATION_SYSTEM_SCRIPT.new()
    population.name = "PopulationSystem"
    add_child(population)

    _build_world()
    player = PLAYER_SCENE.instantiate()
    add_child(player)
    player.global_position = Vector3(0, 2, 5)

    hud = HUD_SCENE.instantiate()
    add_child(hud)
    hud.mode_changed.connect(_on_mode_changed)
    hud.build_requested.connect(_on_build_requested)
    hud.inventory_requested.connect(_on_inventory_requested)
    simulation.world_changed.connect(_refresh_hud)
    simulation.notification_sent.connect(hud.show_message)
    _refresh_hud()

func _build_world() -> void:
    world_root = Node3D.new()
    world_root.name = "World"
    add_child(world_root)
    var ground := StaticBody3D.new()
    ground.name = "Ground"
    world_root.add_child(ground)
    var mesh := MeshInstance3D.new()
    var plane := BoxMesh.new()
    plane.size = Vector3(80, 1, 80)
    mesh.mesh = plane
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.28, 0.55, 0.30)
    mesh.material_override = material
    ground.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = plane.size
    collision.shape = shape
    ground.add_child(collision)
    for x in range(-5, 6):
        for z in range(-5, 6):
            if (x + z) % 4 == 0:
                _make_block(Vector3(x * 2.0, 0.55, z * 2.0), Color(0.38, 0.62, 0.31))

func _make_block(pos: Vector3, tint: Color) -> void:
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

func _on_mode_changed(is_creative: bool) -> void:
    creative_mode = is_creative
    simulation.set_mode(0 if creative_mode else 1)

func _on_build_requested() -> void:
    if not creative_mode and not simulation.consume_resource("stone", 1):
        hud.show_message("Necesitas piedra para construir")
        return
    var forward := -player.global_transform.basis.z
    var target := player.global_position + forward * 3.0
    var snapped := Vector3(roundf(target.x), 0.5, roundf(target.z))
    _make_block(snapped, Color(0.63, 0.64, 0.68))
    _refresh_hud()

func _on_inventory_requested() -> void:
    var items: Dictionary = simulation.inventory
    hud.show_message("Madera: %s · Piedra: %s · Arena: %s · Agua: %s" % [
        items.get("wood", 0), items.get("stone", 0),
        items.get("sand", 0), items.get("water", 0)
    ])

func _refresh_hud() -> void:
    if hud:
        creative_mode = simulation.mode == 0
        hud.update_status(creative_mode, simulation.player_money, simulation.inventory)
