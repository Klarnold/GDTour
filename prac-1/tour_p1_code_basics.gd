@tool
extends GDTour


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
	step_language()
	step_lifecycle()
	step_ready()
	step_input()
	step_physics_process()
	step_process()
	step_onready()
	step_export()
	step_abstract()
	step_comments()
	step_nodes()
	step_add_nodes()
	step_node_paths()
	step_math()
	step_variable_methods()

	set_command_context(CommandContext.FINALE_BOOKEND)
	steps_finale()


func steps_welcome() -> void:
	bubble_set_bookend_title(atr("Основы GDScript"))
	bubble_set_bookend_button_text(atr("НАЧАТЬ"))
	bubble_add_bookend_text([
		"[center]" + atr("Этот тур знакомит с языком GDScript: как устроен скрипт, когда движок вызывает методы узла и как скрипт находит другие узлы.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("Дальше идут аннотации, комментарии, математика и методы, которые вызываются у значения переменной.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)


func step_language() -> void:
	context_set_script()
	bubble_set_title(atr("Язык GDScript"))
	bubble_add_text([
		atr("GDScript — язык скриптов Godot. Скрипт крепится к узлу и расширяет его тип строкой [b]extends[/b]. Отступ табами задаёт блок: тело функции, ветка if, тело цикла."),
		atr("Переменная объявляется через [b]var[/b], функция — через [b]func[/b]. Тип пишется после двоеточия. [b]class_name[/b] даёт скрипту глобальное имя, по которому его видно из других файлов."),
		atr("Точка с запятой в конце строки допустима, но в GDScript её обычно опускают. Имена узлов, методов и файлов складываются в snake_case: [b]_physics_process[/b], [b]move_and_slide[/b]."),
	])
	bubble_add_code([
		"extends Node2D",
		"class_name Walker",
		"",
		"var speed: float = 200.0",
		"",
		"func describe() -> String:",
		"	return \"speed is %s\" % speed",
	])
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_lifecycle() -> void:
	context_set_script()
	bubble_set_title(atr("Жизненный цикл узла"))
	bubble_add_text([
		atr("Движок сам вызывает методы узла в известном порядке. Скрипт в эти моменты подставляет свою версию метода."),
		atr("Узел попал в дерево — [b]_enter_tree[/b]. Когда готовы все дети, снизу вверх вызывается [b]_ready[/b]. Пока узел в дереве, каждый кадр рисуется [b]_process[/b], а каждый шаг физики — [b]_physics_process[/b]. Событие ввода приходит в [b]_input[/b]. Узел покидает дерево — [b]_exit_tree[/b]."),
		atr("Порядок важен: в [b]_ready[/b] дети уже готовы, поэтому путь к дочернему узлу в этот момент существует. В [b]_enter_tree[/b] соседние ветки ещё могут быть не собраны."),
	])
	bubble_add_code([
		"func _enter_tree() -> void:",
		"	pass",
		"",
		"func _ready() -> void:",
		"	pass",
		"",
		"func _process(delta: float) -> void:",
		"	pass",
		"",
		"func _physics_process(delta: float) -> void:",
		"	pass",
		"",
		"func _exit_tree() -> void:",
		"	pass",
	])
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_ready() -> void:
	context_set_script()
	bubble_set_title(atr("Метод _ready"))
	bubble_add_text([
		atr("[b]_ready[/b] вызывается один раз, когда узел и все его дети уже вошли в дерево. Сначала [b]_ready[/b] детей, потом [b]_ready[/b] родителя."),
		atr("Сюда кладут начальную настройку: взять дочерний узел, соединить сигнал, выставить стартовое значение. Повторно [b]_ready[/b] сам по себе не вызывается, пока узел не уберут из дерева и не добавят снова."),
		atr("Аргументов у метода нет. Если логика нужна каждый кадр, её место в [b]_process[/b] или [b]_physics_process[/b], а не в [b]_ready[/b]."),
	])
	bubble_add_code([
		"func _ready() -> void:",
		"	var door := get_node(\"Door\") as Node2D",
		"	door.body_entered.connect(_on_door_entered)",
		"",
		"func _on_door_entered(_body: Node2D) -> void:",
		"	print(\"door\")",
	])
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_input() -> void:
	context_set_script()
	bubble_set_title(atr("Метод _input"))
	bubble_add_text([
		atr("[b]_input[/b] вызывается на каждое событие ввода: клавиша, кнопка мыши, движение, стик. Аргумент [b]event[/b] — это конкретное [b]InputEvent[/b]."),
		atr("Событие удобно узнавать через имена из карты ввода: [b]event.is_action_pressed(\"jump\")[/b]. Так одна и та же проверка работает и для клавиши, и для кнопки геймпада."),
		atr("Когда скрипт забрал событие и другим узлам оно уже не нужно, вызывают [b]get_viewport().set_input_as_handled()[/b]. Иначе событие пойдёт дальше по дереву."),
	])
	bubble_add_code([
		"func _input(event: InputEvent) -> void:",
		"	if event.is_action_pressed(\"jump\"):",
		"		print(\"jump\")",
		"		get_viewport().set_input_as_handled()",
	])
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_physics_process() -> void:
	context_set_script()
	bubble_set_title(atr("Метод _physics_process"))
	bubble_add_text([
		atr("[b]_physics_process[/b] вызывается с фиксированным шагом. По умолчанию это 60 раз в секунду. Аргумент [b]delta[/b] — длительность этого шага в секундах."),
		atr("Здесь меняют скорость, гравитацию и вызывают [b]move_and_slide()[/b]. Одинаковый шаг делает столкновения устойчивыми: на разной частоте кадров персонаж проходит один и тот же путь за секунду."),
		atr("Умножение на [b]delta[/b] переводит величину «за кадр» в величину «за секунду». Скорость 200 при [b]delta[/b] около 0.016 сдвигает тело примерно на 3 пикселя за один физический шаг."),
	])
	bubble_add_code([
		"func _physics_process(delta: float) -> void:",
		"	if not is_on_floor():",
		"		velocity.y += gravity * delta",
		"	velocity.x = Input.get_axis(\"left\", \"right\") * speed",
		"	move_and_slide()",
	])
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_process() -> void:
	context_set_script()
	bubble_set_title(atr("Метод _process"))
	bubble_add_text([
		atr("[b]_process[/b] вызывается один раз на каждый нарисованный кадр. [b]delta[/b] здесь — время с прошлого кадра, и оно меняется вместе с частотой кадров."),
		atr("Сюда кладут то, что должно успевать за картинкой: поворот спрайта к курсору, таймер интерфейса, мигание, смену анимации. Физическое тело за этот метод по миру не двигают."),
		atr("Оба метода могут жить в одном скрипте. Физика остаётся в [b]_physics_process[/b], а визуальный отклик — в [b]_process[/b]."),
	])
	bubble_add_code([
		"func _process(delta: float) -> void:",
		"	timer -= delta",
		"	modulate.a = clampf(timer, 0.0, 1.0)",
	])
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_onready() -> void:
	context_set_script()
	bubble_set_title(atr("Аннотация @onready"))
	bubble_add_text([
		atr("[b]@onready[/b] откладывает присваивание до момента, когда узел уже в дереве. Значение попадает в переменную прямо перед [b]_ready[/b]."),
		atr("Поэтому справа от знака равенства можно писать [b]$Sprite2D[/b] и [b]get_node()[/b]. Обычная [b]var[/b] с таким путём вычислилась бы слишком рано: узла в дереве ещё нет, и путь ничего не найдёт."),
		atr("Тип после двоеточия включает подсказки редактора. Если путь когда-нибудь сломается, ошибка всплывёт в [b]_ready[/b], а не посередине кадра."),
	])
	bubble_add_code([
		"@onready var sprite: Sprite2D = $Sprite2D",
		"@onready var door: Area2D = $Doors/Exit",
		"",
		"func _ready() -> void:",
		"	sprite.visible = true",
	])
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_export() -> void:
	context_set_script()
	bubble_set_title(atr("Аннотация @export"))
	bubble_add_text([
		atr("[b]@export[/b] показывает переменную в Inspector. Значение, которое поставили на узле, сохраняется в сцене и может отличаться у каждого экземпляра."),
		atr("Тип решает, какой виджет появится в инспекторе: число, строка, цвет, ресурс, сцена. [b]@export_range[/b] ограничивает число ползунком."),
		atr("Скрипт задаёт значение по умолчанию. То, что записано в сцене, перекрывает его у этого конкретного узла."),
	])
	bubble_add_code([
		"@export var speed: float = 200.0",
		"@export_range(0.0, 10.0, 0.1) var weight: float = 1.0",
		"@export var portrait: Texture2D",
		"@export var next_scene: PackedScene",
	])
	highlight_editor_nodes([
		EditorNodePoints.SCRIPT_EDITOR,
		EditorNodePoints.INSPECTOR_DOCK,
	], true)
	complete_step()


func step_abstract() -> void:
	context_set_script()
	bubble_set_title(atr("Аннотация @abstract"))
	bubble_add_text([
		atr("[b]@abstract[/b] помечает класс или метод, который обязан дописать наследник. У абстрактного класса есть общий контракт, а конкретное поведение живёт в подклассах."),
		atr("Абстрактный класс не создают через [b].new()[/b] и не ставят узлом в сцену. Наследник реализует каждый абстрактный метод, иначе скрипт не соберётся."),
		atr("Так базовая заготовка описывает «здесь будет движение», а PCStatic и PCDynamic уже подставляют каждый своё тело метода."),
	])
	bubble_add_code([
		"@abstract",
		"extends RefCounted",
		"class_name Motion",
		"",
		"@abstract",
		"func apply(delta: float) -> void",
		"",
		"extends Motion",
		"class_name StandStill",
		"",
		"func apply(_delta: float) -> void:",
		"	pass",
	])
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_comments() -> void:
	context_set_script()
	bubble_set_title(atr("Комментарии и регионы"))
	bubble_add_text([
		atr("Одна решётка начинает комментарий до конца строки. Движок эту строку пропускает. Комментарий объясняет, зачем написан кусок, а не повторяет, что в нём и так написано."),
		atr("Две решётки — документирующий комментарий. Его текст редактор показывает во всплывающей подсказке у функции и у свойства."),
		atr("[b]#region Имя[/b] и [b]#endregion[/b] складывают кусок файла в сворачиваемый блок. Имя региона видно на полоске слева от скрипта. Регион ничего не меняет в работе игры, он только группирует код."),
	])
	bubble_add_code([
		"## Скорость по горизонтали, пиксели в секунду.",
		"@export var speed: float = 200.0",
		"",
		"#region Motion",
		"func _physics_process(delta: float) -> void:",
		"	# Гравитация копится, пока тело в воздухе.",
		"	velocity.y += gravity * delta",
		"#endregion",
	])
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_nodes() -> void:
	context_set_2d()
	bubble_set_title(atr("Узел в Godot"))
	bubble_add_text([
		atr("Узел — одна деталь сцены. У него есть имя, тип, свойства и место в дереве: один родитель и сколько угодно детей."),
		atr("Сцена — это сохранённое дерево узлов. Корень держит ветки, ветки держат листья. Sprite2D рисует картинку, CollisionShape2D задаёт форму, скрипт добавляет узлу свои переменные и методы."),
		atr("Поведение пишут на том узле, которому оно принадлежит. Персонаж знает свою скорость. Дверь знает, кого впустила. Общий родитель только собирает их в одну сцену."),
	])
	highlight_editor_nodes([
		EditorNodePoints.SCENE_DOCK,
		EditorNodePoints.CANVAS_ITEM_EDITOR,
	], true)
	complete_step()


func step_add_nodes() -> void:
	context_set_2d()
	bubble_set_title(atr("Как добавлять узлы"))
	bubble_add_text([
		atr("В редакторе узел добавляют к выделенному родителю: кнопка [b]Add Child Node[/b] или сочетание [b]%s+A[/b]. Новый узел становится последним ребёнком и сразу виден в доке Scene.") % shortcuts.ctrl,
		atr("Из кода узел сначала создают, потом вставляют в дерево. [b]Node2D.new()[/b] только выделяет объект. [b]add_child()[/b] даёт ему родителя, после этого у ребёнка проходят [b]_enter_tree[/b] и [b]_ready[/b]."),
		atr("Имя можно задать до добавления. Пока [b]add_child()[/b] не вызван, [b]get_node()[/b] этот узел не найдёт: его ещё нет в дереве."),
	])
	bubble_add_code([
		"func _ready() -> void:",
		"	var marker := Node2D.new()",
		"	marker.name = \"Spawn\"",
		"	marker.position = Vector2(120, 40)",
		"	add_child(marker)",
	])
	highlight_editor_nodes([
		EditorNodePoints.SCENE_DOCK,
		EditorNodePoints.SCENE_TREE_ADD_NODE_BUTTON,
	], true)
	complete_step()


func step_node_paths() -> void:
	context_set_2d()
	bubble_set_title(atr("Переход от узла к узлу"))
	bubble_add_text([
		atr("От текущего узла к другому идут по пути. [b]get_node(\"Door\")[/b] и короткая запись [b]$Door[/b] ищут прямого ребёнка. [b]$Body/Sprite2D[/b] спускается на уровень глубже. [b]get_parent()[/b] поднимается к родителю, [b]get_child(0)[/b] берёт ребёнка по номеру."),
		atr("Путь считается от узла, на котором висит скрипт. Один и тот же [b]$Sprite2D[/b] в родителе и в ребёнке указывает на разные узлы."),
		atr("Имя с процентом — уникальное имя в сцене: [b]%Player[/b] находит узел, даже если он лежит глубоко. Такой поиск начинают от корня текущей сцены."),
	])
	bubble_add_code([
		"@onready var sprite: Sprite2D = $Body/Sprite2D",
		"@onready var player: CharacterBody2D = %Player",
		"",
		"func _ready() -> void:",
		"	var door := get_node(\"Door\") as Area2D",
		"	var parent := get_parent()",
		"	var first := get_child(0)",
	])
	highlight_editor_nodes([
		EditorNodePoints.SCENE_DOCK,
		EditorNodePoints.SCRIPT_EDITOR,
	], true)
	complete_step()


func step_math() -> void:
	context_set_script()
	bubble_set_title(atr("Математика в Godot"))
	bubble_add_text([
		atr("Обычные операции пишутся как в школьной записи: [b]+[/b], [b]-[/b], [b]*[/b], [b]/[/b]. Для целых и дробных чисел есть отдельные функции с суффиксом: [b]clampf[/b], [b]lerpf[/b], [b]absf[/b], [b]mini[/b], [b]maxi[/b]."),
		atr("[b]lerpf(a, b, t)[/b] даёт точку между a и b. [b]move_toward(from, to, step)[/b] сдвигает значение к цели не дальше чем на step. [b]clampf[/b] удерживает число в отрезке. Угол в поворот узла переводят через [b]deg_to_rad[/b]."),
		atr("[b]Vector2[/b] хранит пару x и y. [b]Vector2.RIGHT.rotated(angle)[/b] поворачивает направление, [b]length()[/b] возвращает длину, [b]normalized()[/b] приводит её к 1. Скаляр умножает вектор: [b]direction * speed[/b]."),
	])
	bubble_add_code([
		"var speed := clampf(raw_speed, 0.0, 400.0)",
		"var x := move_toward(position.x, target_x, speed * delta)",
		"var blend := lerpf(0.0, 1.0, 0.25)",
		"var facing := Vector2.RIGHT.rotated(rotation)",
		"var step := facing * speed",
	])
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func step_variable_methods() -> void:
	context_set_script()
	bubble_set_title(atr("Методы переменных"))
	bubble_add_text([
		atr("У переменной есть тип, а у типа — методы. Вызов пишется через точку: [b]variable.method()[/b]. Метод видит то значение, которое лежит в переменной в этот момент."),
		atr("Строка умеет [b]length()[/b], [b]to_upper()[/b] и [b]contains()[/b]. Массив умеет [b]append()[/b], [b]size()[/b] и [b]pop_back()[/b]. Vector2 умеет [b]length()[/b], [b]normalized()[/b] и [b]lerp()[/b]. Список методов в подсказке редактора зависит от типа слева от точки."),
		atr("Метод, который меняет объект на месте, меняет саму переменную: [b]scores.append(3)[/b] дописывает число в тот же массив. Метод, который возвращает новое значение, сам переменную не переписывает, пока результат не положат обратно: [b]direction = velocity.normalized()[/b]."),
	])
	bubble_add_code([
		"var title := \"godot\"",
		"var loud := title.to_upper()",
		"var letters := title.length()",
		"",
		"var scores: Array[int] = [1, 2]",
		"scores.append(3)",
		"",
		"var velocity := Vector2(30, 40)",
		"var direction := velocity.normalized()",
	])
	highlight_editor_nodes([EditorNodePoints.SCRIPT_EDITOR], true)
	complete_step()


func steps_finale() -> void:
	bubble_set_bookend_title(atr("Каркас скрипта собран"))
	bubble_set_bookend_button_text(atr("ДАЛЕЕ"))
	bubble_add_bookend_text([
		"[center]" + atr("_ready настраивает узел один раз. _physics_process двигает тело с ровным шагом, _process обновляет картинку каждый кадр, _input читает события.") + "[/center]",
	], Bubble.BookendTextStyle.RECAP)
	bubble_add_bookend_text([
		"[center]" + atr("@onready берёт узлы, когда дерево уже есть. @export отдаёт число в Inspector. Путь $ и get_node ведут от текущего узла к соседнему.") + "[/center]",
	], Bubble.BookendTextStyle.KEY)
