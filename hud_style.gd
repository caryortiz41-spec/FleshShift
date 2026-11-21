extends RefCounted
## Shared compact chapter-HUD styling for a consistent 12-world prototype.
static func apply_panel(panel:PanelContainer)->void:
    var style:=StyleBoxFlat.new()
    style.bg_color=Color(.035,.045,.08,.9)
    style.border_color=Color("81798f")
    style.set_border_width_all(1)
    style.set_corner_radius_all(10)
    style.content_margin_left=9
    style.content_margin_right=9
    style.content_margin_top=6
    style.content_margin_bottom=6
    panel.add_theme_stylebox_override("panel",style)

static func apply_form_label(label:Label)->void:
    label.add_theme_font_size_override("font_size",15)
    label.add_theme_color_override("font_color",Color("f4d9af"))
    label.add_theme_color_override("font_shadow_color",Color("110f19"))

static func apply_ability_label(label:Label)->void:
    label.add_theme_font_size_override("font_size",11)
    label.add_theme_color_override("font_color",Color("ddd4ea"))
    label.add_theme_color_override("font_shadow_color",Color("110f19"))
    label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    label.custom_minimum_size=Vector2(0,28)

static func apply_status_label(label:Label)->void:
    label.add_theme_font_size_override("font_size",12)
    label.add_theme_color_override("font_color",Color("f7e5c7"))
    label.add_theme_color_override("font_shadow_color",Color("130f1e"))
    label.add_theme_constant_override("shadow_offset_x",1)
    label.add_theme_constant_override("shadow_offset_y",1)
    label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    # Stay beneath the chapter panel, never spanning the entire screen.
    # Long boss and puzzle warnings wrap onto up to three readable lines.
    label.custom_minimum_size=Vector2(0,52)
    label.size=Vector2(420,66)
    label.clip_text=false
    label.vertical_alignment=VERTICAL_ALIGNMENT_TOP
