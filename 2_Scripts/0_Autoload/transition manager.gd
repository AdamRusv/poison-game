extends Node

var transitionEncounterRef : PackedScene = preload("res://1_Scenes/0_Screens/transition encounter.tscn")
var endScreenRef : PackedScene = preload("res://1_Scenes/0_Screens/end screen.tscn")
var transitionEncounter : TransitionEncounter = null

enum TransitionStates{
	blank,
	retry,
	restarting,
	traveling,
	mainMenuTraveling,
	endScreen
}

func _create_transition(state : TransitionStates = TransitionStates.blank):
	if TransitionManager.transitionEncounter != null:
		TransitionManager.transitionEncounter.queue_free()
	
	if state == TransitionStates.endScreen:
		transitionEncounter = endScreenRef.instantiate()
	else:
		transitionEncounter = transitionEncounterRef.instantiate()
	add_child(transitionEncounter)
	
	await transitionEncounter._start_transition(state)
