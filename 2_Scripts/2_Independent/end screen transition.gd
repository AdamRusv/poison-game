extends TransitionEncounter

@export var header : Control
@export var description : Control
@export var arrow : Control

func _start_transition(state : TransitionManager.TransitionStates):
	await super._start_transition(state)
	
	var newTween : Tween = create_tween()
	
	newTween.tween_property(header, "self_modulate:a", 1.0, 1)\
	.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	newTween.tween_property(description, "self_modulate:a", 1.0, 1)\
	.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	newTween.tween_property(arrow, "self_modulate:a", 1.0, 1)\
	.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _end_transition():
	var newTween : Tween = create_tween()
	newTween.tween_method(_tween_circle_transition, 0.0, 1.0, duration)
