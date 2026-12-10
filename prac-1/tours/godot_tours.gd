@tool
extends "res://addons/godot_tours/gdtour_metadata.gd"

func _define() -> void:
	auto_open_tour_list = true

	title = tr("Welcome to GDTours")
	subtitle = tr("Get to Know 3D")
	description.push_back("[center]" + tr("In this series of guided workshops, you take your first steps in Godot and GDScript!") + "[/center]")

	register_tour(
		"p1_editor",
		"p1.0",
		tr("Редактор Godot"),
		10,
		"res://tours/prac1/tours/tour_p1_redactor_basics.gd",
	)
	register_tour(
		"p1_code",
		"p1.gd",
		tr("Основы GDScript"),
		15,
		"res://tours/prac1/tours/tour_p1_code_basics.gd",
	)
	#register_tour(
		#"p1_character",
		#"p1.1",
		#tr("Персонаж: CharacterBody2D"),
		#7,
		#"res://tours/prac1/tours/tour_p1_character.gd",
	#)
	#register_tour(
		#"p1_pickups",
		#"p1.2",
		#tr("Подбираемые объекты: RigidBody2D"),
		#4,
		#"res://tours/prac1/tours/tour_p1_pickups.gd",
	#)
	#register_tour(
		#"p1_modules",
		#"p1.3",
		#tr("Модули"),
		#6,
		#"res://tours/prac1/tours/tour_p1_modules.gd",
	#)
	#register_tour(
		#"p1_controllers",
		#"p1.4",
		#tr("Контроллеры персонажа"),
		#6,
		#"res://tours/prac1/tours/tour_p1_controllers.gd",
	#)
	#register_tour(
		#"p1_activation_zones",
		#"p1.5",
		#tr("Зоны активации"),
		#9,
		#"res://tours/prac1/tours/tour_p1_activation_zones.gd",
	#)
	#register_tour(
		#"p1_global_ui",
		#"p1.6",
		#tr("Глобальный UI"),
		#5,
		#"res://tours/prac1/tours/tour_p1_global_ui_controller.gd",
	#)
	#register_tour(
		#"p1_global_node",
		#"p1.7",
		#tr("Глобальная нода GShell"),
		#7,
		#"res://tours/prac1/tours/tour_p1_global_node.gd",
	#)
