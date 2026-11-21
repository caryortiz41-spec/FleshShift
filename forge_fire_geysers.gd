extends Node2D
## Random lanes, fixed telegraphs, active flame and cooldown cycles.
## The player gets time to recognize a floor warning before fire erupts.
const LANES := [3228.0,3340.0,3452.0,3564.0,3676.0,3790.0]
const FLOOR_Y:=1293.0
const WARN_DURATION:=1.0
const BURN_DURATION:=.72
const COOLDOWN:=.72
const DAMAGE:=25.0
var enabled:=false
var timer:=0.8
var warning_remaining:=0.0
var fire_remaining:=0.0
var current_lane:float=0.0
var cycle_count:=0
var last_lane:float=-1.0
var damage_registered:=false
var clock:=0.0
var rng:=RandomNumberGenerator.new()
var player:CharacterBody2D
func _ready()->void:
    rng.randomize()
    player=get_tree().get_first_node_in_group("player") as CharacterBody2D
    z_index=1
func begin()->void:
    # Geysers are instantiated before the hero in the stage _ready().
    player=get_tree().get_first_node_in_group("player") as CharacterBody2D
    enabled=true
    timer=1.5 # Landing breathing space before the first tell.
    warning_remaining=0.0
    fire_remaining=0.0
    damage_registered=false
    queue_redraw()
func stop()->void:
    enabled=false
    warning_remaining=0
    fire_remaining=0
    queue_redraw()
func _process(delta:float)->void:
    if not enabled:
        return
    if not is_instance_valid(player):
        player=get_tree().get_first_node_in_group("player") as CharacterBody2D
    clock+=delta
    if warning_remaining>0:
        warning_remaining=maxf(0.0,warning_remaining-delta)
        if warning_remaining<=0:
            fire_remaining=BURN_DURATION
            damage_registered=false
    elif fire_remaining>0:
        fire_remaining=maxf(0.0,fire_remaining-delta)
        if not damage_registered and is_instance_valid(player) and not player.transport_locked:
            if absf(player.global_position.x-current_lane)<37.0 and player.global_position.y>FLOOR_Y-140.0 and player.global_position.y<FLOOR_Y+35.0:
                player.take_damage(DAMAGE)
                damage_registered=true
        if fire_remaining<=0:
            timer=COOLDOWN
    else:
        timer-=delta
        if timer<=0:
            _choose_lane()
    queue_redraw()
func _choose_lane()->void:
    var options:Array[float]=[]
    for x in LANES:
        if x!=last_lane:
            options.append(x)
    current_lane=options[rng.randi_range(0,options.size()-1)]
    last_lane=current_lane
    cycle_count+=1
    warning_remaining=WARN_DURATION
func _draw()->void:
    if not enabled:
        return
    if warning_remaining>0:
        var completion:float=1.0-warning_remaining/WARN_DURATION
        draw_rect(Rect2(current_lane-40,FLOOR_Y-8,80,14),Color(1,.67,.22,.5+.37*completion))
        draw_arc(Vector2(current_lane,FLOOR_Y-10),42,PI,TAU,30,Color(1,.87,.37,.85),5,true)
        for i in range(5):
            var x:float=current_lane-32+i*16
            draw_line(Vector2(x,FLOOR_Y-13),Vector2(x,FLOOR_Y-24-22*completion),
                Color(1,.84,.35,.88),3,true)
        draw_string(ThemeDB.fallback_font,Vector2(current_lane-47,FLOOR_Y-165),
            "FIRE!",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("ffdc9d"))
    if fire_remaining>0:
        var power:float=minf(1.0,minf(fire_remaining/.16,(BURN_DURATION-fire_remaining)/.16))
        for i in range(11):
            var x:float=current_lane-38+i*7.5
            var rise:float=80+float(i%4)*32+sin(clock*24+i)*22
            draw_colored_polygon(PackedVector2Array([
                Vector2(x-8,FLOOR_Y),Vector2(x+3,FLOOR_Y-rise*power),
                Vector2(x+14,FLOOR_Y)
            ]),Color(1,.41+.04*(i%3),.12,.8))
        draw_rect(Rect2(current_lane-35,FLOOR_Y-10,70,15),Color("ffe0a1"))
