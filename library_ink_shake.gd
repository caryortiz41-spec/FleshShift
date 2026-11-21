extends Node2D
## An animated splattery shake, visible on top of the human character.
signal finished
const DURATION := 1.1
var clock:=0.0
var original_rotation:=0.0
var hero:CharacterBody2D
func _ready()->void:
    hero=get_parent() as CharacterBody2D
    original_rotation=hero.rotation
    z_index=5
func _process(delta:float)->void:
    clock+=delta
    var fade:float=clampf(1.0-clock/DURATION,0,1)
    hero.rotation=sin(clock*65.0)*.18*fade
    if clock>=DURATION:
        hero.rotation=original_rotation
        finished.emit()
        queue_free()
        return
    queue_redraw()
func _draw()->void:
    var fade:float=clampf(1.0-clock/DURATION,0,1)
    # At first the hero is drenched in dark ink; the black coating thins.
    draw_arc(Vector2(0,-8),26,PI*.12,TAU-PI*.12,36,
        Color(.19,.16,.32,.85*fade),10*fade,true)
    draw_circle(Vector2(-9,-20),6*fade,Color(.13,.11,.26,.7*fade))
    draw_circle(Vector2(11,-2),8*fade,Color(.15,.13,.27,.6*fade))
    # Splatter bursts spin outwards, covering the player's entire silhouette.
    for i in range(26):
        var angle:float=TAU*float(i)/26.0+float(i%3)*.45
        var speed:float=60+float(i%5)*75
        var distance:float=15+clock*speed
        var pos:=Vector2.from_angle(angle)*distance+Vector2(0,-12)
        var alpha:float=fade*(.5+float(i%3)*.16)
        draw_circle(pos,maxf(1.0,(3+float(i%4))*fade),
            Color(.33,.27,.51,alpha))
        if i%4==0:
            draw_line(pos,pos+Vector2.from_angle(angle)*(10*fade),
                Color(.64,.48,.85,.48*fade),2,true)
