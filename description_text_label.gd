
extends RichTextLabel

@export var max_font_size: int = 24
@export var min_font_size: int = 10

var updating := false


func _ready() -> void:
	fit_text()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		if is_node_ready():
			fit_text()


func fit_text() -> void:
	if updating:
		return

	updating = true

	# Aguarda a atualização do layout
	await get_tree().process_frame

	var font_size := max_font_size

	# Tenta encontrar o maior tamanho que cabe
	while font_size >= min_font_size:

		add_theme_font_size_override(
			"normal_font_size",
			font_size
		)

		# Aguarda o RichTextLabel recalcular o conteúdo
		await get_tree().process_frame

		if get_content_height() <= size.y:
			break

		font_size -= 1

	updating = false
