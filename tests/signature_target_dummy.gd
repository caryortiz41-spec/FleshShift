extends Node2D
var hits:int=0
var received:float=0.0
func _ready()->void:
    add_to_group("enemy")
func take_damage(amount:float)->void:
    hits+=1
    received+=amount
