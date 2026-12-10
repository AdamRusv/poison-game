extends Control

class_name GameplayManager

@export var gameTimelineRef : GameTimeline
@export var atlasHolder : AtlasHolder
@export var timelineCounterLabel : RichTextLabel
@export var portraitManager : PortraitManager

var accessibilityManager : AccessibilityManager
var playmatManager : PlaymatManager
var poisonManager : PoisonManager
var cupsManager : CupsManager
var dialogueManager : DialogueManager
var hintSystemManager : HintSystemManager

var gameTimeline : GameTimeline = GameTimeline.new()

var cupCount : int = 2 #NOTE: change for other gamemodes

#gameplay sequence
var gameplayStarted : bool = false
signal cutsceneFinished
signal opponentSatDown
signal opponentPapersGiven

var holdingPoison : bool = false
signal poisonGrabbed
signal poisonReleased

var cupIsPoisoned : bool = false
signal cupHasBeenPoisoned
var correctCupChosen : bool = false

var playerIsDead : bool = false
signal playerDied

signal newEncounter
signal restartEncounter

var currentPoisonCup : CurrentPoisonCup = CurrentPoisonCup.none
enum CurrentPoisonCup{
	none,
	opponent,
	player
}

var currentRegion : RegionInfo = null
var gamestateJSON : GamestateJSON = GamestateJSON.new()

func _ready() -> void:
	gamestateJSON._load_gamestate()
	_set_timeline()
	currentRegion = gameTimeline.timeline[gamestateJSON.timelineIndex]
	SoundManager._set_region_music(currentRegion.music, gameTimeline._get_current_encounter_number())
	_update_timeline_counter()
	_set_connections()
	_start_new_encounter()
func _set_timeline():
	for regionInfo in gameTimelineRef.timeline:
		gameTimeline.timeline.append(regionInfo.duplicate(true))
func _set_connections():
	newEncounter.connect(_set_next_encounter)
	restartEncounter.connect(_restart_current_encounter)
	cupHasBeenPoisoned.connect(_check_if_cup_choice_is_correct)

func _start_new_encounter():
	_setup_encounter_papers()
	
	await TransitionManager.transitionEncounter.transitionCutscene.finishedAnimating
	playmatManager._add_main_papers()
	
	dialogueManager._start_dialogue()

func _update_timeline_counter():
	var regionNumber : int = -1
	for i in range(0, gamestateJSON.timelineIndex + 1):
		if gameTimeline.timeline[i].increaseRegion == true:
			regionNumber += 1
		
	portraitManager._hide_and_update(regionNumber)
	timelineCounterLabel.text = str(regionNumber) + " - " + str(gameTimeline._get_current_encounter_number())

#- - -
func _setup_encounter_papers():
	var nextEncounterIndex : int = gamestateJSON.currentCharacterIndex
	
	playmatManager.mainTraitSheet = currentRegion.traitSheet
	playmatManager.characterSheet = currentRegion.characterSheets[nextEncounterIndex].duplicate(true)
	
	gamestateJSON.currentCharacterIndex = nextEncounterIndex
	gamestateJSON._save_gamestate()

#
func _check_if_cup_choice_is_correct():
	var answerCup : EncounterInfo.CupAnswer = playmatManager.characterSheet.cupAnswer
	if currentPoisonCup == CurrentPoisonCup.opponent && answerCup == EncounterInfo.CupAnswer.opponentCup:
		correctCupChosen = true
	elif currentPoisonCup == CurrentPoisonCup.player && answerCup == EncounterInfo.CupAnswer.playerCup:
		correctCupChosen = true

func _restart_current_encounter():
	playmatManager._save_paper_positions()

	await TransitionManager._create_transition(TransitionManager.TransitionStates.restarting)
	_reset_gamestate_to_start_of_current_region()
	await get_tree().create_timer(0.6).timeout
	get_tree().reload_current_scene()
func _reset_gamestate_to_start_of_current_region():
	gamestateJSON._load_gamestate()
	
	gamestateJSON._add_completed_character(gamestateJSON.timelineIndex, gamestateJSON.currentCharacterIndex)
	gamestateJSON.regionDeathCount += 1
	if gamestateJSON.regionDeathCount >= 2:
		gamestateJSON._clear_all_completed()
	
	gamestateJSON.currentRegionEncounterCount = 1
	gamestateJSON.timelineIndex = gameTimeline._get_timeline_index_of_current_region_start()
	gamestateJSON.currentCharacterIndex = _get_next_encounter_index()

	gamestateJSON._save_gamestate()

func _set_next_encounter():
	playmatManager._save_paper_positions()
	 
	if gamestateJSON.timelineIndex >= gameTimeline.timeline.size() - 1 && gamestateJSON.currentRegionEncounterCount >= currentRegion.encounterDialogueTrees.size():
		TransitionManager._create_transition(TransitionManager.TransitionStates.endScreen)
		return
	await TransitionManager._create_transition(TransitionManager.TransitionStates.traveling)

	gamestateJSON._add_completed_character(gamestateJSON.timelineIndex, gamestateJSON.currentCharacterIndex)

	if gamestateJSON.currentRegionEncounterCount >= currentRegion.encounterDialogueTrees.size():
		gamestateJSON.timelineIndex += 1
		gamestateJSON.currentRegionEncounterCount = 1
		if gameTimeline.timeline[gamestateJSON.timelineIndex].increaseRegion == true:
			gamestateJSON._clear_all_completed()
	else:
		gamestateJSON.currentRegionEncounterCount += 1

	gamestateJSON.currentCharacterIndex = _get_next_encounter_index()
	
	gamestateJSON._save_gamestate()
	
	await get_tree().create_timer(0.6).timeout
	get_tree().reload_current_scene()

#- - -
func _get_next_encounter_index() -> int:
	var nextRegion : RegionInfo = gameTimeline.timeline[gamestateJSON.timelineIndex]

	var completedCharacters : Array = gamestateJSON._get_completed_for_pool(gamestateJSON.timelineIndex)
	var allCharacters : Array = nextRegion.characterSheets
	var uncompletedCharacters : Array = []

	for i in range(0, allCharacters.size()):
		if !completedCharacters.has(i):
			uncompletedCharacters.append(i)

	#fixed pools like tutorial just add their 1 character and move on
	if uncompletedCharacters.is_empty():
		for i in range(0, allCharacters.size()):
			uncompletedCharacters.append(i)
	
	var randomIndex : int = randi_range(0, uncompletedCharacters.size() - 1)
	return uncompletedCharacters[randomIndex]
