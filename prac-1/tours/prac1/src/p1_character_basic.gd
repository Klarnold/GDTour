extends CharacterBody2D
class_name P1CharacterBasic

@export var speed: float = 200.0;
@export_range(0.0, 10.0, 0.1) var steering_factor: float = 4.0;
@export var fall_speed_cap: float = 30.0;

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity");

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	var direction: float = Input.get_axis("left", "right");
	
	velocity.x = lerp(velocity.x, direction * speed * steering_factor, delta);
	
	if !is_on_floor():
		#print()
		velocity.y = clampf(velocity.y + gravity * delta * steering_factor, -fall_speed_cap, fall_speed_cap); 
	move_and_slide();
