extends CanvasLayer

signal mode_changed(is_creative: bool)
signal build_requested
signal inventory_requested
signal collect_requested
signal creative_add_requested(resource_id: String, amount: int)
signal resource_selected(resource_id: String)
signal creative_money_changed(amount: float)
signal production_requested(recipe_id: String)
signal company_create_requested(company_name: String)
signal hire_worker_requested
signal os_create_requested(project_name: String)
signal os_component_requested(component_id: String)
signal os_compile_requested
signal os_update_requested
signal os_connection_requested(from_node: String, to_node: String)
signal save_requested
signal load_requested
signal family_create_requested(family_name: String, adult_one: String, adult_two: String, child_name: String)
signal market_buy_requested(resource_id: String, amount: int)
signal market_sell_requested(resource_id: String, amount: int)

var status_label: Label
var message_label: Label
var joystick_touch := -1
var joystick_value := Vector2.ZERO
var joystick_base: ColorRect
var joystick_knob: ColorRect
var creative_tools: Control
var mode_label: Label
var family_panel: PanelContainer
var family_name_input: LineEdit
var adult_one_input: LineEdit
var adult_two_input: LineEdit
var child_input: LineEdit
var market_panel: PanelContainer
var material_selector: OptionButton
var material_amount: SpinBox
var creative_money: SpinBox
var selected_resource_id := "stone"
var factory_panel: PanelContainer
var os_panel: PanelContainer
var recipe_selector: OptionButton
var os_name_input: LineEdit
var os_component_selector: OptionButton
var os_graph: GraphEdit
var os_graph_counter := 0
var company_name_input: LineEdit
const RESOURCE_IDS := ["wood", "stone", "sand", "water", "gypsum", "metal", "food", "silicon", "copper", "planks", "glass", "metal_parts", "circuit", "battery", "smartphone", "limestone", "coal", "iron_ore", "copper_ore", "oil", "steel", "copper_wire", "plastic", "cement", "solar_panel", "motor", "bus"]

func _ready() -> void:
    _make_interface()

func _make_interface() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_PASS
    add_child(root)

    var top_panel := PanelContainer.new()
    top_panel.position = Vector2(18, 16)
    top_panel.custom_minimum_size = Vector2(340, 76)
    root.add_child(top_panel)
    var top_column := VBoxContainer.new()
    top_column.add_theme_constant_override("separation", 3)
    top_panel.add_child(top_column)

    status_label = Label.new()
    status_label.add_theme_font_size_override("font_size", 20)
    top_column.add_child(status_label)
    mode_label = Label.new()
    mode_label.text = "MUNDO COMPARTIDO · DÍA 1"
    mode_label.add_theme_font_size_override("font_size", 12)
    top_column.add_child(mode_label)

    var mode_row := HBoxContainer.new()
    mode_row.position = Vector2(18, 104)
    root.add_child(mode_row)
    var survival := _button("SUPERVIVENCIA", Vector2.ZERO, Vector2(166, 52))
    survival.pressed.connect(func(): mode_changed.emit(false))
    mode_row.add_child(survival)
    var creative := _button("CREATIVO", Vector2.ZERO, Vector2(128, 52))
    creative.pressed.connect(func(): mode_changed.emit(true))
    mode_row.add_child(creative)

    var family_open := _button("CREAR FAMILIA", Vector2(18, 226), Vector2(166, 50))
    family_open.pressed.connect(func():
        family_panel.visible = not family_panel.visible
        market_panel.visible = false
        factory_panel.visible = false
        os_panel.visible = false
    )
    root.add_child(family_open)

    family_panel = PanelContainer.new()
    family_panel.position = Vector2(196, 220)
    family_panel.custom_minimum_size = Vector2(280, 300)
    family_panel.visible = false
    root.add_child(family_panel)
    var family_form := VBoxContainer.new()
    family_form.add_theme_constant_override("separation", 8)
    family_panel.add_child(family_form)
    var family_title := Label.new()
    family_title.text = "NUEVA FAMILIA"
    family_title.add_theme_font_size_override("font_size", 18)
    family_form.add_child(family_title)
    family_name_input = _line_input("Apellido de la familia")
    family_form.add_child(family_name_input)
    adult_one_input = _line_input("Nombre del adulto 1")
    family_form.add_child(adult_one_input)
    adult_two_input = _line_input("Nombre del adulto 2")
    family_form.add_child(adult_two_input)
    child_input = _line_input("Nombre del hijo/a")
    family_form.add_child(child_input)
    var create_family_button := _button("AÑADIR AL MUNDO", Vector2.ZERO, Vector2(230, 48))
    create_family_button.pressed.connect(_submit_family)
    family_form.add_child(create_family_button)

    var market_open := _button("MERCADO", Vector2(18, 286), Vector2(166, 50))
    market_open.pressed.connect(func():
        market_panel.visible = not market_panel.visible
        family_panel.visible = false
        factory_panel.visible = false
        os_panel.visible = false
    )
    root.add_child(market_open)

    market_panel = PanelContainer.new()
    market_panel.position = Vector2(196, 286)
    market_panel.custom_minimum_size = Vector2(260, 170)
    market_panel.visible = false
    root.add_child(market_panel)
    var market_column := VBoxContainer.new()
    market_panel.add_child(market_column)
    var market_title := Label.new()
    market_title.text = "MERCADO LOCAL"
    market_title.add_theme_font_size_override("font_size", 16)
    market_column.add_child(market_title)
    var buy_stone := _button("COMPRAR 5 SELECCIONADO", Vector2.ZERO, Vector2(220, 48))
    buy_stone.pressed.connect(func(): market_buy_requested.emit(selected_resource_id, 5))
    market_column.add_child(buy_stone)
    var sell_stone := _button("VENDER 5 SELECCIONADO", Vector2.ZERO, Vector2(220, 48))
    sell_stone.pressed.connect(func(): market_sell_requested.emit(selected_resource_id, 5))
    market_column.add_child(sell_stone)


    var factory_open := _button("FÁBRICA", Vector2(18, 346), Vector2(166, 50))
    factory_open.pressed.connect(func():
        factory_panel.visible = not factory_panel.visible
        os_panel.visible = false
        family_panel.visible = false
        market_panel.visible = false
    )
    root.add_child(factory_open)

    factory_panel = PanelContainer.new()
    factory_panel.position = Vector2(196, 340)
    factory_panel.custom_minimum_size = Vector2(280, 290)
    factory_panel.visible = false
    root.add_child(factory_panel)
    var factory_column := VBoxContainer.new()
    factory_panel.add_child(factory_column)
    var factory_title := Label.new()
    factory_title.text = "PRODUCCIÓN INDUSTRIAL"
    factory_title.add_theme_font_size_override("font_size", 17)
    factory_column.add_child(factory_title)
    recipe_selector = OptionButton.new()
    recipe_selector.add_item("Tablones", 0)
    recipe_selector.add_item("Vidrio", 1)
    recipe_selector.add_item("Piezas metálicas", 2)
    recipe_selector.add_item("Circuito electrónico", 3)
    recipe_selector.add_item("Batería", 4)
    recipe_selector.add_item("Teléfono inteligente", 5)
    recipe_selector.add_item("Cemento", 6)
    recipe_selector.add_item("Acero", 7)
    recipe_selector.add_item("Cable de cobre", 8)
    recipe_selector.add_item("Plástico", 9)
    recipe_selector.add_item("Panel solar", 10)
    recipe_selector.add_item("Motor", 11)
    recipe_selector.add_item("Autobús", 12)
    factory_column.add_child(recipe_selector)
    var produce_button := _button("FABRICAR", Vector2.ZERO, Vector2(220, 48))
    produce_button.pressed.connect(_submit_production)
    factory_column.add_child(produce_button)
    company_name_input = _line_input("Nombre de la empresa")
    factory_column.add_child(company_name_input)
    var create_company_button := _button("FUNDAR EMPRESA · $100", Vector2.ZERO, Vector2(240, 44))
    create_company_button.pressed.connect(func(): company_create_requested.emit(company_name_input.text))
    factory_column.add_child(create_company_button)
    var hire_button := _button("CONTRATAR ADULTO", Vector2.ZERO, Vector2(240, 44))
    hire_button.pressed.connect(func(): hire_worker_requested.emit())
    factory_column.add_child(hire_button)

    var os_open := _button("DISEÑAR SISTEMA OPERATIVO", Vector2(18, 406), Vector2(210, 50))
    os_open.pressed.connect(func():
        os_panel.visible = not os_panel.visible
        factory_panel.visible = false
        family_panel.visible = false
        market_panel.visible = false
    )
    root.add_child(os_open)

    os_panel = PanelContainer.new()
    os_panel.position = Vector2(238, 170)
    os_panel.custom_minimum_size = Vector2(650, 610)
    os_panel.visible = false
    root.add_child(os_panel)
    var os_column := VBoxContainer.new()
    os_panel.add_child(os_column)
    var os_title := Label.new()
    os_title.text = "LABORATORIO DE SOFTWARE"
    os_title.add_theme_font_size_override("font_size", 16)
    os_column.add_child(os_title)
    os_name_input = _line_input("Nombre del sistema operativo")
    os_column.add_child(os_name_input)
    var create_os := _button("NUEVO PROYECTO", Vector2.ZERO, Vector2(240, 44))
    create_os.pressed.connect(func():
        _clear_os_graph()
        os_create_requested.emit(os_name_input.text)
    )
    os_column.add_child(create_os)
    os_component_selector = OptionButton.new()
    os_component_selector.add_item("Pantalla de inicio", 0)
    os_component_selector.add_item("Ajustes", 1)
    os_component_selector.add_item("Tienda de aplicaciones", 2)
    os_component_selector.add_item("Notificaciones", 3)
    os_component_selector.add_item("Gestor de archivos", 4)
    os_component_selector.add_item("Navegador", 5)
    os_component_selector.add_item("Lanzador de aplicaciones", 6)
    os_component_selector.add_item("Gestor de energía", 7)
    os_component_selector.add_item("Accesibilidad", 8)
    os_column.add_child(os_component_selector)
    var add_component := _button("AÑADIR COMPONENTE", Vector2.ZERO, Vector2(240, 44))
    add_component.pressed.connect(_submit_os_component)
    os_column.add_child(add_component)
    var compile_os := _button("COMPILAR OS", Vector2.ZERO, Vector2(240, 44))
    compile_os.pressed.connect(func(): os_compile_requested.emit())
    os_column.add_child(compile_os)
    var update_os := _button("ACTUALIZAR VERSIÓN", Vector2.ZERO, Vector2(240, 44))
    update_os.pressed.connect(func(): os_update_requested.emit())
    os_column.add_child(update_os)
    os_graph = GraphEdit.new()
    os_graph.custom_minimum_size = Vector2(600, 390)
    os_graph.right_disconnects = true
    os_graph.connection_request.connect(_on_os_graph_connection_request)
    os_column.add_child(os_graph)

    creative_tools = HBoxContainer.new()
    creative_tools.position = Vector2(168, 166)
    root.add_child(creative_tools)
    material_selector = OptionButton.new()
    material_selector.custom_minimum_size = Vector2(142, 48)
    for resource_id in RESOURCE_IDS:
        material_selector.add_item(resource_id.capitalize())
    material_selector.select(1)
    material_selector.item_selected.connect(_on_material_selected)
    material_selector.position = Vector2(18, 166)
    root.add_child(material_selector)
    material_amount = SpinBox.new()
    material_amount.min_value = 1
    material_amount.max_value = 9999
    material_amount.value = 25
    material_amount.custom_minimum_size = Vector2(94, 48)
    creative_tools.add_child(material_amount)
    var add_material := _button("AÑADIR", Vector2.ZERO, Vector2(110, 50))
    add_material.pressed.connect(func(): creative_add_requested.emit(selected_resource_id, int(material_amount.value)))
    creative_tools.add_child(add_material)
    creative_money = SpinBox.new()
    creative_money.min_value = 0
    creative_money.max_value = 1000000
    creative_money.step = 50
    creative_money.value = 250
    creative_money.prefix = "$ "
    creative_money.custom_minimum_size = Vector2(130, 48)
    creative_money.value_changed.connect(func(value: float): creative_money_changed.emit(value))
    creative_tools.add_child(creative_money)

    var build := _button("CONSTRUIR", Vector2.ZERO, Vector2(166, 64))
    build.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    build.position = Vector2(-184, -156)
    build.pressed.connect(func(): build_requested.emit())
    root.add_child(build)

    var collect := _button("RECOGER", Vector2.ZERO, Vector2(166, 58))
    collect.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    collect.position = Vector2(-184, -84)
    collect.pressed.connect(func(): collect_requested.emit())
    root.add_child(collect)

    var inventory := _button("MOCHILA", Vector2.ZERO, Vector2(166, 52))
    inventory.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    inventory.position = Vector2(-184, -220)
    inventory.pressed.connect(func(): inventory_requested.emit())
    root.add_child(inventory)

    var save_button := _button("GUARDAR", Vector2.ZERO, Vector2(112, 46))
    save_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    save_button.position = Vector2(-250, 18)
    save_button.pressed.connect(func(): save_requested.emit())
    root.add_child(save_button)
    var load_button := _button("CARGAR", Vector2.ZERO, Vector2(112, 46))
    load_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    load_button.position = Vector2(-128, 18)
    load_button.pressed.connect(func(): load_requested.emit())
    root.add_child(load_button)

    message_label = Label.new()
    message_label.anchor_left = 0.5
    message_label.anchor_right = 0.5
    message_label.anchor_top = 1.0
    message_label.anchor_bottom = 1.0
    message_label.position = Vector2(-300, -34)
    message_label.size = Vector2(600, 28)
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.add_theme_font_size_override("font_size", 18)
    root.add_child(message_label)

    joystick_base = ColorRect.new()
    joystick_base.color = Color(0.06, 0.10, 0.14, 0.48)
    joystick_base.size = Vector2(156, 156)
    joystick_base.anchor_top = 1.0
    joystick_base.anchor_bottom = 1.0
    joystick_base.position = Vector2(28, -188)
    joystick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(joystick_base)

    joystick_knob = ColorRect.new()
    joystick_knob.color = Color(0.86, 0.92, 1.0, 0.88)
    joystick_knob.size = Vector2(64, 64)
    joystick_knob.anchor_top = 1.0
    joystick_knob.anchor_bottom = 1.0
    joystick_knob.position = Vector2(74, -142)
    joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(joystick_knob)


func _submit_production() -> void:
    var recipe_ids := ["planks", "glass", "metal_parts", "circuit", "battery", "smartphone", "cement", "steel", "copper_wire", "plastic", "solar_panel", "motor", "bus"]
    var index := recipe_selector.selected
    if index >= 0 and index < recipe_ids.size():
        production_requested.emit(recipe_ids[index])


func _add_os_graph_node(component_id: String) -> void:
    if os_graph == null:
        return
    var graph_node := GraphNode.new()
    graph_node.name = "%s_%d" % [component_id, os_graph_counter]
    os_graph_counter += 1
    graph_node.title = component_id.replace("_", " ").capitalize()
    graph_node.position_offset = Vector2(24 + (os_graph_counter - 1) % 3 * 190, 24 + floori(float(os_graph_counter - 1) / 3.0) * 112)
    graph_node.custom_minimum_size = Vector2(170, 72)
    var label := Label.new()
    label.text = "Módulo del sistema"
    graph_node.add_child(label)
    graph_node.set_slot(0, true, 0, Color(0.35, 0.72, 0.95), true, 0, Color(0.45, 0.85, 0.55))
    os_graph.add_child(graph_node)

func _clear_os_graph() -> void:
    if os_graph == null:
        return
    for child in os_graph.get_children():
        child.queue_free()
    os_graph.clear_connections()
    os_graph_counter = 0

func _on_os_graph_connection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
    if from_node == to_node:
        return
    os_graph.connect_node(from_node, from_port, to_node, to_port)
    os_connection_requested.emit(str(from_node), str(to_node))

func _submit_os_component() -> void:
    var component_ids := ["home_screen", "settings", "app_store", "notifications", "file_manager", "browser", "app_grid", "power_manager", "accessibility"]
    var index := os_component_selector.selected
    if index >= 0 and index < component_ids.size():
        os_component_requested.emit(component_ids[index])
        _add_os_graph_node(component_ids[index])

func _on_material_selected(index: int) -> void:
    if index >= 0 and index < RESOURCE_IDS.size():
        selected_resource_id = RESOURCE_IDS[index]
        resource_selected.emit(selected_resource_id)

func _line_input(hint: String) -> LineEdit:
    var field := LineEdit.new()
    field.placeholder_text = hint
    field.custom_minimum_size = Vector2(240, 42)
    field.clear_button_enabled = true
    return field

func _submit_family() -> void:
    var surname := family_name_input.text.strip_edges()
    var first := adult_one_input.text.strip_edges()
    var second := adult_two_input.text.strip_edges()
    var child := child_input.text.strip_edges()
    if surname.is_empty() or first.is_empty() or second.is_empty() or child.is_empty():
        show_message("Completa los cuatro nombres.")
        return
    family_create_requested.emit(surname, first, second, child)
    family_name_input.clear()
    adult_one_input.clear()
    adult_two_input.clear()
    child_input.clear()
    family_panel.visible = false

func _button(label_text: String, pos: Vector2, dimensions: Vector2) -> Button:
    var button := Button.new()
    button.text = label_text
    button.position = pos
    button.size = dimensions
    button.custom_minimum_size = dimensions
    button.add_theme_font_size_override("font_size", 16)
    button.focus_mode = Control.FOCUS_NONE
    return button

func set_creative_tools_visible(visible: bool) -> void:
    if creative_tools:
        creative_tools.visible = visible

func update_status(is_creative: bool, money: float, items: Dictionary) -> void:
    if status_label:
        status_label.text = "%s   ·   $%s" % ["CREATIVO" if is_creative else "SUPERVIVENCIA", str(int(money))]
    if creative_money and is_creative and not creative_money.has_focus():
        creative_money.set_value_no_signal(money)

func show_message(value: String) -> void:
    if message_label:
        message_label.text = value
        await get_tree().create_timer(2.8).timeout
        if is_instance_valid(message_label):
            message_label.text = ""

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x < get_viewport().size.x * 0.20 and event.position.y > get_viewport().size.y * 0.68:
            joystick_touch = event.index
            _update_joystick(event.position)
        elif not event.pressed and event.index == joystick_touch:
            joystick_touch = -1
            joystick_value = Vector2.ZERO
            joystick_knob.position = Vector2(74, -142)
            _send_move()
    elif event is InputEventScreenDrag and event.index == joystick_touch:
        _update_joystick(event.position)

func _update_joystick(pos: Vector2) -> void:
    var center := joystick_base.global_position + joystick_base.size * 0.5
    var offset := (pos - center).limit_length(54.0)
    joystick_value = Vector2(offset.x / 54.0, offset.y / 54.0)
    joystick_knob.position = Vector2(74, -142) + offset
    _send_move()

func _send_move() -> void:
    var player := get_parent().get_node_or_null("Player")
    if player and player.has_method("set_move_vector"):
        player.call("set_move_vector", joystick_value)
