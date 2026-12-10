@tool
extends GDTour

const WORK_DIR := "res://experiments/studies/prac1/work/"
const PATH_MODULE_BASIC_TSCN := WORK_DIR + "module_basic.tscn"
const PATH_MODULE_BASIC_GD := WORK_DIR + "module_basic.gd"
const PATH_M_PICKUP_TSCN := WORK_DIR + "m_pickup.tscn"
const PATH_M_PICKUP_GD := WORK_DIR + "m_pickup.gd"
const PATH_M_PICKUP_TEST_TSCN := WORK_DIR + "m_pickup_test.tscn"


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
	var text := file.get_as_text()
	file.close()
	return text


func _build() -> void:
	set_command_context(CommandContext.TOUR_RESET)
	editor_reset_state()

	set_command_context(CommandContext.WELCOME_BOOKEND)
	_steps_welcome()

	set_command_context(CommandContext.TOUR_STEP)
	_step_31_theory()
	_step_32_theory()
	_step_33_basic()
	_step_34_inherited()
	_step_35_pickup()
	_step_36_test()

	set_command_context(CommandContext.FINALE_BOOKEND)
	_steps_finale()


func _steps_welcome() -> void:
	bubble_set_bookend_title(atr("Модули"))
	bubble_set_bookend_button_text(atr("НАЧАТЬ"))
	bubble_add_bookend_text([
		"[center]" + atr("Модуль — это маленькая сцена со своим скриптом. Её можно добавить, заменить или снять, не переписывая всю игру.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("Вы соберёте базу ModuleBasic, наследника MPickUp и тестовую сцену, где зона узнаёт тело по скрипту.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)
	bubble_add_bookend_text([
		"[center]" + atr("Все файлы этого тура сохраняйте в res://experiments/studies/prac1/work/.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)


func _step_31_theory() -> void:
	bubble_set_title(atr("3.1. Сущность, компонент, система"))
	bubble_add_text([
		atr("На практике ECS читается из трёх частей. [b]Entity[/b] — это идентификатор или объект. [b]Component[/b] — данные, которые на нём висят. [b]System[/b] — логика, которая обходит компоненты и обновляет их."),
		atr("В Godot рядом с этой схемой стоят привычные роли. Узел — сущность. Маленький узел-модуль — компонент с данными. Контроллер, который эти модули тикает (раз за кадр обходит и обновляет), — система."),
		atr("Сам Godot при этом остаётся деревом узлов и скриптов. Схема нужна, чтобы держать данные модуля отдельно от логики, которая его обновляет."),
	])
	complete_step()


func _step_32_theory() -> void:
	bubble_set_title(atr("3.2. Зачем делить на модули"))
	bubble_add_text([
		atr("Скрипт, который знает про всю сцену сразу, быстро становится нередактируемым. Так бывает и на маленьком проекте, и на большом: правка одной механики цепляет остальные."),
		atr("Модуль можно добавить, заменить или убрать отдельно от остальных. Сцена-наследник делит базу с родителем и переопределяет только свои куски."),
		atr("Общая правка живёт в базовой сцене и доходит до наследников. Частная правка остаётся у того наследника, которому она нужна."),
	])
	complete_step()


func _step_33_basic() -> void:
	context_set_2d()
	bubble_set_title(atr("3.3. База ModuleBasic"))
	bubble_add_text([
		atr("Создайте папку [b]res://experiments/studies/prac1/work/[/b], если её ещё нет."),
		atr("Сделайте новую сцену. Корень — [b]Node2D[/b]. Сохраните её как [b]res://experiments/studies/prac1/work/module_basic.tscn[/b]."),
		atr("Прикрепите к корню скрипт [b]res://experiments/studies/prac1/work/module_basic.gd[/b] и вставьте в него код ниже. Сохраните сцену и скрипт на диск: проверка читает сохранённые файлы."),
	])
	bubble_add_code([
		"extends Node2D\nclass_name ModuleBasic",
	])
	bubble_add_task(
		atr("Сохраните module_basic.tscn с корнем Node2D и module_basic.gd с extends Node2D и class_name ModuleBasic"),
		1,
		func(_task: Task) -> int:
			var scene_text := _read_text(PATH_MODULE_BASIC_TSCN)
			var script_text := _read_text(PATH_MODULE_BASIC_GD)
			var scene_ok := scene_text.contains('type="Node2D"')
			var script_ok := script_text.contains("class_name ModuleBasic") and script_text.contains("extends Node2D")
			return 1 if scene_ok and script_ok else 0
	)
	highlight_editor_nodes([
		EditorNodePoints.SCENE_DOCK,
		EditorNodePoints.SCRIPT_EDITOR,
	], true)
	complete_step()


func _step_34_inherited() -> void:
	context_set_2d()
	bubble_set_title(atr("3.4. Наследник MPickUp"))
	bubble_add_text([
		atr("Откройте [b]Scene → New Inherited Scene[/b] и выберите [b]module_basic.tscn[/b]."),
		atr("Переименуйте корень в [b]MPickUp[/b]. Сохраните сцену как [b]res://experiments/studies/prac1/work/m_pickup.tscn[/b]."),
		atr("В файле наследника есть [b]instance=[/b]: он указывает на базовую сцену. Поэтому правки ModuleBasic доходят до MPickUp, а собственные узлы и свойства остаются у наследника."),
	])
	bubble_add_task(
		atr("Сохраните m_pickup.tscn: instance на module_basic.tscn и корень с именем MPickUp"),
		1,
		func(_task: Task) -> int:
			var scene_text := _read_text(PATH_M_PICKUP_TSCN)
			var inherited := scene_text.contains("instance=") and scene_text.contains("module_basic.tscn") and scene_text.contains('name="MPickUp"')
			return 1 if inherited else 0
	)
	highlight_editor_nodes([
		EditorNodePoints.SCENE_DOCK,
		EditorNodePoints.FILE_SYSTEM_DOCK,
	], true)
	complete_step()


func _step_35_pickup() -> void:
	context_set_script()
	bubble_set_title(atr("3.5. Зона и скрипт MPickUp"))
	bubble_add_text([
		atr("Откройте [b]m_pickup.tscn[/b]. На корне [b]MPickUp[/b] добавьте дочерний узел [b]Area2D[/b] и назовите его [b]Area2D[/b]."),
		atr("Дайте зоне дочерний [b]CollisionShape2D[/b] и назначьте ему форму, например RectangleShape2D. Без формы зона не видит тела. Сохраните сцену."),
		atr("Прикрепите к корню скрипт [b]res://experiments/studies/prac1/work/m_pickup.gd[/b]. ModuleBasic уже должен быть сохранён, чтобы строка extends ModuleBasic собралась."),
	])
	bubble_add_code([_pickup_script_snippet()])
	bubble_add_text([
		atr("[b]allowed_class[/b] — скрипт, который зоне разрешено узнавать. На тестовой сцене вы назначите его в инспекторе. Пустое поле или другой скрипт зона пропускает."),
	])
	bubble_add_task(
		atr("Сохраните m_pickup.gd с class_name MPickUp, extends ModuleBasic и allowed_class: Script, а в m_pickup.tscn добавьте Area2D"),
		1,
		func(_task: Task) -> int:
			var script_text := _read_text(PATH_M_PICKUP_GD)
			var scene_text := _read_text(PATH_M_PICKUP_TSCN)
			var script_ok := (
				script_text.contains("class_name MPickUp")
				and script_text.contains("extends ModuleBasic")
				and script_text.contains("allowed_class")
				and script_text.contains("Script")
			)
			var scene_ok := scene_text.contains('type="Area2D"')
			return 1 if script_ok and scene_ok else 0
	)
	highlight_editor_nodes([
		EditorNodePoints.SCENE_DOCK,
		EditorNodePoints.SCRIPT_EDITOR,
		EditorNodePoints.INSPECTOR_DOCK,
	], true)
	complete_step()


func _step_36_test() -> void:
	context_set_2d()
	bubble_set_title(atr("3.6. Тестовая сцена"))
	bubble_add_text([
		atr("Создайте [b]res://experiments/studies/prac1/work/m_pickup_test.tscn[/b]. Поместите в неё экземпляр [b]m_pickup.tscn[/b], чтобы файл ссылался на эту сцену."),
		atr("Добавьте тело, которое зона может увидеть: [b]CharacterBody2D[/b] или [b]RigidBody2D[/b], и ему тоже [b]CollisionShape2D[/b] с формой. Поставьте фигуры друг на друга. Слои коллизии по умолчанию уже пересекаются."),
		atr("Повесьте на тело сохранённый скрипт и назначьте [b]этот же скрипт[/b] в [b]Allowed Class[/b] у MPickUp. Запустите сцену. Строка в Output появится только когда скрипт тела совпал с allowed_class. Чужой скрипт или пустое поле зона пропускает."),
	])
	bubble_add_task(
		atr("Сохраните m_pickup_test.tscn со ссылкой на m_pickup.tscn и телом CharacterBody2D или RigidBody2D"),
		1,
		func(_task: Task) -> int:
			var scene_text := _read_text(PATH_M_PICKUP_TEST_TSCN)
			var has_pickup := scene_text.contains("m_pickup.tscn")
			var has_body := scene_text.contains('type="CharacterBody2D"') or scene_text.contains('type="RigidBody2D"')
			return 1 if has_pickup and has_body else 0
	)
	highlight_editor_nodes([
		EditorNodePoints.SCENE_DOCK,
		EditorNodePoints.INSPECTOR_DOCK,
		EditorNodePoints.FILE_SYSTEM_DOCK,
	], true)
	complete_step()


func _steps_finale() -> void:
	bubble_set_bookend_title(atr("Дальше контроллеры"))
	bubble_set_bookend_button_text(atr("ДАЛЕЕ"))
	bubble_add_bookend_text([
		"[center]" + atr("ModuleBasic задаёт базу. MPickUp наследует её, добавляет зону и узнаёт тело по скрипту в allowed_class.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("Дальше эту работу забирает контроллер: он тикает модули, добавляет их и снимает, не разбирая устройство каждого.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)


func _pickup_script_snippet() -> String:
	var lines := PackedStringArray([
		"extends ModuleBasic",
		"class_name MPickUp",
		"",
		"@export var allowed_class: Script",
		"",
		"func _ready() -> void:",
		"\tvar zone := get_node_or_null(\"Area2D\") as Area2D",
		"\tif zone:",
		"\t\tzone.body_entered.connect(_on_body_entered)",
		"",
		"func _on_body_entered(body: Node2D) -> void:",
		"\tif allowed_class == null or body.get_script() != allowed_class:",
		"\t\treturn",
		"\tprint(body.name, \" recognized by MPickUp\")",
	])
	return "\n".join(lines)
