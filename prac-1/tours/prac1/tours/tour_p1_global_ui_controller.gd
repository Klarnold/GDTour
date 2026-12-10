@tool
extends GDTour

const PATH_LAYER_SCRIPT := "res://experiments/studies/prac1/work/global_ui_layer.gd"
const PATH_UI_SAMPLE := "res://experiments/studies/prac1/work/ui_sample.tscn"
const PATH_TEST_SCENE := "res://experiments/studies/prac1/work/global_ui_test.tscn"
const PATH_TEST_SCRIPT := "res://experiments/studies/prac1/work/global_ui_test.gd"


func _build() -> void:
	set_command_context(CommandContext.TOUR_RESET)
	editor_reset_state()

	set_command_context(CommandContext.WELCOME_BOOKEND)
	_steps_welcome()

	set_command_context(CommandContext.TOUR_STEP)
	_step_6_1_autoload()
	_step_6_2_canvas_layer()
	_step_6_3_script_and_autoload()
	_step_6_4_push_and_pop()
	_step_6_5_test_scene()

	set_command_context(CommandContext.FINALE_BOOKEND)
	_steps_finale()


func _steps_welcome() -> void:
	bubble_set_bookend_title(atr("Глобальный интерфейс"))
	bubble_set_bookend_button_text(atr("НАЧАТЬ"))
	bubble_add_bookend_text([
		"[center]" + atr("В этом туре вы собираете глобальный интерфейс: слой, который остаётся на экране, когда игровая сцена меняется.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("Вы зарегистрируете CanvasLayer как автозагрузку GlobalUILayer, напишете push_ui и pop_ui и проверите стек на тестовой сцене.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)


func _step_6_1_autoload() -> void:
	bubble_set_title(atr("6.1 Автозагрузка"))
	bubble_add_text([
		atr("Автозагрузка (Autoload) — узел, который Godot создаёт раньше любой сцены. Список задаётся в [b]Project > Project Settings > Globals > Autoload[/b]."),
		atr("К такому узлу обращаются по имени из любого скрипта. Он переживает смену сцены: новый уровень его не удаляет."),
		atr("Автозагрузку держат для сервисов: звук, сохранения, общий интерфейс. Контент уровня живёт в сценах уровня."),
	])
	complete_step()


func _step_6_2_canvas_layer() -> void:
	bubble_set_title(atr("6.2 CanvasLayer"))
	bubble_add_text([
		atr("[b]CanvasLayer[/b] рисует в собственном слое поверх игрового мира. Порядок слоёв задаёт свойство [b]layer[/b]: большее значение рисуется выше."),
		atr("Если CanvasLayer зарегистрирован как автозагрузка, он остаётся на экране, когда игровая сцена меняется. Корню глобального интерфейса нужно именно это."),
		atr("Control, родитель которого — этот слой, находится в экранных координатах."),
	])
	complete_step()


func _step_6_3_script_and_autoload() -> void:
	var layer_path := PATH_LAYER_SCRIPT
	context_set_script()
	bubble_set_title(atr("6.3 Скрипт и автозагрузка"))
	bubble_add_text([
		atr("Создайте папку [b]res://experiments/studies/prac1/work/[/b]."),
		atr("В ней создайте скрипт [b]res://experiments/studies/prac1/work/global_ui_layer.gd[/b]:"),
	])
	bubble_add_code([
		"extends CanvasLayer",
		"class_name GlobalUILayer",
	])
	bubble_add_text([
		atr("Откройте [b]Project > Project Settings > Globals > Autoload[/b]. В Path укажите этот скрипт. В Node Name впишите точно [b]GlobalUILayer[/b] (редактор может подставить GlobalUiLayer — поправьте регистр) и оставьте автозагрузку включённой."),
		atr("Синглтон вызывается как [b]GlobalUILayer[/b] из любого скрипта. Это имя узла автозагрузки, отдельный preload не нужен."),
		atr("Сохраните скрипт и project.godot, чтобы проверка прочитала файлы с диска."),
	])
	bubble_add_task(
		atr("Скрипт global_ui_layer.gd с extends CanvasLayer и class_name GlobalUILayer, автозагрузка с именем GlobalUILayer"),
		1,
		func(_task) -> int:
			var text := self._read_text(layer_path)
			if not text.contains("class_name GlobalUILayer"):
				return 0
			if not text.contains("extends CanvasLayer"):
				return 0
			if not self._has_autoload("GlobalUILayer", layer_path):
				return 0
			return 1
	)
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR, EditorNodePoints.FILE_SYSTEM_DOCK], true)
	complete_step()


func _step_6_4_push_and_pop() -> void:
	var layer_path := PATH_LAYER_SCRIPT
	context_set_script()
	bubble_set_title(atr("6.4 push_ui и pop_ui"))
	bubble_add_text([
		atr("Допишите в [b]global_ui_layer.gd[/b] два метода. Скрипт целиком:"),
	])
	bubble_add_code([
		"extends CanvasLayer",
		"class_name GlobalUILayer",
		"",
		"func push_ui(ui_packed: PackedScene, _args: Dictionary[String, Variant] = {}) -> Node:",
		"	var ui := ui_packed.instantiate()",
		"	add_child(ui)",
		"	return ui",
		"",
		"func pop_ui(ui: Control = null) -> void:",
		"	if ui != null:",
		"		if is_instance_valid(ui) and ui.get_parent() == self:",
		"			ui.queue_free()",
		"		return",
		"	if get_child_count() == 0:",
		"		return",
		"	get_child(get_child_count() - 1).queue_free()",
	])
	bubble_add_text([
		atr("[b]push_ui[/b] создаёт экземпляр PackedScene и добавляет его дочерним узлом слоя. Метод возвращает этот узел."),
		atr("[b]pop_ui(ui)[/b] освобождает переданный Control, если он является дочерним узлом слоя. [b]pop_ui()[/b] с null освобождает последний дочерний узел."),
		atr("Словарь [b]_args[/b] пока не читается: он зарезервирован под данные настройки, которые появятся позже."),
		atr("Сохраните скрипт."),
	])
	bubble_add_task(
		atr("В global_ui_layer.gd есть func push_ui, func pop_ui, PackedScene и add_child"),
		1,
		func(_task) -> int:
			var text := self._read_text(layer_path)
			if not text.contains("func push_ui"):
				return 0
			if not text.contains("func pop_ui"):
				return 0
			if not text.contains("PackedScene"):
				return 0
			if not text.contains("add_child"):
				return 0
			return 1
	)
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func _step_6_5_test_scene() -> void:
	var ui_sample_path := PATH_UI_SAMPLE
	var test_scene_path := PATH_TEST_SCENE
	var test_script_path := PATH_TEST_SCRIPT
	context_set_2d()
	bubble_set_title(atr("6.5 Тестовая сцена"))
	bubble_add_text([
		atr("Создайте [b]res://experiments/studies/prac1/work/ui_sample.tscn[/b]. Корень — Control: подойдут Panel, Label, Control или MarginContainer."),
		atr("Создайте [b]res://experiments/studies/prac1/work/global_ui_test.tscn[/b]. Корень — [b]Node2D[/b]. Добавьте два дочерних [b]Button[/b] с именами точно [b]add_ui[/b] и [b]pop_ui[/b]."),
		atr("На корень повесьте скрипт [b]res://experiments/studies/prac1/work/global_ui_test.gd[/b]:"),
	])
	bubble_add_code([
		"extends Node2D",
		"",
		"@export var ui_scene: PackedScene",
		"",
		"func _on_add_ui_pressed() -> void:",
		"	if ui_scene:",
		"		GlobalUILayer.push_ui(ui_scene)",
		"",
		"func _on_pop_ui_pressed() -> void:",
		"	GlobalUILayer.pop_ui()",
	])
	bubble_add_text([
		atr("Подключите сигнал [b]pressed[/b] кнопки add_ui к [b]_on_add_ui_pressed[/b], а сигнал [b]pressed[/b] кнопки pop_ui к [b]_on_pop_ui_pressed[/b]. В инспекторе корня назначьте [b]ui_sample.tscn[/b] свойству [b]ui_scene[/b]."),
		atr("Запустите сцену. [b]add_ui[/b] кладёт контрол в стек, [b]pop_ui[/b] снимает последний. Интерфейс виден, хотя тестовая сцена — Node2D: [b]GlobalUILayer[/b] — автозагрузка и живёт отдельно от неё."),
		atr("Сохраните сцены и скрипт."),
	])
	bubble_add_task(
		atr("ui_sample.tscn с корнем Control, в global_ui_test.tscn кнопки add_ui и pop_ui, в скрипте вызовы GlobalUILayer.push_ui и GlobalUILayer.pop_ui"),
		1,
		func(_task) -> int:
			var sample := self._read_text(ui_sample_path)
			var sample_ok := (
				sample.contains("type=\"Control\"")
				or sample.contains("type=\"Panel\"")
				or sample.contains("type=\"Label\"")
				or sample.contains("type=\"MarginContainer\"")
			)
			if not sample_ok:
				return 0
			var test_scene := self._read_text(test_scene_path)
			if not test_scene.contains("name=\"add_ui\""):
				return 0
			if not test_scene.contains("name=\"pop_ui\""):
				return 0
			var test_script := self._read_text(test_script_path)
			if not test_script.contains("GlobalUILayer.push_ui"):
				return 0
			if not test_script.contains("GlobalUILayer.pop_ui"):
				return 0
			return 1
	)
	highlight_editor_nodes([
		EditorNodePoints.SCENE_DOCK,
		EditorNodePoints.INSPECTOR_DOCK,
		EditorNodePoints.FILE_SYSTEM_DOCK,
	], true)
	complete_step()


func _steps_finale() -> void:
	bubble_set_bookend_title(atr("Глобальный интерфейс готов"))
	bubble_set_bookend_button_text(atr("ДАЛЕЕ"))
	bubble_add_bookend_text([
		"[center]" + atr("GlobalUILayer — автозагрузка на CanvasLayer. push_ui ставит интерфейс поверх игры, pop_ui снимает последний элемент стека.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("Дальше — GShell и глобальный узел: к сервису обращаются по имени так же, как к GlobalUILayer.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)


# Godot 4.7 already declares Node.atr(message, context).
@warning_ignore("native_method_override")
func atr(message: String, context: StringName = &"") -> String:
	return tr(message, context)


func _read_text(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	return file.get_as_text()


func _has_autoload(autoload_name: String, script_path: String) -> bool:
	var key := "autoload/" + autoload_name
	if not ProjectSettings.has_setting(key):
		return false
	return str(ProjectSettings.get_setting(key)).contains(script_path)
