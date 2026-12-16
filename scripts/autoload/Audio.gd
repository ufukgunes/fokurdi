extends Node
## Ses yöneticisi. Gerçek ses dosyaları gelene kadar efektler kod ile sentezlenir.
## Dosya varsa onu kullanır:  res://audio/sfx/<ad>.ogg, res://audio/music/<parça>.ogg,
## res://audio/voice/<lang>/<id>.ogg  (seslendirme dosya adı = öğe id'si). .ogg yoksa aynı adlı .wav da olur
## (kayıtlar dönüştürülmeden konabilsin; pakette küçük kalsın diye .ogg yeğlenir).

const AUDIO_EXTS := ["ogg", "wav"]


## "res://audio/voice/tr/water" -> var olan ilk dosya (.ogg, sonra .wav); yoksa "".
static func find_audio(base: String) -> String:
	for ext in AUDIO_EXTS:
		var f := "%s.%s" % [base, ext]
		if ResourceLoader.exists(f):
			return f
	return ""

const MIX_RATE := 22050
const POOL := 6

var _sfx: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer
var _voice: AudioStreamPlayer
var _voice_queue: Array[String] = []
var _music_track := ""


func _ready() -> void:
	for i in POOL:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	add_child(_music)
	_voice = AudioStreamPlayer.new()
	add_child(_voice)
	_voice.finished.connect(_on_voice_finished)
	# Dosyadan gelen müzik (içe aktarmada döngü kapalı olabilir) bitince baştan: laboratuvar sessiz kalmasın
	_music.finished.connect(_on_music_finished)
	if tts_available():
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_ENDED, _on_tts_done)
		# İşletim sistemi okumayı keserse (ör. başka uygulama konuştu) sıra devam etsin
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_CANCELED, _on_tts_done)
	_build_sfx()
	Settings.settings_changed.connect(_apply_volumes)
	_apply_volumes()


func _apply_volumes() -> void:
	var s := Settings.sfx_vol()
	for p in _players:
		p.volume_db = linear_to_db(maxf(s, 0.0001))
	_voice.volume_db = linear_to_db(maxf(s, 0.0001))
	_music.volume_db = linear_to_db(maxf(Settings.music_vol() * 0.6, 0.0001))


func play(sfx_name: String, pitch: float = 1.0) -> void:
	var stream: AudioStream = null
	var file := find_audio("res://audio/sfx/" + sfx_name)
	if file != "":
		stream = load(file)
	else:
		stream = _sfx.get(sfx_name)
	if stream == null:
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = stream
	p.pitch_scale = pitch
	p.play()


## Öğe adını veya repliği seslendirir. İki dil modunda önce İngilizce sonra Türkçe.
func say(key: String) -> void:
	say_seq([key])


## Birkaç kaydı art arda söyler (ör. "FOKUR-DU!" + öğe adı). Çalan sesi keser.
func say_seq(keys: Array) -> void:
	_voice_queue.clear()
	for k in keys:
		_enqueue(String(k))
	_voice.stop()
	if _tts_busy:
		_tts_busy = false
		DisplayServer.tts_stop()
	_on_voice_finished()


## Çalan sesi kesmeden sıraya ekler (ör. günün ipucu bitince sipariş repliği).
func say_after(key: String) -> void:
	_enqueue(key)
	if not _voice.playing and not _tts_busy:
		_on_voice_finished()


## Son seslendirme istekleri (anahtar), kayıt dosyası olmasa da tutulur: testler için.
var said_log: Array[String] = []


func _enqueue(key: String) -> void:
	said_log.append(key)
	if said_log.size() > 30:
		said_log.pop_front()
	if Settings.bilingual():
		_voice_queue.append("en/" + key)
		_voice_queue.append("tr/" + key)
	else:
		_voice_queue.append(Loc.lang + "/" + key)


func _on_voice_finished() -> void:
	while not _voice_queue.is_empty():
		var entry: String = _voice_queue.pop_front()
		var file := find_audio("res://audio/voice/" + entry)
		if file != "":
			_voice.stream = load(file)
			_voice.play()
			return
		# Kayıt yoksa (son seslendirme gelene kadar) cihazın metin okuma sesi
		if Settings.device_voice() and tts_available():
			var parts := entry.split("/", true, 1)
			var text := voice_text(parts[1], parts[0])
			var vid := _tts_voice(parts[0])
			if text != "" and vid != "":
				_tts_busy = true
				_tts_id += 1
				DisplayServer.tts_speak(text, vid, int(Settings.sfx_vol() * 100.0), TTS_PITCH, TTS_RATE, _tts_id, false)
				# Bitiş geri çağrısı hiç gelmezse (motor hatası) sıra takılı kalmasın
				get_tree().create_timer(tts_timeout(text)).timeout.connect(_tts_finished.bind(_tts_id))
				return


# ------------------------------------------------------------ cihaz sesi (TTS)

const TTS_PITCH := 1.15   # Fokurdi biraz ince sesli
const TTS_RATE := 0.9     # küçük çocuk için biraz yavaş
var _tts_busy := false
var _tts_id := 0
var _tts_voices: Dictionary = {}   # dil -> ses kimliği ("" = o dilde ses yok)


func tts_available() -> bool:
	return DisplayServer.get_name() != "headless" \
		and bool(ProjectSettings.get_setting("audio/general/text_to_speech", false)) \
		and DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH)


## Boş sonuç önbelleğe alınmaz: Android'de metin okuma motoru açılışta geç hazırlanır, ilk sorgu boş dönebilir.
func _tts_voice(l: String) -> String:
	if not _tts_voices.has(l):
		var vid := pick_voice(DisplayServer.tts_get_voices_for_language(l))
		if vid == "":
			return ""
		_tts_voices[l] = vid
	return _tts_voices[l]


## Ağ gerektirmeyen (cihazda kurulu) sesi yeğler; Android'de ses kimlikleri "...-local" / "...-network" diye biter.
static func pick_voice(ids: PackedStringArray) -> String:
	for id in ids:
		if not id.to_lower().contains("network"):
			return id
	return ids[0] if ids.size() > 0 else ""


## Geri çağrı gelmezse sıranın ilerleyeceği süre: yavaş bir sese bile yetecek kadar cömert.
static func tts_timeout(text: String) -> float:
	return 3.0 + text.length() * 0.2 / TTS_RATE


## İşletim sistemi geri çağrısı başka bir iş parçacığından gelebilir: iş ana döngüye ertelenir.
func _on_tts_done(id: int) -> void:
	_tts_finished.call_deferred(id)


func _tts_finished(id: int) -> void:
	if id != _tts_id or not _tts_busy:
		return
	_tts_busy = false
	_on_voice_finished()


## Seslendirme anahtarının okunacak metni: replik (ui.*, fact.*, order.*, drop.*) ya da öğe adı.
## Emoji ve sembol atılır; doldurulacak yeri ({pack} gibi) olan metin okunmaz.
static func voice_text(key: String, l: String) -> String:
	var s := ""
	if Loc.has_key(key, l):
		s = Loc.t(key, l)
	elif Loc.has_key("item." + key, l):
		s = Loc.item_name(key, l)
	if s.contains("{"):
		return ""
	var out := ""
	for ch in s:
		if ch.unicode_at(0) < 0x2190:
			out += ch
	return out.strip_edges()


func play_music(track: String) -> void:
	if track == _music_track:
		return
	_music_track = track
	var file := find_audio("res://audio/music/" + track)
	if file != "":
		_music.stream = load(file)
		_music.play()
	elif MusicSynth.has_track(track) and DisplayServer.get_name() != "headless":
		_music.stop()
		if _music_cache.has(track):
			_start_music(track, _music_cache[track])
		else:
			# Yer tutucu müzik arka planda üretilir; hazır olunca başlar (kare takılması olmaz).
			WorkerThreadPool.add_task(_synth_music.bind(track))
	else:
		_music.stop()


var _music_cache: Dictionary = {}


func _synth_music(track: String) -> void:
	var s := MusicSynth.generate(track)
	_start_music.call_deferred(track, s)


func _on_music_finished() -> void:
	if _music_track != "" and _music.stream != null:
		_music.play()


func _start_music(track: String, s: AudioStream) -> void:
	_music_cache[track] = s
	if _music_track != track:
		return
	_music.stream = s
	_music.play()


# ------------------------------------------------------------ sentez

func _build_sfx() -> void:
	_sfx["blup"] = _sweep(520.0, 260.0, 0.14, 0.5)
	_sfx["tap"] = _sweep(900.0, 700.0, 0.05, 0.3)
	_sfx["mix"] = _bubbles(0.6)
	_sfx["ding"] = _notes([880.0, 1318.5], 0.12, 0.45)
	_sfx["known"] = _notes([660.0, 880.0], 0.09, 0.4)
	_sfx["discover"] = _notes([523.3, 659.3, 784.0, 1046.5], 0.11, 0.45)
	_sfx["big_discover"] = _notes([523.3, 659.3, 784.0, 1046.5, 784.0, 1046.5, 1318.5], 0.1, 0.45)
	_sfx["sneeze"] = _sneeze()
	_sfx["star"] = _notes([1318.5, 1568.0, 2093.0], 0.07, 0.35)
	_sfx["wrong"] = _sweep(300.0, 200.0, 0.22, 0.4)
	_sfx["drop"] = _sweep(1200.0, 500.0, 0.09, 0.4)
	_sfx["pop"] = _sweep(400.0, 900.0, 0.07, 0.4)
	_sfx["whoosh"] = _noise(0.25, 0.25, true)
	_sfx["snore"] = _sweep(120.0, 90.0, 0.6, 0.35)


func _make(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = MIX_RATE
	s.stereo = false
	s.data = bytes
	return s


static func _env(t: float, dur: float) -> float:
	var attack := 0.01
	if t < attack:
		return t / attack
	return clampf(1.0 - (t - attack) / maxf(dur - attack, 0.001), 0.0, 1.0)


func _sweep(f0: float, f1: float, dur: float, vol: float) -> AudioStreamWAV:
	var n := int(dur * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		var f := lerpf(f0, f1, t / dur)
		phase += TAU * f / MIX_RATE
		out[i] = sin(phase) * _env(t, dur) * vol
	return _make(out)


func _notes(freqs: Array, each: float, vol: float) -> AudioStreamWAV:
	var n_each := int(each * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n_each * freqs.size() + int(0.15 * MIX_RATE))
	for k in freqs.size():
		var f: float = freqs[k]
		var tail := int(0.15 * MIX_RATE)
		for i in n_each + tail:
			var t := float(i) / MIX_RATE
			var e := _env(t, each + 0.15)
			var v := (sin(TAU * f * t) + 0.3 * sin(TAU * f * 2.0 * t)) * e * vol * 0.7
			var idx := k * n_each + i
			if idx < out.size():
				out[idx] += v
	return _make(out)


func _noise(dur: float, vol: float, swell: bool) -> AudioStreamWAV:
	var n := int(dur * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var lp := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		var e := sin(PI * t / dur) if swell else _env(t, dur)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.25)
		out[i] = lp * e * vol
	return _make(out)


func _sneeze() -> AudioStreamWAV:
	# "Ha..." (yükselen ton) + "PŞU!" (gürültü patlaması)
	var a := int(0.28 * MIX_RATE)
	var b := int(0.3 * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(a + b)
	var phase := 0.0
	for i in a:
		var t := float(i) / MIX_RATE
		phase += TAU * lerpf(300.0, 520.0, t / 0.28) / MIX_RATE
		out[i] = sin(phase) * 0.25 * minf(t * 10.0, 1.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var lp := 0.0
	for i in b:
		var t := float(i) / MIX_RATE
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.5)
		out[a + i] = lp * 0.6 * exp(-t * 9.0)
	return _make(out)


func _bubbles(dur: float) -> AudioStreamWAV:
	var n := int(dur * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var count := 6
	for k in count:
		var start := int(rng.randf_range(0.0, dur - 0.1) * MIX_RATE)
		var f0 := rng.randf_range(300.0, 600.0)
		var len_n := int(0.08 * MIX_RATE)
		var phase := 0.0
		for i in len_n:
			var idx := start + i
			if idx >= n:
				break
			var t := float(i) / MIX_RATE
			phase += TAU * (f0 + 2500.0 * t) / MIX_RATE
			out[idx] += sin(phase) * _env(t, 0.08) * 0.3
	return _make(out)
