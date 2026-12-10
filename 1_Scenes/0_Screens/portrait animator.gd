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
		
	if spriteSheet is AtlasTexture:
		spriteSheet = spriteSheet.atlas
		
	frameCount = spriteSheet.get_width() / frameWidth
	
	#skips individual sprites
	if frameCount <= 1:
		#print("Skipping one frame anim")
		return
		
	var atlas : AtlasTexture = AtlasTexture.new()
	atlas.atlas = spriteSheet
	rect.texture = atlas
	
	var startingFrame : int = randi_range(0, frameCount - 1)
	
	var animation : Dictionary = {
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
		
		var duration : float = 1.0 / fps
		while animation.timer >= duration:
			animation.timer -= duration
			animation.frame = (animation.frame + 1) % animation.frameCount
			
			_update_frame(animation)
	
func _update_frame(animation: Dictionary):
	var sprite : int = animation.frame * frameWidth
	animation.atlas.region = Rect2(sprite, 0, frameWidth, frameHeight)
