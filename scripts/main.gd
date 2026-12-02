extends Control

## 城堡外壳：顶栏 + 左侧导航 + 3×3 房间 + 记事/目标；训练场沿用熟练度面板。
## 只做界面，数值与存档都在 game.gd。

const Game := preload("res://scripts/game.gd")
const PixelIcon := preload("res://scripts/pixel_icon.gd")
const ExpeditionMap := preload("res://scripts/expedition_map.gd")

const BG := Color("#070609")
const TOP_BG := Color("#121016")
const NAV_BG := Color("#0a090d")
const PANEL := Color(0.09, 0.075, 0.105, 0.86)
const PANEL2 := Color(0.075, 0.068, 0.088, 0.94)
const PANEL_SOLID := Color(0.058, 0.053, 0.07, 0.97)
const PANEL_EMPTY := Color(0.05, 0.045, 0.06, 0.8)
const LINE := Color("#2e2820")
const LINE_SOFT := Color("#241f27")
const GOLD := Color("#c2a05c")
const GOLD_HI := Color("#e3c07a")
const GOLD_DIM := Color("#6d5a37")
const TEXT := Color("#b6ab97")
const TEXT_DIM := Color("#8d8475")
const DIM := Color("#7d7466")
const FAINT := Color("#575045")
const BLOOD := Color("#9a3a33")
const MOSS := Color("#61744a")
const TITLE := Color("#d9c9a6")

const ICONS := {
	"sword": [
		".......##.......", ".......##.......", ".......##.......", ".......##.......",
		".......##.......", ".......##.......", ".......##.......", ".......##.......",
		"....########....", ".......##.......", ".......##.......", ".......##.......",
		".......##.......", "......####......", "................", "................",
	],
	"paw": [
		"................", "....##....##....", "...####..####...", "...####..####...",
		"....##....##....", "................", "......####......", ".....######.....",
		"....########....", "....########....", ".....######.....", "......####......",
		"................", "................", "................", "................",
	],
	"anvil": [
		"................", "................", "...##########...", "..############..",
		"..############..", ".....######.....", "......####......", "......####......",
		"......####......", ".....######.....", "....########....", "................",
		"................", "................", "................", "................",
	],
	"flask": [
		".......##.......", ".......##.......", ".......##.......", "......####......",
		"......####......", ".....######.....", "....########....", "...##########...",
		"...##########...", "...##########...", "...##########...", "....########....",
		".....######.....", "................", "................", "................",
	],
	"shield": [
		"..############..", "..############..", "..############..", "..############..",
		"..############..", "..############..", "..############..", "..############..",
		"..############..", "...##########...", "....########....", ".....######.....",
		"......####......", ".......##.......", "................", "................",
	],
	"gate": [
		"..############..", "..#..........#..", "..#..........#..", "..#..........#..",
		"..#...####...#..", "..#..######..#..", "..#..######..#..", "..#..######..#..",
		"..#..######..#..", "..#..######..#..", "..#..######..#..", "..#..######..#..",
		"..#..........#..", "..############..", "................", "................",
	],
	"tower": [
		".....#....#.....", ".....#....#.....", ".....#....#.....", "....########....",
		"....#......#....", "....#..##..#....", "....#..##..#....", "....#..##..#....",
		"....#..##..#....", "....#..##..#....", "....#..##..#....", "....#..##..#....",
		"....########....", "................", "................", "................",
	],
	"map": [
		".......##.......", "......####......", ".....######.....", "....########....",
		"...##########...", "..####....####..", "..###......###..", "..##........##..",
		"..##........##..", "..###......###..", "..####....####..", "...##########...",
		"....########....", ".....######.....", "......####......", ".......##.......",
	],
	"helm": [
		"....########....", "...##########...", "..############..", "..####....####..",
		"..####....####..", "..############..", "..############..", "..############..",
		"..####....####..", "..####....####..", "..####....####..", "...##########...",
		"....########....", "................", "................", "................",
	],
	"book": [
		"................", "..####....####..", "..####....####..", "..####....####..",
		"..####....####..", "..####....####..", "..####....####..", "..####....####..",
		"..####....####..", "..####....####..", "..####....####..", "..####....####..",
		"..############..", "................", "................", "................",
	],
	"food": [
		".......##.......", "......####......", ".....##..##.....", "....##....##....",
		"...##..##..##...", "..##...##...##..", "..##...##...##..", "...##..##..##...",
		"....##.##.##....", ".....######.....", ".......##.......", ".......##.......",
		".......##.......", "......####......", "................", "................",
	],
	"coin": [
		".....######.....", "...##########...", "..############..", "..###..##..###..",
		"..##...##...##..", "..##...##...##..", "..##...##...##..", "..###..##..###..",
		"..############..", "...##########...", ".....######.....", "................",
		"................", "................", "................", "................",
	],
	"wood": [
		"................", "................", "...##########...", "..############..",
		"..###......###..", "..##........##..", "..###......###..", "..############..",
		"...##########...", "................", "................", "................",
		"................", "................", "................", "................",
	],
	"ore": [
		"................", "................", "......####......", ".....######.....",
		"....########....", "...###..#####...", "..###....#####..", "..####....####..",
		"..#####...####..", "..###########...", "...#########....", "....#######.....",
		".....#####......", "................", "................", "................",
	],
}

const BAR := [
	{"id": "castle", "name": "城 堡", "icon": "tower"},
	{"id": "training", "name": "训 练 场", "icon": "sword"},
	{"id": "hunt", "name": "猎 场", "icon": "paw"},
	{"id": "altar", "name": "祭 坛", "icon": "flask", "locked": true},
	{"id": "expedition", "name": "出 征", "icon": "map"},
]

## 素材库出的图标（64px，界面里按需缩小）。
const ART_ICONS := {
	"food": "res://assets/icons/food.png",
	"silver": "res://assets/icons/silver.png",
	"wood": "res://assets/icons/wood.png",
	"ore": "res://assets/icons/ore.png",
	"archery": "res://assets/icons/archery.png",
	"sword": "res://assets/icons/sword.png",
	"riding": "res://assets/icons/riding.png",
	"brawl": "res://assets/icons/brawl.png",
	"dance": "res://assets/icons/dance.png",
	"breath": "res://assets/icons/breath.png",
	"potion": "res://assets/icons/potion.png",
}

## 每个界面一张像素背景，窗口里铺满。
const VIEW_BG := {
	"castle": "res://assets/art/bg_castle.png",
	"training": "res://assets/art/bg_training.png",
	"hunt": "res://assets/art/bg_hunt.png",
	"expedition": "res://assets/art/bg_hunt.png",
}

var game := Game.new()
var view := "castle"
var shot_path := ""
var click_at := Vector2(-1, -1)
var start_view := ""
var frames := 0
var save_timer := 0.0
var notice_text := ""
var notice_time := 0.0
var flash := {}

var castle_view: Control
var training_view: Control
var hunt_view: Control
var expedition_view: Control
var exp_map: Control
var exp_card: VBoxContainer
var exp_food: Label
var exp_progress: Label
var exp_supply: Label
var exp_hint: Label
var exp_stamp := ""
var exp_choice_buttons: Array[Button] = []
var exp_choice_data: Array[Dictionary] = []
var exp_advance: Button
var exp_advance_cost := false
var exp_start: Button
var hunt_rate: Label
var hunt_level: Label
var hunt_next: Label
var hunt_cost: Label
var hunt_upgrade: Button
var hunt_pips: Array[ColorRect] = []
var hunt_food: Label
var hunt_prod: Label
var hunt_drain: Label
var hunt_net: Label
var hunt_hint: Label
var hunt_formula: Label
var preview_labels := {}
var hunt_table: Array[Dictionary] = []
var hunt_log_rows: Array[Dictionary] = []
var content: Control
var bg_layer: TextureRect
var bar_nodes := {}

var food_label: Label
var silver_label: Label
var wood_label: Label
var ore_label: Label
var food_delta: Label
var day_label: Label

var log_box: VBoxContainer
var log_stamp := ""
var log_day: Label
var goal_count: Label
var goal_bar: ProgressBar
var goal_tip: Label
var castle_hint: Label
var training_hint: Label

var rows := {}
var effect_label: Label
var training_foot_left: Label
var breath_name: Label
var breath_tag: Label
var breath_reqs := {}
var stat_food: Label
var stat_produce: Label
var stat_drain: Label
var stat_net: Label

func _ready() -> void:
	_parse_args()
	if shot_path != "" or click_at.x >= 0.0:
		# 截图/点击自检时把窗口挪到屏幕外且不抢焦点，别打断用户。
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
		get_window().position = Vector2i(-4000, -4000)
	_build_theme()
	game.load_balance()
	game.load_game()
	if game.log_entries.is_empty():
		game.seed_log()
	_build_ui()
	_show_view(start_view if start_view != "" else "castle")
	_show_offline_report()

## 回到谷里时，把离线这段时间的收成说清楚。
func _show_offline_report() -> void:
	var rep: Dictionary = game.offline_report
	if rep.is_empty():
		return
	var mins := int(round(float(rep.get("elapsed", 0.0)) / 60.0))
	var when := ("%d 小时 %d 分" % [mins / 60, mins % 60]) if mins >= 60 else ("%d 分钟" % mins)
	var parts: Array[String] = []
	var food_gain: float = float(rep.get("food", 0.0))
	if absf(food_gain) >= 1.0:
		parts.append("食物 %+d" % int(round(food_gain)))
	var gains: Dictionary = rep.get("gains", {})
	for k in gains.keys():
		parts.append("%s +%s" % [str(k), _num(float(gains[k]))])
	var tail := "，".join(parts) if not parts.is_empty() else "没什么变化"
	_notice("你离开了 %s%s：%s" % [when, "（按 8 小时结算）" if bool(rep.get("capped", false)) else "", tail])
	notice_time = 10.0

func _parse_args() -> void:
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--shot" and i + 1 < args.size():
			shot_path = args[i + 1]
		if args[i] == "--click" and i + 2 < args.size():
			click_at = Vector2(float(args[i + 1]), float(args[i + 2]))
		if args[i] == "--view" and i + 1 < args.size():
			start_view = args[i + 1]

func _build_theme() -> void:
	var font: Font = load("res://assets/fonts/cjk.otf")
	if font == null:
		push_warning("中文字体没加载上，界面会是方块")
	var theme := Theme.new()
	theme.default_font = font
	theme.default_font_size = 14
	self.theme = theme

# ---------------------------------------------------------------- 通用

func _panel(bg: Color, border := Color.TRANSPARENT, bw := 0, l := 0.0, t := 0.0, r := 0.0, b := 0.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	if bw > 0:
		sb.border_color = border
		sb.set_border_width_all(bw)
	sb.content_margin_left = l
	sb.content_margin_top = t
	sb.content_margin_right = r
	sb.content_margin_bottom = b
	return sb

func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

## 压在场景上的提示行：背景亮暗不定，统一加一层暗影保证读得清。
func _hint_label() -> Label:
	var l := _label("", 10, Color("#8d8475"))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.92))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	return l

func _art_icon(name: String, px: int) -> Control:
	var tr := TextureRect.new()
	tr.texture = load(str(ART_ICONS[name]))
	tr.custom_minimum_size = Vector2(px, px)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

func _icon(name: String, px: int, color: Color) -> Control:
	var ic := PixelIcon.new()
	ic.custom_minimum_size = Vector2(px, px)
	ic.size = Vector2(px, px)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.setup(ICONS.get(name, ICONS["sword"]), color)
	return ic

func _glow(size: int) -> TextureRect:
	var grad := Gradient.new()
	grad.set_color(0, Color(0.76, 0.63, 0.36, 0.055))
	grad.set_color(1, Color(0.76, 0.63, 0.36, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = size
	tex.height = size
	var tr := TextureRect.new()
	tr.texture = tex
	tr.custom_minimum_size = Vector2(size, size)
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

func _hline(color := LINE, height := 1) -> ColorRect:
	var line := ColorRect.new()
	line.color = color
	line.custom_minimum_size = Vector2(0, height)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line

func _spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

func _num(v: float) -> String:
	var n := int(round(v))
	var s := str(abs(n))
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		count += 1
		if count % 3 == 0 and i > 0:
			out = "," + out
	return ("-" if n < 0 else "") + out

func _cn(n: int) -> String:
	var chars := ["零", "一", "二", "三", "四", "五", "六"]
	return chars[n] if n >= 0 and n < chars.size() else str(n)

# ---------------------------------------------------------------- 顶栏 / 导航

func _build_ui() -> void:
	bg_layer = TextureRect.new()
	bg_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg_layer)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.018, 0.03, 0.34)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	_build_top()

	content = Control.new()
	content.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.offset_top = 56
	add_child(content)

	_build_castle()
	_build_training()
	_build_hunt()
	_build_expedition()

	_build_bar()

## 顶部不再是一条通栏：左上角一排资源石刻，右上角一行场景名与日期，中间留空给背景。
func _build_top() -> void:
	var hud := HBoxContainer.new()
	hud.set_anchors_preset(Control.PRESET_TOP_LEFT)
	hud.offset_left = 20
	hud.offset_top = 14
	hud.offset_right = 20 + 600
	hud.offset_bottom = 14 + 46
	hud.add_theme_constant_override("separation", 10)
	add_child(hud)

	var food_box := _res_box("food", 22)
	food_label = food_box["value"]
	food_delta = food_box["delta"]
	hud.add_child(food_box["root"])

	var silver_box := _res_box("silver", 22)
	silver_label = silver_box["value"]
	hud.add_child(silver_box["root"])

	var wood_box := _res_box("wood", 22)
	wood_label = wood_box["value"]
	hud.add_child(wood_box["root"])

	var ore_box := _res_box("ore", 22)
	ore_label = ore_box["value"]
	hud.add_child(ore_box["root"])

	day_label = _label("黑 水 谷　第 1 日 · 薄雾", 11, Color("#8d8475"))
	day_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	day_label.offset_left = -300
	day_label.offset_right = -24
	day_label.offset_top = 22
	day_label.offset_bottom = 44
	day_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	day_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	day_label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(day_label)

func _res_box(icon_name: String, px: int) -> Dictionary:
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sb := _panel(Color(0.10, 0.088, 0.11, 0.9), Color(0.76, 0.63, 0.36, 0.24), 1, 13, 6, 13, 7)
	panel.add_theme_stylebox_override("panel", sb)

	var root := HBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	panel.add_child(root)

	var ic: Control = _art_icon(icon_name, px) if ART_ICONS.has(icon_name) else _icon(icon_name, px, GOLD_DIM)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	root.add_child(ic)

	var value := _label("0", 14, Color("#dfd0ad"))
	root.add_child(value)

	var delta := _label("", 10, MOSS)
	delta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	root.add_child(delta)

	return {"root": panel, "value": value, "delta": delta}

func _build_bar() -> void:
	var bar := Control.new()
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -128
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)

	# 场景向底部渐隐，让菜单像从石阶里长出来，而不是压在画面上的五个方块。
	var fade := TextureRect.new()
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	grad.colors = PackedColorArray([
		Color(0.024, 0.02, 0.035, 0.0),
		Color(0.024, 0.02, 0.035, 0.82),
		Color(0.018, 0.015, 0.028, 0.97),
	])
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 8
	gt.height = 64
	fade.texture = gt
	fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fade.stretch_mode = TextureRect.STRETCH_SCALE
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(fade)

	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	row.offset_top = -104
	row.offset_bottom = -14
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	bar.add_child(row)

	for item in BAR:
		row.add_child(_bar_item(item))

func _bar_item(item: Dictionary) -> Control:
	var id := str(item["id"])
	var locked := bool(item.get("locked", false))
	var root := Control.new()
	root.custom_minimum_size = Vector2(150, 90)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	root.gui_input.connect(_on_bar_input.bind(id))
	root.mouse_entered.connect(_on_bar_hover.bind(id, true))
	root.mouse_exited.connect(_on_bar_hover.bind(id, false))

	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_theme_stylebox_override("panel", _bar_style(false, false, locked))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(panel)

	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 3)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(col)

	var ic: Control
	if ART_ICONS.has(id):
		ic = _art_icon(id, 28)
	else:
		ic = _icon(str(item["icon"]), 28, FAINT if locked else DIM)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ic.modulate = Color(1, 1, 1, 0.55) if locked else Color(1, 1, 1, 1)
	col.add_child(ic)

	var lab := _label(str(item["name"]), 12, FAINT if locked else Color("#cbb992"))
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(lab)

	var sub := _label("", 9, FAINT)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(sub)

	bar_nodes[id] = {"panel": panel, "icon": ic, "label": lab, "sub": sub, "hover": false, "locked": locked}
	return root

## 底部石板：上缘一道高光、下缘压暗，像一块嵌在石阶里的门牌。
func _bar_style(on: bool, hover: bool, locked: bool) -> StyleBoxFlat:
	var sb: StyleBoxFlat
	if on:
		sb = _panel(Color(0.22, 0.17, 0.12, 0.97), Color(0.95, 0.8, 0.5, 0.72), 1, 0, 0, 0, 0)
		sb.shadow_color = Color(0.85, 0.68, 0.38, 0.22)
		sb.shadow_size = 14
	else:
		var bg := Color(0.085, 0.075, 0.10, 0.94)
		if hover and not locked:
			bg = Color(0.13, 0.115, 0.14, 0.94)
		sb = _panel(bg, Color(0.76, 0.63, 0.36, 0.34 if hover else 0.16), 0, 0, 0, 0, 0)
		sb.border_width_top = 1
		sb.border_color = Color(1, 1, 1, 0.08)
		sb.shadow_color = Color(0, 0, 0, 0.5)
		sb.shadow_size = 10
		sb.shadow_offset = Vector2(0, -2)
	return sb

# ---------------------------------------------------------------- 城堡

func _build_castle() -> void:
	castle_view = Control.new()
	castle_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.add_child(castle_view)

	var log_panel := _build_log_panel()
	log_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	log_panel.offset_left = 24
	log_panel.offset_right = 24 + 408
	log_panel.offset_top = -306
	log_panel.offset_bottom = -138
	castle_view.add_child(log_panel)

	var goal_panel := _build_goal_panel()
	goal_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	goal_panel.offset_left = -24 - 280
	goal_panel.offset_right = -24
	goal_panel.offset_top = 74
	goal_panel.offset_bottom = 74 + 164
	castle_view.add_child(goal_panel)

	var hint_row := HBoxContainer.new()
	hint_row.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint_row.offset_left = 456
	hint_row.offset_right = -26
	hint_row.offset_top = -156
	hint_row.offset_bottom = -134
	castle_view.add_child(hint_row)
	castle_hint = _hint_label()
	hint_row.add_child(castle_hint)
	hint_row.add_child(_spacer())
	var hint_right := _hint_label()
	hint_row.add_child(hint_right)
	hint_row.set_meta("right", hint_right)

func _build_log_panel() -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _panel(Color(0.048, 0.044, 0.06, 0.86), Color(0.45, 0.38, 0.24, 0.26), 1, 14, 11, 14, 12))

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　谷 中 记 事", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)
	log_day = _label("1 日", 9, FAINT)
	head.add_child(log_day)

	log_box = VBoxContainer.new()
	log_box.add_theme_constant_override("separation", 9)
	log_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(log_box)
	return panel

func _build_goal_panel() -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 150)
	panel.add_theme_stylebox_override("panel", _panel(Color(0.048, 0.044, 0.06, 0.86), Color(0.45, 0.38, 0.24, 0.26), 1, 14, 11, 14, 12))

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 9)
	panel.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　当 前 目 标", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)

	var line := HBoxContainer.new()
	col.add_child(line)
	line.add_child(_label("五艺推至一阶圆满", 11, Color("#c9b791")))
	line.add_child(_spacer())
	goal_count = _label("0 / 5", 10, GOLD)
	line.add_child(goal_count)

	goal_bar = ProgressBar.new()
	goal_bar.show_percentage = false
	goal_bar.custom_minimum_size = Vector2(0, 3)
	goal_bar.add_theme_stylebox_override("background", _panel(Color("#221d25")))
	goal_bar.add_theme_stylebox_override("fill", _panel(GOLD))
	col.add_child(goal_bar)

	goal_tip = _label("", 10, Color("#9a9182"))
	goal_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goal_tip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(goal_tip)
	return panel

# ---------------------------------------------------------------- 训练场

func _build_training() -> void:
	training_view = Control.new()
	training_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.add_child(training_view)

	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 118)
	m.add_theme_constant_override("margin_top", 34)
	m.add_theme_constant_override("margin_right", 118)
	m.add_theme_constant_override("margin_bottom", 150)
	training_view.add_child(m)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	m.add_child(col)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(h)

	var ledger := PanelContainer.new()
	ledger.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ledger.add_theme_stylebox_override("panel", _panel(PANEL2, LINE, 1, 0, 0, 0, 0))
	h.add_child(ledger)

	var lcol := VBoxContainer.new()
	lcol.add_theme_constant_override("separation", 0)
	ledger.add_child(lcol)

	var head_wrap := MarginContainer.new()
	head_wrap.custom_minimum_size = Vector2(0, 46)
	head_wrap.add_theme_constant_override("margin_left", 18)
	head_wrap.add_theme_constant_override("margin_right", 18)
	lcol.add_child(head_wrap)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	head_wrap.add_child(head)
	var head_title := _label("◆　熟 练 度", 12, Color("#c9b791"))
	head_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(head_title)
	head.add_child(_spacer())
	var cap_note := _label("一阶 · 上限 10,000", 9, FAINT)
	cap_note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(cap_note)

	var rows_scroll := ScrollContainer.new()
	rows_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rows_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lcol.add_child(rows_scroll)
	var rows_box := VBoxContainer.new()
	rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows_box.add_theme_constant_override("separation", 0)
	rows_scroll.add_child(rows_box)
	for s in game.skills:
		var row := _build_skill_row(s)
		rows_box.add_child(row)

	var effects_wrap := MarginContainer.new()
	effects_wrap.custom_minimum_size = Vector2(0, 46)
	effects_wrap.add_theme_constant_override("margin_left", 18)
	effects_wrap.add_theme_constant_override("margin_right", 18)
	lcol.add_child(effects_wrap)
	var effects := HBoxContainer.new()
	effects.add_theme_constant_override("separation", 12)
	effects_wrap.add_child(effects)
	var et := _label("已 领 悟 特 效", 9, GOLD_DIM)
	et.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	effects.add_child(et)
	effect_label = _label("", 10, TEXT_DIM)
	effect_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	effects.add_child(effect_label)

	var foot_wrap := MarginContainer.new()
	foot_wrap.custom_minimum_size = Vector2(0, 38)
	foot_wrap.add_theme_constant_override("margin_left", 18)
	foot_wrap.add_theme_constant_override("margin_right", 18)
	lcol.add_child(foot_wrap)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	foot_wrap.add_child(foot)
	training_foot_left = _label("", 10, TEXT_DIM)
	training_foot_left.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(training_foot_left)
	foot.add_child(_spacer())
	var f2 := _label("同一时间只能专注一个技能", 9, FAINT)
	f2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(f2)

	var rail := VBoxContainer.new()
	rail.custom_minimum_size = Vector2(270, 0)
	rail.add_theme_constant_override("separation", 14)
	h.add_child(rail)
	rail.add_child(_build_breath_panel())
	rail.add_child(_build_stats_panel())

	var hint_row := HBoxContainer.new()
	hint_row.custom_minimum_size = Vector2(0, 22)
	col.add_child(hint_row)
	training_hint = _hint_label()
	hint_row.add_child(training_hint)

func _make_button(text: String, font_size: int) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", Color("#c6b795"))
	b.add_theme_color_override("font_hover_color", GOLD_HI)
	b.add_theme_color_override("font_pressed_color", GOLD_HI)
	b.add_theme_color_override("font_disabled_color", FAINT)
	b.add_theme_stylebox_override("normal", _panel(Color(0, 0, 0, 0), LINE, 1, 14, 8, 14, 8))
	b.add_theme_stylebox_override("hover", _panel(Color(0.76, 0.63, 0.36, 0.05), GOLD_DIM, 1, 14, 8, 14, 8))
	b.add_theme_stylebox_override("pressed", _panel(Color(0.76, 0.63, 0.36, 0.08), GOLD, 1, 14, 8, 14, 8))
	b.add_theme_stylebox_override("disabled", _panel(Color(0, 0, 0, 0), LINE_SOFT, 1, 14, 8, 14, 8))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b

func _build_hunt() -> void:
	hunt_view = Control.new()
	hunt_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.add_child(hunt_view)

	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 118)
	m.add_theme_constant_override("margin_top", 34)
	m.add_theme_constant_override("margin_right", 118)
	m.add_theme_constant_override("margin_bottom", 150)
	hunt_view.add_child(m)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	m.add_child(col)

	var top := HBoxContainer.new()
	top.custom_minimum_size = Vector2(0, 26)
	col.add_child(top)
	var back := _make_button("← 返回城堡", 10)
	back.flat = true
	back.pressed.connect(_on_back_castle)
	top.add_child(back)
	top.add_child(_spacer())

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(h)

	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _panel(PANEL2, LINE, 1, 22, 18, 22, 18))
	h.add_child(panel)

	var pc := VBoxContainer.new()
	pc.add_theme_constant_override("separation", 12)
	panel.add_child(pc)

	var head := HBoxContainer.new()
	pc.add_child(head)
	head.add_child(_label("◆　猎 场", 13, Color("#c9b791")))
	head.add_child(_spacer())
	hunt_level = _label("LV.1 / 10", 10, GOLD_DIM)
	head.add_child(hunt_level)

	hunt_rate = _label("+0.12 / 秒", 32, GOLD_HI)
	pc.add_child(hunt_rate)
	var sub_row := HBoxContainer.new()
	pc.add_child(sub_row)
	sub_row.add_child(_label("当前食物产出", 10, DIM))
	sub_row.add_child(_spacer())
	hunt_formula = _label("基础 0.12 × LV.1", 9, FAINT)
	sub_row.add_child(hunt_formula)

	var pips := HBoxContainer.new()
	pips.add_theme_constant_override("separation", 4)
	pc.add_child(pips)
	for i in 10:
		var pip := ColorRect.new()
		pip.color = LINE
		pip.custom_minimum_size = Vector2(0, 6)
		pip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pips.add_child(pip)
		hunt_pips.append(pip)

	pc.add_child(_hline(LINE_SOFT))

	var next_row := HBoxContainer.new()
	pc.add_child(next_row)
	next_row.add_child(_label("下一级产出", 10, TEXT_DIM))
	next_row.add_child(_spacer())
	hunt_next = _label("+0.24 / 秒", 10, MOSS)
	next_row.add_child(hunt_next)

	var cost_row := HBoxContainer.new()
	pc.add_child(cost_row)
	cost_row.add_child(_label("扩建消耗", 10, TEXT_DIM))
	cost_row.add_child(_spacer())
	hunt_cost = _label("30 食物", 10, GOLD)
	cost_row.add_child(hunt_cost)

	hunt_upgrade = _make_button("扩 建", 12)
	hunt_upgrade.custom_minimum_size = Vector2(190, 40)
	hunt_upgrade.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	hunt_upgrade.pressed.connect(_on_upgrade_hunt)
	pc.add_child(hunt_upgrade)

	var desc := _label("林子里的鹿越来越少。扩建猎场，能多养几个人；存粮花在这里，训练就慢一点。", 9, Color("#7c7364"))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pc.add_child(desc)

	var table_scroll := ScrollContainer.new()
	table_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	table_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pc.add_child(table_scroll)
	var table_box := VBoxContainer.new()
	table_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	table_box.add_theme_constant_override("separation", 4)
	table_scroll.add_child(table_box)

	var table_head := HBoxContainer.new()
	table_head.add_theme_constant_override("separation", 8)
	table_box.add_child(table_head)
	var th_lv := _label("等 级", 9, GOLD_DIM)
	th_lv.custom_minimum_size = Vector2(46, 0)
	table_head.add_child(th_lv)
	var th_rate := _label("产 出", 9, GOLD_DIM)
	th_rate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	table_head.add_child(th_rate)
	var th_cost := _label("扩建消耗", 9, GOLD_DIM)
	th_cost.custom_minimum_size = Vector2(70, 0)
	th_cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	table_head.add_child(th_cost)

	for i in range(1, 11):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		table_box.add_child(row)
		var lv_l := _label("LV.%d" % i, 10, TEXT_DIM)
		lv_l.custom_minimum_size = Vector2(46, 0)
		row.add_child(lv_l)
		var rate_l := _label("+%.2f / 秒" % (game.base_produce * i), 10, TEXT_DIM)
		rate_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(rate_l)
		var cost_l := _label("", 10, TEXT_DIM)
		cost_l.custom_minimum_size = Vector2(70, 0)
		cost_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(cost_l)
		hunt_table.append({"lv": i, "lv_l": lv_l, "rate": rate_l, "cost": cost_l})

	var rail := VBoxContainer.new()
	rail.custom_minimum_size = Vector2(270, 0)
	rail.add_theme_constant_override("separation", 14)
	h.add_child(rail)
	rail.add_child(_build_hunt_stats())
	rail.add_child(_build_hunt_preview())
	rail.add_child(_build_hunt_note())

	var hint_row := HBoxContainer.new()
	hint_row.custom_minimum_size = Vector2(0, 22)
	col.add_child(hint_row)
	hunt_hint = _hint_label()
	hint_row.add_child(hunt_hint)

func _build_hunt_stats() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel(PANEL_SOLID, LINE, 1, 16, 12, 16, 14))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 7)
	panel.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　收 支", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)

	var made := {}
	for d in [["食物存量", "food"], ["猎场产出", "prod"], ["修习消耗", "drain"], ["净额", "net"]]:
		var line := HBoxContainer.new()
		col.add_child(line)
		line.add_child(_label(str(d[0]), 10, TEXT_DIM))
		line.add_child(_spacer())
		var v := _label("", 10, Color("#c2b294"))
		line.add_child(v)
		made[d[1]] = v
	hunt_food = made["food"]
	hunt_prod = made["prod"]
	hunt_drain = made["drain"]
	hunt_net = made["net"]
	return panel

func _build_hunt_preview() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel(PANEL_SOLID, LINE, 1, 16, 12, 16, 14))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 7)
	panel.add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　产 出 预 览", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)
	for d in [["当前", "hunt_pv_now"], ["下一级", "hunt_pv_next"], ["满级", "hunt_pv_max"]]:
		var line := HBoxContainer.new()
		col.add_child(line)
		line.add_child(_label(str(d[0]), 10, TEXT_DIM))
		line.add_child(_spacer())
		var v := _label("", 10, Color("#c2b294"))
		line.add_child(v)
		preview_labels[str(d[1])] = v
	return panel

func _build_hunt_log() -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _panel(PANEL_SOLID, LINE, 1, 16, 12, 16, 14))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　近 期 记 事", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)
	for i in 3:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 7)
		col.add_child(line)
		var d := _label("", 8, Color("#4f493f"))
		d.custom_minimum_size = Vector2(24, 0)
		line.add_child(d)
		var t := _label("", 9, Color("#9a9182"))
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(t)
		hunt_log_rows.append({"day": d, "text": t})
	return panel

func _build_hunt_note() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel(PANEL_SOLID, LINE, 1, 16, 12, 16, 14))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 7)
	panel.add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　猎 场 手 记", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)
	var tip := _label("断粮时训练会停，猎场照常出食。\n扩建是拿存粮换长期产出。", 9, Color("#7c7364"))
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(tip)
	return panel

func _refresh_hunt(net: float) -> void:
	var lv := game.hunt_level()
	var maxlv := game.hunt_max_level()
	var maxed := lv >= maxlv
	hunt_level.text = "LV.%d / %d" % [lv, maxlv]
	hunt_rate.text = "+%.2f / 秒" % game.produce
	hunt_formula.text = "基础 %.2f × LV.%d" % [game.base_produce, lv]
	hunt_next.text = "已 满" if maxed else "+%.2f / 秒" % game.hunt_next_rate()
	hunt_next.add_theme_color_override("font_color", FAINT if maxed else MOSS)
	var cost := game.hunt_cost()
	if maxed:
		hunt_cost.text = "—"
		hunt_cost.add_theme_color_override("font_color", FAINT)
	else:
		hunt_cost.text = "%s 食物" % _num(cost)
		hunt_cost.add_theme_color_override("font_color", GOLD if game.food >= cost else BLOOD)
	var can := game.can_upgrade_hunt()
	hunt_upgrade.disabled = not can
	if maxed:
		hunt_upgrade.text = "已 满"
	elif can:
		hunt_upgrade.text = "扩 建"
	else:
		hunt_upgrade.text = "存 粮 不 足"
	for i in hunt_pips.size():
		hunt_pips[i].color = GOLD if i < lv else LINE
	for row in hunt_table:
		var n := int(row["lv"])
		var col := TEXT_DIM
		if n == lv:
			col = GOLD_HI
		elif n == lv + 1:
			col = Color("#b09a6f")
		row["lv_l"].add_theme_color_override("font_color", col)
		row["rate"].add_theme_color_override("font_color", col)
		row["cost"].add_theme_color_override("font_color", col)
		row["cost"].text = "—" if n == 1 else _num(ceilf(30.0 * pow(1.55, n - 2)))
	preview_labels["hunt_pv_now"].text = "LV.%d  +%.2f" % [lv, game.produce]
	preview_labels["hunt_pv_next"].text = "已满" if maxed else "LV.%d  +%.2f" % [lv + 1, game.hunt_next_rate()]
	preview_labels["hunt_pv_max"].text = "LV.%d  +%.2f" % [maxlv, game.base_produce * maxlv]
	for i in hunt_log_rows.size():
		var row: Dictionary = hunt_log_rows[i]
		if i < game.log_entries.size():
			var e: Dictionary = game.log_entries[i]
			row["day"].text = "%d日" % int(e["day"])
			row["text"].text = str(e["text"])
		else:
			row["day"].text = ""
			row["text"].text = ""
	hunt_food.text = _num(game.food)
	hunt_prod.text = "+%.2f / 秒" % game.produce
	hunt_drain.text = "-%.2f / 秒" % game.total_drain()
	hunt_net.text = "%+.2f / 秒" % net
	hunt_net.add_theme_color_override("font_color", MOSS if net >= 0.0 else BLOOD)

func _on_upgrade_hunt() -> void:
	if game.upgrade_hunt():
		_notice("猎场扩到 LV.%d，食物 +%.2f / 秒。" % [game.hunt_level(), game.produce])
	else:
		_notice("存粮不够，先去练一会儿。" if game.hunt_level() < game.hunt_max_level() else "猎场已经扩到头了。")

func _on_back_castle() -> void:
	_show_view("castle")

func _vspacer() -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

func _build_expedition() -> void:
	expedition_view = Control.new()
	expedition_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.add_child(expedition_view)

	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 118)
	m.add_theme_constant_override("margin_top", 34)
	m.add_theme_constant_override("margin_right", 118)
	m.add_theme_constant_override("margin_bottom", 150)
	expedition_view.add_child(m)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	m.add_child(col)

	var top := HBoxContainer.new()
	top.custom_minimum_size = Vector2(0, 26)
	col.add_child(top)
	var back := _make_button("← 返回城堡", 10)
	back.flat = true
	back.pressed.connect(_on_exp_back)
	top.add_child(back)
	top.add_child(_spacer())
	var title := _label("出 征 · 黑 水 沼 地", 12, Color("#c9b791"))
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(title)
	top.add_child(_spacer())
	exp_food = _label("", 11, Color("#cbbd9f"))
	exp_food.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(exp_food)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(h)

	var map_panel := PanelContainer.new()
	map_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_panel.add_theme_stylebox_override("panel", _panel(PANEL2, LINE, 1, 18, 14, 18, 14))
	h.add_child(map_panel)

	var mcol := VBoxContainer.new()
	mcol.add_theme_constant_override("separation", 8)
	map_panel.add_child(mcol)

	var mhead := HBoxContainer.new()
	mhead.add_theme_constant_override("separation", 8)
	mcol.add_child(mhead)
	mhead.add_child(_label("◆　黑 水 沼 地", 12, Color("#c9b791")))
	mhead.add_child(_spacer())
	mhead.add_child(_label("第 一 章 · 狼 群", 9, GOLD_DIM))

	exp_progress = _label("", 9, FAINT)
	mcol.add_child(exp_progress)

	exp_map = ExpeditionMap.new()
	exp_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	exp_map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	exp_map.custom_minimum_size = Vector2(0, 420)
	exp_map.setup(game.expedition_nodes())
	mcol.add_child(exp_map)

	var side := PanelContainer.new()
	side.custom_minimum_size = Vector2(380, 0)
	side.add_theme_stylebox_override("panel", _panel(Color("#1b1713"), Color("#4a3d2b"), 1, 18, 16, 18, 16))
	h.add_child(side)

	var side_col := VBoxContainer.new()
	side_col.add_theme_constant_override("separation", 8)
	side.add_child(side_col)

	exp_card = VBoxContainer.new()
	exp_card.add_theme_constant_override("separation", 10)
	exp_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_col.add_child(exp_card)

	side_col.add_child(_hline(Color("#3b3122")))
	side_col.add_child(_label("队 伍　你 · 佛雷德", 9, TEXT_DIM))
	side_col.add_child(_label("随 行　小白 · 小灰 · 小胖", 9, TEXT_DIM))
	exp_supply = _label("补 给　食物 0", 9, TEXT_DIM)
	side_col.add_child(exp_supply)

	var hint_row := HBoxContainer.new()
	hint_row.custom_minimum_size = Vector2(0, 22)
	col.add_child(hint_row)
	exp_hint = _hint_label()
	hint_row.add_child(exp_hint)

func _refresh_expedition(net: float) -> void:
	exp_map.set_state(game.expedition_node, game.expedition_active)
	exp_food.text = "食物 %s" % _num(game.food)
	exp_supply.text = "补 给　食物 %s" % _num(game.food)
	var total := game.expedition_nodes().size()
	var seen := (game.expedition_node + 1) if game.expedition_active else 1
	exp_progress.text = "已探明 %d / %d · 每程 -%d 食物" % [mini(seen, total), total, int(game.expedition_step_cost())]

	var stamp := "%s|%d|%s|%s|%s" % [game.expedition_active, game.expedition_node, game.expedition_resolved, game.expedition_result, game.expedition_last_result]
	if stamp != exp_stamp:
		exp_stamp = stamp
		_rebuild_exp_card()

	for i in exp_choice_buttons.size():
		exp_choice_buttons[i].disabled = not game.expedition_choice_affordable(exp_choice_data[i])
	if exp_advance != null and exp_advance_cost:
		exp_advance.disabled = game.food < game.expedition_step_cost()
	if exp_start != null:
		exp_start.disabled = game.food < game.expedition_step_cost()

func _clear_exp_card() -> void:
	for c in exp_card.get_children():
		exp_card.remove_child(c)
		c.queue_free()
	exp_choice_buttons.clear()
	exp_choice_data.clear()
	exp_advance = null
	exp_advance_cost = false
	exp_start = null

func _rebuild_exp_card() -> void:
	_clear_exp_card()

	if game.expedition_active:
		var node := game.expedition_node_data()
		var ev: Dictionary = node.get("event", {})
		var title := str(ev.get("title", "路 上"))
		exp_card.add_child(_label(title, 15, Color("#dcc9a4")))
		exp_card.add_child(_label("第 %d 程 / 共 %d 程" % [game.expedition_node, game.expedition_nodes().size() - 1], 9, FAINT))
		exp_card.add_child(_hline(Color("#4a3d2b")))

		if not game.expedition_resolved:
			for line in ev.get("lines", []):
				var l := _label(str(line), 11, Color("#a99c85"))
				l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				exp_card.add_child(l)
			exp_card.add_child(_hline(Color("#3b3122")))
			var choices: Array = ev.get("choices", [])
			for i in choices.size():
				var ch: Dictionary = choices[i]
				var b := _make_button("%s　%s" % [str(ch.get("text", "")), str(ch.get("hint", ""))], 10)
				b.alignment = HORIZONTAL_ALIGNMENT_LEFT
				b.custom_minimum_size = Vector2(0, 36)
				b.pressed.connect(_on_exp_choice.bind(i))
				exp_card.add_child(b)
				exp_choice_buttons.append(b)
				exp_choice_data.append(ch)
		else:
			var res := _label(game.expedition_result, 11, Color("#d8c19a"))
			res.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			res.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			exp_card.add_child(res)
			exp_card.add_child(_vspacer())
			if game.expedition_at_end():
				exp_advance = _make_button("回 师", 12)
				exp_advance.pressed.connect(_on_exp_finish)
			else:
				exp_advance = _make_button("继续深入 · -%d 食物" % int(game.expedition_step_cost()), 12)
				exp_advance_cost = true
				exp_advance.pressed.connect(_on_exp_advance)
			exp_card.add_child(exp_advance)
			var retreat := _make_button("撤 退", 10)
			retreat.pressed.connect(_on_exp_retreat)
			exp_card.add_child(retreat)
	else:
		var heading := "归 来" if game.expedition_last_result != "" else "出 征"
		exp_card.add_child(_label(heading, 15, Color("#dcc9a4")))
		exp_card.add_child(_hline(Color("#4a3d2b")))
		var lines: Array[String] = []
		if game.expedition_last_result != "":
			lines.append(game.expedition_last_result)
		else:
			lines.append("城门外的雪还没化。佛雷德在等你的命令。")
			lines.append("狼群下了山，谷里的民兵挡不住。")
			lines.append("沿着后山走，能找到狼王的巢。")
		for line in lines:
			var l := _label(line, 11, Color("#a99c85"))
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			exp_card.add_child(l)
		if game.expedition_last_result == "":
			exp_card.add_child(_hline(Color("#3b3122")))
			exp_card.add_child(_label("任 务", 9, GOLD_DIM))
			for task in ["找到狼王的巢", "取回梅隆家的遗物", "把佛雷德活着带回来"]:
				exp_card.add_child(_label("· " + task, 10, TEXT_DIM))
		exp_card.add_child(_vspacer())
		exp_start = _make_button("出 发 · -%d 食物" % int(game.expedition_step_cost()), 12)
		exp_start.pressed.connect(_on_exp_start)
		exp_card.add_child(exp_start)
		var back := _make_button("返回城堡", 10)
		back.pressed.connect(_on_exp_back)
		exp_card.add_child(back)

func _on_exp_start() -> void:
	game.start_expedition()
	exp_stamp = ""

func _on_exp_choice(index: int) -> void:
	game.expedition_choose(index)
	exp_stamp = ""

func _on_exp_advance() -> void:
	game.expedition_advance()
	exp_stamp = ""

func _on_exp_retreat() -> void:
	game.retreat_expedition()
	exp_stamp = ""

func _on_exp_finish() -> void:
	game.finish_expedition()
	exp_stamp = ""

func _on_exp_back() -> void:
	_show_view("castle")

func _build_skill_row(s: Dictionary) -> Control:
	var id := str(s["id"])
	var row := Control.new()
	row.custom_minimum_size = Vector2(0, 70)
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	row.gui_input.connect(_on_row_input.bind(id))
	row.mouse_entered.connect(_on_row_hover.bind(id, true))
	row.mouse_exited.connect(_on_row_hover.bind(id, false))

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0, 0, 0, 0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(bg)

	var sep := ColorRect.new()
	sep.color = LINE_SOFT
	sep.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	sep.offset_left = 18
	sep.offset_right = -18
	sep.offset_top = -1
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(sep)

	var bar := ColorRect.new()
	bar.position = Vector2(0, 8)
	bar.size = Vector2(2, 54)
	bar.color = GOLD
	bar.visible = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(bar)

	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 18)
	m.add_theme_constant_override("margin_right", 18)
	row.add_child(m)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	m.add_child(h)

	var seal := PanelContainer.new()
	seal.custom_minimum_size = Vector2(32, 32)
	seal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	seal.add_theme_stylebox_override("panel", _panel(Color(0, 0, 0, 0), LINE, 1, 0, 0, 0, 0))
	var seal_label := _label("一", 15, Color("#a08b62"))
	seal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	seal_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	seal.add_child(seal_label)
	h.add_child(seal)

	var art_key := "breath" if id == "breathing" else id
	if ART_ICONS.has(art_key):
		h.add_child(_art_icon(art_key, 24))

	var names := VBoxContainer.new()
	names.custom_minimum_size = Vector2(112, 0)
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	names.add_theme_constant_override("separation", 4)
	h.add_child(names)
	var nm := _label(str(s["name"]), 13, Color("#c8b998"))
	names.add_child(nm)
	var en := _label(str(s["id"]).to_upper(), 9, FAINT)
	names.add_child(en)

	var track := VBoxContainer.new()
	track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	track.alignment = BoxContainer.ALIGNMENT_CENTER
	track.add_theme_constant_override("separation", 7)
	h.add_child(track)

	var bar_pb := ProgressBar.new()
	bar_pb.show_percentage = false
	bar_pb.custom_minimum_size = Vector2(0, 3)
	bar_pb.add_theme_stylebox_override("background", _panel(Color("#211c24")))
	bar_pb.add_theme_stylebox_override("fill", _panel(GOLD))
	track.add_child(bar_pb)

	var nums := HBoxContainer.new()
	track.add_child(nums)
	var left := _label("0", 10, Color("#7d7364"))
	nums.add_child(left)
	nums.add_child(_spacer())
	var right := _label("10,000", 10, Color("#7d7364"))
	nums.add_child(right)

	var rate := VBoxContainer.new()
	rate.custom_minimum_size = Vector2(66, 0)
	rate.alignment = BoxContainer.ALIGNMENT_CENTER
	rate.add_theme_constant_override("separation", 3)
	h.add_child(rate)
	var rate_l := _label("+0.0", 11, MOSS)
	rate_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rate.add_child(rate_l)
	var rate_s := _label("每秒", 8, FAINT)
	rate_s.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rate.add_child(rate_s)

	var action := Button.new()
	action.text = "修 习"
	action.custom_minimum_size = Vector2(54, 26)
	action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	action.focus_mode = Control.FOCUS_NONE
	action.add_theme_font_size_override("font_size", 10)
	action.add_theme_color_override("font_color", Color("#c6b795"))
	action.add_theme_color_override("font_hover_color", GOLD_HI)
	action.add_theme_color_override("font_pressed_color", GOLD_HI)
	action.add_theme_color_override("font_disabled_color", FAINT)
	action.add_theme_stylebox_override("normal", _panel(Color(0, 0, 0, 0), LINE, 1, 0, 0, 0, 0))
	action.add_theme_stylebox_override("hover", _panel(Color(0.76, 0.63, 0.36, 0.06), GOLD_DIM, 1, 0, 0, 0, 0))
	action.add_theme_stylebox_override("pressed", _panel(Color(0.76, 0.63, 0.36, 0.10), GOLD, 1, 0, 0, 0, 0))
	action.add_theme_stylebox_override("disabled", _panel(Color(0, 0, 0, 0), LINE_SOFT, 1, 0, 0, 0, 0))
	action.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	action.tooltip_text = "停练：不再涨熟练度，也不再吃粮"
	action.pressed.connect(_on_pause_toggle.bind(id))
	h.add_child(action)

	rows[id] = {
		"row": row, "bg": bg, "bar": bar, "seal": seal_label, "name": nm,
		"bar_pb": bar_pb, "left": left, "right": right, "rate": rate_l,
		"rate_s": rate_s, "action": action, "hover": false,
	}
	return row

func _build_breath_panel() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel(PANEL_SOLID, LINE, 1, 16, 12, 16, 14))

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　呼 吸 法", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)

	breath_name = _label("黑 蛇", 16, Color("#8f8471"))
	col.add_child(breath_name)

	breath_tag = _label("未 解 锁", 9, Color("#6b5a3e"))
	col.add_child(breath_tag)

	var desc := _label("五艺圆满者，方可听闻血脉深处的嘶鸣。此后每一次呼吸，都在把凡人的躯壳往更深处拧。", 9, Color("#7c7364"))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(desc)

	col.add_child(_hline(LINE_SOFT))

	var req_box := VBoxContainer.new()
	req_box.add_theme_constant_override("separation", 6)
	col.add_child(req_box)
	for id in ["archery", "sword", "riding", "brawl", "dance"]:
		var s := game.find(id)
		var line := HBoxContainer.new()
		req_box.add_child(line)
		line.add_child(_label(str(s["name"]), 10, TEXT_DIM))
		line.add_child(_spacer())
		var v := _label("0 / 10,000", 9, FAINT)
		line.add_child(v)
		breath_reqs[id] = v
	return panel

func _build_stats_panel() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel(PANEL_SOLID, LINE, 1, 16, 12, 16, 14))

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	head.add_child(_label("◆　收 支", 11, Color("#c9b791")))
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size = Vector2(0, 1)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rule)

	var defs := [["食物存量", "stat_food"], ["猎场产出", "stat_produce"], ["修习消耗", "stat_drain"], ["净额", "stat_net"]]
	var made := {}
	for d in defs:
		var line := HBoxContainer.new()
		col.add_child(line)
		line.add_child(_label(str(d[0]), 10, TEXT_DIM))
		line.add_child(_spacer())
		var v := _label("", 10, Color("#c2b294"))
		line.add_child(v)
		made[d[1]] = v
	stat_food = made["stat_food"]
	stat_produce = made["stat_produce"]
	stat_drain = made["stat_drain"]
	stat_net = made["stat_net"]

	return panel

# ---------------------------------------------------------------- 刷新

func _process(delta: float) -> void:
	frames += 1
	game.tick(delta)

	for id in flash.keys():
		flash[id] -= delta
		if flash[id] <= 0.0:
			flash.erase(id)
	if notice_time > 0.0:
		notice_time -= delta

	_refresh()

	save_timer += delta
	if save_timer > 10.0:
		save_timer = 0.0
		game.save_game()

	if click_at.x >= 0.0 and frames == 12:
		_inject_click(click_at)
		await get_tree().process_frame
		print("CLICK 结果：view=%s focus=%s 剑术=%.1f 食物=%.1f 猎场=LV.%d 产出=%.2f" % [view, game.focus, game.find("sword")["progress"], game.food, game.hunt_level(), game.produce])
		get_tree().quit()

	if shot_path != "" and frames >= 60:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shot_path)
		get_tree().quit()

func _refresh() -> void:
	var net := game.produce - game.total_drain()
	food_label.text = _num(game.food)
	food_label.add_theme_color_override("font_color", BLOOD if game.starved else Color("#cbbd9f"))
	food_delta.text = "%+.2f" % net
	food_delta.add_theme_color_override("font_color", MOSS if net >= 0.0 else BLOOD)
	silver_label.text = _num(game.silver)
	wood_label.text = _num(game.wood)
	ore_label.text = _num(game.ore)
	day_label.text = "第 %d 日 · 薄雾" % game.day
	_refresh_bar()

	match view:
		"castle":
			_refresh_castle(net)
		"training":
			_refresh_training(net)
		"hunt":
			_refresh_hunt(net)
		"expedition":
			_refresh_expedition(net)

func _refresh_castle(net: float) -> void:
	var arts := 0
	for id in ["archery", "sword", "riding", "brawl", "dance"]:
		var s := game.find(id)
		if not s.is_empty() and game.maxed(s):
			arts += 1

	goal_count.text = "%d / 5" % arts
	goal_bar.value = arts * 20.0
	if arts >= 5:
		goal_tip.text = "五艺圆满。黑蛇呼吸法已解锁。"
	else:
		var left: Array[String] = []
		for id in ["archery", "sword", "riding", "brawl", "dance"]:
			var s := game.find(id)
			if not game.maxed(s):
				left.append(str(s["name"]))
		goal_tip.text = "尚缺：" + "、".join(left) + "。"

	_refresh_log()
	_refresh_hints()

## 底部石板的第二行小字：等级、产出、状态。
func _refresh_bar() -> void:
	if bar_nodes.is_empty():
		return
	var arts := 0
	for id in ["archery", "sword", "riding", "brawl", "dance"]:
		var s := game.find(id)
		if not s.is_empty() and game.maxed(s):
			arts += 1
	bar_nodes["castle"]["sub"].text = "第 %d 日" % game.day
	bar_nodes["training"]["sub"].text = "五艺 %d/5" % arts
	bar_nodes["hunt"]["sub"].text = "LV.%d · +%.2f/秒" % [game.hunt_level(), game.produce]
	bar_nodes["altar"]["sub"].text = "未 开 放"
	bar_nodes["expedition"]["sub"].text = "行 军 中" if game.expedition_active else "可 出 征"

func _refresh_bar_style() -> void:
	for id in bar_nodes.keys():
		var n: Dictionary = bar_nodes[id]
		var on: bool = str(id) == view
		var locked := bool(n["locked"])
		n["label"].add_theme_color_override("font_color", GOLD_HI if on else (FAINT if locked else Color("#cbb992")))
		var ic: Control = n["icon"]
		if ic is TextureRect:
			ic.modulate = Color(1.0, 0.95, 0.80) if on else (Color(1, 1, 1, 0.45) if locked else Color(1, 1, 1, 0.9))
		else:
			ic.color = GOLD_HI if on else (FAINT if locked else DIM)
			ic.queue_redraw()
		var panel: Panel = n["panel"]
		panel.add_theme_stylebox_override("panel", _bar_style(on, bool(n["hover"]), locked))

func _refresh_log() -> void:
	if log_box == null:
		return
	if log_day != null:
		log_day.text = "%d 日" % game.day
	var stamp := "%d|%s" % [game.log_entries.size(), str(game.log_entries[0]["text"]) if game.log_entries.size() > 0 else ""]
	if stamp == log_stamp:
		return
	log_stamp = stamp
	for child in log_box.get_children():
		child.queue_free()
	var shown := 0
	for entry in game.log_entries:
		if shown >= 4:
			break
		shown += 1
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		var day := _label("%d日" % int(entry["day"]), 9, Color("#6d6558"))
		day.custom_minimum_size = Vector2(26, 0)
		line.add_child(day)
		var text := _label(str(entry["text"]), 10, Color("#b0a794"))
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(text)
		log_box.add_child(line)

func _refresh_training(net: float) -> void:
	for s in game.skills:
		var id := str(s["id"])
		var r: Dictionary = rows.get(id, {})
		if r.is_empty():
			continue
		var row: Control = r["row"]
		var unlocked := bool(s["unlocked"])
		if not unlocked:
			r["bg"].color = Color(0, 0, 0, 0)
			r["bar"].visible = false
			r["seal"].text = "—"
			r["seal"].add_theme_color_override("font_color", Color("#4b453c"))
			r["name"].add_theme_color_override("font_color", Color("#5d564b"))
			r["bar_pb"].value = 0.0
			r["left"].text = "—"
			r["right"].text = "五艺圆满后解锁"
			r["right"].add_theme_color_override("font_color", Color("#4b453c"))
			r["rate"].text = "—"
			r["rate"].text = "—"
			r["rate_s"].text = ""
			r["action"].text = "—"
			r["action"].disabled = true
			r["action"].visible = false
			r["action"].add_theme_color_override("font_color", Color("#4b453c"))
			continue
		var focused := id == game.focus
		var paused := bool(s["paused"])
		var lit := flash.has(id)
		var hovered := bool(r["hover"])
		var bg: ColorRect = r["bg"]
		if lit:
			bg.color = Color(0.76, 0.63, 0.36, 0.10)
		elif focused and not paused:
			bg.color = Color(0.76, 0.63, 0.36, 0.05)
		elif hovered:
			bg.color = Color(1, 1, 1, 0.02)
		elif paused:
			bg.color = Color(0, 0, 0, 0.30)
		else:
			bg.color = Color(0, 0, 0, 0)
		r["bar"].visible = focused and not paused
		var tier_no := int(s["tier"]) if game.maxed(s) else int(s["tier"]) + 1
		r["seal"].text = _cn(tier_no)
		r["seal"].add_theme_color_override("font_color", GOLD_HI if focused and not paused else Color("#a08b62"))
		var name_col := Color("#e2cfa9") if focused and not paused else Color("#c8b998")
		if paused:
			name_col = Color("#8d8475")
		r["name"].add_theme_color_override("font_color", name_col)

		if game.maxed(s):
			r["bar_pb"].value = 100.0
			r["left"].text = "—"
			r["right"].text = "—"
			r["rate"].text = "圆 满"
			r["rate_s"].text = "已 满"
			r["action"].visible = false
		elif paused:
			var cap_p := game.cap(s)
			r["bar_pb"].value = (float(s["progress"]) / cap_p) * 100.0 if cap_p > 0.0 else 0.0
			r["left"].text = _num(s["progress"])
			r["right"].text = _num(cap_p)
			r["rate"].text = "—"
			r["rate_s"].text = "已停"
			r["action"].text = "继 续"
			r["action"].visible = true
			r["action"].disabled = false
			r["action"].add_theme_color_override("font_color", GOLD)
		else:
			var cap := game.cap(s)
			r["bar_pb"].value = (float(s["progress"]) / cap) * 100.0 if cap > 0.0 else 0.0
			r["left"].text = _num(s["progress"])
			r["right"].text = _num(cap)
			r["rate"].text = "+%.1f" % game.speed(s)
			r["rate_s"].text = "每秒"
			r["action"].text = "停 练"
			r["action"].visible = true
			r["action"].disabled = false
			r["action"].add_theme_color_override("font_color", Color("#8d8475"))

	var effects: Array[String] = []
	for s in game.skills:
		if game.maxed(s) and str(s.get("effect", "")) != "":
			effects.append("%s（%s）" % [s["name"], s["effect"]])
	if effects.is_empty():
		effect_label.text = "尚无。推满一艺，会有东西醒来。"
		effect_label.add_theme_color_override("font_color", FAINT)
	else:
		effect_label.text = "、".join(effects)
		effect_label.add_theme_color_override("font_color", Color("#c2b294"))

	var b := game.find("breathing")
	if not b.is_empty():
		var unlocked := bool(b["unlocked"])
		breath_tag.text = "第 %d 阶" % (int(b["tier"]) + 1) if unlocked else "未 解 锁"
		breath_tag.add_theme_color_override("font_color", GOLD if unlocked else Color("#6b5a3e"))
		breath_name.add_theme_color_override("font_color", Color("#d8c19a") if unlocked else Color("#8f8471"))
		for id in breath_reqs.keys():
			var s := game.find(str(id))
			var label: Label = breath_reqs[id]
			if game.maxed(s):
				label.text = "圆满"
				label.add_theme_color_override("font_color", GOLD)
			else:
				label.text = "%s / %s" % [_num(s["progress"]), _num(game.cap(s))]
				label.add_theme_color_override("font_color", FAINT)

	stat_food.text = _num(game.food)
	stat_produce.text = "+%.2f / 秒" % game.produce
	stat_drain.text = "-%.2f / 秒" % game.total_drain()
	stat_drain.add_theme_color_override("font_color", BLOOD if game.total_drain() > 0.0 else Color("#c2b294"))
	stat_net.text = "%+.2f / 秒" % net
	stat_net.add_theme_color_override("font_color", MOSS if net >= 0.0 else BLOOD)

	_refresh_hints()

func _refresh_hints() -> void:
	var net := game.produce - game.total_drain()
	var text := ""
	if notice_time > 0.0:
		text = notice_text
	if view == "castle":
		castle_hint.text = text if text != "" else "点击房间进入"
		castle_hint.add_theme_color_override("font_color", GOLD_HI if text != "" else Color("#9a9182"))
		var right: Label = castle_hint.get_parent().get_meta("right")
		right.text = "食物 %s · 净额 %+.2f / 秒" % [_num(game.food), net]
	elif view == "training":
		training_hint.text = text if text != "" else "点技能行 = 专注并 +1 · 右侧可停练，停练不吃粮"
		training_hint.add_theme_color_override("font_color", GOLD_HI if text != "" else Color("#9a9182"))
		if training_foot_left != null:
			training_foot_left.text = "净额 %+.2f / 秒 · 断粮则修习几近停滞" % (-game.total_drain() + game.produce)
	elif view == "hunt":
		hunt_hint.text = text if text != "" else "扩建消耗存粮，产出立刻生效 · 上限 LV.10"
		hunt_hint.add_theme_color_override("font_color", GOLD_HI if text != "" else Color("#9a9182"))
	else:
		exp_hint.text = text if text != "" else "每程消耗 20 食物 · 事件处理完才能继续"
		exp_hint.add_theme_color_override("font_color", GOLD_HI if text != "" else Color("#9a9182"))

func _show_view(name: String) -> void:
	view = name
	castle_view.visible = name == "castle"
	training_view.visible = name == "training"
	hunt_view.visible = name == "hunt"
	expedition_view.visible = name == "expedition"
	if VIEW_BG.has(name):
		bg_layer.texture = load(str(VIEW_BG[name]))
	_refresh_bar_style()

# ---------------------------------------------------------------- 交互

func _on_bar_input(event: InputEvent, id: String) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	match id:
		"altar":
			_notice("祭坛落满灰。秘药还没影。")
		_:
			_show_view(id)
	get_viewport().set_input_as_handled()

func _on_bar_hover(id: String, entered: bool) -> void:
	var n: Dictionary = bar_nodes.get(id, {})
	if not n.is_empty():
		n["hover"] = entered

func _on_row_input(event: InputEvent, id: String) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var s := game.find(id)
		if s.is_empty() or not s["unlocked"]:
			return
		game.focus = id
		game.train(id)
		flash[id] = 0.12
		get_viewport().set_input_as_handled()

func _on_pause_toggle(id: String) -> void:
	var s := game.find(id)
	if s.is_empty() or not s["unlocked"] or game.maxed(s):
		return
	game.set_paused(id, not bool(s["paused"]))
	_notice("「%s」%s。" % [s["name"], "停练，不再吃粮" if s["paused"] else "重新开始修习"])

func _on_row_hover(id: String, entered: bool) -> void:
	var r: Dictionary = rows.get(id, {})
	if not r.is_empty():
		r["hover"] = entered

func _notice(text: String) -> void:
	notice_text = text
	notice_time = 3.0

func _inject_click(pos: Vector2) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = pos
	Input.parse_input_event(down)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = pos
	Input.parse_input_event(up)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		game.save_game()
