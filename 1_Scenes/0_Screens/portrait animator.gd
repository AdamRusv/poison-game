extends MarginContainer

class_name PortraitAnimator

@export var frameWidth : int = 211
@export var frameHeight : int = 257
@export var fps : float = 10.0
var frameCount : int

var animations : Array[Dictionary] = []


func _ready():
	for child in find_children("*", "TextureRect", true, false):
		_setup_animation(child)
	
func _setup_animation(rect: TextureRect):
	var spriteSheet = rect.texture
	
	if spriteSheet == null:
		push_error("No sprite sheet was assigned to " + rect.name)
		return
		
	frameCount = spriteSheet.get_width() / frameWidth
	
	#skips individual sprites
	if frameCount <= 1:
		print("Skipping animation: only one frame detected")
		return
	
	var atlas := AtlasTexture.new()
	atlas.atlas = spriteSheet
	rect.texture = atlas
	
	var startingFrame := randi_range(0, frameCount - 1)
	
	var animation := {
		"atlas" : atlas,
		"frameCount" : frameCount,
		"frame" : startingFrame,
		"timer" : 0.0
	}
	
	animations.append(animation)
	_update_frame(animation)
	
func _process(delta):
	if fps <= 0:
		return
		
	for animation in animations:
		animation.timer += delta
		
		var duration := 1.0 / fps
		while animation.timer >= duration:
			animation.timer -= duration
			animation.frame = (animation.frame + 1) % animation.frameCount
			
			_update_frame(animation)
	
func _update_frame(animation: Dictionary):
	var sprite = animation.frame * frameWidth
	animation.atlas.region = Rect2(sprite, 0, frameWidth, frameHeight)
