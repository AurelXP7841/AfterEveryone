class_name Openable
extends RefCounted
## Tout objet qui s'ouvre : joue « ouvrir » puis « fermer ».

var _anim: AnimationPlayer
var _open := false

func _init(anim: AnimationPlayer) -> void:
	_anim = anim

func toggle() -> void:
	if _anim.is_playing():
		return
	if not _open:
		_anim.play("ouvrir")
	elif _anim.has_animation("fermer"):
		_anim.play("fermer")
	else:
		return
	_open = not _open
