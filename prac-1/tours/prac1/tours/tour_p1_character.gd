@tool
extends GDTour

const WORK_DIR := "res://experiments/studies/prac1/work/"
const SCENE_PATH := "res://experiments/studies/prac1/work/character_basic.tscn"
const SCRIPT_PATH := "res://experiments/studies/prac1/work/character_basic.gd"


func _build() -> void:
	set_command_context(CommandContext.TOUR_RESET)
	editor_reset_state()

	set_command_context(CommandContext.WELCOME_BOOKEND)
	steps_welcome()

	set_command_context(CommandContext.TOUR_STEP)
	step_011_collision_object()
	step_012_character_body()
	step_013_create_scene()
	step_014_attach_script()
	step_015_input_map()
	step_016_read_actions()
	step_017_gravity_and_run()

	set_command_context(CommandContext.FINALE_BOOKEND)
	steps_finale()


func steps_welcome() -> void:
	bubble_set_bookend_title(atr("Персонаж: CharacterBody2D"))
	bubble_set_bookend_button_text(atr("НАЧАТЬ"))
	bubble_add_bookend_text([
		"[center]" + atr("В этом туре вы разберёте базу 2D-физики и соберёте персонажа на CharacterBody2D: сцена, коллизия, скрипт и запуск.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("Вы создадите папку work, сцену character_basic.tscn, скрипт CharacterBasic, действия up, left, right и jump, а затем добавите ходьбу, прыжок и гравитацию.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)


func step_011_collision_object() -> void:
	context_set_2d()
	_anchor_bubble_to_inspector()
	bubble_set_title(atr("База тел: CollisionObject2D"))
	bubble_add_text([
		atr("CollisionObject2D — общий предок двумерных физических тел. От него наследуются StaticBody2D, RigidBody2D, CharacterBody2D и Area2D."),
		atr("На этом узле живут слои и маски столкновений: collision_layer и collision_mask. Форму тела задают дочерние CollisionShape2D."),
		atr("Сам CollisionObject2D остаётся на месте. Сдвиг, падение и скольжение делают уже наследники — своим кодом или симуляцией."),
	])
	complete_step()


func step_012_character_body() -> void:
	context_set_2d()
	_anchor_bubble_to_inspector()
	bubble_set_title(atr("Тело персонажа: CharacterBody2D"))
	bubble_add_text([
		atr("CharacterBody2D вы ведёте сами. Скорость записывается в свойство velocity, физический движок её не вычисляет."),
		atr("В _physics_process вызовите move_and_slide(). Метод сдвинет тело по velocity, проскользит вдоль стен и пола и обновит is_on_floor()."),
		atr("Гравитацию и прыжок позже прибавите к velocity сами. Пока достаточно схемы кадра, без полного класса."),
	])
	bubble_add_code([
		"velocity.x = direction * speed",
		"velocity.y += gravity * delta",
		"move_and_slide()",
	])
	complete_step()


func step_013_create_scene() -> void:
	context_set_2d()
	_anchor_bubble_to_inspector()
	bubble_set_title(atr("Сцена персонажа"))
	bubble_add_text([
		atr("Откройте [b]Scene → New Scene[/b]. В окне новой сцены выберите другой узел и поставьте корнем [b]CharacterBody2D[/b]."),
		atr("Если папки ещё нет, создайте её в FileSystem: щёлкните правой кнопкой по [b]res://experiments/studies/prac1/[/b], выберите New Folder и назовите папку [b]work[/b]. Полный путь — [b]%s[/b].") % WORK_DIR,
		atr("Добавьте дочерний [b]CollisionShape2D[/b]. В инспекторе задайте ему форму, например CapsuleShape2D или RectangleShape2D. В 2D это CollisionShape2D, не объёмный вариант."),
		atr("Добавьте дочерний [b]MeshInstance2D[/b] и задайте ему меш, например CapsuleMesh или QuadMesh. Сохраните сцену как [b]%s[/b].") % SCENE_PATH,
	])
	bubble_add_task(
		atr("Сохраните сцену с CharacterBody2D, CollisionShape2D и MeshInstance2D"),
		1,
		func(_task: Task) -> int:
			var source := _read_text(SCENE_PATH)
			if (
				source.contains('type="CharacterBody2D"')
				and source.contains('type="CollisionShape2D"')
				and source.contains('type="MeshInstance2D"')
			):
				return 1
			return 0
	)
	highlight_editor_nodes([EditorNodePoints.SCENE_DOCK], true)
	complete_step()


func step_014_attach_script() -> void:
	context_set_script()
	_anchor_bubble_to_inspector()
	bubble_set_title(atr("Скрипт CharacterBasic"))
	bubble_add_text([
		atr("Выделите корень CharacterBody2D и прикрепите скрипт кнопкой [b]Attach Script[/b] на доке сцены. Сохраните файл как [b]%s[/b].") % SCRIPT_PATH,
		atr("Если Godot подставил свой шаблон движения, замените его каркасом ниже. Тело _physics_process пока может быть просто pass."),
		atr("В файле нужны строки extends CharacterBody2D, class_name CharacterBasic и func _physics_process."),
	])
	bubble_add_code([
		"extends CharacterBody2D",
		"class_name CharacterBasic",
		"",
		"func _physics_process(_delta: float) -> void:",
		"\tpass",
	])
	bubble_add_task(
		atr("Сохраните character_basic.gd с class_name CharacterBasic"),
		1,
		func(_task: Task) -> int:
			var source := _read_text(SCRIPT_PATH)
			if (
				source.contains("class_name CharacterBasic")
				and source.contains("extends CharacterBody2D")
				and source.contains("func _physics_process")
			):
				return 1
			return 0
	)
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_015_input_map() -> void:
	_anchor_bubble_to_inspector()
	bubble_set_title(atr("Карта ввода"))
	bubble_add_text([
		atr("Откройте [b]Project → Project Settings → Input Map[/b] (Проект → Параметры проекта → Карта ввода)."),
		atr("Новое действие: введите имя в поле [b]Add New Action[/b] и нажмите [b]Add[/b]. У строки действия нажмите [b]+[/b] и выберите [b]Key[/b] (клавиша)."),
		atr("В окне события включите физическую клавишу — поле [b]Physical Keycode[/b] (physical_keycode), а не только обычный Keycode. Нажмите клавишу и подтвердите."),
		atr("Нужны четыре действия: [b]up[/b] — W, [b]left[/b] — A, [b]right[/b] — D, [b]jump[/b] — Пробел. up, left и right могут уже быть в проекте: проверьте физические W, A и D. jump добавьте, если его нет. Стрелки можно оставить, шаг завершится только когда совпадут все четыре физические клавиши."),
	])
	bubble_add_task(
		atr("Привяжите up к W, left к A, right к D и jump к Пробелу"),
		1,
		func(_task: Task) -> int:
			if (
				_action_has_physical_key("up", KEY_W)
				and _action_has_physical_key("left", KEY_A)
				and _action_has_physical_key("right", KEY_D)
				and _action_has_physical_key("jump", KEY_SPACE)
			):
				return 1
			return 0
	)
	complete_step()


func step_016_read_actions() -> void:
	context_set_script()
	_anchor_bubble_to_inspector()
	bubble_set_title(atr("Движение и прыжок"))
	bubble_add_text([
		atr("В начале CharacterBasic, над _physics_process, объявите экспортируемые поля скорости и прыжка."),
		atr("jump_velocity отрицательный: в 2D ось Y направлена вниз, поэтому прыжок — это скорость вверх, меньше нуля."),
		atr("В _physics_process прочитайте действия. Input.get_axis(\"left\", \"right\") даёт −1, 0 или 1. Прыжок срабатывает по Input.is_action_just_pressed(\"jump\"), и только если is_on_floor()."),
	])
	bubble_add_code([
		"@export var speed: float = 200.0",
		"@export var jump_velocity: float = -400.0",
	])
	bubble_add_code([
		"var direction := Input.get_axis(\"left\", \"right\")",
		"velocity.x = direction * speed",
		"if Input.is_action_just_pressed(\"jump\") and is_on_floor():",
		"\tvelocity.y = jump_velocity",
	])
	bubble_add_task(
		atr("В _physics_process прочитайте действия left, right и jump"),
		1,
		func(_task: Task) -> int:
			var source := _read_text(SCRIPT_PATH)
			if (
				source.contains("func _physics_process")
				and source.contains("Input")
				and source.contains("left")
				and source.contains("right")
				and source.contains("jump")
			):
				return 1
			return 0
	)
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_017_gravity_and_run() -> void:
	context_set_2d()
	scene_open(SCENE_PATH)
	_anchor_bubble_to_inspector()
	bubble_set_title(atr("Гравитация и запуск"))
	bubble_add_text([
		atr("Добавьте гравитацию из настроек проекта. Пока тело не на полу, прибавляйте gravity * delta к velocity.y, а в конце кадра вызовите move_and_slide()."),
		atr("Сохраните скрипт (Ctrl+S). Ниже полный файл — сверьте с ним CharacterBasic."),
		atr("Откройте [b]%s[/b] и нажмите [b]Run Current Scene[/b] ([b]%s[/b]). Пола в сцене нет, поэтому персонаж упадёт вниз — так и должно быть.") % [
			SCENE_PATH,
			shortcuts.run_current,
		],
	])
	bubble_add_code([
		"extends CharacterBody2D",
		"class_name CharacterBasic",
		"",
		"@export var speed: float = 200.0",
		"@export var jump_velocity: float = -400.0",
		"",
		"var gravity: float = ProjectSettings.get_setting(\"physics/2d/default_gravity\")",
		"",
		"func _physics_process(delta: float) -> void:",
		"\tvar direction := Input.get_axis(\"left\", \"right\")",
		"\tvelocity.x = direction * speed",
		"\tif Input.is_action_just_pressed(\"jump\") and is_on_floor():",
		"\t\tvelocity.y = jump_velocity",
		"\tif not is_on_floor():",
		"\t\tvelocity.y += gravity * delta",
		"\tmove_and_slide()",
	])
	bubble_add_task(
		atr("В скрипте есть gravity и move_and_slide()"),
		1,
		func(_task: Task) -> int:
			var source := _read_text(SCRIPT_PATH)
			if source.contains("move_and_slide") and source.contains("gravity"):
				return 1
			return 0
	)
	var run_button: Button = EditorInterfaceAccess.get_node(EditorNodePoints.RUN_BAR_PLAY_CURRENT_BUTTON)
	if run_button != null:
		bubble_add_task_press_button(run_button, atr("Запустить текущую сцену"))
	highlight_editor_nodes([EditorNodePoints.RUN_BAR_PLAY_CURRENT_BUTTON], true)
	complete_step()


func steps_finale() -> void:
	bubble_set_bookend_title(atr("Отлично!"))
	bubble_set_bookend_button_text(atr("ДАЛЕЕ"))
	bubble_add_bookend_text([
		"[center]" + atr("Персонаж на CharacterBody2D ходит, прыгает и падает под гравитацией. Сцена и скрипт CharacterBasic готовы.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("Следующий тур — подбираемые предметы и RigidBody2D.") + "[/center]",
	], Bubble.BookendTextStyle.INFO)


# Node.atr(message, context) is native in Godot 4.7. The extra argument keeps the override valid.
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


func _action_has_physical_key(action: String, keycode: Key) -> bool:
	var setting := "input/" + action
	if not ProjectSettings.has_setting(setting):
		return false
	var data: Dictionary = ProjectSettings.get_setting(setting)
	for event in data.get("events", []):
		if event is InputEventKey and (event as InputEventKey).physical_keycode == keycode:
			return true
	return false


func _anchor_bubble_to_inspector() -> void:
	var inspector := EditorInterfaceAccess.get_node(EditorNodePoints.INSPECTOR_DOCK) as Control
	if inspector == null:
		return
	bubble_move_and_anchor(inspector, Bubble.At.CENTER)
