extends CanvasLayer
## A deliberately small game-wide mystery notebook.
## Hidden discoveries become readable anywhere without spoilers in the HUD.
const PROGRESS = preload("res://progress.gd")
var panel: Control
var cover: ColorRect
var heading: Label
var content: Label
var hint: Label
var opened := false

func _ready() -> void:
    layer=45
    process_mode=Node.PROCESS_MODE_ALWAYS
    cover=ColorRect.new()
    cover.name="NotebookShade"
    cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    cover.color=Color(.045,.034,.07,.87)
    cover.mouse_filter=Control.MOUSE_FILTER_STOP
    add_child(cover)
    panel=PanelContainer.new()
    panel.name="NotebookPanel"
    panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    panel.position=Vector2(-305,-213)
    panel.custom_minimum_size=Vector2(610,426)
    cover.add_child(panel)
    var stack:=VBoxContainer.new()
    stack.add_theme_constant_override("separation",18)
    panel.add_child(stack)
    heading=Label.new()
    heading.text="THE LOST PAGES"
    heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    heading.add_theme_font_size_override("font_size",30)
    heading.add_theme_color_override("font_color",Color("dfcaff"))
    stack.add_child(heading)
    var line:=HSeparator.new()
    stack.add_child(line)
    content=Label.new()
    content.name="RecoveredPage"
    content.custom_minimum_size=Vector2(565,242)
    content.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    content.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    content.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    content.add_theme_font_size_override("font_size",21)
    content.add_theme_color_override("font_color",Color("dfd1eb"))
    stack.add_child(content)
    hint=Label.new()
    hint.text="P or ESC — Close notebook"
    hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_font_size_override("font_size",15)
    hint.add_theme_color_override("font_color",Color("ad9cbc"))
    stack.add_child(hint)
    cover.visible=false

func update_page() -> void:
    var progress:Dictionary=PROGRESS.load_progress()
    if bool(progress.get("library_secret_found",false)):
        heading.text="THE LOST PAGES  /  DISCOVERY 01"
        content.text="THE MISSING CHAPTER\n\n13\n\nThe floor they erased still remembers you.\n\nA note in the margin: An elevator does not always tell the truth."
    else:
        heading.text="THE LOST PAGES"
        content.text="No lost pages recovered.\n\nListen for places the world forgot.\n\nSome shelves hide more than books."

func open_notebook() -> bool:
    if opened or get_tree().paused:
        return false
    update_page()
    opened=true
    cover.visible=true
    get_tree().paused=true
    return true

func close_notebook() -> void:
    if not opened:
        return
    opened=false
    cover.visible=false
    get_tree().paused=false

func _unhandled_key_input(event:InputEvent) -> void:
    if not event.pressed or event.echo:
        return
    if event is not InputEventKey:
        return
    if event.keycode==KEY_P:
        get_viewport().set_input_as_handled()
        if opened:
            close_notebook()
        else:
            open_notebook()
    elif event.keycode==KEY_ESCAPE and opened:
        get_viewport().set_input_as_handled()
        close_notebook()
