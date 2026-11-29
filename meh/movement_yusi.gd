extends CharacterBody3D

@export_group("Hareket Ayarları")
@export var walk_speed: float = 5.0
@export var sprint_speed: float = 8.0
@export var jump_velocity: float = 4.5
@export var rotation_speed: float = 60
@export var push_force: float = 2.0

@export_group("Referanslar")
# Inspector'dan karakterin görsel küpünü/modelini buraya sürükle
@onready var character_mesh: Node3D = $yusi/MeshInstance3D
# Mevcut node hiyerarşine göre kamera yolu
@onready var pivot: Node3D = $SpringArmPivot

func _physics_process(delta: float) -> void:
	# 1. Yerçekimi
	if not is_on_floor():
		velocity += get_gravity() * delta

	# 2. Zıplama
	if Input.is_action_just_pressed("jump_space_bar") and is_on_floor():
		velocity.y = jump_velocity

	# 3. Hız belirleme (Shift basılıysa koşma)
	var current_speed := sprint_speed if Input.is_action_pressed("sprint_shift") else walk_speed

	# 4. WASD girdisini al ve kameranın baktığı yöne çevir
	var input_dir := Input.get_vector("a_left", "d_right", "w_forward", "s_backwards")
	var direction := Vector3(input_dir.x, 0.0, input_dir.y).rotated(Vector3.UP, pivot.global_rotation.y).normalized()
	

	# 5. Hareketi ve dönüşü uygula
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
		
		# Sadece görsel modeli (küpü) yürüdüğün yöne yumuşakça döndür
		if character_mesh:
			var target_angle := atan2(direction.x, direction.z)
			character_mesh.rotation.y = lerp_angle(character_mesh.rotation.y, target_angle, rotation_speed * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, current_speed)
		velocity.z = move_toward(velocity.z, 0.0, current_speed)

	move_and_slide()
	
	# Çarpılan RigidBody3D objelerine itme kuvveti uygula
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		if collider is RigidBody3D:
			collider.apply_central_impulse(-collision.get_normal() * push_force)
