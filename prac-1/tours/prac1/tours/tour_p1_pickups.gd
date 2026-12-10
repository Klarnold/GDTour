@tool
extends GDTour

const WORK_FOLDER := "res://experiments/studies/prac1/work/"
const PICKUP_SCENE_PATH := "res://experiments/studies/prac1/work/pickup_rigid.tscn"
const PICKUP_SCRIPT_PATH := "res://experiments/studies/prac1/work/pickup_rigid.gd"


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


func _build() -> void:
	set_command_context(CommandContext.TOUR_RESET)
	editor_reset_state()

	set_command_context(CommandContext.WELCOME_BOOKEND)
	steps_welcome()

	set_command_context(CommandContext.TOUR_STEP)
	step_021_theory()
	step_022_scene()
	step_023_script()
	step_024_run()

	set_command_context(CommandContext.FINALE_BOOKEND)
	steps_finale()


func steps_welcome() -> void:
	bubble_set_bookend_title(atr("Подбираемые предметы: RigidBody2D"))
	bubble_set_bookend_button_text(atr("НАЧАТЬ"))
	bubble_add_bookend_text([
		"[center]" + atr("В этом туре ты соберёшь подбираемый предмет на RigidBody2D. Физический движок сам интегрирует силы, гравитацию и столкновения, без move_and_slide.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("Сначала теория, затем сцена, скрипт с методом destroy и короткий запуск текущей сцены.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)
	bubble_add_bookend_text([
		"[center]" + atr("Создай папку res://experiments/studies/prac1/work/. Сцену и скрипт ты сохранишь туда сам: тур только проверяет файлы и ничего не создаёт.") + "[/center]",
	], Bubble.BookendTextStyle.INFO)


func step_021_theory() -> void:
	context_set_2d()
	bubble_set_title(atr("2.1. Теория: RigidBody2D"))
	bubble_add_text([
		atr("RigidBody2D двигает физический движок, а не код перемещения. Каждый кадр он интегрирует силы, гравитацию и столкновения и сам обновляет позицию и поворот. Метод move_and_slide здесь не пишут: он нужен CharacterBody2D, когда скорость задаёшь сам."),
		atr("На корне в Inspector сразу полезны [b]mass[/b], [b]gravity_scale[/b] и [b]lock_rotation[/b]. Масса задаёт, насколько сильно толчки сдвигают тело. gravity_scale умножает гравитацию: 0.0 оставляет предмет на месте, 1.0 даёт обычное падение. lock_rotation блокирует вращение, если монета или кристалл должны оставаться ровными."),
		atr("Мониторинг контактов включает сигналы столкновений: свойство [b]contact_monitor[/b], а чтобы сигналы реально приходили, ещё и [b]max_contacts_reported[/b] больше нуля. Тогда предмет может узнать, кого коснулся. Само исчезновение лучше отдать наружу, а не решать его каждый кадр внутри тела."),
		atr("Такое тело хорошо подходит для подбираемых предметов, которые могут упасть и отскочить. Ты настраиваешь форму и массу, а падение и удары считает движок. Дальше предмет научится исчезать по просьбе другой системы, например модуля."),
	])
	highlight_editor_nodes([EditorNodePoints.INSPECTOR_DOCK], true)
	complete_step()


func step_022_scene() -> void:
	context_set_2d()
	bubble_set_title(atr("2.2. Сцена физического предмета"))
	bubble_add_text([
		atr("Создай папку [b]%s[/b], если её ещё нет. Тур эту папку не создаёт. В FileSystem можно нажать Create New Folder на [b]res://experiments/studies/prac1/[/b].") % WORK_FOLDER,
		atr("Открой [b]Scene > New Scene[/b]. Корневой узел — [b]RigidBody2D[/b] (в диалоге корня это Other Node, не готовая 2D-сцена с Node2D). Выдели корень и добавь двух детей: [b]CollisionShape2D[/b] и [b]MeshInstance2D[/b]. В 2D узел столкновения называется CollisionShape2D."),
		atr("У CollisionShape2D в Inspector задай [b]Shape[/b]: например CircleShape2D или RectangleShape2D. У MeshInstance2D задай [b]Mesh[/b]: например SphereMesh или QuadMesh, иначе при запуске тело будет невидимым."),
		atr("Сохрани сцену как [b]%s[/b]. Проверка читает текст файла на диске, поэтому узлы должны быть именно в сохранённом .tscn. Имя корня может быть любым: важны типы узлов.") % PICKUP_SCENE_PATH,
	])
	bubble_add_task(
		atr("Сохрани pickup_rigid.tscn: корень RigidBody2D, дети CollisionShape2D и MeshInstance2D"),
		1,
		func(_task) -> int:
			var scene_text := _read_text(PICKUP_SCENE_PATH)
			if (
				scene_text.contains('type="RigidBody2D"')
				and scene_text.contains('type="CollisionShape2D"')
				and scene_text.contains('type="MeshInstance2D"')
			):
				return 1
			return 0
	)
	highlight_editor_nodes([EditorNodePoints.SCENE_DOCK, EditorNodePoints.FILE_SYSTEM_DOCK], true)
	complete_step()


func step_023_script() -> void:
	context_set_script()
	bubble_set_title(atr("2.3. Скрипт PickUpRigid"))
	bubble_add_text([
		atr("Выдели корневой RigidBody2D и прикрепи скрипт. Сохрани его как [b]%s[/b]. Вставь образец ниже и сохрани файл: проверка читает исходник на диске, а не несохранённый буфер редактора.") % PICKUP_SCRIPT_PATH,
		atr("[b]destroy[/b] вызывают другие системы, например модуль, когда предмет подобран. Само тело не решает, когда исчезнуть: его просят удалиться. [b]queue_free()[/b] убирает узел в конце кадра, после текущих сигналов."),
		atr("Аргумент [b]_args[/b] имеет тип [b]Dictionary[String, Variant][/b]. Вызывающий код может передать дополнительные данные, не меняя сигнатуру метода. Подчёркивание в имени значит, что этот скрипт аргумент пока не читает, но словарь в сигнатуре уже есть."),
	])
	var sample: Array[String] = [
		"extends RigidBody2D",
		"class_name PickUpRigid",
		"",
		"func destroy(_args: Dictionary[String, Variant]) -> void:",
		"	queue_free()",
	]
	bubble_add_code(sample)
	bubble_add_task(
		atr("В pickup_rigid.gd есть class_name PickUpRigid, extends RigidBody2D и func destroy с Dictionary"),
		1,
		func(_task) -> int:
			var script_text := _read_text(PICKUP_SCRIPT_PATH)
			if (
				script_text.contains("class_name PickUpRigid")
				and script_text.contains("extends RigidBody2D")
				and script_text.contains("func destroy")
				and script_text.contains("Dictionary")
			):
				return 1
			return 0
	)
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_024_run() -> void:
	scene_open(PICKUP_SCENE_PATH)
	context_set_2d()
	bubble_set_title(atr("2.4. Запуск текущей сцены"))
	bubble_add_text([
		atr("Сцена [b]pickup_rigid.tscn[/b] открыта. Запусти её кнопкой [b]Run Current Scene[/b] (клавиша [b]%s[/b]), чтобы увидеть, как тело падает. Движок сам применяет гравитацию: отдельный код движения не нужен.") % shortcuts.run_current,
		atr("Пол в сцене необязателен. Без него тело всё равно симулируется и уходит вниз за край вида. Столкновение и отскок появятся, только если добавить другое тело с CollisionShape2D, например StaticBody2D."),
		atr("После просмотра останови игру кнопкой Stop или клавишей [b]%s[/b] и только потом переходи дальше. Иначе редактор останется в режиме игры.") % shortcuts.stop,
	])
	var run_button: Button = EditorInterfaceAccess.get_node(EditorNodePoints.RUN_BAR_PLAY_CURRENT_BUTTON)
	bubble_add_task_press_button(run_button, atr("Запусти текущую сцену"))
	highlight_editor_nodes([EditorNodePoints.RUN_BAR_PLAY_CURRENT_BUTTON], true)
	complete_step()


func steps_finale() -> void:
	bubble_set_bookend_title(atr("Дальше — модули"))
	bubble_set_bookend_button_text(atr("ДАЛЕЕ"))
	bubble_add_bookend_text([
		"[center]" + atr("Сцена pickup_rigid.tscn и скрипт PickUpRigid с методом destroy готовы. Предмет умеет падать сам и исчезать по внешней просьбе.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("В следующих турах модули будут вызывать destroy и передавать дополнительные данные в Dictionary, не меняя сигнатуру метода.") + "[/center]",
	], Bubble.BookendTextStyle.INFO)
