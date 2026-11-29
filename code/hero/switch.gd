extends Node2D

@onready var active = 1
var quantity_hero = 0
@export var quantity_for_victory = 2
var check := true
@export var right_edge = 1150
var switching := false

func _ready() -> void:
	add_to_group("hero_manager")
	Events.hero_gone.connect(change_quantity)
	var hero_now = get_tree().get_nodes_in_group("hero")
	quantity_hero = hero_now.size()
	var i = 1
	for hero in hero_now:
		hero.get_node("Camera2D").limit_right = right_edge
		hero.player_id = i
		i += 1
	Events.who_active.emit(active)
	Events.quantity_victory_text.emit(quantity_for_victory)
	MenuMusic.stop()
	if !LevelMusic.playing:
		LevelMusic.play()
	if !Globals.music_on:
		LevelMusic.stop()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("switch_hero") and not switching and quantity_hero > 1:
		var new_active = active + 1 if active != quantity_hero else 1
		smooth_switch(active, new_active)
	if Input.is_action_just_pressed("switch_hero_back") and not switching and quantity_hero > 1:
		var new_active = quantity_hero if active == 1 else active - 1
		smooth_switch(active, new_active)


func change_quantity(id_gone: int):
	var dead_hero = get_hero_by_id(id_gone)
	var dead_cam = dead_hero.get_node("Camera2D")
	var was_active: bool = (active == id_gone)
	quantity_hero -= 1
	
	if dead_hero:
		dead_hero.player_id = -1
		dead_hero.is_transitioning = true
		
	for player in get_tree().get_nodes_in_group("hero"):
		if player.player_id > id_gone:
			player.player_id -= 1
			
	if was_active:
		active = clampi(id_gone, 1, max(quantity_hero, 1))
	elif active > id_gone:
		active -= 1
		
	Events.who_active.emit(active)
	
	if quantity_hero <= 0 and quantity_for_victory != 0:
		if dead_cam and dead_hero:
			var saved_pos = dead_cam.global_position
			dead_hero.remove_child(dead_cam)
			add_child(dead_cam) 
			dead_cam.top_level = true
			dead_cam.global_position = saved_pos
			dead_cam.enabled = true
			dead_cam.make_current()
		Events.lost.emit()
		
	elif quantity_for_victory == 0:
		Events.all_win.emit()
		if check:
			check = false
			Events.final_win.emit()
	if was_active and quantity_hero > 0 and dead_cam and not switching:
		smooth_switch_from_camera(dead_cam, active)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if not body.is_in_group("hero"):
		return
	quantity_for_victory -= 1
	Events.win.emit(active)

func _on_dead_body_entered(body: Node2D) -> void:
	if body.is_in_group("hero") and body.player_id > 0:
		Events.hero_gone.emit(body.player_id)
	body.queue_free()

func smooth_switch(old_id: int, new_id: int) -> void:
	switching = true
	var old_hero = get_hero_by_id(old_id)
	var new_hero = get_hero_by_id(new_id)
	if not old_hero or not new_hero:
		switching = false
		return
	var old_cam: Camera2D = old_hero.get_node("Camera2D")
	var new_cam: Camera2D = new_hero.get_node("Camera2D")
	old_hero.is_transitioning = true
	new_hero.is_transitioning = true
	active = new_id
	Events.who_active.emit(active)
	var saved := old_cam.global_position
	old_cam.top_level = true
	old_cam.position = saved
	old_cam.enabled = true
	old_cam.make_current()
	var tween = create_tween()
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(old_cam, "position", new_cam.global_position, 0.35)
	tween.tween_property(old_cam, "zoom", new_cam.zoom, 0.35)
	await tween.finished
	old_cam.top_level = false
	old_cam.position = Vector2.ZERO
	old_cam.enabled = false
	new_cam.enabled = true
	new_cam.make_current()
	old_hero.is_transitioning = false
	new_hero.is_transitioning = false
	switching = false

func smooth_switch_from_camera(from_cam: Camera2D, new_id: int) -> void:
	var new_hero = get_hero_by_id(new_id)
	if not new_hero:
		return
	var new_cam: Camera2D = new_hero.get_node("Camera2D")
	var old_parent := from_cam.get_parent()
	var saved := from_cam.global_position
	switching = true
	new_hero.is_transitioning = true
	if old_parent:
		old_parent.remove_child(from_cam)
	add_child(from_cam)
	from_cam.top_level = true
	from_cam.position = saved
	from_cam.enabled = true
	from_cam.make_current()
	var tween := create_tween()
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(from_cam, "position", new_cam.global_position, 0.35)
	tween.tween_property(from_cam, "zoom", new_cam.zoom, 0.35)
	await tween.finished
	new_cam.enabled = true
	new_cam.make_current()
	from_cam.queue_free()
	new_hero.is_transitioning = false
	switching = false

func get_hero_by_id(id: int):
	for h in get_tree().get_nodes_in_group("hero"):
		if h.player_id == id:
			return h
	return null
