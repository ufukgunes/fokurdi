class_name AppStoreBackend
extends StoreBackend
## iOS StoreKit 2: hrk4649/godot_ios_plugin_iap 0.4.0 (MIT). Bu sürüm Godot 4.7 için derlenmiş, `ios/plugins/ios-in-app-purchase/`
## altında kurulu (karar #76).
## Tekil nesne "IOSInAppPurchase": request(istek, sözlük) 0 (gönderildi) ya da 1 (geçersiz) döner. Her yanıt
## response(istek, veri) sinyaliyle gelir; biçimler eklentinin SwiftClass.swift dosyasından alındı.
## Eklenti sinyali StoreKit'in kendi iş parçacığından yayar. Bu yüzden bağlantı ertelenmiştir (CONNECT_DEFERRED):
## işleyici ana iş parçacığında, kare arasında çalışır.
## ⚠️ Gerçek cihazda App Store sandbox hesabıyla doğrulanmadı.

const SINGLETON := "IOSInAppPurchase"

## Testler taklit nesne verebilir; boşsa start() eklentinin tekilini alır.
var store: Object = null
## Eklentinin hata yanıtında ürün kimliği olmayabilir; o sırada beklenen satın alma.
var _buying := ""
var _restoring := false
## Sıradaki hak listesi taze (AppStore.sync() ya da iade bildirimi sonrası): boş olsa da mağazanın tam listesidir.
var _fresh := false
var _have_prices := false


static func is_available() -> bool:
	return Engine.has_singleton(SINGLETON)


func backend_name() -> String:
	return "app_store"


func start(ids: PackedStringArray) -> void:
	super.start(ids)
	if store == null and Engine.has_singleton(SINGLETON):
		store = Engine.get_singleton(SINGLETON)
	if store == null:
		ready_changed.emit(false)
		return
	if not store.is_connected("response", _on_response):
		store.connect("response", _on_response, CONNECT_DEFERRED)
	# Transaction.updates: uygulama dışında tamamlananlar (aile onayıyla sonradan gelen satın alma, iade, başka
	# cihazdaki satın alma). Yalnız bir kez başlar; ikinci istek 1 döner, zararsız.
	_request("startUpdateTask", {})
	_request_products()
	# Transaction.currentEntitlements cihazdaki imzalı kayıtlardan okunur, internet gerekmez.
	_request("purchasedProducts", {})
	ready_changed.emit(true)


func purchase(product_id: String) -> void:
	_buying = product_id
	if not _request("purchase", {"productID": product_id}):
		_buying = ""
		purchase_failed.emit(product_id, "app_store_error")


## Apple tek seferlik ürünler için "Satın alımları geri yükle" düğmesini zorunlu tutar. AppStore.sync() Apple kimliği
## sorabildiği için yalnız bu düğmeyle çağrılır. Ardından hak listesi okunur.
func restore() -> void:
	if store == null:
		restore_done.emit()
		return
	_restoring = true
	if not _have_prices:
		_request_products()
	if not _request("appStoreSync", {}):
		_request("purchasedProducts", {})


## Açılışta fiyatlar alınamadıysa (internet yok) uygulamaya dönüşte yeniden istenir.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and store != null and not _have_prices:
		_request_products()


func _request_products() -> void:
	# Dizi olarak gider: eklentinin Variant -> NSObject çevirisi PackedStringArray'i tanımaz.
	_request("products", {"productIDs": Array(product_ids)})


func _request(kind: String, data: Dictionary) -> bool:
	return store != null and int(store.call("request", kind, data)) == 0


func _on_response(kind: String, data: Dictionary) -> void:
	var result := String(data.get("result", ""))
	match kind:
		"products":
			if result != "success":
				push_warning("App Store ürünleri alınamadı: %s" % data.get("error", ""))
				return
			var prices := {}
			for p in data.get("products", []):
				if p is Dictionary and String(p.get("displayPrice", "")) != "":
					prices[String(p.get("id", ""))] = String(p.displayPrice)
			_have_prices = not prices.is_empty()
			prices_updated.emit(prices)
		"purchase":
			_on_purchase(result, data)
		"purchasedProducts":
			var ids: Array = []
			for id in data.get("productIDs", []):
				ids.append(String(id))
			# Boş liste "hiç satın alma yok" kadar "Apple kimliği yok / henüz eşitlenmedi" de olabilir: önbellek
			# silinmez, yalnız eklenir. Dolu liste ya da eşitleme sonrası liste tamdır: iade edilenler kapanır.
			owned_list.emit(ids, not ids.is_empty() or _fresh)
			_fresh = false
			if _restoring:
				_restoring = false
				restore_done.emit()
		"appStoreSync":
			if result != "success":
				push_warning("App Store eşitlenemedi: %s" % data.get("error", ""))
			_fresh = result == "success"
			if not _request("purchasedProducts", {}) and _restoring:
				_restoring = false
				restore_done.emit()


func _on_purchase(result: String, data: Dictionary) -> void:
	var pid := String(data.get("productID", ""))
	if pid == "":
		pid = _buying
	if pid == _buying:
		_buying = ""
	match result:
		"success":
			purchased.emit(pid)
		"pending":
			# Aile onayı (Satın Almak İçin Sor): onaylanınca Transaction.updates ile "success" gelir.
			purchase_pending.emit(pid)
		"userCancelled":
			purchase_failed.emit(pid, "cancelled")
		"revoked":
			# İade ya da Aile Paylaşımı'ndan çıkış: StoreKit'in bilgisi taze, güncel hak listesi tam liste sayılır.
			_fresh = true
			_request("purchasedProducts", {})
		_:
			# "error" (ağ, Ekran Süresi kısıtı...), "unverified", "unknown". Eklenti hatanın türünü değil yalnız cihaz
			# dilindeki açıklamasını verir; ebeveyne iki olası neden gösterilir.
			push_warning("App Store satın alma %s: %s" % [result, data.get("error", "")])
			purchase_failed.emit(pid, "app_store_error")
