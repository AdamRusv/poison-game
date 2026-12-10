extends Control

class_name PoisonManager

@export_category("References")
@export var gameplayManager : GameplayManager
@export var poisonTexture : TextureRect
@export var leftSword : TextureRect
@export var rightSword : TextureRect
@export var poisonButton : Button

const NEUTRAL_POISON : Rect2 = Rect2(0, 0, 209, 64)
const HOVERED_POISON : Rect2 = Rect2(209, 0, 209, 64)
const GRABBED_POISON : Rect2 = Rect2(418, 0, 209, 64)

var pourSFX : AudioStream = preload("res://0_Art/1_Audio/1_SFX/Audio/pour1.wav")

func _ready() -> void:
	gameplayManager.poisonManager = self
	poisonTexture.texture = poisonTexture.texture.duplicate(true)
	_oscillate_swords()
	_set_connections()
func _set_connections():
	poisonButton.mouse_entered.connect(_on_enter)
	poisonButton.mouse_exited.connect(_on_exit)
	poisonButton.button_down.connect(_on_down)
	poisonButton.button_up.connect(_on_up)
	gameplayManager.playerDied.connect(_hide)
func _oscillate_swords():
	leftSword.offset_transform_enabled = true
	rightSword.offset_transform_enabled = true
	
	var newTween : Tween = create_tween().set_loops()
	var duration : float = 1.5
	
	newTween.tween_property(leftSword, "offset_transform_position:x", -3, duration)\
	.set_trans(Tween.TRANS_QUAD)#.set_ease(Tween.EASE_OUT)
	newTween.parallel().tween_property(rightSword, "offset_transform_position:x", 3, duration)\
	.set_trans(Tween.TRANS_QUAD)#.set_ease(Tween.EASE_OUT)
	
	newTween.tween_property(leftSword, "offset_transform_position:x", 0, duration)\
	.set_trans(Tween.TRANS_QUAD)#.set_ease(Tween.EASE_OUT)
	newTween.parallel().tween_property(rightSword, "offset_transform_position:x", 0, duration)\
	.set_trans(Tween.TRANS_QUAD)#.set_ease(Tween.EASE_OUT)

#- - -
func _on_enter():
	if gameplayManager.holdingPoison == true || gameplayManager.cupIsPoisoned == true:
		return
	SoundManager._create_sfx(DefaultButton.MENU_HOVER_SFX, -10.0)
	_set_poison_texture_to(HOVERED_POISON)

func _on_exit():
	if gameplayManager.holdingPoison == true || gameplayManager.cupIsPoisoned == true:
		return
	_set_poison_texture_to(NEUTRAL_POISON)

func _on_down():
	if gameplayManager.cupIsPoisoned == true:
		return
	SoundManager._create_sfx(DefaultButton.MENU_ACTIVATION_SFX, -4.0, DefaultButton.MENU_ACTIVATION_PITCH_TWO_SEMITONES)

	gameplayManager.holdingPoison = true
	gameplayManager.poisonGrabbed.emit()
	_set_poison_texture_to(GRABBED_POISON)
	GlobalReferences.cursor._swap_cursor_to(GlobalReferences.cursor.poisonVileCursor)
	
	leftSword.visible = false
	rightSword.visible = false

func _on_up():
	if gameplayManager.cupIsPoisoned == true:
		return
	if gameplayManager.currentPoisonCup != GameplayManager.CurrentPoisonCup.none:
		_trigger_place_poison()
		return
	
	if _is_mouse_over_poison_button() == true:
		_set_poison_texture_to(HOVERED_POISON)
	
	else:
		_set_poison_texture_to(NEUTRAL_POISON)
	
	GlobalReferences.cursor._swap_cursor_to(GlobalReferences.cursor.defaultCursor)
	gameplayManager.holdingPoison = false
	gameplayManager.poisonReleased.emit()
	
	leftSword.visible = true
	rightSword.visible = true

func _trigger_place_poison():
	SoundManager._create_sfx(pourSFX)
	gameplayManager.cupIsPoisoned = true
	gameplayManager.cupHasBeenPoisoned.emit()
	
	GlobalReferences.cursor._swap_cursor_to(GlobalReferences.cursor.defaultCursor)
	gameplayManager.holdingPoison = false
	gameplayManager.poisonReleased.emit()

#--------------------------
func _set_poison_texture_to(newRect : Rect2):
	var atlasTexture : AtlasTexture = poisonTexture.texture
	atlasTexture.region = newRect

func _show():
	poisonTexture.visible = true
func _hide():
	poisonTexture.visible = false

#-
func _is_mouse_over_poison_button() -> bool:
	var mousePos : Vector2 = get_global_mouse_position()
	return poisonButton.get_global_rect().has_point(mousePos)
