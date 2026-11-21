extends Control
## Zero-cost title presentation. No progress mutations occur on this screen.
const PROGRESS = preload("res://progress.gd")
const CHAPTERS:PackedStringArray = [
    "main","toybox","ocean","spore","gravity","library",
    "clockwork","mirror","sugar","graveyard","forge","void"
]
const CHAPTER_NAMES:PackedStringArray = [
    "THE LIVING WORLD","THE FORGOTTEN TOYBOX","ABYSSAL OCEAN",
    "SPORE EMPIRE","INVERTED KINGDOM","THE UNWRITTEN LIBRARY",
    "CLOCKWORK WASTELAND","MIRROR REALM","THE SUGAR NIGHTMARE",
    "THE BONE GRAVEYARD","THE FORGE","THE END OF EVERYTHING"
]
const VICTORIES:PackedStringArray = [
    "boss_defeated","dollmaker_defeated","skywhale_defeated",
    "spore_queen_defeated","inverted_monarch_defeated",
    "unwritten_author_defeated","last_clockkeeper_defeated",
    "other_self_defeated","confectioner_defeated",
    "bone_cathedral_defeated","first_smith_defeated","unmaking_defeated"
]
const CHECKPOINTS:PackedStringArray = [
    "checkpoint","toybox_checkpoint","ocean_checkpoint","spore_checkpoint",
    "gravity_checkpoint","library_checkpoint","clockwork_checkpoint",
    "mirror_checkpoint","sugar_checkpoint","graveyard_checkpoint",
    "forge_checkpoint","void_checkpoint"
]
const REWARDS:PackedStringArray = [
    "parasite","windup","leviathan","spore","gravity","ink","chrono",
    "mirror","glutton","bone","molten","chimera"
]
const BG = Color("0b0e1a")
const GOLD = Color("f4d9a4")
const BLUE = Color("79deec")
var elapsed:float=0.0
var resume_chapter:int=0
var details:Label
var info:Label
var help_panel:PanelContainer
var resume_button:Button
var _resuming:bool=false

static func chapter_from_save(data:Dictionary)->int:
    # Look for proven progress, not a guessed 'latest chapter'. Boss defeat
    # unlocks the next world, checkpoints/pickups prove presence in one.
    var best:int=0
    for i in range(CHAPTERS.size()):
        if int(data.get(CHECKPOINTS[i],0))>0 or bool(data.get(REWARDS[i],false)):
            best=maxi(best,i)
        if bool(data.get(VICTORIES[i],false)):
            best=maxi(best,mini(i+1,CHAPTERS.size()-1))
    if bool(data.get("world_complete",false)):
        best=maxi(best,1)
    return best

func _ready()->void:
    mouse_filter=Control.MOUSE_FILTER_STOP
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    resume_chapter=chapter_from_save(PROGRESS.load_progress())
    _create_ui()
    queue_redraw()

func _process(delta:float)->void:
    elapsed+=delta
    queue_redraw()

func _draw()->void:
    var w:float=size.x
    var h:float=size.y
    draw_rect(Rect2(Vector2.ZERO,size),BG)
    # An original multi-layered transformation motif; purely procedural.
    var center:Vector2=Vector2(w*.76,h*.46)
    for ring in range(5):
        var radius:float=91+ring*37
        draw_arc(center,radius,0,TAU,70,
            Color(.29+.07*ring,.19,.4+.05*ring,.23-ring*.025),2.5,true)
    for shard in range(22):
        var angle:float=TAU*float(shard)/22.0+elapsed*(.06 if shard%2 else -.04)
        var distance:float=103+float(shard%5)*34
        var pt:Vector2=center+Vector2.from_angle(angle)*distance
        var size_f:float=8+float(shard%4)*5
        draw_colored_polygon(PackedVector2Array([
            pt+Vector2(-size_f*.6,-size_f),pt+Vector2(size_f*.7,-size_f*.2),
            pt+Vector2(-size_f*.3,size_f)]),
            Color(.4,.48,.72,.13+float(shard%3)*.045))
    var breathe:float=sin(elapsed*2.2)*5
    draw_colored_polygon(PackedVector2Array([
        center+Vector2(-76,-55+breathe),
        center+Vector2(-18,-132+breathe),
        center+Vector2(47,-121+breathe),
        center+Vector2(88,-28+breathe),
        center+Vector2(74,84+breathe),
        center+Vector2(0,130+breathe),
        center+Vector2(-84,69+breathe)]),Color("343250"))
    draw_colored_polygon(PackedVector2Array([
        center+Vector2(-55,-41+breathe),
        center+Vector2(-11,-107+breathe),
        center+Vector2(12,96+breathe),
        center+Vector2(-52,53+breathe)]),Color("68658d"))
    draw_colored_polygon(PackedVector2Array([
        center+Vector2(18,-99+breathe),
        center+Vector2(68,-24+breathe),
        center+Vector2(57,60+breathe),
        center+Vector2(20,98+breathe)]),Color("494c71"))
    for horn in [-1.0,1.0]:
        draw_colored_polygon(PackedVector2Array([
            center+Vector2(horn*40,-98+breathe),
            center+Vector2(horn*83,-176+breathe),
            center+Vector2(horn*61,-92+breathe)]),Color("9e9ab6"))
    for eye_x in [-29.0,-9.0,11.0,31.0]:
        draw_circle(center+Vector2(eye_x,-47+breathe),5.2,
            Color("a4f5de") if eye_x<0 else Color("f8c68c"))
    draw_circle(center+Vector2(0,5+breathe),30,Color("9184c5"))
    draw_circle(center+Vector2(0,5+breathe),19,Color("201c38"))
    draw_circle(center+Vector2(0,5+breathe),10+sin(elapsed*3)*2,BLUE)
    for spark in range(12):
        var angle:float=TAU*float(spark)/12.0+elapsed*.3
        var v:Vector2=Vector2.from_angle(angle)
        draw_line(center+Vector2(0,5)+v*30,center+Vector2(0,5)+v*53,
            Color(.53,.95,.79,.42),3,true)
    draw_line(Vector2(0,h-64),Vector2(w,h-64),Color("676179"),1,true)

func _create_ui()->void:
    var header:=Label.new()
    header.text="F L E S H S H I F T"
    header.position=Vector2(72,68)
    header.size=Vector2(720,79)
    header.add_theme_font_size_override("font_size",51)
    header.add_theme_color_override("font_color",GOLD)
    header.add_theme_color_override("font_shadow_color",Color("100b1b"))
    header.add_theme_constant_override("shadow_offset_x",4)
    header.add_theme_constant_override("shadow_offset_y",5)
    add_child(header)
    var sub:=Label.new()
    sub.text="BECOME SOMETHING MORE"
    sub.position=Vector2(77,149)
    sub.size=Vector2(520,38)
    sub.add_theme_font_size_override("font_size",18)
    sub.add_theme_color_override("font_color",BLUE)
    add_child(sub)
    var panel:=PanelContainer.new()
    panel.position=Vector2(72,219)
    panel.custom_minimum_size=Vector2(399,302)
    panel.size=panel.custom_minimum_size
    var backdrop:=StyleBoxFlat.new()
    backdrop.bg_color=Color(.07,.075,.12,.92)
    backdrop.border_color=Color("84748d")
    backdrop.set_border_width_all(1)
    backdrop.set_corner_radius_all(12)
    backdrop.set_content_margin_all(17)
    panel.add_theme_stylebox_override("panel",backdrop)
    add_child(panel)
    var stack:=VBoxContainer.new()
    stack.add_theme_constant_override("separation",10)
    panel.add_child(stack)
    resume_button=_make_button("CONTINUE",true)
    resume_button.pressed.connect(_continue_game)
    stack.add_child(resume_button)
    details=Label.new()
    details.text="WORLD %02d  /  %s" % [
        resume_chapter+1, CHAPTER_NAMES[resume_chapter]]
    details.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    details.add_theme_font_size_override("font_size",12)
    details.add_theme_color_override("font_color",Color("e1cbad"))
    details.custom_minimum_size=Vector2(350,40)
    stack.add_child(details)
    var first:=_make_button("PLAY WORLD I",false)
    first.pressed.connect(func():_open_chapter(0))
    stack.add_child(first)
    var controls:=_make_button("HOW TO PLAY",false)
    controls.pressed.connect(_toggle_help)
    stack.add_child(controls)
    var quit_button:=_make_button("QUIT",false)
    quit_button.pressed.connect(func():get_tree().quit())
    stack.add_child(quit_button)
    info=Label.new()
    info.text="12 WORLDS    ·    16 FORMS    ·    ONE LAST EVOLUTION"
    info.position=Vector2(75,548)
    info.size=Vector2(850,34)
    info.add_theme_font_size_override("font_size",15)
    info.add_theme_color_override("font_color",Color("bbb4c6"))
    add_child(info)
    _create_help_panel()

func _make_button(caption:String,emphasis:bool)->Button:
    var button:=Button.new()
    button.text=caption
    button.custom_minimum_size=Vector2(356,39)
    button.focus_mode=Control.FOCUS_ALL
    button.add_theme_font_size_override("font_size",17 if emphasis else 15)
    button.add_theme_color_override("font_color",GOLD if emphasis else Color("e7e0eb"))
    button.add_theme_color_override("font_hover_color",Color("b4f2ee"))
    var style:=StyleBoxFlat.new()
    style.bg_color=Color("2a273f") if emphasis else Color("1b1c2e")
    style.border_color=Color("8e85b2") if emphasis else Color("474355")
    style.set_border_width_all(1)
    style.set_corner_radius_all(7)
    style.set_content_margin_all(5)
    button.add_theme_stylebox_override("normal",style)
    var hover:StyleBoxFlat=style.duplicate()
    hover.bg_color=Color("393956")
    hover.border_color=BLUE
    button.add_theme_stylebox_override("hover",hover)
    button.add_theme_stylebox_override("focus",hover)
    return button

func _create_help_panel()->void:
    help_panel=PanelContainer.new()
    help_panel.position=Vector2(498,222)
    help_panel.custom_minimum_size=Vector2(575,305)
    help_panel.size=help_panel.custom_minimum_size
    var style:=StyleBoxFlat.new()
    style.bg_color=Color(.08,.09,.15,.97)
    style.border_color=BLUE
    style.set_border_width_all(1)
    style.set_corner_radius_all(10)
    style.set_content_margin_all(19)
    help_panel.add_theme_stylebox_override("panel",style)
    add_child(help_panel)
    var text:=Label.new()
    text.text="CONTROLS\n\nA / D  Move      SPACE / W  Jump\nJ  Attack        K  Change form\nL  Super move    SHIFT  Human dodge\n1–0, F G H V N M  Choose unlocked form\nESC  Controls and pause in game\n\nEarn forms and grow stronger in each world.\nProgress saves automatically at checkpoints.\nPLAY WORLD I does not erase your progress."
    text.add_theme_font_size_override("font_size",17)
    text.add_theme_color_override("font_color",Color("e5deef"))
    text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    help_panel.add_child(text)
    help_panel.hide()

func _toggle_help()->void:
    help_panel.visible=not help_panel.visible

func _continue_game()->void:
    _open_chapter(resume_chapter)

func _open_chapter(index:int)->void:
    if _resuming:
        return
    if index<0 or index>=CHAPTERS.size():
        return
    _resuming=true
    get_tree().call_deferred("change_scene_to_file",
        "res://%s.tscn"%CHAPTERS[index])

func _unhandled_key_input(event:InputEvent)->void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode==KEY_ENTER and not _resuming:
            _continue_game()
        elif event.keycode==KEY_ESCAPE and help_panel.visible:
            help_panel.hide()
            get_viewport().set_input_as_handled()
