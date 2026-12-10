extends ColorRect

class_name PopupMenuBackground

@export_category("References")
@export var backgroundColorRect : ColorRect
@export var closeButton : DefaultButton

func _ready() -> void:
	_set_connections()

func _set_connections():
	closeButton.onEnter.connect(SoundManager._create_sfx.bind(DefaultButton.MENU_HOVER_SFX, -10.0))
	closeButton.onClicked.connect(SoundManager._create_sfx.bind(DefaultButton.MENU_ACTIVATION_SFX, -4.0, DefaultButton.MENU_ACTIVATION_PITCH_TWO_SEMITONES))
	closeButton.onClicked.connect(PopupMenuManager._close_current_menu)
