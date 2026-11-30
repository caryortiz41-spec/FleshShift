extends Control
## Zero-cost title presentation. No progress mutations occur on this screen.
const PROGRESS = preload("res://progress.gd")
# Original layered raster artwork, generated locally via tools/generate_title_art.py.
const TITLE_PAINTING:Texture2D=preload("res://assets/title/title_painting.png")
const TITLE_LOGO:Texture2D=preload("res://assets/title/fleshshift_logo.png")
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
var chapter_panel:PanelContainer
var chapter_buttons:Array[Button]=[]
var resume_button:Button
var chapter_select_button:Button
var help_button:Button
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
    # Full-bleed illustrated game art instead of the old geometric placeholder.
    draw_texture_rect(TITLE_PAINTING,Rect2(Vector2.ZERO,size),false)
    var center:Vector2=Vector2(size.x*.78,size.y*.56)
    for mote in range(18):
        var a:float=TAU*float(mote)/18.0+elapsed*(.1 if mote%2==0 else -.07)
        var r:float=109+float(mote%4)*34+sin(elapsed*1.3+mote)*4
        var pt:Vector2=center+Vector2.from_angle(a)*r
        draw_circle(pt,1.2+float(mote%3)*.5,
            Color(.53,.91,.83,.16+.17*absf(sin(elapsed*1.1+mote))))
    draw_line(Vector2(0,size.y-63),Vector2(size.x,size.y-63),
        Color(.56,.54,.6,.45),1.0,true)

func _create_ui()->void:
    var header:=TextureRect.new()
    header.texture=TITLE_LOGO
    header.position=Vector2(62,62)
    header.size=Vector2(575,85)
    header.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    header.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    header.mouse_filter=Control.MOUSE_FILTER_IGNORE
    add_child(header)
    var sub:=Label.new()
    sub.text="BECOME SOMETHING MORE"
    sub.position=Vector2(77,158)
    sub.size=Vector2(520,38)
    sub.add_theme_font_size_override("font_size",16)
    sub.add_theme_color_override("font_color",BLUE)
    add_child(sub)
    var panel:=PanelContainer.new()
    panel.position=Vector2(72,205)
    panel.custom_minimum_size=Vector2(399,342)
    panel.size=panel.custom_minimum_size
    var backdrop:=StyleBoxFlat.new()
    backdrop.bg_color=Color(.045,.05,.085,.95)
    backdrop.border_color=Color("8d8692")
    backdrop.set_border_width_all(1)
    backdrop.set_corner_radius_all(12)
    backdrop.set_content_margin_all(17)
    panel.add_theme_stylebox_override("panel",backdrop)
    add_child(panel)
    var stack:=VBoxContainer.new()
    stack.add_theme_constant_override("separation",7)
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
    var chapters:=_make_button("CHAPTER SELECT",false)
    chapters.pressed.connect(_toggle_chapter_select)
    chapter_select_button=chapters
    stack.add_child(chapters)
    var controls:=_make_button("HOW TO PLAY",false)
    controls.pressed.connect(_toggle_help)
    help_button=controls
    stack.add_child(controls)
    var quit_button:=_make_button("QUIT",false)
    quit_button.pressed.connect(func():get_tree().quit())
    stack.add_child(quit_button)
    info=Label.new()
    info.text="12 WORLDS    ·    16 FORMS    ·    ONE LAST EVOLUTION"
    info.position=Vector2(75,566)
    info.size=Vector2(850,34)
    info.add_theme_font_size_override("font_size",15)
    info.add_theme_color_override("font_color",Color("bbb4c6"))
    add_child(info)
    _create_help_panel()
    _create_chapter_panel()
    resume_button.grab_focus.call_deferred()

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

func _create_chapter_panel()->void:
    chapter_panel=PanelContainer.new()
    chapter_panel.position=Vector2(505,181)
    chapter_panel.custom_minimum_size=Vector2(605,444)
    chapter_panel.size=chapter_panel.custom_minimum_size
    var panel_style:=StyleBoxFlat.new()
    panel_style.bg_color=Color(.045,.055,.105,.98)
    panel_style.border_color=BLUE
    panel_style.set_border_width_all(1)
    panel_style.set_corner_radius_all(10)
    panel_style.set_content_margin_all(13)
    chapter_panel.add_theme_stylebox_override("panel",panel_style)
    add_child(chapter_panel)
    var stack:=VBoxContainer.new()
    stack.add_theme_constant_override("separation",6)
    chapter_panel.add_child(stack)
    var heading:=Label.new()
    heading.text="CHAPTER SELECT  /  UNLOCKED WORLDS"
    heading.add_theme_font_size_override("font_size",18)
    heading.add_theme_color_override("font_color",BLUE)
    stack.add_child(heading)
    var note:=Label.new()
    note.text="Revisit earned chapters. Existing progress is not erased."
    note.add_theme_font_size_override("font_size",12)
    note.add_theme_color_override("font_color",Color("c7c4d5"))
    stack.add_child(note)
    var scroll:=ScrollContainer.new()
    scroll.custom_minimum_size=Vector2(570,344)
    scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
    stack.add_child(scroll)
    var list:=VBoxContainer.new()
    list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    list.add_theme_constant_override("separation",3)
    scroll.add_child(list)
    for index in range(CHAPTERS.size()):
        var available:bool=index<=resume_chapter
        var caption:String="%02d  /  %s" % [index+1,CHAPTER_NAMES[index]]
        if not available:
            caption+="  [LOCKED]"
        var chapter:=_make_button(caption,false)
        chapter.custom_minimum_size=Vector2(550,27)
        chapter.add_theme_font_size_override("font_size",12)
        chapter.disabled=not available
        chapter.focus_mode=Control.FOCUS_ALL if available else Control.FOCUS_NONE
        chapter.pressed.connect(_open_chapter.bind(index))
        chapter_buttons.append(chapter)
        list.add_child(chapter)
    chapter_panel.hide()

func _toggle_chapter_select()->void:
    if _resuming:
        return
    var opening:bool=not chapter_panel.visible
    help_panel.hide()
    chapter_panel.visible=opening
    if opening and not chapter_buttons.is_empty():
        # Focus the latest accessible chapter; the ScrollContainer keeps it
        # visible when the saved campaign extends below the first page.
        chapter_buttons[resume_chapter].grab_focus.call_deferred()
    elif not opening:
        chapter_select_button.grab_focus.call_deferred()

func _toggle_help()->void:
    chapter_panel.hide()
    help_panel.visible=not help_panel.visible
    help_button.grab_focus.call_deferred()

func _continue_game()->void:
    _open_chapter(resume_chapter)

func _open_chapter(index:int)->void:
    if _resuming:
        return
    if index<0 or index>=CHAPTERS.size() or index>resume_chapter:
        return
    _resuming=true
    get_tree().call_deferred("change_scene_to_file",
        "res://%s.tscn"%CHAPTERS[index])

func _unhandled_key_input(event:InputEvent)->void:
    if not event is InputEventKey or not event.pressed or event.echo:
        return
    if event.keycode==KEY_ESCAPE:
        if _close_overlay():
            get_viewport().set_input_as_handled()
    elif event.keycode==KEY_ENTER or event.keycode==KEY_KP_ENTER:
        # Enter is a Continue shortcut only when focus is not on a button;
        # otherwise Godot's native focus navigation handles the selection.
        if not _resuming and not chapter_panel.visible and not help_panel.visible:
            var focus:Control=get_viewport().gui_get_focus_owner()
            if not is_instance_valid(focus) or not focus is Button:
                _continue_game()
                get_viewport().set_input_as_handled()

func _unhandled_input(event:InputEvent)->void:
    # Controller B / mapped ui_cancel closes menus without launching a world.
    if event.is_action_pressed("ui_cancel") and not event.is_echo():
        if _close_overlay():
            get_viewport().set_input_as_handled()

func _close_overlay()->bool:
    if chapter_panel.visible:
        chapter_panel.hide()
        chapter_select_button.grab_focus.call_deferred()
        return true
    if help_panel.visible:
        help_panel.hide()
        help_button.grab_focus.call_deferred()
        return true
    return false
