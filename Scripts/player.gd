extends RigidBody3D
@onready var explosion_sound: AudioStreamPlayer = $ExplosionSound
@onready var success_sound: AudioStreamPlayer = $SuccessSound
@onready var engine_sound: AudioStreamPlayer3D = $EngineSound
@onready var booster_particles: GPUParticles3D = $BoosterParticles
@onready var booster_particles_left: GPUParticles3D = $BoosterParticles_left
@onready var booster_particles_right: GPUParticles3D = $BoosterParticles_right
@onready var explosion_particles: GPUParticles3D = $ExplosionParticles
@onready var mesh: MeshInstance3D = $Body
@onready var success_particles: GPUParticles3D = $SuccessParticles

var a: int = 0
var is_transitioning: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("Hello world")
	print("Y0ur mom")
	print("Booba")
## How much vertical force to apply when moving.
@export_range(750.0, 3000.0) var thrust: float = 1000.0
## How much rotation force to apply.
@export_range(75.0, 200.0) var torque_thrust: float = 100.0
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (Input.is_action_pressed("boost")):
		apply_central_force(basis.y * delta * thrust)
		booster_particles.emitting = true
		if engine_sound.playing == false:
			engine_sound.play()
	else:
		engine_sound.stop()
		booster_particles.emitting = false
	if (Input.is_action_pressed("rotate_left")):
		apply_torque(Vector3(0.0, 0.0, torque_thrust * delta))
		booster_particles_right.emitting = true
	else:
		booster_particles_right.emitting = false
	if(Input.is_action_pressed("rotate_right")):
		apply_torque(Vector3(0.0, 0.0, torque_thrust * (-delta)))
		booster_particles_left.emitting = true
	else:
		booster_particles_left.emitting = false


func _on_body_entered(body: Node) -> void:
	if is_transitioning == false:
		if "Goal" in body.get_groups():
			complete_level(body.file_path)
		if "Floor" in body.get_groups():
			crash_sequence()

func crash_sequence() -> void:
	mesh.visible = false
	engine_sound.stop()
	explosion_sound.play()
	explosion_particles.emitting = true
	booster_particles.emitting = false
	booster_particles_left.emitting = false
	booster_particles_right.emitting = false
	print("KABOOM!")
	set_process(false)
	is_transitioning = true
	var tween = create_tween()
	tween.tween_interval(2.5)
	tween.tween_callback(get_tree().reload_current_scene)
	
func complete_level(next_level) -> void:
	engine_sound.stop()
	success_sound.play()
	success_particles.emitting = true
	booster_particles.emitting = false
	booster_particles_left.emitting = false
	booster_particles_right.emitting = false
	print("LEVEL COMPLETED!")
	set_process(false)
	is_transitioning = true
	
	var tween = create_tween()
	tween.tween_interval(2.5)
	tween.tween_callback(get_tree().change_scene_to_file.bind(next_level))
