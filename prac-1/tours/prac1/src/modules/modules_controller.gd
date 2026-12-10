extends Node2D
class_name ModulesController

func add_module_empty(module_class: ModuleBasic3D) -> void:
	pass


func remove_module(module_class, hiding: bool = false) -> void:
	for child: ModuleBasic3D in get_children():
		if child.typeof(module_class):
			child.destroy();
			break;
