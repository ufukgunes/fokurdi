class_name MusicSynth
extends RefCounted
## Yer tutucu müzik: pentatonik, sakin, döngülü. Gerçek müzik (audio/music/<parça>.ogg) gelince kullanılmaz.
## Belirlenimci (aynı parça adı = aynı müzik); arka plan iş parçacığında üretilir.

const RATE := 22050

## parça -> {root (MIDI), scale, bpm, bars, seed, bright}
const TRACKS := {
	"lab_home": {"root": 60, "scale": [0, 2, 4, 7, 9], "bpm": 96, "bars": 8, "seed": 11, "bright": 1.0},
	"lab_space": {"root": 57, "scale": [0, 3, 5, 7, 10], "bpm": 72, "bars": 8, "seed": 23, "bright": 0.6},
	"lab_dino": {"root": 55, "scale": [0, 2, 5, 7, 9], "bpm": 88, "bars": 8, "seed": 51, "bright": 0.9},
	"lab_ocean": {"root": 62, "scale": [0, 2, 4, 7, 9], "bpm": 76, "bars": 8, "seed": 67, "bright": 0.7},
	"lab_bakery": {"root": 64, "scale": [0, 2, 4, 7, 9], "bpm": 104, "bars": 8, "seed": 79, "bright": 1.1},
	"lab_winter": {"root": 67, "scale": [0, 2, 4, 7, 9], "bpm": 84, "bars": 8, "seed": 83, "bright": 1.2},
	"lab_forest": {"root": 64, "scale": [0, 2, 3, 7, 9], "bpm": 80, "bars": 8, "seed": 97, "bright": 0.85},
	"color": {"root": 65, "scale": [0, 2, 4, 7, 9], "bpm": 108, "bars": 8, "seed": 37, "bright": 1.2},
}
# I - vi - IV - V benzeri akor kökleri (ölçek derecesi, yarım ses)
const PROGRESSION := [0, 9, 5, 7]


static func has_track(track: String) -> bool:
	return TRACKS.has(track)


static func midi_hz(m: float) -> float:
	return 440.0 * pow(2.0, (m - 69.0) / 12.0)


static func generate(track: String) -> AudioStreamWAV:
	var cfg: Dictionary = TRACKS.get(track, TRACKS["lab_home"])
	var rng := RandomNumberGenerator.new()
	rng.seed = int(cfg.seed)
	var beat := 60.0 / float(cfg.bpm)
	var bars := int(cfg.bars)
	var total := int(bars * 4 * beat * RATE)
	var buf := PackedFloat32Array()
	buf.resize(total)
	var root := int(cfg.root)
	var scale: Array = cfg.scale
	var bright := float(cfg.bright)
	for bar in bars:
		var chord_root: int = root - 12 + PROGRESSION[bar % 4]
		var bar_start := int(bar * 4 * beat * RATE)
		# Bas: her vuruşun başında yumuşak nota
		for b in 4:
			var m := chord_root - 12 + (7 if b % 2 == 1 else 0)
			_note(buf, bar_start + int(b * beat * RATE), beat * 0.9, midi_hz(m), 0.16, 0.0)
		# Ped: akor (kök + üçlü + beşli), tüm ölçü boyunca çok kısık
		for iv in [0, 4 if scale.has(4) else 3, 7]:
			_note(buf, bar_start, beat * 4.0, midi_hz(chord_root + 12 + iv), 0.045, 0.3)
		# Melodi: sekizlik notalar, ara sıra es; pentatonik basamaklarla yürür
		var step := rng.randi_range(0, scale.size() - 1)
		for e in 8:
			if rng.randf() < 0.3:
				continue
			step = clampi(step + rng.randi_range(-2, 2), 0, scale.size() * 2 - 1)
			var octave := step / scale.size()
			var m2: int = root + 12 * octave + int(scale[step % scale.size()])
			var dur := beat * (0.5 if rng.randf() < 0.75 else 1.0)
			_note(buf, bar_start + int(e * beat * 0.5 * RATE), dur, midi_hz(m2), 0.11 * bright, 0.0, true)
	# Yumuşak eko (uzay temasında daha belirgin)
	var delay := int(beat * 0.75 * RATE)
	var fb := 0.35 if track in ["lab_space", "lab_ocean", "lab_winter"] else 0.2  # uzayda, su altında ve karlı ovada daha uzun yankı
	for i in range(delay, total):
		buf[i] += buf[i - delay] * fb
	return _to_wav(buf)


static func _note(buf: PackedFloat32Array, start: int, dur: float, hz: float, vol: float, attack: float, bell: bool = false) -> void:
	var n := int(dur * RATE)
	var a := maxf(attack, 0.01)
	for i in n:
		var idx := start + i
		if idx >= buf.size():
			idx -= buf.size()  # döngü sınırını sarar: dikişsiz loop
		var t := float(i) / RATE
		var env := minf(t / a, 1.0) * pow(1.0 - float(i) / n, 2.0 if bell else 1.0)
		var ph := TAU * hz * t
		var s := sin(ph) + (0.25 * sin(2.0 * ph) if bell else 0.0)
		buf[idx] += s * env * vol


## Döngünün ilk kareleri verinin sonuna da yazılır. Godot 4.7 loop_end'i çalınan son kare sayar ve o kareyi
## okur (içe aktarıcısı da en çok kare sayısı - 1 verir); veriye dolgu da eklemez. loop_end = kare sayısı
## olunca her döngü sonunda verinin bir kare ötesi okunuyordu: Android'in bellek ayırıcısı büyük tamponların
## hemen arkasına koruma sayfası koyar, ses iş parçacığı müziğin ilk dönüşünde çöküyordu (20 sn).
## Eklenen kareler döngünün başıyla aynı: sınırda okunan değer doğru, döngü dikişsiz kalır.
const LOOP_PAD := 16


static func _to_wav(buf: PackedFloat32Array) -> AudioStreamWAV:
	var peak := 0.001
	for v in buf:
		peak = maxf(peak, absf(v))
	var g := 0.8 / peak
	var n := buf.size()
	var bytes := PackedByteArray()
	bytes.resize((n + LOOP_PAD) * 2)
	for i in n + LOOP_PAD:
		bytes.encode_s16(i * 2, int(clampf(buf[i % n] * g, -1.0, 1.0) * 30000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = bytes
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = n
	return s
