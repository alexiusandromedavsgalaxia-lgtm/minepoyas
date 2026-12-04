extends CanvasLayer

signal mode_changed(is_creative: bool)
signal build_requested
signal inventory_requested

var status_label: Label
var message_label: Label
var joystick_touch := -1
var joystick_value := Vector2.ZERO
var joystick_base: ColorRect
var joystick_knob: ColorRect

func _ready() -> void:
    _make_interface()

func _make_interface() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)
    status_label = Label.new()
    status_label.position = Vector2(24, 18)
    status_label.add_theme_font_size_override("font_size", 22)
    root.add_child(status_label)

    var survival := _button("SUPERVIVENCIA", Vector2(24, 62), Vector2(190, 54))
    survival.pressed.connect(func(): mode_changed.emit(false))
    root.add_child(survival)
    var creative := _button("CREATIVO", Vector2(224, 62), Vector2(150, 54))
    creative.pressed.connect(func(): mode_changed.emit(true))
    root.add_child(creative)

    var build := _button("CONSTRUIR", Vector2(-210, -160), Vector2(180, 66))
    build.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    build.position = Vector2(-210, -160)
    build.pressed.connect(func(): build_requested.emit())
    root.add_child(build)

    var inventory := _button("INVENTARIO", Vector2(-210, -82), Vector2(180, 58))
    inventory.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    inventory.position = Vector2(-210, -82)
    inventory.pressed.connect(func(): inventory_requested.emit())
    root.add_child(inventory)

    message_label = Label.new()
    message_label.anchor_left = 0.5
    message_label.anchor_right = 0.5
    message_label.anchor_top = 1.0
    message_label.anchor_bottom = 1.0
    message_label.position = Vector2(-260, -55)
    message_label.size = Vector2(520, 40)
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.add_theme_font_size_override("font_size", 18)
    root.add_child(message_label)

    joystick_base = ColorRect.new()
    joystick_base.color = Color(0.08, 0.12, 0.16, 0.38)
    joystick_base.size = Vector2(150, 150)
    joystick_base.anchor_top = 1.0
    joystick_base.anchor_bottom = 1.0
    joystick_base.position = Vector2(32, -182)
    root.add_child(joystick_base)

    joystick_knob = ColorRect.new()
    joystick_knob.color = Color(0.85, 0.92, 1.0, 0.8)
    joystick_knob.size = Vector2(62, 62)
    joystick_knob.anchor_top = 1.0
    joystick_knob.anchor_bottom = 1.0
    joystick_knob.position = Vector2(76, -138)
    root.add_child(joystick_knob)

func _button(label_text: String, pos: Vector2, dimensions: Vector2) -> Button:
    var button := Button.new()
    button.text = label_text
    button.position = pos
    button.size = dimensions
    button.add_theme_font_size_override("font_size", 18)
    return button

func update_status(is_creative: bool, money: float, items: Dictionary) -> void:
    if status_label:
        status_label.text = "%s  ·  $%s" % ["CREATIVO" if is_creative else "SUPERVIVENCIA", str(int(money))]

func show_message(value: String) -> void:
    if message_label:
        message_label.text = value
        get_tree().create_timer(2.5).timeout.connect(func(): message_label.text = "")

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x < get_viewport().size.x * 0.42 and event.position.y > get_viewport().size.y * 0.48:
            joystick_touch = event.index
            _update_joystick(event.position)
        elif not event.pressed and event.index == joystick_touch:
            joystick_touch = -1
            joystick_value = Vector2.ZERO
            joystick_knob.position = Vector2(76, -138)
            _send_move()
    elif event is InputEventScreenDrag and event.index == joystick_touch:
        _update_joystick(event.position)

func _update_joystick(pos: Vector2) -> void:
    var center := joystick_base.global_position + joystick_base.size * 0.5
    var offset := (pos - center).limit_length(52.0)
    joystick_value = Vector2(offset.x / 52.0, offset.y / 52.0)
    joystick_knob.position = Vector2(76, -138) + offset
    _send_move()

func _send_move() -> void:
    var player := get_parent().get_node_or_null("Player")
    if player and player.has_method("set_move_vector"):
        player.set_move_vector(joystick_value)
