class_name ScriptCalls

var game

func _init(game_instance: Screen) -> void:
    self.game = game_instance

## Helpers
func get_state():
    return self.game.app_root.state

## Script calls
func show_npc_dialog(title: String, content: String, npc: int) -> void:
    game.get_node('NpcDialog').show_content(title, content, npc)

func hide_npc_dialog() -> void:
    game.get_node('NpcDialog').hide()

func show_wide_dialog(content: String) -> void:
    game.get_node('WideDialog').show_content(content)

func hide_wide_dialog() -> void:
    game.get_node('WideDialog').hide()

func show_confirm_dialog() -> void:
    game.get_node('CommandButtons').hide()
    game.get_node('ConfirmButtons').show()

func hide_confirm_dialog() -> void:
    game.get_node('CommandButtons').show()
    game.get_node('ConfirmButtons').hide()

func add_quest(id: String, desc: String) -> void:
    var state = self.game.app_root.state
    state.add_quest(id, desc)

func has_quest(id: String, yes: int, no: int) -> void:
    var state = self.get_state()
    if state.has_quest(id):
        self.game.script_runner.set_pointer(yes)
    else:
        self.game.script_runner.set_pointer(no)

func has_completed_quest(id: String, yes: int, no: int) -> void:
    var state = self.get_state()
    if state.has_completed_quest(id):
        self.game.script_runner.set_pointer(yes)
    else:
        self.game.script_runner.set_pointer(no)

func update_quest(id: String, status: Quest.Status) -> void:
    var state = self.get_state()
    state.update_quest(id, status)

func add_quest_item(id: String, desc: String, icon: int) -> void:
    var state = self.get_state()
    state.add_quest_item(id, desc, icon)

func has_quest_item(id: String, yes: int, no: int) -> void:
    var state = self.get_state()
    if state.has_quest_item(id):
        self.game.script_runner.set_pointer(yes)
    else:
        self.game.script_runner.set_pointer(no)

func has_quest_item_count(id: String, count: int, yes: int, no: int) -> void:
    var state = self.get_state()
    if state.has_quest_item_count(id, count):
        self.game.script_runner.set_pointer(yes)
    else:
        self.game.script_runner.set_pointer(no)

func update_quest_item(id: String, count: int) -> void:
    var state = self.get_state()
    state.update_quest_item(id, count)

func load_map(id: String) -> void:
    self.show_wide_dialog("Loading map...")
    self.game.load_map(id)
    self.hide_wide_dialog()

func if_confirm(yes: int, no: int) -> void:
    if self.game.script_runner.current_cond:
        self.game.script_runner.set_pointer(yes)
    else:
        self.game.script_runner.set_pointer(no)

func show_shop(id: String) -> void:
    pass
    #self.game.show_

func hide_shop() -> void:
    pass

func exit_script() -> void:
    self.game.script_runner.set_pointer(-1)
