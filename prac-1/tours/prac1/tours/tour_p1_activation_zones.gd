@tool
extends GDTour

const WORK_SCENE := "res://experiments/studies/prac1/work/activation_zone_basic.tscn"
const WORK_SCRIPT := "res://experiments/studies/prac1/work/activation_zone_basic.gd"
const TEST_SCENE := "res://experiments/studies/prac1/work/activation_zone_test.tscn"
const EVENTS := "res://src/globals/events.gd"
const SHADER := "res://experiments/studies/prac1/src/shaders/finish_sh1.gdshader"
const CHARACTER_SCRIPT := "res://experiments/studies/prac1/src/p1_character_basic.gd"


# Godot 4.7 already declares Node.atr(message, context). The one-argument
# form the tour calls still resolves here; context stays empty.
@warning_ignore("native_method_override")
func atr(message: String, context: StringName = &"") -> String:
	return tr(message, context)


func _build() -> void:
	set_command_context(CommandContext.TOUR_RESET)
	editor_reset_state()
	context_set_2d()

	set_command_context(CommandContext.WELCOME_BOOKEND)
	steps_welcome()

	set_command_context(CommandContext.TOUR_STEP)
	step_051_theory_area()
	step_052_theory_signal()
	step_053_task_scene()
	step_054_task_layers()
	step_055_task_mask()
	step_056_task_signal()
	step_057_task_shader()
	step_058_task_print()
	step_059_task_test()

	set_command_context(CommandContext.FINALE_BOOKEND)
	steps_finale()


func steps_welcome() -> void:
	bubble_set_bookend_title(atr("Зоны активации"))
	bubble_set_bookend_button_text(atr("НАЧАТЬ"))
	bubble_add_bookend_text([
		"[center]" + atr("Зона активации замечает, что в неё вошло тело, и сообщает об этом остальной игре.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("Area2D не толкает персонажа. Она только следит за пересечением и шлёт сигнал, когда PhysicsBody2D входит в её форму.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)
	bubble_add_bookend_text([
		"[center]" + atr("Сначала создайте папку %s. В ней вы сохраните сцену зоны и тестовую сцену. Тур эти файлы не создаёт.") % WORK_SCENE.get_base_dir() + "[/center]",
	], Bubble.BookendTextStyle.INFO)


func step_051_theory_area() -> void:
	context_set_2d()
	var scene_dock := EditorInterfaceAccess.get_node(EditorNodePoints.SCENE_DOCK) as Control
	bubble_move_and_anchor(scene_dock, Bubble.At.CENTER_RIGHT)
	bubble_set_title(atr("5.1. Area2D только замечает пересечение"))
	bubble_add_text([
		atr("Area2D обнаруживает наложение. Она не толкает тела и не заменяет пол: по земле персонажа по-прежнему ведёт его собственный move_and_slide."),
		atr("Сигналы body_entered и body_exited приходят для PhysicsBody2D — CharacterBody2D, StaticBody2D, RigidBody2D — если слой этого тела входит в collision_mask зоны."),
		atr("collision_layer — на каких слоях лежит сама зона, то есть чем она является. collision_mask — какие слои она ищет."),
		atr("Галочка Monitoring должна оставаться включённой. Если её снять, body_entered не придёт, даже когда тело стоит внутри формы."),
	])
	highlight_editor_nodes([EditorNodePoints.SCENE_DOCK], true)
	complete_step()


func step_052_theory_signal() -> void:
	context_set_script()
	var script_editor := EditorInterfaceAccess.get_node(EditorNodePoints.SCRIPT_EDITOR) as Control
	bubble_move_and_anchor(script_editor, Bubble.At.BOTTOM_RIGHT)
	bubble_set_title(atr("5.2. Зачем сигнал в Events"))
	bubble_add_text([
		atr("Зоне не нужно знать про интерфейс и про загрузчик уровня. Её дело — заметить тело и сообщить факт входа."),
		atr("Автозагрузка Events уже подключена. Это скрипт [b]%s[/b], имя автозагрузки — Events. Зона вызывает сигнал, а подписаться может кто угодно, в том числе узел, который живёт после смены уровня.") % EVENTS,
		atr("Прямой путь get_node ломается, когда сцена освобождается: узла уже нет, а строка пути всё ещё указывает в старое дерево."),
		atr("На этом шаге ничего менять не нужно. Сигнал вы добавите в events.gd на шаге 5.6 и не будете удалять сигналы, которые там уже есть."),
	])
	highlight_filesystem_paths([EVENTS])
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR, EditorNodePoints.FILE_SYSTEM_DOCK], true)
	complete_step()


func step_053_task_scene() -> void:
	context_set_2d()
	var filesystem_dock := EditorInterfaceAccess.get_node(EditorNodePoints.FILE_SYSTEM_DOCK) as Control
	bubble_move_and_anchor(filesystem_dock, Bubble.At.CENTER_RIGHT)
	bubble_set_title(atr("5.3. Сцена ActivationZoneBasic"))
	bubble_add_text([
		atr("В доке FileSystem откройте [b]res://experiments/studies/prac1/[/b] и создайте папку [b]work[/b]. Полный путь: [b]%s[/b].") % WORK_SCENE.get_base_dir(),
		atr("Сцена → Новая сцена. Корень — [b]Area2D[/b] (Add Node, поиск Area2D). Сохраните сцену как [b]%s[/b].") % WORK_SCENE,
		atr("Прикрепите скрипт и сохраните его как [b]%s[/b]. Шаблон Godot можно стереть: в файле должны быть эти две строки, и не оставляйте второй func _ready().") % WORK_SCRIPT,
		atr("Сохраните сцену и скрипт ([b]%s+S[/b]). Проверка читает текст файлов с диска и не открывает сцену.") % shortcuts.ctrl,
	])
	bubble_add_code([
		"extends Area2D",
		"class_name ActivationZoneBasic",
	])
	bubble_add_task(
		atr("Сохраните корень Area2D и скрипт с class_name ActivationZoneBasic"),
		1,
		func(_task: Task) -> int:
			var scene_text := _read_text(WORK_SCENE)
			var script_text := _read_text(WORK_SCRIPT)
			if not scene_text.contains('type="Area2D"'):
				return 0
			if not script_text.contains("class_name ActivationZoneBasic"):
				return 0
			if not script_text.contains("extends Area2D"):
				return 0
			return 1
	)
	highlight_editor_nodes([EditorNodePoints.FILE_SYSTEM_DOCK, EditorNodePoints.SCENE_DOCK], true)
	complete_step()


func step_054_task_layers() -> void:
	context_set_2d()
	bubble_set_title(atr("5.4. Имена слоёв 2D Physics"))
	bubble_add_text([
		atr("Откройте [b]Project → Project Settings → Layer Names → 2D Physics[/b]."),
		atr("Задайте имена точно так, строчными буквами: слой 1 — world, слой 2 — player, слой 3 — pickup."),
		atr("Слой 3 может сейчас называться coins. Его нужно переименовать в pickup. На слоях 1 и 2 при этом должны стоять world и player."),
		atr("Закройте окно настроек, чтобы значения записались. Пока любого из трёх имён нет, шаг не завершится."),
	])
	bubble_add_code([
		"layer 1 = world",
		"layer 2 = player",
		"layer 3 = pickup",
	])
	bubble_add_task(
		atr("Назовите слои 2D Physics: world, player, pickup"),
		1,
		func(_task: Task) -> int:
			return 1 if _physics_layers_named() else 0
	)
	complete_step()


func step_055_task_mask() -> void:
	context_set_2d()
	var inspector_dock := EditorInterfaceAccess.get_node(EditorNodePoints.INSPECTOR_DOCK) as Control
	bubble_move_and_anchor(inspector_dock, Bubble.At.CENTER_LEFT)
	bubble_set_title(atr("5.5. Форма и маска игрока"))
	bubble_add_text([
		atr("Откройте сцену зоны. Выберите корень Area2D и добавьте дочерний [b]CollisionShape2D[/b]."),
		atr("В инспекторе формы: Shape → New RectangleShape2D. Сделайте прямоугольник достаточно большим, чтобы в него можно было войти, например около 256 на 128."),
		atr("Маска задаётся на самой Area2D, не на форме. В инспекторе: [b]Collision → Collision Mask[/b]. Снимите слой 1 и оставьте только слой 2 — player."),
		atr("Godot записывает это в сцену как [b]collision_mask = 2[/b]. Слой 2 — это бит со значением 2. Маска по умолчанию равна 1 (только world) и шаг не засчитает. Подойдёт и более широкая маска, если в ней включён этот бит."),
		atr("Monitoring оставьте включённым. Сохраните сцену ([b]%s+S[/b]).") % shortcuts.ctrl,
	])
	bubble_add_task(
		atr("Добавьте CollisionShape2D и маску, в которой включён слой player"),
		1,
		func(_task: Task) -> int:
			var scene_text := _read_text(WORK_SCENE)
			if not scene_text.contains('type="CollisionShape2D"'):
				return 0
			if not _mask_includes_player_bit(scene_text):
				return 0
			return 1
	)
	highlight_editor_nodes([EditorNodePoints.SCENE_DOCK, EditorNodePoints.INSPECTOR_DOCK], true)
	complete_step()


func step_056_task_signal() -> void:
	context_set_script()
	var script_editor := EditorInterfaceAccess.get_node(EditorNodePoints.SCRIPT_EDITOR) as Control
	bubble_move_and_anchor(script_editor, Bubble.At.BOTTOM_RIGHT)
	bubble_set_title(atr("5.6. Сигнал player_entered_activation_zone"))
	bubble_add_text([
		atr("Откройте [b]%s[/b]. Не удаляйте уже объявленные сигналы, в том числе kill_plane_touched и flag_reached. Добавьте рядом новый сигнал.") % EVENTS,
		atr("В скрипте зоны подпишитесь на body_entered и перешлите тело в Events. Это должен быть единственный func _ready(). Зона не ищет UI: она только вызывает emit."),
		atr("Сохраните оба скрипта ([b]%s+S[/b]).") % shortcuts.ctrl,
	])
	bubble_add_code([
		"signal player_entered_activation_zone(body: Node2D)",
		"",
		"func _ready() -> void:",
		"\tbody_entered.connect(_on_body_entered)",
		"",
		"func _on_body_entered(body: Node2D) -> void:",
		"\tEvents.player_entered_activation_zone.emit(body)",
	])
	bubble_add_task(
		atr("Объявите сигнал в Events и вызовите его из body_entered"),
		1,
		func(_task: Task) -> int:
			var events_text := _read_text(EVENTS)
			var script_text := _read_text(WORK_SCRIPT)
			if not events_text.contains("signal player_entered_activation_zone"):
				return 0
			if not script_text.contains("player_entered_activation_zone"):
				return 0
			if not script_text.contains("body_entered"):
				return 0
			return 1
	)
	highlight_filesystem_paths([EVENTS])
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR, EditorNodePoints.FILE_SYSTEM_DOCK], true)
	complete_step()


func step_057_task_shader() -> void:
	context_set_2d()
	var inspector_dock := EditorInterfaceAccess.get_node(EditorNodePoints.INSPECTOR_DOCK) as Control
	bubble_move_and_anchor(inspector_dock, Bubble.At.CENTER_LEFT)
	bubble_set_title(atr("5.7. Видимая зона и шейдер"))
	bubble_add_text([
		atr("Снова откройте сцену зоны. Добавьте дочерний [b]MeshInstance2D[/b]."),
		atr("В инспекторе: Mesh → New QuadMesh, чтобы у зоны была видимая плоскость. Размер квада можно сделать близким к прямоугольнику коллизии."),
		atr("Создайте ShaderMaterial и назначьте его в Material (материал CanvasItem у MeshInstance2D) или в материал поверхности меша. В поле Shader подставьте уже готовый [b]%s[/b]. Не копируйте шейдер в другую папку.") % SHADER,
		atr("У шейдера есть uniform-ы alpha_map, target_color и blend_weight. Задавать их необязательно. Сохраните сцену: в тексте файла должен остаться путь finish_sh1.gdshader."),
	])
	bubble_add_task(
		atr("Добавьте MeshInstance2D с шейдером finish_sh1.gdshader"),
		1,
		func(_task: Task) -> int:
			var scene_text := _read_text(WORK_SCENE)
			if not scene_text.contains('type="MeshInstance2D"'):
				return 0
			if not scene_text.contains("finish_sh1.gdshader"):
				return 0
			return 1
	)
	highlight_filesystem_paths([SHADER])
	highlight_editor_nodes([EditorNodePoints.INSPECTOR_DOCK, EditorNodePoints.FILE_SYSTEM_DOCK, EditorNodePoints.SCENE_DOCK], true)
	complete_step()


func step_058_task_print() -> void:
	context_set_script()
	var script_editor := EditorInterfaceAccess.get_node(EditorNodePoints.SCRIPT_EDITOR) as Control
	bubble_move_and_anchor(script_editor, Bubble.At.BOTTOM_RIGHT)
	bubble_set_title(atr("5.8. Печать входа в Output"))
	bubble_add_text([
		atr("В том же обработчике напечатайте тело, чтобы панель Output показала событие. Не добавляйте второй _on_body_entered: замените функцию из прошлого шага. Строка emit остаётся."),
		atr("Сохраните скрипт зоны ([b]%s+S[/b]).") % shortcuts.ctrl,
	])
	bubble_add_code([
		"func _on_body_entered(body: Node2D) -> void:",
		"\tprint(\"player entered zone: \", body)",
		"\tEvents.player_entered_activation_zone.emit(body)",
	])
	bubble_add_task(
		atr("Печатайте тело в обработчике body_entered"),
		1,
		func(_task: Task) -> int:
			var script_text := _read_text(WORK_SCRIPT)
			if not script_text.contains("print"):
				return 0
			if not script_text.contains("body_entered"):
				return 0
			return 1
	)
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_059_task_test() -> void:
	context_set_2d()
	var scene_dock := EditorInterfaceAccess.get_node(EditorNodePoints.SCENE_DOCK) as Control
	bubble_move_and_anchor(scene_dock, Bubble.At.CENTER_RIGHT)
	bubble_set_title(atr("5.9. Тестовая сцена"))
	bubble_add_text([
		atr("Создайте новую сцену и сохраните её как [b]%s[/b]. Корень может быть Node2D.") % TEST_SCENE,
		atr("Добавьте экземпляр зоны: перетащите [b]activation_zone_basic.tscn[/b] в сцену как дочернюю сцену. В файле теста должна быть ссылка на этот tscn, а не копия узлов."),
		atr("Добавьте [b]StaticBody2D[/b] — пол — и дочерний CollisionShape2D с широким прямоугольником. Слой физики пола — 1, world."),
		atr("Добавьте узел [b]CharacterBody2D[/b] прямо в эту сцену, чтобы в файле было type=\"CharacterBody2D\". Слой персонажа — 2, player. Его Collision Mask должна включать слой world, иначе он провалится сквозь пол."),
		atr("Чтобы персонаж ходил, прикрепите [b]%s[/b] и добавьте ему CollisionShape2D. Движение — действия left и right (в этом проекте A и D). Поставьте его так, чтобы короткий шаг вводил тело в зону.") % CHARACTER_SCRIPT,
		atr("Запустите текущую сцену ([b]%s[/b]) и смотрите Output: должна появиться строка player entered zone:. Пол на слое world зона не замечает, потому что её маска смотрит только на player. Остановка — [b]%s[/b]. Сохраните тестовую сцену.") % [shortcuts.run_current, shortcuts.stop],
	])
	bubble_add_task(
		atr("Соберите тест: экземпляр зоны, пол StaticBody2D и CharacterBody2D"),
		1,
		func(_task: Task) -> int:
			var scene_text := _read_text(TEST_SCENE)
			if not scene_text.contains("activation_zone_basic.tscn"):
				return 0
			if not scene_text.contains('type="StaticBody2D"'):
				return 0
			if not scene_text.contains('type="CharacterBody2D"'):
				return 0
			return 1
	)
	highlight_editor_nodes([EditorNodePoints.SCENE_DOCK, EditorNodePoints.FILE_SYSTEM_DOCK], true)
	complete_step()


func steps_finale() -> void:
	bubble_set_bookend_title(atr("Зона сообщает о входе"))
	bubble_set_bookend_button_text(atr("ДАЛЕЕ"))
	bubble_add_bookend_text([
		"[center]" + atr("Зона ловит body_entered, печатает тело в Output и шлёт Events.player_entered_activation_zone. Ей не нужно знать про интерфейс или загрузчик уровня.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("Прямой путь get_node ломается, когда сцена освобождается. Глобальный сигнал переживает смену уровня.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)
	bubble_add_bookend_text([
		"[center]" + atr("Дальше — глобальный контроллер интерфейса: он подпишется на этот сигнал и обновит UI, не держа ссылку на зону.") + "[/center]",
	], Bubble.BookendTextStyle.INFO)


func _read_text(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	return file.get_as_text()


func _physics_layers_named() -> bool:
	var layer_1 := "layer_names/2d_physics/layer_1"
	var layer_2 := "layer_names/2d_physics/layer_2"
	var layer_3 := "layer_names/2d_physics/layer_3"
	if not ProjectSettings.has_setting(layer_1):
		return false
	if not ProjectSettings.has_setting(layer_2):
		return false
	if not ProjectSettings.has_setting(layer_3):
		return false
	if str(ProjectSettings.get_setting(layer_1)) != "world":
		return false
	if str(ProjectSettings.get_setting(layer_2)) != "player":
		return false
	if str(ProjectSettings.get_setting(layer_3)) != "pickup":
		return false
	return true


# Godot writes "collision_mask = 2" when only physics layer 2 is on.
# Default mask 1 must not pass. Any saved value with that bit set does.
func _mask_includes_player_bit(scene_text: String) -> bool:
	var needle := "collision_mask ="
	var from := 0
	var at := scene_text.find(needle, from)
	while at >= 0:
		var i := at + needle.length()
		while i < scene_text.length() and (scene_text[i] == " " or scene_text[i] == "\t"):
			i += 1
		var start := i
		if i < scene_text.length() and scene_text[i] == "-":
			i += 1
		var digit_start := i
		while i < scene_text.length() and scene_text[i] >= "0" and scene_text[i] <= "9":
			i += 1
		if i > digit_start:
			var value := int(scene_text.substr(start, i - start))
			if (value & 2) != 0:
				return true
		from = at + needle.length()
		at = scene_text.find(needle, from)
	return false
