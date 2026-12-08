extends MarginContainer

class_name AccessibilityManager

@export_category("References")
@export var gameplayManager : GameplayManager
@export var quit : DefaultButton
@export var settings : DefaultButton

var titleScreenRef : String = "res://1_Scenes/0_Screens/title.tscn"

func _ready() -> void:
	gameplayManager.accessibilityManager = self
	_set_connections()
func _set_connections():
	quit.onClicked.connect(_exit_to_title)
	settings.onClicked.connect(_open_settings)


#- - -
func _exit_to_title():
	await TransitionManager._create_transition(TransitionManager.TransitionStates.blank)
	
	await get_tree().create_timer(0.6).timeout
	get_tree().change_scene_to_file(titleScreenRef)

func _open_settings():
	PopupMenuManager._create_settings_menu()
