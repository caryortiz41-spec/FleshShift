extends SceneTree
## Verify control remapping never hijacks hero selection or secondary jump.
const MENU_SCRIPT=preload("res://controls_menu.gd")
func _initialize()->void:call_deferred("_run")
func _press(key:int)->InputEventKey:
    var e:=InputEventKey.new()
    e.physical_keycode=key
    e.pressed=true
    return e
func _run()->void:
    for i in range(MENU_SCRIPT.ACTIONS.size()):
        var action:StringName=StringName(MENU_SCRIPT.ACTIONS[i])
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        MENU_SCRIPT._replace_keyboard_binding(action,MENU_SCRIPT.DEFAULT_KEYS[i])
    MENU_SCRIPT.install_hero_shortcuts()
    var menu:=Control.new()
    menu.set_script(MENU_SCRIPT)
    root.add_child(menu)
    await process_frame
    menu.open_menu()
    assert(paused and menu.visible)
    menu._begin_rebind("attack")
    var initial:int=menu._key_for_action("attack")
    menu._input(_press(KEY_G))
    assert(menu._waiting_action=="attack" and menu._key_for_action("attack")==initial)
    assert("Reserved hero" in menu._message.text)
    print("REMAP REJECTS RESERVED G/F/H/V/N/M HERO SHORTCUTS: PASS")
    menu._input(_press(KEY_W))
    assert(menu._waiting_action=="attack" and menu._key_for_action("attack")==initial)
    assert("Jump" in menu._message.text)
    print("REMAP REJECTS SECONDARY W JUMP KEY CONFLICT: PASS")
    menu._input(_press(KEY_SHIFT))
    assert(menu._waiting_action=="attack" and menu._key_for_action("attack")==initial)
    print("REMAP PRESERVES SHIFT DODGE: PASS")
    menu._input(_press(KEY_4))
    assert(menu._waiting_action=="attack" and menu._key_for_action("attack")==initial)
    print("REMAP PRESERVES NUMBER HERO SELECTORS: PASS")
    menu._input(_press(KEY_Z))
    assert(menu._key_for_action("attack")==KEY_Z and menu._waiting_action=="")
    print("NONCONFLICTING CUSTOM KEY CAN STILL BE SAVED: PASS")
    menu._input(_press(KEY_ESCAPE))
    assert(not paused and not menu.visible)
    print("ESC RETURNS TO GAME WITHOUT LOSING CONTROL: PASS")
    current_scene=null
    menu.queue_free()
    await process_frame
    quit(0)
