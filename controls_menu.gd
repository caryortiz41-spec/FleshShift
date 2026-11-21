extends Control
## Keyboard remapping overlay. Controller input bindings remain intact.
signal menu_closed
const SETTINGS_PATH := "user://metamorph_controls.cfg"
const ACTIONS := ["ui_left", "ui_right", "ui_up", "attack", "morph", "super", "restart"]
const NAMES := ["Move left", "Move right", "Jump / glide", "Attack", "Transform", "Super move", "Restart stage"]
const DEFAULT_KEYS := [KEY_A, KEY_D, KEY_SPACE, KEY_J, KEY_K, KEY_L, KEY_R]
# These keys choose late-game forms even when the normal action keys are remapped.
const RESERVED_HERO_KEYS := [KEY_F,KEY_G,KEY_H,KEY_V,KEY_N,KEY_M]
const RESERVED_HERO_NAMES := "F / G / H / V / N / M"
var _key_buttons: Dictionary = {}
var _waiting_action: String = ""
var _message: Label
var _summary: Label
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
        if key <= 0 or key == KEY_ESCAPE or key == KEY_SHIFT or key in RESERVED_HERO_KEYS:
            continue
        if key in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0,
                  KEY_KP_1,KEY_KP_2,KEY_KP_3,KEY_KP_4,KEY_KP_5,KEY_KP_6,KEY_KP_7,KEY_KP_8,KEY_KP_9,KEY_KP_0]:
            continue
        var conflict:bool=false
        for other in ACTIONS:
            if other!=ACTIONS[i] and _key_bound_to_action(StringName(other),key):
                conflict=true
                break
        if not conflict:
            _replace_keyboard_binding(action, key)

static func _key_bound_to_action(action:StringName,key:int)->bool:
    # One action may own multiple physical keys: jump defaults to Space + W.
    for event in InputMap.action_get_events(action):
        if event is InputEventKey and (event as InputEventKey).physical_keycode==key:
            return true
    return false

static func _replace_keyboard_binding(action: StringName, key: int) -> void:
    for event in InputMap.action_get_events(action):
        if event is InputEventKey:
            InputMap.action_erase_event(action, event)
    var binding := InputEventKey.new()
    binding.physical_keycode = key
    InputMap.action_add_event(action, binding)
    # The original jump layout includes both Space and W. Restore both
    # when the primary jump binding is Space; remapping to another key
    # intentionally removes the old Space/W keys.
    if action == &"ui_up" and key == KEY_SPACE:
        var secondary := InputEventKey.new()
        secondary.physical_keycode = KEY_W
        InputMap.action_add_event(action, secondary)

# Fixed default hero slots are separate from custom action bindings.
# Both the number row and numpad trigger the same numbered forms.
static func install_hero_shortcuts() -> void:
    if not InputMap.has_action(&"dodge"):
        InputMap.add_action(&"dodge")
    var dodge_key := InputEventKey.new()
    dodge_key.physical_keycode=KEY_SHIFT
    if not InputMap.action_has_event(&"dodge",dodge_key):
        InputMap.action_add_event(&"dodge",dodge_key)
    for i in range(16):
        var action := StringName("hero_%d" % (i+1))
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        var normal_key:int=KEY_M if i==15 else (KEY_N if i==14 else (KEY_V if i==13 else (KEY_H if i==12 else (KEY_G if i==11 else (KEY_F if i==10 else (KEY_0 if i==9 else KEY_1+i))))))
        var keypad_key:int=KEY_M if i==15 else (KEY_N if i==14 else (KEY_V if i==13 else (KEY_H if i==12 else (KEY_G if i==11 else (KEY_F if i==10 else (KEY_KP_0 if i==9 else KEY_KP_1+i))))))
        for key in [normal_key,keypad_key]:
            var event := InputEventKey.new()
            event.physical_keycode=key
            if not InputMap.action_has_event(action,event):
                InputMap.action_add_event(action,event)

func open_menu() -> void:
    _waiting_action = ""
    _refresh()
    visible = true
    get_tree().paused = true
    _message.text = "1-9/0/F/G/H/V/N/M switch heroes; K cycles; Human uses Shift to dodge. ESC closes."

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
    if key == KEY_SHIFT:
        _message.text = "Shift is reserved for Human's dodge."
        return
    if key in RESERVED_HERO_KEYS:
        _message.text = "Reserved hero selection keys: %s." % RESERVED_HERO_NAMES
        return
    if key in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0,
               KEY_KP_1,KEY_KP_2,KEY_KP_3,KEY_KP_4,KEY_KP_5,KEY_KP_6,KEY_KP_7,KEY_KP_8,KEY_KP_9,KEY_KP_0]:
        _message.text = "Number keys 1-9 and 0 are reserved for direct hero selection."
        return
    for action in ACTIONS:
        if action != _waiting_action and _key_bound_to_action(StringName(action),key):
            _message.text = "That key is already assigned to %s. Choose another." % NAMES[ACTIONS.find(action)]
            return
    var changed_action := _waiting_action
    _replace_keyboard_binding(StringName(changed_action), key)
    var save_result := _save_bindings()
    _waiting_action = ""
    _refresh()
    if save_result == OK:
        _message.text = "Saved: %s is now %s. Yellow keys are customized." % [
            NAMES[ACTIONS.find(changed_action)],OS.get_keycode_string(key)]
    else:
        _message.text = "Key changed for this session, but saving failed: " + error_string(save_result)

func _begin_rebind(action: String) -> void:
    _waiting_action = action
    _refresh()
    _message.text = "Press a new key for %s (ESC to cancel)." % NAMES[ACTIONS.find(action)]

func _key_for_action(action: String) -> int:
    for event in InputMap.action_get_events(StringName(action)):
        if event is InputEventKey:
            return (event as InputEventKey).physical_keycode
    return 0

func _save_bindings() -> Error:
    var config := ConfigFile.new()
    for action in ACTIONS:
        config.set_value("keyboard", action, _key_for_action(action))
    var result := config.save(SETTINGS_PATH)
    if result != OK:
        push_warning("Unable to save controls: " + error_string(result))
    return result

func _reset_defaults() -> void:
    var change_list: Array[String] = []
    for i in range(ACTIONS.size()):
        var existing := _key_for_action(ACTIONS[i])
        if existing != DEFAULT_KEYS[i]:
            change_list.append("%s: %s -> %s" % [
                NAMES[i],OS.get_keycode_string(existing),OS.get_keycode_string(DEFAULT_KEYS[i])])
        _replace_keyboard_binding(StringName(ACTIONS[i]), DEFAULT_KEYS[i])
    var save_result := _save_bindings()
    _waiting_action = ""
    _refresh()
    if save_result != OK:
        _message.text = "Defaults active for this session, but saving failed: " + error_string(save_result)
    elif change_list.is_empty():
        _message.text = "Already at defaults. No changes needed. W and Space both jump."
    else:
        _message.text = "Restored and saved %d default key(s): %s" % [
            change_list.size(),", ".join(change_list)]

func _refresh() -> void:
    var custom_count := 0
    for i in range(ACTIONS.size()):
        var action: String = ACTIONS[i]
        var button: Button = _key_buttons[action]
        var key := _key_for_action(action)
        var is_default: bool = key == DEFAULT_KEYS[i]
        if not is_default:
            custom_count += 1
        button.text = "PRESS KEY..." if action == _waiting_action else (
            "%s  [default]" % OS.get_keycode_string(key) if is_default else
            "%s  [changed]" % OS.get_keycode_string(key))
        button.add_theme_color_override("font_color", Color("c5ffd4") if is_default else Color("ffe29a"))
    if _summary != null:
        _summary.text = "1-9/0 select heroes / K cycles / 7 keys at default" if custom_count == 0 else (
            "%d customized key(s) highlighted in yellow" % custom_count)

func _build_menu() -> void:
    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0.018, 0.014, 0.035, 0.92)
    shade.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(shade)
    _menu_panel = PanelContainer.new()
    _menu_panel.position = Vector2(315, 14)
    _menu_panel.custom_minimum_size = Vector2(520, 583)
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
    _summary = Label.new()
    _summary.text = "Click a key to change it. Gamepads are unchanged."
    _summary.add_theme_font_size_override("font_size", 13)
    _summary.add_theme_color_override("font_color", Color("c5ffd4"))
    stack.add_child(_summary)
    var hero_legend := Label.new()
    hero_legend.text = "1 Human (Shift dodge)    2 Wolf    3 Golem    4 Phoenix\n5 Parasite    6 Wind-Up    7 Leviathan    8 Spore Titan    9 Gravity Beast    0 Ink Demon    F Chrono Phantom    G Mirror Wraith    H Glutton Beast    V Bone Colossus    N Molten Juggernaut    M Chimera Prime"
    hero_legend.add_theme_font_size_override("font_size",13)
    hero_legend.add_theme_color_override("font_color",Color("bcebd0"))
    stack.add_child(hero_legend)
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
        button.custom_minimum_size = Vector2(170, 35)
        button.pressed.connect(_begin_rebind.bind(ACTIONS[i]))
        row.add_child(button)
        _key_buttons[ACTIONS[i]] = button
    _message = Label.new()
    _message.custom_minimum_size = Vector2(455, 78)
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
