extends Node2D
## Living World visual prototype. Original procedural drawing; no external assets.
const WORLD_WIDTH := 2880.0
const PLATFORMS := [
    Rect2(0, 530, 575, 140), Rect2(655, 530, 690, 140),
    Rect2(1435, 530, 1445, 140),
    Rect2(330, 425, 145, 18), Rect2(550, 365, 170, 18),
    Rect2(800, 415, 190, 18), Rect2(1080, 320, 185, 18),
    Rect2(1285, 425, 195, 18), Rect2(1550, 340, 190, 18),
    Rect2(1810, 260, 200, 18), Rect2(2070, 365, 180, 18),
    Rect2(2375, 440, 230, 18)
]
var _t := 0.0
var active_checkpoint: int = 0
var activation_flash: float = 0.0

func set_active_checkpoint(index: int) -> void:
    if index > active_checkpoint:
        activation_flash = 2.0
    active_checkpoint = index
var _font: Font

func _ready() -> void:
    _font = ThemeDB.fallback_font

func _process(delta: float) -> void:
    _t += delta
    activation_flash = maxf(0.0, activation_flash - delta)
    queue_redraw()

func _draw() -> void:
    # A night sky filled with distant floating spores and a red organic eclipse.
    draw_rect(Rect2(0, -200, WORLD_WIDTH, 990), Color("100e20"))
    for band in range(22):
        var v := float(band) / 22.0
        draw_rect(Rect2(0, -200 + band * 43, WORLD_WIDTH, 44), Color("171326").lerp(Color("50253e"), v))
    for x in [540.0, 1680.0, 2660.0]:
        draw_circle(Vector2(x, 90), 79.0, Color("8b3a60"))
        draw_circle(Vector2(x + 21, 77), 73.0, Color("211528"))
        draw_arc(Vector2(x, 90), 80.0, 0, TAU, 64, Color("ef7394"), 2.0, true)
    for i in range(125):
        var px := float((i * 1739 + 117) % int(WORLD_WIDTH))
        var py := float((i * 619 + 83) % 610) - 100.0
        var pulse := 0.45 + sin(_t * 1.2 + float(i) * 2.7) * 0.25
        draw_circle(Vector2(px, py), 1.2 + float(i % 3), Color(0.95, 0.39, 0.56, pulse))
    # Breath-like silhouettes suggest that the terrain is part of a vast organism.
    for layer in range(3):
        var ridge := PackedVector2Array([Vector2(0, 660)])
        for i in range(33):
            var xx := float(i * 96)
            var yy := 280.0 + layer * 75.0 + sin(float(i) * 1.43 + layer * 2.1 + _t * (0.13 + layer * 0.07)) * (38.0 + layer * 12.0)
            ridge.append(Vector2(xx, yy))
        ridge.append(Vector2(3000, 790))
        ridge.append(Vector2(0, 790))
        draw_colored_polygon(ridge, [Color("25152d"), Color("381b36"), Color("4b293c")][layer])
    # Vertebrae rise from the distance; each is subtly alive.
    for x in range(95, 2920, 285):
        var base := Vector2(float(x), 525)
        var sway := sin(_t * 0.95 + float(x) * 0.02) * 12.0
        draw_line(base, Vector2(float(x) + sway, 228), Color("65384d"), 23, true)
        for j in range(4):
            var y := float(255 + j * 55)
            var root := float(x) + sway * (525.0 - y) / 297.0
            draw_arc(Vector2(root, y), 45.0, 0.20, PI - 0.20, 19, Color("93516b"), 9.0, true)
    # Sturdy collidable platforms are painted as glowing living tissue.
    for rect in PLATFORMS:
        draw_rect(rect, Color("3e2137"))
        draw_rect(Rect2(rect.position, Vector2(rect.size.x, minf(rect.size.y, 12.0))), Color("8b4b60"))
        draw_line(rect.position, rect.position + Vector2(rect.size.x, 0), Color("da8293"), 3)
        for xx in range(int(rect.position.x) + 25, int(rect.end.x), 75):
            var xx_f := float(xx)
            var y0: float = rect.position.y + 12.0
            var y1: float = minf(rect.end.y, y0 + 55.0)
            draw_line(Vector2(xx_f, y0), Vector2(xx_f + 17, y1), Color("a74e65"), 3, true)
            draw_circle(Vector2(xx_f + 17, y1), 3.0, Color("dd7888"))
    # Checkpoints are shown as distinct amber arches, separate from scenery.
    for i in range(1, 3):
        var x := 1000.0 if i == 1 else 2110.0
        var ground_y := 530.0 if i == 1 else 365.0
        var top := Vector2(x, ground_y - 70.0)
        var activated := i <= active_checkpoint
        var color := Color("7bffab") if activated else Color("ffbb68")
        var glow := 0.55 + sin(_t * 3.0 + x) * 0.3
        # Biome identity: living ribs and pulsing veins.
        var growth := float(i)
        for side in [-1.0, 1.0]:
            var foot := Vector2(x + side * (20.0 + 5.0 * growth), ground_y)
            var shoulder := Vector2(x + side * (20.0 + 7.0 * growth), ground_y - 44.0)
            draw_line(foot, shoulder, Color("56304d"), 13.0, true)
            draw_line(shoulder, top + Vector2(side * 4.0, 0), Color("a35a70"), 9.0, true)
            draw_line(foot, top + Vector2(side * 3.0, 0), color.darkened(0.36), 2.0, true)
            # Checkpoint two grows extra feelers; animations strengthen as world progresses.
            for j in range(i + 1):
                var offset := float(j) * 17.0
                var sway := sin(_t * (1.7 + i * 0.2) + float(j) + side) * (5.0 + growth * 2.0)
                var start := Vector2(x + side * (22.0 + offset), ground_y - 22.0 - offset)
                var tip := start + Vector2(side * (12.0 + growth * 6.0) + sway, -28.0 - 6.0 * growth)
                draw_line(start, tip, Color("bf7184"), 3.0 + 0.5 * growth, true)
                draw_circle(tip, 3.2 + 0.5 * growth, color)
        # Bioluminescent roots brighten when activated.
        for j in range(i + 3):
            var a := TAU * float(j) / float(i + 3) + _t * (0.25 + 0.1 * growth)
            var orb := top + Vector2.from_angle(a) * (30.0 + sin(_t * 2.0 + j) * 4.0)
            draw_circle(orb, 3.0 + growth * 0.6, Color(color, 0.9 if activated else 0.45))
        draw_line(Vector2(x-20.0, ground_y), top, color, 3.5, true)
        draw_line(Vector2(x+20.0, ground_y), top, color, 3.5, true)
        draw_circle(top, 23.0, Color(color, 0.2))
        draw_circle(top, 14.0, Color(color, glow))
        if activated:
            draw_line(top + Vector2(-8, 0), top + Vector2(-1, 8), Color("103825"), 4.0, true)
            draw_line(top + Vector2(-1, 8), top + Vector2(10, -8), Color("103825"), 4.0, true)
            if activation_flash > 0.0 and i == active_checkpoint:
                draw_arc(top, 25.0 + (2.0-activation_flash) * 60.0, 0.0, TAU, 48, Color(color, activation_flash / 2.0), 5.0, true)
        draw_string(_font, Vector2(x-54, ground_y-105), "ACTIVATED" if activated else "CHECKPOINT", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, color)
    # Luminescent hearts function as visual landmarks.
    for x in [190.0, 990.0, 2510.0]:
        var p := Vector2(x, 453)
        var throb := 8.0 + sin(_t * 4.0 + x) * 2.5
        draw_line(p + Vector2(0, 26), p + Vector2(0, 66), Color("713547"), 7, true)
        draw_circle(p, throb * 2.0, Color(0.98, 0.26, 0.39, 0.12))
        draw_circle(p, throb, Color("f66c82"))
    draw_string(_font, Vector2(100, 347), "THE LIVING WORLD", HORIZONTAL_ALIGNMENT_LEFT, -1, 31, Color("f0b0bb"))
    draw_string(_font, Vector2(100, 378), "THE FLESHBOUND RUINS  /  V0.4", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("c88eaa"))
    draw_string(_font, Vector2(2400, 394), "HEART REGENT", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("ffc3b8"))
