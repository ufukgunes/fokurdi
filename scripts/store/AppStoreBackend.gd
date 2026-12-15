class_name AppStoreBackend
extends StoreBackend
## iOS StoreKit (godot-sdk-integrations/godot-ios-plugins, inappstore eklentisi, Godot 4 / master).
## Eklenti olay kuyruğu ile çalışır: her karede bekleyen olaylar okunur.
## ⚠️ Gerçek cihazda App Store sandbox hesabıyla doğrulanmadı.

var store: Object = null


static func is_available() -> bool:
	return Engine.has_singleton("InAppStore")


func backend_name() -> String:
	return "app_store"


func start(ids: PackedStringArray) -> void:
	super.start(ids)
	store = Engine.get_singleton("InAppStore")
	if store == null:
		ready_changed.emit(false)
		return
	store.call("set_auto_finish_transaction", true)
	store.call("request_product_info", {"product_ids": Array(ids)})
	ready_changed.emit(true)


## Eklenti, cihazda uygulama içi satın alma kapalıysa (Ekran Süresi kısıtlaması — çocuk cihazlarında yaygın)
## olay göndermeden ERR_UNAVAILABLE döndürür; sessiz kalmasın diye bildirilir.
func purchase(product_id: String) -> void:
	var err = store.call("purchase", {"product_id": product_id})
	if err is int and err != OK:
		purchase_failed.emit(product_id, "restricted" if err == ERR_UNAVAILABLE else "error")


func restore() -> void:
	# Apple, tek seferlik ürünler için "Satın alımları geri yükle" butonunu zorunlu tutar.
	store.call("restore_purchases")


func _process(_delta: float) -> void:
	if store == null:
		return
	while int(store.call("get_pending_event_count")) > 0:
		_handle(store.call("pop_pending_event"))


func _handle(ev: Dictionary) -> void:
	var type := String(ev.get("type", ""))
	var result := String(ev.get("result", ""))
	match type:
		"product_info":
			if result == "ok":
				var prices := {}
				var ids: Array = ev.get("ids", [])
				var loc: Array = ev.get("localized_prices", [])
				for i in mini(ids.size(), loc.size()):
					prices[String(ids[i])] = String(loc[i])
				prices_updated.emit(prices)
		"purchase":
			var pid := String(ev.get("product_id", ""))
			if result == "ok":
				purchased.emit(pid)
			elif result != "progress":
				purchase_failed.emit(pid, result)
		# in_app_store.mm: her geri yüklenen ürün {restore, ok, product_id}; bitiş {restore, completed}; hata {restore, error}
		"restore":
			if result == "ok":
				owned_list.emit([String(ev.get("product_id", ""))], false)
			elif result == "completed":
				restore_done.emit()
			elif result == "error":
				push_warning("Geri yükleme hatası: %s" % ev.get("error", ""))
				restore_done.emit()
