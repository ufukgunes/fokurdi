extends Node
## Üretim listesi: içerik tablolarından çizilecek ikonları ve kaydedilecek sesleri çıkarır.
##   godot --headless --path . res://tools/AssetList.tscn
## Çıktı: docs/ASSET_LIST.md (+ docs/voice_<lang>.tsv: kayıt stüdyosu için dosya adı <TAB> metin)

const VOICE_LINES := ["ui.hungry", "ui.what_now", "ui.try_yourself", "ui.lets_mix", "ui.known", "ui.sneeze",
	"ui.discover", "ui.call_adult", "ui.sleep", "ui.no_hints", "ui.more_discoveries", "ui.not_enough_stars",
	"ui.new_place", "ui.color_ok", "ui.daily_hint", "ui.thanks", "ui.not_this", "ui.lab_complete", "ui.nudge", "ui.who_plays", "ui.color_close", "ui.color_all_done", "ui.locked_elsewhere", "ui.lab_intro", "drop.R", "drop.Y", "drop.B", "drop.W", "drop.K"]
const SFX := ["blup", "tap", "mix", "ding", "known", "discover", "big_discover", "sneeze", "star", "wrong",
	"drop", "pop", "whoosh", "snore"]


## Arka plan temaları (Main.gd): her paketin laboratuvarı (paket id'si; "color" Renk Kazanı), harita,
## Ebeveyn Alanı ("night"), Tarif Kitabı ve Gardırop ("plain"). Son çizim: art/backgrounds/<tema>.png
static func background_themes(pack_ids: Array) -> Array[String]:
	var out: Array[String] = []
	for p in pack_ids:
		out.append(String(p))
	out.append_array(["map", "night", "plain"])
	return out


## Müzik parçaları paketlerden türetilir (Main.gd: laboratuvar "lab_<paket>", Renk Kazanı "color").
## Elle yazılmış liste Dinozor yayına girince lab_dino'yu kaçırmıştı.
static func music_tracks(pack_ids: Array) -> Array[String]:
	var out: Array[String] = []
	for p in pack_ids:
		out.append("color" if p == "color" else "lab_" + p)
	return out


func _ready() -> void:
	# Taslak (henüz satışta olmayan) paketler de üretim planına girsin.
	GameData.include_unreleased = true
	GameData.load_all(GameData.DATA_DIR)
	var md := PackedStringArray()
	md.append("# Varlık listesi (otomatik üretildi — elle düzenlemeyin)")
	md.append("")
	md.append("`godot --headless --path . res://tools/AssetList.tscn` ile yeniden üretilir. ✅ = dosya mevcut.")
	md.append("")
	var voice: Dictionary = {}
	for lang in GameData.languages:
		voice[lang] = PackedStringArray(["file\ttext"])

	for pack in GameData.pack_ids:
		var ids := GameData.items_in_pack(pack)
		if ids.is_empty():
			continue
		var draft: String = " (taslak — henüz satışta değil)" if GameData.packs[pack].status == "soon" else ""
		md.append("## %s — %d öğe%s" % [Loc.t("pack." + pack, "tr"), ids.size(), draft])
		md.append("")
		md.append("| İkon | id | TR | EN | Çizim | Ses TR | Ses EN |")
		md.append("|---|---|---|---|---|---|---|")
		for id in ids:
			var art := _has("res://art/items/%s.png" % id)
			md.append("| %s | `%s` | %s | %s | %s | %s | %s |" % [GameData.icon(id), id, Loc.item_name(id, "tr"), Loc.item_name(id, "en"),
				art, _has("res://audio/voice/tr/%s.ogg" % id), _has("res://audio/voice/en/%s.ogg" % id)])
			for lang in GameData.languages:
				voice[lang].append("%s/%s.ogg\t%s" % [lang, id, Loc.item_name(id, lang)])
				var fact := Loc.fact(id, lang)
				if fact != "":
					voice[lang].append("%s/fact.%s.ogg\t%s" % [lang, id, fact])
		md.append("")

	md.append("## Müşteriler, şapkalar ve arka planlar")
	md.append("")
	md.append("Ölçüler ve stil: `docs/ART_GUIDE.md`. Fokurdi (maskot) kodla çiziliyor; son çizimi için rehberdeki bölüme bakın.")
	md.append("")
	md.append("| İkon | Dosya | TR | Durum |")
	md.append("|---|---|---|---|")
	for c in GameData.customers:
		md.append("| %s | `art/customers/%s.png` | %s | %s |" % [GameData.customers[c].icon, c, Loc.t("customer." + c, "tr"), _has("res://art/customers/%s.png" % c)])
	for h in GameData.wardrobe:
		var hd := " (taslak paket)" if h.pack != "" and GameData.packs.get(h.pack, {}).get("status", "") == "soon" else ""
		md.append("| %s | `art/hats/%s.png` | %s | %s%s |" % [h.icon, h.id, Loc.t("hat." + String(h.id), "tr"), _has("res://art/hats/%s.png" % h.id), hd])
	for t in background_themes(GameData.pack_ids):
		var td := " (taslak paket)" if GameData.packs.has(t) and GameData.packs[t].status == "soon" else ""
		md.append("| %s | `art/backgrounds/%s.png` | %s | %s%s |" % ["🖼️", t, _theme_name(t), _has("res://art/backgrounds/%s.png" % t), td])
	md.append("")

	md.append("## Fokurdi replikleri ve siparişler")
	md.append("")
	var keys: Array = VOICE_LINES.duplicate()
	for o in GameData.orders:
		keys.append("order." + String(o.id))
	md.append("| Anahtar | TR | EN |")
	md.append("|---|---|---|")
	for k in keys:
		md.append("| `%s` | %s | %s |" % [k, Loc.t(k, "tr"), Loc.t(k, "en")])
		for lang in GameData.languages:
			voice[lang].append("%s/%s.ogg\t%s" % [lang, k, Loc.t(k, lang)])
	md.append("")

	md.append("## Efektler ve müzik")
	md.append("")
	md.append("| Dosya | Durum |")
	md.append("|---|---|")
	for s in SFX:
		md.append("| `audio/sfx/%s.ogg` | %s |" % [s, _has("res://audio/sfx/%s.ogg" % s)])
	for p in GameData.pack_ids:
		var m: String = music_tracks([p])[0]
		var draft := " (taslak paket)" if GameData.packs[p].status == "soon" else ""
		md.append("| `audio/music/%s.ogg` | %s%s |" % [m, _has("res://audio/music/%s.ogg" % m), draft])
	md.append("")
	var total_voice := 0
	for lang in voice:
		total_voice += voice[lang].size() - 1
	md.append("**Toplam:** %d öğe ikonu, %d müşteri, %d şapka, %d arka plan, %d seslendirme kaydı (%d dil)." % [
		GameData.item_ids.size(), GameData.customers.size(), GameData.wardrobe.size(),
		background_themes(GameData.pack_ids).size(), total_voice, voice.size()])

	_write("res://docs/ASSET_LIST.md", "\n".join(md) + "\n")
	for lang in voice:
		_write("res://docs/voice_%s.tsv" % lang, "\n".join(voice[lang]) + "\n")
	print("Yazıldı: docs/ASSET_LIST.md, docs/voice_*.tsv (%d kayıt)" % total_voice)
	get_tree().quit()


func _theme_name(t: String) -> String:
	match t:
		"map": return "Harita"
		"night": return "Ebeveyn Alanı"
		"plain": return "Tarif Kitabı ve Gardırop"
		"color": return "Renk Kazanı"
	return Loc.t("pack." + t, "tr")


func _has(path: String) -> String:
	# Ses için .ogg yerine aynı adlı .wav da sayılır (Audio.find_audio)
	var wav := path.trim_suffix(".ogg") + ".wav" if path.ends_with(".ogg") else ""
	for f in [path, wav]:
		if f != "" and (ResourceLoader.exists(f) or FileAccess.file_exists(f)):
			return "✅"
	return "—"


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
