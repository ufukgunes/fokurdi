class_name MockBackend
extends StoreBackend
## Editör/debug için sahte mağaza: gerçek ödeme yok. Yayın derlemesinde asla seçilmez.

var delay := 0.6
var fail_next := ""   # testler için: bir sonraki satın alma bu nedenle başarısız olur


func backend_name() -> String:
	return "mock"


func start(ids: PackedStringArray) -> void:
	super.start(ids)
	var prices := {}
	for id in ids:
		prices[id] = "₺199,99" if id == "pack_all" else "₺49,99"
	call_deferred("emit_signal", "prices_updated", prices)
	call_deferred("emit_signal", "ready_changed", true)


func purchase(product_id: String) -> void:
	await get_tree().create_timer(delay).timeout
	if fail_next != "":
		var r := fail_next
		fail_next = ""
		purchase_failed.emit(product_id, r)
		return
	purchased.emit(product_id)


func restore() -> void:
	await get_tree().create_timer(delay).timeout
	restore_done.emit()
