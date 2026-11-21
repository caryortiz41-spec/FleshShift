extends Control
## Keyboard remapping overlay. Controller input bindings remain intact.
signal menu_closed
const SETTINGS_PATH := "user://metamorph_controls.cfg"
const ACTIONS := ["ui_left", "ui_right", "ui_up", "attack", "morph", "super", "restart"]
const NAMES := ["Move left", "Move right", "Jump / glide", "Attack", "Transform", "Super move", "Restart stage"]
const DEFAULT_KEYS := [KEY_A, KEY_D, KEY_SPACE, KEY_J, KEY_K, KEY_L, KEY_R]
var _key_buttons: Dictionary = {}
var _waiting_action: String = ""
var _message: Label
var _menu_panel: PanelContainer

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_STOP
    visible = false
    _build_menu()

static func apply_saved_bindings() -> void:
    var config := ConfigFile.new()
    if config.load(SETTINGS_PATH) != OK:
        return
    for i in range(ACTIONS.size()):
        var action: StringName = StringName(ACTIONS[i])
        var key: int = int(config.get_value("keyboard", ACTIONS[i], DEFAULT_KEYS[i]))
        if key <= 0 or key == KEY_ESCAPE:
            continue
        _replace_keyboard_binding(action, key)

static func _replace_keyboard_binding(action: StringName, key: int) -> void:
    for event in InputMap.action_get_events(action):
        if event is InputEventKey:
            InputMap.action_erase_event(action, event)
    var binding := InputEventKey.new()
    binding.physical_keycode = key
    InputMap.action_add_event(action, binding)

func open_menu() -> void:
    _waiting_action = ""
    _refresh()
    visible = true
    get_tree().paused = true
    _message.text = "Select an action, then press a key. ESC always closes this menu."

func close_menu() -> void:
    _waiting_action = ""
    visible = false
    get_tree().paused = false
    menu_closed.emit()

func _input(event: InputEvent) -> void:
    if not visible or not event is InputEventKey or not event.pressed or event.echo:
        return
    get_viewport().set_input_as_handled()
    var key_event := event as InputEventKey
    var key: int = key_event.physical_keycode
    if key == KEY_ESCAPE:
        if _waiting_action != "":
            _waiting_action = ""
            _refresh()
            _message.text = "Key change cancelled."
        else:
            close_menu()
        return
    if _waiting_action == "":
        return
    if key <= 0:
        _message.text = "Please use a physical keyboard key."
        return
    for action in ACTIONS:
        if action != _waiting_action and _key_for_action(action) == key:
            _message.text = "That key is already assigned to %s. Choose another." % NAMES[ACTIONS.find(action)]
            return
    _replace_keyboard_binding(StringName(_waiting_action), key)
    _save_bindings()
    _waiting_action = ""
    _refresh()
    _message.text = "Saved! Your new key works immediately."

func _begin_rebind(action: String) -> void:
    _waiting_action = action
    _refresh()
    _message.text = "Press a new key for %s (ESC to cancel)." % NAMES[ACTIONS.find(action)]

func _key_for_action(action: String) -> int:
    for event in InputMap.action_get_events(StringName(action)):
        if event is InputEventKey:
            return (event as InputEventKey).physical_keycode
    return 0

func _save_bindings() -> void:
    var config := ConfigFile.new()
    for action in ACTIONS:
        config.set_value("keyboard", action, _key_for_action(action))
    var result := config.save(SETTINGS_PATH)
    if result != OK:
        push_warning("Unable to save controls: " + error_string(result))

func _reset_defaults() -> void:
    for i in range(ACTIONS.size()):
        _replace_keyboard_binding(StringName(ACTIONS[i]), DEFAULT_KEYS[i])
    _save_bindings()
    _waiting_action = ""
    _refresh()
    _message.text = "Original keyboard controls restored and saved."

func _refresh() -> void:
    for action in ACTIONS:
        var button: Button = _key_buttons[action]
        button.text = "PRESS KEY..." if action == _waiting_action else OS.get_keycode_string(_key_for_action(action))

func _build_menu() -> void:
    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0.018, 0.014, 0.035, 0.92)
    shade.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(shade)
    _menu_panel = PanelContainer.new()
    _menu_panel.position = Vector2(315, 44)
    _menu_panel.custom_minimum_size = Vector2(520, 545)
    var style := StyleBoxFlat.new()
    style.bg_color = Color("1c1d30")
    style.border_color = Color("b9c6d9")
    style.set_border_width_all(2)
    style.set_corner_radius_all(12)
    style.set_content_margin_all(20)
    _menu_panel.add_theme_stylebox_override("panel", style)
    add_child(_menu_panel)
    var stack := VBoxContainer.new()
    stack.add_theme_constant_override("separation", 10)
    _menu_panel.add_child(stack)
    var title := Label.new()
    title.text = "FLESHSHIFT  /  KEY BINDINGS"
    title.add_theme_font_size_override("font_size", 23)
    title.add_theme_color_override("font_color", Color("e8ebff"))
    stack.add_child(title)
    var intro := Label.new()
    intro.text = "Click a key to change it. Gamepads keep their original controls."
    intro.add_theme_font_size_override("font_size", 13)
    stack.add_child(intro)
    for i in range(ACTIONS.size()):
        var row := HBoxContainer.new()
        row.add_theme_constant_override("separation", 12)
        stack.add_child(row)
        var name := Label.new()
        name.text = NAMES[i]
        name.custom_minimum_size = Vector2(280, 35)
        name.add_theme_font_size_override("font_size", 16)
        row.add_child(name)
        var button := Button.new()
        button.custom_minimum_size = Vector2(155, 35)
        button.pressed.connect(_begin_rebind.bind(ACTIONS[i]))
        row.add_child(button)
        _key_buttons[ACTIONS[i]] = button
    _message = Label.new()
    _message.custom_minimum_size = Vector2(455, 46)
    _message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _message.add_theme_color_override("font_color", Color("f6d39d"))
    stack.add_child(_message)
    var footer := HBoxContainer.new()
    footer.add_theme_constant_override("separation", 14)
    stack.add_child(footer)
    var reset := Button.new()
    reset.text = "Restore defaults"
    reset.custom_minimum_size = Vector2(195, 38)
    reset.pressed.connect(_reset_defaults)
    footer.add_child(reset)
    var resume := Button.new()
    resume.text = "Resume (Esc)"
    resume.custom_minimum_size = Vector2(195, 38)
    resume.pressed.connect(close_menu)
    footer.add_child(resume)
