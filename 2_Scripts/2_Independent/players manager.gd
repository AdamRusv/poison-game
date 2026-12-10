extends Control

class_name PlayersManager

@export_category("References")
@export var gameplayManager : GameplayManager
@export var playersParent : Control
##0 is opponent, 1 is player
@export var players : Array[AnimatedSprite2D]
@export var playerUsername : AnimatedSprite2D

#vector 2 is range of start and end
const SAFE_CLOSE_CUP : Vector2i = Vector2i(0, 12)
const SAFE_FAR_CUP : Vector2i = Vector2i(42, 55)
const DEATH_CLOSE_CUP : Vector2i = Vector2i(13, 26)
const DEATH_FAR_CUP : Vector2i = Vector2i(27, 41)
##for each of the animation brackets, the "x" frame is when they are holding the cup while standing
const STANDING_HOLDING_CUP_PAUSE_POS_CLOSE : int = 5
const STANDING_HOLDING_CUP_PAUSE_POS_FAR : int = 6

var opponentRange : Vector2i = Vector2i.ZERO
var playerRange : Vector2i = Vector2i.ZERO
var isDrinking : bool = false
var isGrabbingDrink : bool = false
var gulpSFX : AudioStream = preload("res://0_Art/1_Audio/1_SFX/Audio/gulp1.wav")

func _ready() -> void:
	_set_connections()
	_prep()
func _set_connections():
	gameplayManager.cupHasBeenPoisoned.connect(_trigger_drink_animations)
	gameplayManager.opponentSatDown.connect(_start)
func _prep():
	players[0].visible = false
func _start():
	players[0].visible = true


func _trigger_drink_animations():
	_set_players_layering()
	opponentRange = _get_player_animation_range(0)
	playerRange = _get_player_animation_range(1)
	
	players[0].frame = opponentRange.x
	players[1].frame = playerRange.x
	
	await gameplayManager.dialogueManager._switch_dialogue_branch()
	players[0].play()
	
	isGrabbingDrink = true

func _process(delta: float) -> void:
	if isGrabbingDrink == true && isDrinking != true:
		_pause_at_standing_holding_cup()
	
	if isGrabbingDrink != true && isDrinking == true:
		_pause_at_dead()

#
func _pause_at_standing_holding_cup():
	var solutionCupPos : int = -1
	if playerRange == DEATH_CLOSE_CUP || playerRange == SAFE_CLOSE_CUP:
		solutionCupPos = STANDING_HOLDING_CUP_PAUSE_POS_CLOSE
	else:
		solutionCupPos = STANDING_HOLDING_CUP_PAUSE_POS_FAR
	
	if players[0].frame == opponentRange.x + solutionCupPos - 1:
		players[0].pause()
		players[1].play()
	
	if players[1].frame == playerRange.x + solutionCupPos - 1:
		players[1].pause()
		isGrabbingDrink = false
		isDrinking = true
		
		await get_tree().create_timer(0.3).timeout
		SoundManager._create_sfx(gulpSFX)
		players[0].play()
		players[1].play()

func _pause_at_dead():
	if players[0].frame == opponentRange.y:
		players[0].pause()
	
	if players[1].frame == playerRange.y:
		players[1].pause()
		gameplayManager.playerDied.emit()

#-
##makes sure that the sprite with poison is behind
func _set_players_layering():
	var currentPoisonCup : GameplayManager.CurrentPoisonCup = gameplayManager.currentPoisonCup
	
	match currentPoisonCup:
		GameplayManager.CurrentPoisonCup.opponent:
			playersParent.move_child(players[1], 0)
		GameplayManager.CurrentPoisonCup.player:
			playersParent.move_child(players[1], 1)

#-----------
func _get_player_animation_range(player : int) -> Vector2i:
	var currentPoisonCup : GameplayManager.CurrentPoisonCup = gameplayManager.currentPoisonCup
	var answerCup : EncounterInfo.CupAnswer = gameplayManager.playmatManager.characterSheet.cupAnswer
	
	#based off opponent's perspective
	if player == 0:
		if answerCup == EncounterInfo.CupAnswer.opponentCup\
		&& currentPoisonCup == GameplayManager.CurrentPoisonCup.opponent:
			gameplayManager.playerIsDead = false
			return DEATH_CLOSE_CUP
		elif answerCup == EncounterInfo.CupAnswer.opponentCup\
		&& currentPoisonCup == GameplayManager.CurrentPoisonCup.player:
			gameplayManager.playerIsDead = true
			return SAFE_CLOSE_CUP
		
		if answerCup == EncounterInfo.CupAnswer.playerCup\
		&& currentPoisonCup == GameplayManager.CurrentPoisonCup.player:
			gameplayManager.playerIsDead = false
			return DEATH_FAR_CUP
		elif answerCup == EncounterInfo.CupAnswer.playerCup\
		&& currentPoisonCup == GameplayManager.CurrentPoisonCup.opponent:
			gameplayManager.playerIsDead = true
			return SAFE_FAR_CUP
	#based off player's perspective
	elif player == 1:
		if answerCup == EncounterInfo.CupAnswer.opponentCup\
		&& currentPoisonCup == GameplayManager.CurrentPoisonCup.opponent:
			gameplayManager.playerIsDead = false
			return SAFE_CLOSE_CUP
		elif answerCup == EncounterInfo.CupAnswer.opponentCup\
		&& currentPoisonCup == GameplayManager.CurrentPoisonCup.player:
			gameplayManager.playerIsDead = true
			return DEATH_CLOSE_CUP
		
		if answerCup == EncounterInfo.CupAnswer.playerCup\
		&& currentPoisonCup == GameplayManager.CurrentPoisonCup.player:
			gameplayManager.playerIsDead = false
			return SAFE_FAR_CUP
		elif answerCup == EncounterInfo.CupAnswer.playerCup\
		&& currentPoisonCup == GameplayManager.CurrentPoisonCup.opponent:
			gameplayManager.playerIsDead = true
			return DEATH_FAR_CUP
	return Vector2i.ZERO
