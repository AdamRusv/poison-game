extends MarginContainer

class_name PortraitManager

@export var portraits : Array[PortraitAnimator] = []

var portraitIndex : int = 0

func _set_portrait() -> void:
	_hide_and_update(portraitIndex)

func _hide_and_update(index: int) -> void:
		
	for portrait in portraits:
		portrait.visible = false
		
	if index >= 0:
		if index < portraits.size():
			portraits[index].visible = true
		else:
			portraits[portraits.size() - 1].visible = true
