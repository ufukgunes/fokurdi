extends Node
## Basit yerelleştirme katmanı. Metinler data/translations.csv'den (key,tr,en,...) gelir.
## Seslendirme dosya adları öğe id'si ile aynıdır: res://audio/voice/<lang>/<id>.ogg

signal language_changed

var lang: String = "tr"


func t(key: String, l: String = "") -> String:
	var lg := l if l != "" else lang
	var table: Dictionary = GameData.strings.get(lg, {})
	if table.has(key):
		return table[key]
	for fallback in ["en", "tr"]:
		var fb: Dictionary = GameData.strings.get(fallback, {})
		if fb.has(key):
			return fb[key]
	return key


func f(key: String, args: Dictionary, l: String = "") -> String:
	# Tekil biçim: n == 1 ise "<anahtar>.one" (varsa) kullanılır ("1 new discovery").
	if args.has("n") and str(args.n) == "1" and GameData.strings.get(l if l != "" else lang, {}).has(key + ".one"):
		key += ".one"
	return t(key, l).format(args)


func item_name(id: String, l: String = "") -> String:
	return t("item." + id, l)


func fact(id: String, l: String = "") -> String:
	var k := "fact." + id
	var s := t(k, l)
	return "" if s == k else s


func has_key(key: String, l: String) -> bool:
	return GameData.strings.get(l, {}).has(key)


func set_language(l: String) -> void:
	if l == lang:
		return
	lang = l
	TranslationServer.set_locale(l)
	language_changed.emit()


## Ebeveyn kilidi sorusu için sayıları yazıyla yazar (0-99).
static func number_words(n: int, l: String) -> String:
	if l == "tr":
		var ones := ["sıfır", "bir", "iki", "üç", "dört", "beş", "altı", "yedi", "sekiz", "dokuz"]
		var tens := ["", "on", "yirmi", "otuz", "kırk", "elli", "altmış", "yetmiş", "seksen", "doksan"]
		if n < 10:
			return ones[n]
		var s: String = tens[n / 10]
		if n % 10 != 0:
			s += " " + ones[n % 10]
		return s
	var ones_en := ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine",
		"ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
	var tens_en := ["", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"]
	if n < 20:
		return ones_en[n]
	var e: String = tens_en[n / 10]
	if n % 10 != 0:
		e += "-" + ones_en[n % 10]
	return e
