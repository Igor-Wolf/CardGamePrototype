
@tool
extends Control
class_name CurvedRichText

@export var source: RichTextLabel

@export_range(-100.0, 100.0)
var curve_amount: float = 20.0:
	set(value):
		curve_amount = value
		queue_redraw()

@export var auto_resize: bool = true:
	set(value):
		auto_resize = value
		queue_redraw()

@export_range(1, 100)
var max_font_size: int = 32:
	set(value):
		max_font_size = value
		queue_redraw()

@export_range(1, 100)
var min_font_size: int = 12:
	set(value):
		min_font_size = value
		queue_redraw()

@export var letter_spacing: float = 0.0:
	set(value):
		letter_spacing = value
		queue_redraw()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if source == null:
		return

	var content: String = source.get_parsed_text()

	if content.is_empty():
		return

	var current_font: Font = source.get_theme_font("normal_font")
	var text_color: Color = source.get_theme_color("default_color")

	if current_font == null:
		return

	# Determina o tamanho da fonte
	var font_size_to_use: int = max_font_size

	if auto_resize:
		font_size_to_use = calculate_font_size(
			content,
			current_font
		)

	# Calcula largura total
	var total_width: float = get_text_width(
		content,
		current_font,
		font_size_to_use
	)

	# Centraliza horizontalmente
	var x: float = (size.x - total_width) / 2.0

	for i in range(content.length()):
		var character: String = content[i]

		var char_width: float = current_font.get_char_size(
			character.unicode_at(0),
			font_size_to_use
		).x

		var center_x: float = x + char_width / 2.0

		# Normaliza posição horizontal
		var normalized_x: float = 0.0

		if size.x > 0.0:
			normalized_x = (
				(center_x - size.x / 2.0) / (size.x / 2.0)
			)

		# Calcula curvatura
		var y: float = (
			size.y / 2.0
			- pow(normalized_x, 2.0) * curve_amount
		)

		# Desenha caractere
		draw_char(
			current_font,
			Vector2(x, y),
			character,
			font_size_to_use,
			text_color
		)

		x += char_width + letter_spacing


func get_text_width(
	content: String,
	current_font: Font,
	font_size: int
) -> float:

	var total_width: float = 0.0

	for character in content:
		total_width += current_font.get_char_size(
			character.unicode_at(0),
			font_size
		).x + letter_spacing

	if content.length() > 0:
		total_width -= letter_spacing

	return total_width


func calculate_font_size(
	content: String,
	current_font: Font
) -> int:

	var available_width: float = size.x
	var available_height: float = size.y

	for font_size in range(max_font_size, min_font_size - 1, -1):

		var text_width: float = get_text_width(
			content,
			current_font,
			font_size
		)

		# Espaço ocupado pela curvatura
		var curve_height: float = abs(curve_amount)

		var text_height: float = (
			current_font.get_height(font_size)
			+ curve_height
		)

		# Verifica se o texto cabe na caixa
		if (
			text_width <= available_width
			and text_height <= available_height
		):
			return font_size

	# Caso não caiba, utiliza o tamanho mínimo
	return min_font_size
