extends Control

## 16×16 点阵图标：用 "#" 画像素，代码里直接出图，不依赖美术资源。

var pattern: PackedStringArray = []
var color := Color("#9c8a63")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func setup(rows: Array, tint: Color) -> void:
	pattern = PackedStringArray(rows)
	color = tint
	queue_redraw()

func _draw() -> void:
	if pattern.is_empty():
		return
	var cell := minf(size.x, size.y) / 16.0
	if cell <= 0.0:
		return
	var px := maxf(1.0, ceilf(cell))
	for y in pattern.size():
		var line := pattern[y]
		for x in line.length():
			if line[x] == "#":
				draw_rect(Rect2(x * cell, y * cell, px, px), color)
