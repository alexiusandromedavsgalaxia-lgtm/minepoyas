extends Node3D
## Infinite deterministic terrain streamed in square chunks around the player.
signal chunk_created(chunk_coord: Vector2i)
signal chunk_removed(chunk_coord: Vector2i)

const CHUNK_SIZE := 32.0
const RESOLUTION := 16
const VIEW_RADIUS := 2
const HEIGHT_SCALE := 13.0
var seed_value: int = 72419
var noise := FastNoiseLite.new()
var chunks: Dictionary = {}
var player: Node3D

func _ready() -> void:
    noise.seed = seed_value
    noise.frequency = 0.006
    noise.fractal_octaves = 4
    noise.fractal_lacunarity = 2.0
    noise.fractal_gain = 0.48
    _stream_around(Vector3.ZERO)

func _process(_delta: float) -> void:
    if not is_instance_valid(player):
        player = get_tree().get_first_node_in_group("player") as Node3D
    if is_instance_valid(player):
        _stream_around(player.global_position)

func _coord_at(position: Vector3) -> Vector2i:
    return Vector2i(floori(position.x / CHUNK_SIZE), floori(position.z / CHUNK_SIZE))

func _stream_around(position: Vector3) -> void:
    var center := _coord_at(position)
    for x in range(center.x - VIEW_RADIUS, center.x + VIEW_RADIUS + 1):
        for z in range(center.y - VIEW_RADIUS, center.y + VIEW_RADIUS + 1):
            var coord := Vector2i(x, z)
            if not chunks.has(coord):
                _create_chunk(coord)
    for key in chunks.keys():
        var c: Vector2i = key
        if abs(c.x - center.x) > VIEW_RADIUS + 1 or abs(c.y - center.y) > VIEW_RADIUS + 1:
            var node: Node = chunks[key]
            if is_instance_valid(node):
                node.queue_free()
            chunks.erase(key)
            chunk_removed.emit(c)

func height_at(x: float, z: float) -> float:
    return noise.get_noise_2d(x, z) * HEIGHT_SCALE

func _create_chunk(coord: Vector2i) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = "Chunk_%d_%d" % [coord.x, coord.y]
    mesh_instance.position = Vector3(coord.x * CHUNK_SIZE, 0.0, coord.y * CHUNK_SIZE)
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for x in range(RESOLUTION + 1):
        for z in range(RESOLUTION + 1):
            if x == RESOLUTION or z == RESOLUTION:
                continue
            var a := _vertex(coord, x, z)
            var b := _vertex(coord, x + 1, z)
            var c := _vertex(coord, x, z + 1)
            var d := _vertex(coord, x + 1, z + 1)
            _triangle(st, a, c, b)
            _triangle(st, b, c, d)
    st.generate_normals()
    var mesh := st.commit()
    mesh_instance.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.28, 0.48, 0.23)
    material.roughness = 1.0
    mesh_instance.material_override = material
    add_child(mesh_instance)
    var body := StaticBody3D.new()
    body.name = "TerrainCollision"
    var collision := CollisionShape3D.new()
    collision.shape = mesh.create_trimesh_shape()
    body.add_child(collision)
    mesh_instance.add_child(body)
    chunks[coord] = mesh_instance
    chunk_created.emit(coord)

func _vertex(coord: Vector2i, x: int, z: int) -> Vector3:
    var step := CHUNK_SIZE / float(RESOLUTION)
    var wx := coord.x * CHUNK_SIZE + x * step
    var wz := coord.y * CHUNK_SIZE + z * step
    return Vector3(x * step, height_at(wx, wz), z * step)

func _triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
    st.add_vertex(a)
    st.add_vertex(b)
    st.add_vertex(c)
