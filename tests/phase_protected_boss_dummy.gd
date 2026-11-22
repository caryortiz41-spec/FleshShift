extends Node2D
## Lightweight boss-shaped stand-in for invulnerability and counterplay QA.
var vulnerable:bool=false
var hits:int=0
var damage_received:float=0.0
var last_attack_origin:Vector2=Vector2.ZERO
func _ready()->void:
    add_to_group("enemy")
    add_to_group("boss")
func can_receive_attack_at(attacker:Vector2,reach:float,facing:float,omni:bool)->bool:
    last_attack_origin=attacker
    return vulnerable and reach>0.0
func take_damage(amount:float)->void:
    hits+=1
    damage_received+=amount
