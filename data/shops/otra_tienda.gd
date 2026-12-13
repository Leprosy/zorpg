extends Panel


func _on_title_3_gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and not event.pressed:
        print("Comprando copetae")


func _on_title_2_gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and not event.pressed:
        print("Comprando puxos")
