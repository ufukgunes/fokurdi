@tool
extends EditorScript
## İçerik doğrulayıcı (editör aracı).
## Kullanım: Godot editöründe bu dosyayı aç → Dosya > Çalıştır (Ctrl+Shift+X).
## Aynı kontroller başsız testlerde de çalışır: res://tests/TestRunner.tscn


func _run() -> void:
	var gd: Node = load("res://scripts/autoload/GameData.gd").new()
	var res := ContentValidator.validate(gd)
	print("— Fokurdi içerik doğrulama —")
	print("Öğe: %d · Tarif: %d · Sipariş: %d · Renk siparişi: %d" % [gd.items.size(), gd.recipes.size(), gd.orders.size(), gd.color_orders.size()])
	for pack in gd.pack_ids:
		var n: int = gd.discoverable_in_pack(pack).size()
		if n > 0:
			print("  %s: %d keşif" % [pack, n])
	for w in res.warnings:
		push_warning(w)
	for e in res.errors:
		push_error(e)
	if res.errors.is_empty():
		print("✔ Hata yok (%d uyarı)" % res.warnings.size())
	else:
		print("✘ %d hata, %d uyarı" % [res.errors.size(), res.warnings.size()])
	gd.free()
