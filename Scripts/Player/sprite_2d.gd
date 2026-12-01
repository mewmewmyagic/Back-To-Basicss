@tool
class_name SpriteStack
extends Sprite2D

@export var showSprites = false: set = set_show_sprites
@export var rotateSprites = false: set = set_rotate_sprites

func set_show_sprites(_showSprites):
	showSprites = _showSprites
	
	if showSprites:
		render_sprites()
	else:
		clear_sprites()

func set_modulate_sprites(_modulate: Color):
	for i in get_children():
		i.set_modulate(_modulate)

func set_rotate_sprites(_rotateSprites):
	rotateSprites = _rotateSprites

func stack_rotation(_rotation):
	for sprite in get_children():
		sprite.rotation = _rotation

func _process(delta):
	if rotateSprites:
		for sprite in get_children():
			print("fuck")
			sprite.rotation += delta

func clear_sprites():
	for sprite in get_children():
		sprite.queue_free()

func _ready():
	render_sprites()

func render_sprites():
	clear_sprites()
	for i in range(0, hframes):
		var nextSprite = Sprite2D.new()
		nextSprite.texture = texture
		nextSprite.hframes = hframes
		nextSprite.frame = i
		nextSprite.position.y = -i
		add_child(nextSprite)
