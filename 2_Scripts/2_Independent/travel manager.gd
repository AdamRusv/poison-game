extends DefaultButton

class_name TravelTexture

@export_category("References")
@export var gameplayManager : GameplayManager
@export var travelTexture : TextureRect 
@export var nextMemberLabel : RichTextLabel
@export var restartLabel : RichTextLabel

var travelTriggered : bool = false

func _ready() -> void:
	super._ready()
	_hide()

func _set_connections():
	super._set_connections()
	onEnter.connect(SoundManager._create_sfx.bind(DefaultButton.MENU_HOVER_SFX, -10.0))
	onClicked.connect(SoundManager._create_sfx.bind(DefaultButton.MENU_ACTIVATION_SFX, -4.0, DefaultButton.MENU_ACTIVATION_PITCH_TWO_SEMITONES))
	onClicked.connect(_go_to_next_encounter)
	gameplayManager.playerDied.connect(_show)

func _go_to_next_encounter():
	if travelTriggered == true:
		return
	travelTriggered = true
	await get_tree().create_timer(0.6).timeout
	if gameplayManager.playerIsDead == true:
		gameplayManager.restartEncounter.emit()
	else:
		gameplayManager.newEncounter.emit()

#- - -
func _show():
	travelTexture.visible = true
	if gameplayManager.correctCupChosen == true:
		nextMemberLabel.visible = true
	else:
		restartLabel.visible = true
func _hide():
	travelTexture.visible = false
	nextMemberLabel.visible = false
	restartLabel.visible = false
