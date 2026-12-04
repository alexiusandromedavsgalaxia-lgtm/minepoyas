extends CanvasLayer

signal mode_changed(is_creative: bool)
signal build_requested
signal inventory_requested
signal collect_requested
signal creative_add_requested
signal save_requested
signal load_requested

var status_label: Label
var message_label: Label
var joystick_touch := -1
var joystick_value := Vector2.ZERO
var joystick_base: ColorRect
var joystick_knob: ColorRect
var creative_tools: Control
var mode_label: Label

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

    creative_tools = HBoxContainer.new()
    creative_tools.position = Vector2(18, 166)
    root.add_child(creative_tools)
    var add_material := _button("+25 MATERIAL", Vector2.ZERO, Vector2(166, 50))
    add_material.pressed.connect(func(): creative_add_requested.emit())
    creative_tools.add_child(add_material)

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

func _button(label_text: String, pos: Vector2, dimensions: Vector2) -> Button:
    var button := Button.new()
    button.text = label_text
    button.position = pos
    button.size = dimensions
    button.add_theme_font_size_override("font_size", 16)
    button.focus_mode = Control.FOCUS_NONE
    return button

func set_creative_tools_visible(visible: bool) -> void:
    if creative_tools:
        creative_tools.visible = visible

func update_status(is_creative: bool, money: float, items: Dictionary) -> void:
    if status_label:
        status_label.text = "%s   ·   $%s" % ["CREATIVO" if is_creative else "SUPERVIVENCIA", str(int(money))]

func show_message(value: String) -> void:
    if message_label:
        message_label.text = value
        await get_tree().create_timer(2.8).timeout
        if is_instance_valid(message_label):
            message_label.text = ""

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x < get_viewport().size.x * 0.42 and event.position.y > get_viewport().size.y * 0.48:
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
        player.set_move_vector(joystick_value)
