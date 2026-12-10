@tool
extends GDTour

const WORK_DIR := "res://experiments/studies/prac1/work/"
const PATH_BASIC := WORK_DIR + "player_controller_basic.gd"
const PATH_STATIC := WORK_DIR + "pc_static.gd"
const PATH_DYNAMIC := WORK_DIR + "pc_dynamic.gd"
const PATH_SCENE := WORK_DIR + "character_controlled.tscn"
const PATH_CHARACTER := WORK_DIR + "character_controlled.gd"


func _build() -> void:
	set_command_context(CommandContext.TOUR_RESET)
	editor_reset_state()

	set_command_context(CommandContext.WELCOME_BOOKEND)
	steps_welcome()

	set_command_context(CommandContext.TOUR_STEP)
	step_4_1_why_controllers()
	step_4_2_basic_controller()
	step_4_3_static_and_dynamic()
	step_4_4_input_map()
	step_4_5_dynamic_input()
	step_4_6_character_scene()

	set_command_context(CommandContext.FINALE_BOOKEND)
	steps_finale()


func steps_welcome() -> void:
	bubble_set_bookend_title(atr("Контроллеры"))
	bubble_set_bookend_button_text(atr("НАЧАТЬ"))
	bubble_add_bookend_text([
		"[center]" + atr("Одна сцена персонажа — много поведений. Контроллер описывает, как тело двигается, и его можно подменить, не переписывая движение внутри тела.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("Контроллер — гибкий объект поведения на RefCounted, а не узел сцены. CharacterBody2D передаёт себя в args по ключу body. PCStatic и PCDynamic меняются одной строкой.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)
	bubble_add_bookend_text([
		"[center]" + atr("Файлы этой части кладите в папку res://experiments/studies/prac1/work/. Если её ещё нет — создайте её.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)


func step_4_1_why_controllers() -> void:
	context_set_script()
	bubble_set_title(atr("4.1 Зачем нужен контроллер"))
	bubble_add_text([
		atr("Одна сцена персонажа должна уметь вести себя по-разному: стоять, бежать, прыгать. Если записать все эти режимы прямо в [b]CharacterBody2D[/b], каждое новое поведение придётся переписывать внутри тела."),
		atr("Контроллер — гибкий объект поведения. Это стратегия на [b]RefCounted[/b], а не узел сцены: его нет в дереве, у него нет позиции, и он ничего не рисует. Персонаж только вызывает его."),
		atr("Тело передаёт себя в словаре [b]args[/b] по ключу [b]body[/b]: physics_process_velocity(delta, {\"body\": self}). В том же словаре вызывающий код может передать и любые другие данные. Контроллер читает args и меняет velocity у переданного тела."),
		atr("Поэтому [b]PCStatic[/b] и [b]PCDynamic[/b] подменяются без правки сцены. Стоять на месте или бегать и прыгать — это другой объект поведения, а не другой [b]CharacterBody2D[/b] и не заново написанное движение в теле."),
	])
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_4_2_basic_controller() -> void:
	context_set_script()
	bubble_set_minimum_size_scaled(Vector2(760, 0))
	bubble_set_title(atr("4.2 Базовый класс PlayerControllerBasic"))
	bubble_add_text([
		atr("Сначала создайте папку [b]res://experiments/studies/prac1/work/[/b]. В доке FileSystem щёлкните правой кнопкой по [b]prac1[/b] и создайте папку с именем [b]work[/b]."),
		atr("В этой папке создайте скрипт [b]player_controller_basic.gd[/b]. Это только скрипт, не сцена: файл .gd, без .tscn. В диалоге создания укажите наследника [b]RefCounted[/b] или сразу замените текст на код ниже."),
		atr("Класс [b]PlayerControllerBasic[/b] задаёт общий контракт. Метод [b]physics_process_velocity[/b] пока пустой: наследники заполнят его своим движением."),
		atr("Аргумент [b]args[/b] несёт тело и всё остальное, что захочет передать вызывающий код. Договор такой: ключ [b]body[/b] — это [b]CharacterBody2D[/b]. Базовый метод аргументы не читает, поэтому их имена начинаются с подчёркивания. Сохраните файл (Ctrl+S): проверка читает его с диска."),
	])
	bubble_add_code([_snippet_basic()])
	bubble_add_task(
		atr("Создайте [b]player_controller_basic.gd[/b]: RefCounted, класс PlayerControllerBasic и physics_process_velocity"),
		1,
		func check_basic_controller(_task: Task) -> int:
			var text := _read_text(PATH_BASIC)
			if not text.contains("class_name PlayerControllerBasic"):
				return 0
			if not text.contains("extends RefCounted"):
				return 0
			if not text.contains("func physics_process_velocity"):
				return 0
			if not text.contains("Dictionary"):
				return 0
			return 1
	)
	highlight_editor_nodes([EditorNodePoints.FILE_SYSTEM_DOCK, EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_4_3_static_and_dynamic() -> void:
	context_set_script()
	bubble_set_title(atr("4.3 PCStatic и PCDynamic"))
	bubble_add_text([
		atr("В той же папке [b]work[/b] создайте два наследника [b]PlayerControllerBasic[/b]: [b]pc_static.gd[/b] и [b]pc_dynamic.gd[/b]. Оба остаются объектами [b]RefCounted[/b], а не узлами сцены. Тело по-прежнему приходит в args[\"body\"]."),
		atr("[b]PCStatic[/b] стоит на месте: горизонтальная скорость обнуляется (velocity.x = 0.0), но гравитация по-прежнему тянет тело вниз, если оно не на полу. Затем вызывается move_and_slide(). Если в args нет [b]CharacterBody2D[/b], метод сразу выходит — контроллер не создаёт узлы и не ищет их в дереве."),
		atr("[b]PCDynamic[/b] — бег и прыжок. Подробности ввода разберём на шаге 4.5. На этом шаге в файле нужны класс [b]PCDynamic[/b], родитель [b]PlayerControllerBasic[/b], гравитация и move_and_slide(). Ниже полный скрипт: вставьте его целиком, чтобы не собирать метод по частям."),
		atr("Сохраните оба файла. Проверка этого шага ждёт класс PCStatic, нулевую скорость по X и гравитацию в pc_static.gd, а в pc_dynamic.gd — класс PCDynamic, родителя PlayerControllerBasic и гравитацию."),
	])
	bubble_add_code([_snippet_static(), _snippet_dynamic()])
	bubble_add_task(
		atr("Создайте [b]pc_static.gd[/b] (PCStatic, нулевая скорость по X и гравитация) и [b]pc_dynamic.gd[/b] (PCDynamic и гравитация)"),
		1,
		func check_static_and_dynamic(_task: Task) -> int:
			var static_text := _read_text(PATH_STATIC)
			var dynamic_text := _read_text(PATH_DYNAMIC)
			var zero_x := static_text.contains("velocity.x = 0.0") or static_text.contains("velocity.x = 0")
			if not static_text.contains("class_name PCStatic"):
				return 0
			if not static_text.contains("extends PlayerControllerBasic"):
				return 0
			if not zero_x:
				return 0
			if not static_text.contains("gravity"):
				return 0
			if not dynamic_text.contains("class_name PCDynamic"):
				return 0
			if not dynamic_text.contains("extends PlayerControllerBasic"):
				return 0
			if not dynamic_text.contains("gravity"):
				return 0
			return 1
	)
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_4_4_input_map() -> void:
	bubble_set_title(atr("4.4 Карта ввода"))
	bubble_add_text([
		atr("Откройте [b]Проект → Настройки проекта → Карта ввода[/b] (Project → Project Settings → Input Map). Нужны четыре действия со строчными именами: [b]up[/b], [b]left[/b], [b]right[/b] и [b]jump[/b]. [b]PCDynamic[/b] читает left, right и jump."),
		atr("Назначьте физические клавиши:"),
		atr("[ul][b]up[/b] — W (KEY_W)\n[b]left[/b] — A (KEY_A)\n[b]right[/b] — D (KEY_D)\n[b]jump[/b] — Space (KEY_SPACE)[/ul]"),
		atr("[ol]Внизу карты ввода введите имя действия и нажмите [b]Add[/b] (Добавить).\nВ строке действия нажмите [b]+[/b] и выберите [b]Key[/b] (Клавиша).\nНажмите нужную клавишу и подтвердите. В событии должен заполниться [b]Physical Keycode[/b] (физический код клавиши), а не только символьный Keycode.\nПовторите для up, left, right и jump.[/ol]"),
		atr("Если какое-то действие уже есть, второе с тем же именем не создавайте. Откройте его события и поставьте указанную физическую клавишу. Задача засчитается только когда совпадут все четыре: up — W, left — A, right — D, jump — Space."),
	])
	bubble_add_task(
		atr("Физические клавиши: up = W, left = A, right = D, jump = Space"),
		1,
		func check_input_map(_task: Task) -> int:
			if not _action_has_physical_key("up", KEY_W):
				return 0
			if not _action_has_physical_key("left", KEY_A):
				return 0
			if not _action_has_physical_key("right", KEY_D):
				return 0
			if not _action_has_physical_key("jump", KEY_SPACE):
				return 0
			return 1
	)
	complete_step()


func step_4_5_dynamic_input() -> void:
	context_set_script()
	bubble_set_title(atr("4.5 Ввод в PCDynamic"))
	bubble_add_text([
		atr("Откройте [b]pc_dynamic.gd[/b]. Метод [b]physics_process_velocity[/b] должен читать карту ввода: ось [b]left[/b] / [b]right[/b] задаёт горизонтальную скорость, [b]jump[/b] срабатывает один раз и только когда тело на полу."),
		atr("Эти строки уже были в полном скрипте на шаге 4.3. Если вы его вставили и сохранили, проверка пройдёт сразу. Если нет — добавьте чтение [b]Input[/b] для [b]left[/b], [b]right[/b] и [b]jump[/b]. Гравитацию и move_and_slide() не удаляйте."),
	])
	bubble_add_code([_snippet_dynamic_input()])
	bubble_add_task(
		atr("В [b]pc_dynamic.gd[/b] прочитайте Input: left, right и jump"),
		1,
		func check_dynamic_input(_task: Task) -> int:
			var text := _read_text(PATH_DYNAMIC)
			if not text.contains("func physics_process_velocity"):
				return 0
			if not text.contains("Input"):
				return 0
			if not text.contains("left"):
				return 0
			if not text.contains("right"):
				return 0
			if not text.contains("jump"):
				return 0
			return 1
	)
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_4_6_character_scene() -> void:
	context_set_2d()
	bubble_set_title(atr("4.6 Сцена character_controlled"))
	bubble_add_text([
		atr("Соберите свою сцену [b]res://experiments/studies/prac1/work/character_controlled.tscn[/b]. Если папки [b]work[/b] ещё нет — создайте её. Корень сцены — [b]CharacterBody2D[/b]: так персонаж может стоять на полу, а контроллер двигает его через move_and_slide()."),
		atr("Добавьте дочерний [b]CollisionShape2D[/b] и назначьте форму, например RectangleShape2D. Без формы тело не стоит на полу. Добавьте дочерний [b]MeshInstance2D[/b] и меш, например QuadMesh, чтобы персонажа было видно."),
		atr("На корень повесьте скрипт [b]character_controlled.gd[/b] из той же папки. Скрипт сам скорость не считает: он хранит контроллер и в [b]_physics_process[/b] передаёт себя в args — {\"body\": self}."),
		atr("Сейчас стоит [b]PCDynamic.new()[/b]: ходьба и прыжок. Замените вызов на [b]PCStatic.new()[/b], и горизонтальное движение замирает — скорость по X остаётся нулевой, гравитация работает. Для зачёта этого шага оставьте в скрипте [b]PCDynamic[/b] и сохраните оба файла."),
	])
	bubble_add_code([_snippet_character()])
	bubble_add_task(
		atr("Сцена с корнем CharacterBody2D и скрипт, который вызывает physics_process_velocity у PCDynamic"),
		1,
		func check_character_scene(_task: Task) -> int:
			var scene_text := _read_text(PATH_SCENE)
			var script_text := _read_text(PATH_CHARACTER)
			if not scene_text.contains("type=\"CharacterBody2D\""):
				return 0
			if not script_text.contains("_physics_process"):
				return 0
			if not script_text.contains("physics_process_velocity"):
				return 0
			if not script_text.contains("PCDynamic"):
				return 0
			return 1
	)
	highlight_editor_nodes([
		EditorNodePoints.SCENE_DOCK,
		EditorNodePoints.INSPECTOR_DOCK,
		EditorNodePoints.FILE_SYSTEM_DOCK,
	], true)
	complete_step()


func steps_finale() -> void:
	bubble_set_bookend_title(atr("Контроллер подключён"))
	bubble_set_bookend_button_text(atr("ДАЛЕЕ"))
	bubble_add_bookend_text([
		"[center]" + atr("Сцена персонажа вызывает контроллер из _physics_process и отдаёт себя в args. PCStatic обнуляет скорость по X, PCDynamic читает left, right и jump.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("Дальше — зоны активации: поведение включается, когда персонаж входит в область.") + "[/center]",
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


func _action_has_physical_key(action: String, keycode: Key) -> bool:
	var setting := "input/" + action
	if not ProjectSettings.has_setting(setting):
		return false
	var data: Dictionary = ProjectSettings.get_setting(setting)
	for event in data.get("events", []):
		if event is InputEventKey and (event as InputEventKey).physical_keycode == keycode:
			return true
	return false


func _snippet_basic() -> String:
	return "\n".join(PackedStringArray([
		"extends RefCounted",
		"class_name PlayerControllerBasic",
		"",
		"func physics_process_velocity(_delta: float, _args: Dictionary[String, Variant] = {}) -> void:",
		"\tpass",
	]))


func _snippet_static() -> String:
	return "\n".join(PackedStringArray([
		"extends PlayerControllerBasic",
		"class_name PCStatic",
		"",
		"func physics_process_velocity(delta: float, args: Dictionary[String, Variant] = {}) -> void:",
		"\tvar body := args.get(\"body\") as CharacterBody2D",
		"\tif body == null:",
		"\t\treturn",
		"\tvar gravity: float = ProjectSettings.get_setting(\"physics/2d/default_gravity\")",
		"\tbody.velocity.x = 0.0",
		"\tif not body.is_on_floor():",
		"\t\tbody.velocity.y += gravity * delta",
		"\tbody.move_and_slide()",
	]))


func _snippet_dynamic() -> String:
	return "\n".join(PackedStringArray([
		"extends PlayerControllerBasic",
		"class_name PCDynamic",
		"",
		"@export var speed: float = 200.0",
		"@export var jump_velocity: float = -400.0",
		"",
		"func physics_process_velocity(delta: float, args: Dictionary[String, Variant] = {}) -> void:",
		"\tvar body := args.get(\"body\") as CharacterBody2D",
		"\tif body == null:",
		"\t\treturn",
		"\tvar gravity: float = ProjectSettings.get_setting(\"physics/2d/default_gravity\")",
		"\tvar direction := Input.get_axis(\"left\", \"right\")",
		"\tbody.velocity.x = direction * speed",
		"\tif Input.is_action_just_pressed(\"jump\") and body.is_on_floor():",
		"\t\tbody.velocity.y = jump_velocity",
		"\tif not body.is_on_floor():",
		"\t\tbody.velocity.y += gravity * delta",
		"\tbody.move_and_slide()",
	]))


func _snippet_dynamic_input() -> String:
	return "\n".join(PackedStringArray([
		"var direction := Input.get_axis(\"left\", \"right\")",
		"body.velocity.x = direction * speed",
		"if Input.is_action_just_pressed(\"jump\") and body.is_on_floor():",
		"\tbody.velocity.y = jump_velocity",
	]))


func _snippet_character() -> String:
	return "\n".join(PackedStringArray([
		"extends CharacterBody2D",
		"",
		"var _controller: PlayerControllerBasic = PCDynamic.new()",
		"",
		"func _physics_process(delta: float) -> void:",
		"\t_controller.physics_process_velocity(delta, {\"body\": self})",
	]))
