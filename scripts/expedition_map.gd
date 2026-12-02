extends Control

## 出征地图：5 个节点、虚线路径、当前节点高亮。纯绘制，不依赖美术。

var nodes: Array = []
var current := 0
var active := false
var font: Font

const REL := [
	Vector2(0.10, 0.72),
	Vector2(0.30, 0.54),
	Vector2(0.50, 0.62),
	Vector2(0.70, 0.38),
	Vector2(0.88, 0.30),
]

func _ready() -> void:
	font = load("res://assets/fonts/cjk.otf")
	if font == null:
		font = ThemeDB.fallback_font
	resized.connect(queue_redraw)

func setup(node_list: Array) -> void:
	nodes = node_list
	queue_redraw()

func set_state(node_index: int, is_active: bool) -> void:
	current = node_index
	active = is_active
	queue_redraw()

func _points() -> Array:
	var out: Array = []
	for i in nodes.size():
		var r: Vector2 = REL[i] if i < REL.size() else Vector2(0.5, 0.5)
		out.append(Vector2(r.x * size.x, r.y * size.y))
	return out

func _draw() -> void:
	if nodes.is_empty():
		return
	var pts := _points()
	for i in range(pts.size() - 1):
		var passed := active and i < current
		var col := Color("#6b5636") if passed else Color("#332b35")
		draw_dashed_line(pts[i], pts[i + 1], col, 1.0, 6.0)

	for i in pts.size():
		var here := i == current
		var visited := active and i < current
		var ring := Color("#3a3328")
		if here:
			ring = Color("#c2a05c")
		elif visited:
			ring = Color("#6d5a37")
		draw_circle(pts[i], 9.0, Color("#0f0d13"))
		draw_arc(pts[i], 9.0, 0.0, TAU, 32, ring, 1.0, true)
		if here:
			draw_arc(pts[i], 14.0, 0.0, TAU, 32, Color(0.76, 0.63, 0.36, 0.45), 1.0, true)
			draw_circle(pts[i], 3.0, Color("#e3c07a"))

		var nm := str(nodes[i].get("name", ""))
		var col := Color("#e0c89b") if here else (Color("#8d8475") if visited else Color("#5d564b"))
		var w := 130.0
		draw_string(font, pts[i] + Vector2(-w / 2.0, 28.0), nm, HORIZONTAL_ALIGNMENT_CENTER, w, 10, col)
		var sub := str(nodes[i].get("sub", ""))
		if sub != "":
			draw_string(font, pts[i] + Vector2(-w / 2.0, 42.0), sub, HORIZONTAL_ALIGNMENT_CENTER, w, 8, Color("#4f493f"))
