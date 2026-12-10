@abstract
extends Node3D
class_name ModuleBasic3D

@abstract
func activate(_args: Dictionary[String, Variant] = {}) -> void;

func destroy(_args: Dictionary[String, Variant] = {}) -> void:
	queue_free()
