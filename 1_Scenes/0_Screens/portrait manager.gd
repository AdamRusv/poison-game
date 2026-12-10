extends MarginContainer

class_name PortraitManager

@export var portraits : Array[PortraitAnimator] = []
@export var gameplayManager : GameplayManager

var portraitIndex : int = 0

func _set_portrait() -> void:
	_show_and_tell(portraitIndex)

func _show_and_tell(index: int) -> void:
	var regionNumber : int = -1
	for i in range(0, gameplayManager.gamestateJSON.timelineIndex):
		if gameplayManager.gameTimeline.timeline[i].increaseRegion == true:
			regionNumber += 1
	
	for portrait in portraits:
		portrait.visible = false
		
	if index >= 0 and index < portraits.size():
		portraits[index].visible = true
