@tool
extends GDTour

const PATH_G_SHELL := "res://experiments/studies/prac1/work/g_shell.gd"
const PATH_LEVEL := "res://experiments/studies/prac1/work/level.gd"
const PATH_LEVEL_A := "res://experiments/studies/prac1/work/level_a.tscn"
const PATH_LEVEL_B := "res://experiments/studies/prac1/work/level_b.tscn"
const PATH_TEST_SCENE := "res://experiments/studies/prac1/work/g_shell_test.tscn"
const PATH_TEST_SCRIPT := "res://experiments/studies/prac1/work/g_shell_test.gd"


func _build() -> void:
	set_command_context(CommandContext.TOUR_RESET)
	editor_reset_state()

	set_command_context(CommandContext.WELCOME_BOOKEND)
	steps_welcome()

	set_command_context(CommandContext.TOUR_STEP)
	step_7_1_theory()
	step_7_2_shell_script()
	step_7_3_autoload()
	step_7_4_fields()
	step_7_5_next_level()
	step_7_6_level_scenes()
	step_7_7_test()

	set_command_context(CommandContext.FINALE_BOOKEND)
	steps_finale()


func steps_welcome() -> void:
	bubble_set_bookend_title(atr("Глобальная оболочка"))
	bubble_set_bookend_button_text(atr("НАЧАТЬ"))
	bubble_add_bookend_text([
		"[center]" + atr("В этом туре вы соберёте глобальный узел. Он помнит, какой уровень загружен и кто сейчас играет, и умеет подменять уровень.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("Такие данные нельзя держать на игроке: вместе с игроком они будут освобождены. Оболочка живёт отдельно и остаётся при смене сцены.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)


func step_7_1_theory() -> void:
	bubble_set_title(atr("7.1 Глобальный узел"))
	bubble_add_text([
		atr("Глобальный узел берут для забот, которые не относятся к игроку и не принадлежат одному уровню: какой уровень сейчас загружен, кто является текущим персонажем и как переключить уровень."),
		atr("Такой узел создаёт автозагрузка. Он появляется при старте игры и живёт сам по себе, отдельно от сцен, которые открываются и закрываются по ходу партии."),
		atr("Если хранить это на игроке, данные исчезнут вместе с ним. Смена сцены или queue_free() освобождает игрока, и вместе с ним пропадают ссылки на уровень и на персонажа."),
		atr("Поэтому оболочка держит эти ссылки у себя. Уровень можно выгрузить и поставить новый, а узел, который решает, что сейчас загружено, остаётся на месте."),
	])
	complete_step()


func step_7_2_shell_script() -> void:
	context_set_script()
	bubble_set_title(atr("7.2 Скрипт оболочки"))
	bubble_add_text([
		atr("Создайте папку [b]res://experiments/studies/prac1/work/[/b], если её ещё нет. В ней создайте скрипт [b]%s[/b]." % PATH_G_SHELL),
		atr("Этот скрипт и есть глобальный узел. Автозагрузка сама создаст из него узел при запуске игры. В игровую сцену его вручную добавлять не нужно."),
		atr("В инспекторе создания скрипта укажите базовый тип Node2D. Затем впишите имя класса сразу под extends. Сохраните файл: проверка читает его с диска."),
	])
	bubble_add_code([
		"extends Node2D",
		"class_name GShell",
	])
	bubble_add_task(
		atr("Создайте [b]%s[/b]: extends Node2D и class_name GShell." % PATH_G_SHELL),
		1,
		func(_task) -> int:
			var shell := _read_text(PATH_G_SHELL)
			if shell.contains("extends Node2D") and shell.contains("class_name GShell"):
				return 1
			return 0
	)
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR, EditorNodePoints.FILE_SYSTEM_DOCK], true)
	complete_step()


func step_7_3_autoload() -> void:
	bubble_set_title(atr("7.3 Автозагрузка GShell"))
	bubble_add_text([
		atr("Откройте [b]Project → Project Settings → Autoload[/b]. В русской локали редактора это [b]Проект → Параметры проекта → Автозагрузка[/b]."),
		atr("В поле Path укажите [b]%s[/b]. В поле Node Name напишите [b]GShell[/b] и нажмите Add. У новой строки галочка Enable должна быть включена." % PATH_G_SHELL),
		atr("Имя автозагрузки становится глобальным именем. После этого любой скрипт обращается к узлу как к [b]GShell[/b], например [b]GShell.next_level[/b]."),
		atr("Имя узла совпадает с class_name специально. Если редактор предупредит о совпадении, так и задумано: глобальное имя GShell — это живой узел оболочки."),
	])
	bubble_add_task(
		atr("Добавьте включённую автозагрузку GShell со скриптом g_shell.gd."),
		1,
		func(_task) -> int:
			if _has_autoload("GShell", PATH_G_SHELL):
				return 1
			return 0
	)
	highlight_editor_nodes([EditorNodePoints.FILE_SYSTEM_DOCK], true)
	complete_step()


func step_7_4_fields() -> void:
	context_set_script()
	bubble_set_title(atr("7.4 Текущие персонаж и уровень"))
	bubble_add_text([
		atr("[b]current_character[/b] — это тот, кто играет прямо сейчас. Сюда позже записывают живой узел персонажа. Тип [b]CharacterBody2D[/b] подходит любому такому телу."),
		atr("[b]current_level[/b] — это узел уровня, который сейчас является ребёнком оболочки. Когда уровень меняется, поле должно указывать на новый узел."),
		atr("Класс Level полностью понадобится на следующем шаге. Проверка этого шага читает только [b]g_shell.gd[/b] и ищет в нём current_character, current_level, CharacterBody2D и Level."),
		atr("Без класса Level скрипт оболочки может не скомпилироваться. Файл [b]%s[/b] можно добавить уже сейчас — проверка его пока не требует." % PATH_LEVEL),
	])
	bubble_add_text([
		atr("Добавьте поля в [b]g_shell.gd[/b]:"),
	])
	bubble_add_code([
		"var current_character: CharacterBody2D",
		"var current_level: Level",
	])
	bubble_add_text([
		atr("Чтобы класс Level уже существовал, создайте [b]level.gd[/b]:"),
	])
	bubble_add_code([
		"extends Node2D",
		"class_name Level",
	])
	bubble_add_task(
		atr("В g_shell.gd объявите current_character: CharacterBody2D и current_level: Level."),
		1,
		func(_task) -> int:
			var shell := _read_text(PATH_G_SHELL)
			var ok := shell.contains("current_character")
			ok = ok and shell.contains("current_level")
			ok = ok and shell.contains("CharacterBody2D")
			ok = ok and shell.contains("Level")
			return 1 if ok else 0
	)
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_7_5_next_level() -> void:
	context_set_script()
	bubble_set_title(atr("7.5 Смена уровня"))
	bubble_add_text([
		atr("Убедитесь, что [b]%s[/b] существует. Это базовый тип любого уровня в этой работе: обычный Node2D с именем класса Level." % PATH_LEVEL),
		atr("В GShell добавьте [b]next_level[/b]. Если старый уровень ещё жив, он уходит в queue_free(). Новый узел записывается в current_level и становится ребёнком оболочки через add_child()."),
		atr("Ребёнок автозагрузки не зависит от игровой сцены. Когда сцена геймплея меняется, уровень, который висит на GShell, остаётся."),
		atr("Передавайте новый узел, который ещё не стоит в дереве. next_level сам добавит его к оболочке. Сохраните оба скрипта."),
	])
	bubble_add_text([
		atr("Файл [b]level.gd[/b]:"),
	])
	bubble_add_code([
		"extends Node2D",
		"class_name Level",
	])
	bubble_add_text([
		atr("Функция в [b]g_shell.gd[/b]:"),
	])
	bubble_add_code([
		"func next_level(level: Level) -> void:",
		"	if current_level != null and is_instance_valid(current_level):",
		"		current_level.queue_free()",
		"	current_level = level",
		"	add_child(level)",
	])
	bubble_add_task(
		atr("Объявите класс Level и добавьте в GShell функцию next_level с add_child."),
		1,
		func(_task) -> int:
			var level_script := _read_text(PATH_LEVEL)
			var shell := _read_text(PATH_G_SHELL)
			var level_ok := level_script.contains("class_name Level") and level_script.contains("extends Node2D")
			var shell_ok := shell.contains("func next_level") and shell.contains("add_child")
			return 1 if level_ok and shell_ok else 0
	)
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_7_6_level_scenes() -> void:
	context_set_2d()
	bubble_set_title(atr("7.6 Две сцены уровня"))
	bubble_add_text([
		atr("Сделайте две сцены в папке work. У обеих корень — [b]Node2D[/b], и на корень назначен скрипт [b]level.gd[/b]. Сохраните их как [b]%s[/b] и [b]%s[/b]." % [PATH_LEVEL_A, PATH_LEVEL_B]),
		atr("В [b]level_a.tscn[/b] добавьте ребёнка, которого видно. Подойдёт Label с текстом «Уровень A» или MeshInstance2D с QuadMesh: задайте Size около 200×200 и свой цвет через Modulate. Квад размером 1×1 почти не виден."),
		atr("В [b]level_b.tscn[/b] тот же скрипт level.gd, но другие дети: другой текст Label, другой размер или цвет меша, либо дополнительный узел."),
		atr("Файлы сцен не должны совпадать. У каждого уровня нужен хотя бы один дочерний узел под корнем — корень без детей не подойдёт. Сохраните обе сцены на диск."),
	])
	bubble_add_task(
		atr("Сохраните разные level_a.tscn и level_b.tscn со скриптом level.gd и дочерним узлом."),
		1,
		func(_task) -> int:
			if not FileAccess.file_exists(PATH_LEVEL_A) or not FileAccess.file_exists(PATH_LEVEL_B):
				return 0
			var level_a := _read_text(PATH_LEVEL_A)
			var level_b := _read_text(PATH_LEVEL_B)
			if level_a.is_empty() or level_b.is_empty():
				return 0
			if not level_a.contains("level.gd") or not level_b.contains("level.gd"):
				return 0
			if level_a == level_b:
				return 0
			if not level_a.contains("parent=\".\"") or not level_b.contains("parent=\".\""):
				return 0
			return 1
	)
	highlight_editor_nodes([
		EditorNodePoints.SCENE_DOCK,
		EditorNodePoints.INSPECTOR_DOCK,
		EditorNodePoints.FILE_SYSTEM_DOCK,
	], true)
	complete_step()


func step_7_7_test() -> void:
	context_set_2d()
	bubble_set_title(atr("7.7 Проверка переключения"))
	bubble_add_text([
		atr("Создайте сцену [b]%s[/b]. Корень — [b]Node2D[/b]. Назначьте ему скрипт [b]%s[/b] с кодом ниже и сохраните оба файла." % [PATH_TEST_SCENE, PATH_TEST_SCRIPT]),
		atr("В инспекторе корня назначьте в [b]next_scene[/b] сцену level_a.tscn или level_b.tscn. Запустите текущую сцену. В _ready уровень создаётся и передаётся в [b]GShell.next_level[/b]."),
		atr("Приведение as Level сработает, только если корень уровня использует level.gd. Уровень появится в игре, хотя в дереве тестовой сцены его нет: он висит на GShell, рядом с текущей сценой."),
		atr("Чтобы увидеть смену, добавьте кнопку. По нажатию создайте другой уровень и снова вызовите GShell.next_level. Старый уровень освободится, новый останется ребёнком оболочки. Кнопка для зачёта шага не обязательна."),
	])
	bubble_add_text([
		atr("Скрипт [b]g_shell_test.gd[/b]:"),
	])
	bubble_add_code([
		"extends Node2D",
		"",
		"@export var next_scene: PackedScene",
		"",
		"func _ready() -> void:",
		"	if next_scene == null:",
		"		return",
		"	var level := next_scene.instantiate() as Level",
		"	if level:",
		"		GShell.next_level(level)",
	])
	bubble_add_text([
		atr("Необязательная кнопка. Повесьте вызов на сигнал pressed и назначьте другую сцену уровня:"),
	])
	bubble_add_code([
		"@export var other_scene: PackedScene",
		"",
		"func _on_button_pressed() -> void:",
		"	if other_scene == null:",
		"		return",
		"	var level := other_scene.instantiate() as Level",
		"	if level:",
		"		GShell.next_level(level)",
	])
	bubble_add_task(
		atr("В g_shell_test.gd вызовите GShell.next_level, а корень g_shell_test.tscn сделайте Node2D."),
		1,
		func(_task) -> int:
			var script_text := _read_text(PATH_TEST_SCRIPT)
			var scene_text := _read_text(PATH_TEST_SCENE)
			if script_text.contains("GShell.next_level") and not scene_text.is_empty() and scene_text.contains("type=\"Node2D\""):
				return 1
			return 0
	)
	highlight_editor_nodes([
		EditorNodePoints.SCRIPT_EDITOR,
		EditorNodePoints.SCENE_DOCK,
		EditorNodePoints.INSPECTOR_DOCK,
	], true)
	complete_step()


func steps_finale() -> void:
	bubble_set_bookend_title(atr("Серия prac1 завершена"))
	bubble_set_bookend_button_text(atr("ДАЛЕЕ"))
	bubble_add_bookend_text([
		"[center]" + atr("GShell владеет текущим уровнем и текущим персонажем. Уровень является ребёнком оболочки и остаётся, когда игровая сцена меняется.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("На этом серия туров prac1 закончена. Оболочка уже принимает следующий уровень и помнит, кто сейчас играет.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)


# Godot 4.7 already declares Node.atr(message, context). Call sites still pass one string.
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
