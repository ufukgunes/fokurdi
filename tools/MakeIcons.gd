extends SceneTree
## Geliştirme aracı: iOS uygulama simgesini SVG'den alfa kanalsız (RGB) PNG olarak üretir.
## App Store, alfa kanalı olan simgeyi tamamen opak olsa bile reddeder (ITMS-90717); SVG'den gelen görüntü hep RGBA'dır.
##   godot --headless --path . -s res://tools/MakeIcons.gd
## Simge çizimi değişince yeniden çalıştırın (son sanat gelince art/icon/*.svg güncellenir).

const SRC := "res://art/icon/icon_square.svg"
const DST := "res://art/icon/icon_square_ios.png"


func _init() -> void:
	var img := Image.new()
	var err := img.load_svg_from_string(FileAccess.get_file_as_string(SRC), 1.0)
	if err != OK:
		push_error("SVG okunamadı: %s" % SRC)
		quit(1)
		return
	if img.get_width() != 1024 or img.get_height() != 1024:
		push_error("Simge 1024x1024 olmalı, %dx%d geldi" % [img.get_width(), img.get_height()])
		quit(1)
		return
	img.convert(Image.FORMAT_RGB8)
	err = img.save_png(ProjectSettings.globalize_path(DST))
	print("%s -> %s (%s)" % [SRC, DST, "tamam" if err == OK else "HATA %d" % err])
	quit(0 if err == OK else 1)
