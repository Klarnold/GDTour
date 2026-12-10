@tool
extends GDTour

const SCENE_PATH := "res://experiments/studies/prac1/work/editor_basics.tscn"


# Godot 4.7 already declares Node.atr(message, context).
@warning_ignore("native_method_override")
func atr(message: String, context: StringName = &"") -> String:
	return tr(message, context)


func _build() -> void:
	set_command_context(CommandContext.TOUR_RESET)
	editor_reset_state()

	set_command_context(CommandContext.WELCOME_BOOKEND)
	steps_welcome()

	set_command_context(CommandContext.TOUR_STEP)
	step_2d()
	step_3d()
	step_game()
	step_asset_store()
	step_filesystem()
	step_output()
	step_scene()
	step_inspector()
	step_import()
	step_signals()

	set_command_context(CommandContext.FINALE_BOOKEND)
	steps_finale()


func steps_welcome() -> void:
	bubble_set_bookend_title(atr("Редактор Godot"))
	bubble_set_bookend_button_text(atr("НАЧАТЬ"))
	bubble_add_bookend_text([
		"[center]" + atr("Этот тур проводит по главным частям редактора: рабочие экраны, доки и нижняя панель.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("В конце вы создадите 2D-сцену, добавите в неё узел и сдвинете его через Inspector.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)


func step_2d() -> void:
	context_set_2d()
	bubble_set_title(atr("2D-редактор"))
	bubble_add_text([
		atr("Кнопка [b]2D[/b] в верхней панели открывает холст для плоских сцен. Здесь живут Node2D, спрайты, тайловые карты и интерфейс Control."),
		atr("Колёсико мыши приближает вид. Средняя кнопка мыши, или инструмент Pan на верхней панели вида, двигает камеру по холсту. Сетка и привязка включаются там же."),
		atr("Ось X смотрит вправо, ось Y — вниз. Начало координат — перекрестье в центре вида. Узлы рисуются в этом пространстве, пока вы не запустите игру."),
	])
	highlight_editor_nodes([
		EditorNodePoints.MAIN_VIEW_SWITCHER_2D_BUTTON,
		EditorNodePoints.CANVAS_ITEM_EDITOR,
	], true)
	complete_step()


func step_3d() -> void:
	context_set_3d()
	bubble_set_title(atr("3D-редактор"))
	bubble_add_text([
		atr("Кнопка [b]3D[/b] открывает объёмный вид. Сюда попадают Node3D, меши, камеры и источники света."),
		atr("Зажмите среднюю кнопку мыши и двигайте курсор, чтобы повернуть обзор. Shift и средняя кнопка сдвигают камеру. Колёсико приближает. Клавиша F наводит вид на выделенный узел."),
		atr("В 3D игра ничего не покажет, пока в сцене нет Camera3D: редактор смотрит своей камерой, а запущенная игра — камерой сцены."),
	])
	highlight_editor_nodes([
		EditorNodePoints.MAIN_VIEW_SWITCHER_3D_BUTTON,
		EditorNodePoints.NODE_3D_EDITOR,
	], true)
	complete_step()


func step_game() -> void:
	context_set_game()
	bubble_set_title(atr("Экран Game"))
	bubble_add_text([
		atr("Кнопка [b]Game[/b] показывает уже запущенную игру внутри окна редактора. Это тот же кадр, который видит игрок, а не рабочий вид 2D или 3D."),
		atr("Запуск — кнопки в правом верхнем углу. [b]Run Project[/b] стартует главную сцену. [b]Run Current Scene[/b] ([b]%s[/b]) запускает открытую сцену. [b]Stop[/b] ([b]%s[/b]) останавливает игру.") % [
			shortcuts.run_current,
			shortcuts.stop,
		],
		atr("Пока игра не запущена, экран Game пуст. Редактировать узлы удобнее на экранах 2D и 3D, а здесь проверяют управление, камеру и интерфейс."),
	])
	highlight_editor_nodes([
		EditorNodePoints.MAIN_VIEW_SWITCHER_GAME_BUTTON,
		EditorNodePoints.GAME_VIEW,
		EditorNodePoints.RUN_BAR,
	], true)
	complete_step()


func step_asset_store() -> void:
	context_set_asset_store()
	bubble_set_title(atr("AssetLib"))
	bubble_add_text([
		atr("Кнопка [b]AssetLib[/b] открывает библиотеку дополнений Godot. Там лежат готовые сцены, модели, шейдеры и плагины, которые можно скачать в текущий проект."),
		atr("Карточка ассета показывает автора, версию Godot и лицензию. Установка кладёт файлы в папку проекта, после этого они появляются в FileSystem."),
		atr("Чужой ассет стоит открыть и посмотреть, из каких сцен он собран, прежде чем встраивать его в свою игру."),
	])
	highlight_editor_nodes([
		EditorNodePoints.MAIN_VIEW_SWITCHER_ASSET_STORE_BUTTON,
		EditorNodePoints.MAIN_VIEW_CONTAINER,
	], true)
	complete_step()


func step_filesystem() -> void:
	context_set_2d()
	_show_dock(EditorNodePoints.FILE_SYSTEM_DOCK)
	bubble_set_title(atr("FileSystem"))
	bubble_add_text([
		atr("[b]FileSystem[/b] — это файлы проекта. Путь [b]res://[/b] означает корень проекта, ту папку, где лежит project.godot."),
		atr("Двойной щелчок по .tscn открывает сцену, по .gd — скрипт, по картинке — предпросмотр. Перетаскивание файла из этого дока в сцену или в Inspector создаёт ссылку на ресурс."),
		atr("Новая папка и сцена появляются здесь после сохранения. Пока файл не сохранён, в дереве проекта его нет."),
	])
	highlight_editor_nodes([EditorNodePoints.FILE_SYSTEM_DOCK], true)
	complete_step()


func step_output() -> void:
	_show_dock(EditorNodePoints.OUTPUT_DOCK)
	bubble_set_title(atr("Output"))
	bubble_add_text([
		atr("[b]Output[/b] — нижняя панель журнала. Сюда попадают print(), ошибки скриптов, предупреждения движка и сообщения редактора."),
		atr("Красная строка — ошибка, жёлтая — предупреждение. Щелчок по строке со ссылкой на скрипт открывает это место в коде."),
		atr("Кнопки панели прячут обычные сообщения, ошибки или предупреждения по отдельности. Очистка стирает текущий журнал и не чинит причину сообщения."),
	])
	highlight_editor_nodes([EditorNodePoints.OUTPUT_DOCK], true)
	complete_step()


func step_scene() -> void:
	context_set_2d()
	_show_dock(EditorNodePoints.SCENE_DOCK)
	bubble_set_title(atr("Scene и 2D-сцена"))
	bubble_add_text([
		atr("[b]Scene[/b] слева показывает дерево узлов открытой сцены. Игра в Godot собирается из таких деревьев: родитель задаёт пространство, дети живут внутри него."),
		atr("Создайте новую 2D-сцену: [b]Scene > New Scene[/b] и кнопка [b]2D Scene[/b]. Корень будет [b]Node2D[/b]. Сохраните её как [b]%s[/b]. Папку work создайте, если её ещё нет.") % SCENE_PATH,
		atr("После сохранения выделение остаётся на доке Scene и на 2D-редакторе: дерево узлов слева, холст в центре."),
	])
	bubble_add_task(
		atr("Сохраните 2D-сцену с корнем Node2D в editor_basics.tscn"),
		1,
		func(_task: Task) -> int:
			return 1 if _scene_root_is_node2d(SCENE_PATH) else 0
	)
	highlight_editor_nodes([
		EditorNodePoints.SCENE_DOCK,
		EditorNodePoints.CANVAS_ITEM_EDITOR,
	], true)
	complete_step()


func step_inspector() -> void:
	context_set_2d()
	_show_dock(EditorNodePoints.SCENE_DOCK)
	_show_dock(EditorNodePoints.INSPECTOR_DOCK)
	bubble_set_title(atr("Inspector и трансформ"))
	bubble_add_text([
		atr("[b]Inspector[/b] справа показывает свойства узла, который выделен в Scene. Смена выделения сразу меняет содержимое инспектора."),
		atr("Выделите корень [b]editor_basics.tscn[/b]. Нажмите [b]Add Child Node[/b] (или [b]%s+A[/b]) и добавьте ребёнка [b]Node2D[/b]. Подойдут и Sprite2D, и MeshInstance2D: это тоже Node2D.") % shortcuts.ctrl,
		atr("Выделите нового ребёнка. В Inspector откройте [b]Transform[/b] и поменяйте Position, Rotation или Scale. Тот же сдвиг можно сделать инструментом Move на холсте. Сцена, инспектор и 2D-вид подсвечены вместе: дерево, свойства и картинка одного узла."),
	])
	bubble_add_task(
		atr("Добавьте дочерний Node2D и измените его Position, Rotation или Scale"),
		1,
		func(_task: Task) -> int:
			return 1 if _child_transform_changed() else 0
	)
	highlight_editor_nodes([
		EditorNodePoints.SCENE_DOCK,
		EditorNodePoints.INSPECTOR_DOCK,
		EditorNodePoints.CANVAS_ITEM_EDITOR,
	], true)
	complete_step()


func step_import() -> void:
	_show_dock(EditorNodePoints.IMPORT_DOCK)
	bubble_set_title(atr("Import"))
	bubble_add_text([
		atr("[b]Import[/b] настраивает, как Godot читает файл с диска. Картинка, звук, шрифт и 3D-модель при первом появлении в проекте получают файл .import рядом с собой."),
		atr("Выделите такой файл в FileSystem. Док Import покажет пресет: для текстуры это фильтр, сжатие и повтор, для сцены — масштаб и анимации."),
		atr("Кнопка [b]Reimport[/b] применяет новые настройки и обновляет ресурс, которым уже пользуются сцены. Сам исходный файл при этом остаётся на месте."),
	])
	highlight_editor_nodes([
		EditorNodePoints.IMPORT_DOCK,
		EditorNodePoints.FILE_SYSTEM_DOCK,
	], true)
	complete_step()


func step_signals() -> void:
	_show_dock(EditorNodePoints.SIGNALS_DOCK)
	bubble_set_title(atr("Signals"))
	bubble_add_text([
		atr("[b]Signals[/b] — список сигналов выделенного узла. Сигнал сообщает, что событие уже случилось: кнопка нажата, тело вошло в Area2D, кадр анимации закончился."),
		atr("Двойной щелчок по сигналу открывает окно соединения. Там выбирают узел-приёмник и метод, который вызовется в ответ. Соединение записывается в сцену."),
		atr("Узел, который испускает сигнал, не обязан знать устройство приёмника. Поэтому интерфейс, зона и персонаж связываются через сигнал, а не через прямую ссылку друг на друга."),
	])
	highlight_editor_nodes([
		EditorNodePoints.SIGNALS_DOCK,
		EditorNodePoints.SCENE_DOCK,
	], true)
	complete_step()


func steps_finale() -> void:
	bubble_set_bookend_title(atr("Редактор собран по частям"))
	bubble_set_bookend_button_text(atr("ДАЛЕЕ"))
	bubble_add_bookend_text([
		"[center]" + atr("2D, 3D, Game и AssetLib — это экраны. FileSystem, Scene и Inspector — доки вокруг сцены. Output, Import и Signals открываются, когда нужны журнал, импорт или соединение.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("Дальше на этом редакторе собирается персонаж: CharacterBody2D, форма столкновения и движение.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)


func _show_dock(point: EditorNodePoints) -> void:
	var dock := EditorInterfaceAccess.get_node(point) as EditorDock
	if dock == null:
		return
	docks_make_visible(dock)


func _read_text(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	return file.get_as_text()


func _scene_root_is_node2d(path: String) -> bool:
	var text := _read_text(path)
	if text.is_empty():
		return false
	for line in text.split("\n"):
		if not line.begins_with("[node "):
			continue
		if line.contains("parent="):
			continue
		return line.contains('type="Node2D"')
	return false


func _child_transform_changed() -> bool:
	var root := EditorInterface.get_edited_scene_root()
	if root == null or root.scene_file_path != SCENE_PATH:
		return false
	for child in root.get_children():
		if not child is Node2D:
			continue
		var node := child as Node2D
		if not node.position.is_equal_approx(Vector2.ZERO):
			return true
		if not is_zero_approx(node.rotation):
			return true
		if not node.scale.is_equal_approx(Vector2.ONE):
			return true
	return false
