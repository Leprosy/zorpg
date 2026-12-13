extends PanelContainer

func open(inst: Node) -> void:
    $ShopInstance.add_child(inst)

func _on_close_pressed() -> void:
    for node in $ShopInstance.get_children():
        node.queue_free()
    self.get_parent().get_node('PC').show()
    self.hide()
