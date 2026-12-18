extends RefCounted
## Testler için iOS "IOSInAppPurchase" tekili taklidi (hrk4649/godot_ios_plugin_iap 0.4.0 ile aynı arayüz):
## request(istek, sözlük) 0 ya da 1 döner, yanıtlar response sinyaliyle gelir.

signal response(kind: String, data: Dictionary)

## Gelen istekler: [istek, sözlük]
var requests: Array = []
## request() dönüş değeri (1 = eklenti isteği reddetti)
var reply := 0


func request(kind: String, data: Dictionary) -> int:
	requests.append([kind, data])
	return reply


func kinds() -> Array:
	return requests.map(func(r): return r[0])
