extends MarginContainer

class_name PortraitManager

@export var containers : Array[MarginContainer] = []
#var mainScript = get_tree().root.get_child(1)
#var gameTimeline = mainScript.gameTimeline.timeline
var portrait : int

func _ready() -> void:
	#access gamestateJSON
	portrait = int(4 / 4)
	_show_and_tell(portrait)

func _show_and_tell(index: int) -> void:
	for container in containers:
		container.visible = false
		
	if index >= 0 and index < containers.size():
		containers[index].visible = true
