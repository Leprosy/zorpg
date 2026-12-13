extends Panel

var state: State

func _ready():
    self.state = self.get_parent().get_parent().get_parent().app_root.state
    print(self.state)
    print("gold %s" % self.state.gold)

func _on_title_3_gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and not event.pressed:
        print("Comprando copetae")

func _on_title_2_gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and not event.pressed:
        print("Comprando puxos")
