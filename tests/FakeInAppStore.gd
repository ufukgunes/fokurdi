extends RefCounted
## Testler için iOS InAppStore tekili taklidi (godot-ios-plugins/inappstore metot adlarıyla).

var purchase_error := OK
var purchased: Array = []
var events: Array = []


func purchase(params: Dictionary) -> int:
	purchased.append(params.get("product_id", ""))
	return purchase_error


func restore_purchases() -> int:
	return OK


func get_pending_event_count() -> int:
	return events.size()


func pop_pending_event() -> Dictionary:
	return events.pop_front()
