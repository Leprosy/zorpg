extends Screen

const SPEED = 1 # All geometries are 1m width/tall/depth
const CAMERA_SHAKE_BLOCKED_MOVE = 0.005
const CAMERA_SHAKE_PERIOD = 0.15
const MOVE_DURATION = 0.075

var char_portrait_scene = preload("res://components/chars/char-portrait.tscn")
var is_scripting = false
var script_runner: ScriptRunner

func _ready() -> void:
    var state = self.app_root.state
    for character: Character in state.party.chars:
        var portrait: CharPortrait = char_portrait_scene.instantiate()
        portrait.custom_minimum_size.x = 84
        $Characters.add_child(portrait)
        portrait.set_face(character.portrait)
        portrait.connect("gui_input", self._on_portrait_pressed.bind(character))
    self.load_map("test_map")


## Helpers
func get_map() -> GameMap:
    var map_holder = $PC/VC/V/CurrentMap
    return map_holder.get_children()[0]

func camera_shake(magnitude: float) -> void:
    var camera = $PC/VC/V/Party/Camera3D
    var initial_transform: Transform3D = camera.transform # Store the full initial transform of the camera
    var elapsed_time: float = 0.0
    while elapsed_time < CAMERA_SHAKE_PERIOD:
        var offset = Vector3(randf_range(-magnitude, magnitude),
                            randf_range(-magnitude, magnitude),
                            0.0)
        camera.transform.origin = initial_transform.origin + offset
        elapsed_time += get_process_delta_time()
        await get_tree().process_frame
    camera.transform = initial_transform # Reset back to the original transform

func is_playing() -> bool:
    return $PC.visible and not self.is_scripting

func get_data_instance(id: String, data_type: String):
    var res = load ("res://data/%s/%s.tscn" % [data_type, id])
    var inst = res.instantiate()
    return inst

func load_map(id: String) -> void:
    var map = $PC/VC/V/CurrentMap.get_children() as Array[GameMap]
    if len(map):
        map[0].queue_free()
    $PC/VC/V/CurrentMap.add_child(get_data_instance(id, "maps"))
    # Position of the party. TODO: this can come from map metadata?
    $PC/VC/V/Party.position.x = 0
    $PC/VC/V/Party.position.z = 0

func load_shop(id: String) -> void:
    $PC.hide()
    $ShopView.open(get_data_instance(id, "shops"))
    $ShopView.show()

## Movement functions
func _on_forward_pressed() -> void:
    self._execute_move(-$PC/VC/V/Party.global_basis.z)

func _on_backwards_pressed() -> void:
    self._execute_move($PC/VC/V/Party.global_basis.z)

func _on_strafe_left_pressed() -> void:
    self._execute_move(-$PC/VC/V/Party.global_basis.x)

func _on_strafe_right_pressed() -> void:
    self._execute_move($PC/VC/V/Party.global_basis.x)

func _on_turn_left_pressed() -> void:
    self._execute_turn(1)

func _on_turn_right_pressed() -> void:
    self._execute_turn(-1)

func _execute_move(direction: Vector3) -> void:
    if not self.is_playing():
        return
    var party = $PC/VC/V/Party
    var new_position = party.global_position + direction * SPEED
    var is_passable = self.get_map().is_cell_passable(new_position)
    if not is_passable:
        self.camera_shake(CAMERA_SHAKE_BLOCKED_MOVE)
        return
    var tween = get_tree().create_tween()
    tween.tween_property(party, "position", new_position , MOVE_DURATION)
    tween.play()
    await tween.finished
    var script = get_map().get_cell_script(new_position)
    if len(script):
        self.script_runner = ScriptRunner.new(script, self)
    else:
        self.script_runner = null

func _execute_turn(direction: int) -> void:
    if not self.is_playing():
        return
    var party = $PC/VC/V/Party
    var tween = get_tree().create_tween()
    var new_position = party.rotation + Vector3(0, direction * PI / 2, 0)
    tween.tween_property(party, "rotation", new_position , MOVE_DURATION)
    tween.play()
    await tween.finished


# Commands buttons & similar stuff
func _on_yes_pressed() -> void:
    self.script_runner.set_cond(true)
    self.script_runner.run()

func _on_no_pressed() -> void:
    self.script_runner.set_cond(false)
    self.script_runner.run()

func _on_pc_gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and not event.pressed:
        if self.script_runner:
            if not self.is_scripting:
                self.is_scripting = true
            self.script_runner.run()

func _on_portrait_pressed(event: InputEvent, data: Character):
    if self.is_scripting or $QuestView.visible:
        return
    if event is InputEventMouseButton and not event.pressed:
        $PC.hide()
        $CharacterView.show()
        $CharacterView.set_data(data)

func _on_quests_pressed() -> void:
    if not self.is_playing():
        return
    $PC.hide()
    $QuestView.show()
    $QuestView.set_data(self.app_root.state)



# Debug
func _on_button_8_pressed() -> void:
    self.load_map("taldo")

func _on_button_7_pressed() -> void:
    self.load_map("test_map")
