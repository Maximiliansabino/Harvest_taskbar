extends Node
## Autoload "Sound": efeitos sonoros e música ambiente, gerados por código (sem arquivos).
## A música é generativa: acordes suaves e uma melodia pentatônica que nunca se repete igual,
## tocada com um único timbre de "caixinha de música" afinado por pitch_scale.
## Liga/desliga ficam em user://audio.cfg.

const RATE := 22050
const CONFIG_PATH := "user://audio.cfg"
const MUSIC_DB := -17.0
const PAD_DB := -23.0
const SFX_DB := -9.0
## colcheia a 66 BPM
const STEP := 60.0 / 66.0 / 2.0
const STEPS_PER_BAR := 8
## acordes (semitons a partir de Dó 4 = 60), um por compasso: C - Am - F - G, Em - Am - Dm - G
const CHORDS := [
	[48, 55, 60, 64], [45, 52, 57, 60], [41, 48, 57, 60], [43, 50, 55, 59],
	[40, 47, 55, 59], [45, 52, 57, 60], [38, 45, 53, 57], [43, 50, 55, 59],
]
## escala pentatônica de Dó para a melodia (oitava 5)
const MELODY := [72, 74, 76, 79, 81, 84, 86, 88]

var music_on := true
var sfx_on := true

var _enabled := false
var _sfx: Dictionary = {}
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_next := 0
## notas graves (baixo) e agudas (melodia) usam amostras diferentes para o pitch_scale
## não esticar demais o timbre
var _voices: Array[AudioStreamPlayer] = []
var _voice_next := 0
var _high: Array[AudioStreamPlayer] = []
var _high_next := 0
var _pads: Array[AudioStreamPlayer] = []
var _pad_next := 0
var _music_time := 0.0
var _step := 0
var _bar := 0
var _melody_idx := 2
var _rest_bars := 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	# sem placa de som (testes headless): nada a fazer
	if DisplayServer.get_name() == "headless" or AudioServer.get_output_device_list().is_empty():
		return
	_enabled = true
	_load_config()
	Game.acted.connect(play)
	_rng.randomize()
	_build.call_deferred()


func _build() -> void:
	var pluck := _make_tone(261.63, 2.6, 0.004, 0.9, [1.0, 0.35, 0.12, 0.05])
	var pad := _make_pad(130.81, 4.2)
	var pluck_hi := _make_tone(1046.5, 1.8, 0.003, 0.6, [1.0, 0.25, 0.08])
	for i in 4:
		_voices.append(_player(pluck, MUSIC_DB))
	for i in 6:
		_high.append(_player(pluck_hi, MUSIC_DB))
	for i in 6:
		_pads.append(_player(pad, PAD_DB))
	_sfx = {
		"plant": _make_sweep(320.0, 180.0, 0.12, 0.35),
		"water": _make_noise(0.32, 0.18, 0.55),
		"harvest": _make_notes([76, 81], 0.07, 0.25),
		"pick": _make_notes([79, 84, 88], 0.06, 0.22),
		"collect": _make_notes([79, 83], 0.07, 0.22),
		"sell": _make_notes([83, 88], 0.06, 0.2, true),
		"buy": _make_notes([74, 81], 0.07, 0.22),
		"craft": _make_notes([67, 72, 76], 0.06, 0.22),
		"cast": _make_noise(0.22, 0.25, 0.4),
		"bite": _make_sweep(700.0, 1100.0, 0.08, 0.35),
		"fish": _make_notes([72, 76, 79], 0.07, 0.25),
		"miss": _make_sweep(300.0, 140.0, 0.25, 0.3),
		"cook_start": _make_noise(0.45, 0.1, 0.3),
		"cook": _make_tone(1046.5, 0.8, 0.002, 0.25, [1.0, 0.5, 0.25, 0.1], 0.35),
		"achievement": _make_notes([72, 76, 79, 84], 0.09, 0.3),
	}
	for i in 6:
		_sfx_players.append(_player(null, SFX_DB))


func _player(stream: AudioStream, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = db
	add_child(p)
	return p


func _process(delta: float) -> void:
	if not _enabled or not music_on or _voices.is_empty():
		return
	_music_time += delta
	while _music_time >= STEP:
		_music_time -= STEP
		_tick()


## Uma colcheia da música.
func _tick() -> void:
	var chord: Array = CHORDS[_bar % CHORDS.size()]
	if _step == 0:
		# acorde novo: baixo + pad nas notas do acorde
		_note(int(chord[0]), 0.55)
		for k in range(1, 3):
			_pad(int(chord[k]))
		# de vez em quando a melodia descansa um compasso inteiro
		if _rest_bars > 0:
			_rest_bars -= 1
		elif _rng.randf() < 0.15:
			_rest_bars = 1
	if _step == 4:
		_note(int(chord[1]) + 12, 0.25)
	if _rest_bars == 0:
		var chance := 0.55 if _step % 2 == 0 else 0.25
		if _rng.randf() < chance:
			# passeio aleatório na escala, preferindo passos curtos
			_melody_idx = clampi(_melody_idx + _rng.randi_range(-2, 2), 0, MELODY.size() - 1)
			_note(int(MELODY[_melody_idx]), _rng.randf_range(0.35, 0.6))
	_step += 1
	if _step >= STEPS_PER_BAR:
		_step = 0
		_bar += 1


func _note(midi: int, gain: float) -> void:
	var p: AudioStreamPlayer
	if midi >= 66:
		p = _high[_high_next]
		_high_next = (_high_next + 1) % _high.size()
		p.pitch_scale = pow(2.0, (midi - 84) / 12.0)
	else:
		p = _voices[_voice_next]
		_voice_next = (_voice_next + 1) % _voices.size()
		p.pitch_scale = pow(2.0, (midi - 60) / 12.0)
	p.volume_db = MUSIC_DB + linear_to_db(gain)
	p.play()


func _pad(midi: int) -> void:
	var p := _pads[_pad_next]
	_pad_next = (_pad_next + 1) % _pads.size()
	p.pitch_scale = pow(2.0, (midi - 48) / 12.0)
	p.play()


## Toca um efeito ("plant", "harvest", "sell"...). Nome desconhecido: silêncio.
func play(sfx_name: String) -> void:
	if not _enabled or not sfx_on or not _sfx.has(sfx_name):
		return
	var p := _sfx_players[_sfx_next]
	_sfx_next = (_sfx_next + 1) % _sfx_players.size()
	p.stream = _sfx[sfx_name]
	p.pitch_scale = _rng.randf_range(0.97, 1.03)
	p.play()


func set_music(on: bool) -> void:
	music_on = on
	if not on:
		for p: AudioStreamPlayer in _voices + _high + _pads:
			p.stop()
	_save_config()


func set_sfx(on: bool) -> void:
	sfx_on = on
	_save_config()


func _load_config() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CONFIG_PATH) != OK:
		return
	music_on = bool(cfg.get_value("audio", "music", true))
	sfx_on = bool(cfg.get_value("audio", "sfx", true))


func _save_config() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", music_on)
	cfg.set_value("audio", "sfx", sfx_on)
	cfg.save(CONFIG_PATH)


# ---------------------------------------------------------------- síntese

func _wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w


## Nota com harmônicos e queda exponencial (caixinha de música / marimba).
func _make_tone(freq: float, length: float, attack: float, decay: float, harmonics: Array, gain: float = 0.5) -> AudioStreamWAV:
	var n := int(length * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / RATE
		var env := minf(t / attack, 1.0) * exp(-t / decay)
		var v := 0.0
		for h in harmonics.size():
			v += float(harmonics[h]) * sin(TAU * freq * (h + 1) * t) * exp(-t * h * 1.5)
		out[i] = v * env * gain
	# fim sem estalo
	for i in mini(200, n):
		out[n - 1 - i] *= float(i) / 200.0
	return _wav(out)


## Fundo macio: senos levemente desafinados com entrada e saída lentas.
func _make_pad(freq: float, length: float) -> AudioStreamWAV:
	var n := int(length * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / RATE
		var env := minf(t / 0.9, 1.0) * minf((length - t) / 1.6, 1.0)
		var v := sin(TAU * freq * t) + 0.6 * sin(TAU * freq * 1.004 * t) + 0.25 * sin(TAU * freq * 2.0 * t)
		out[i] = v * env * 0.3
	return _wav(out)


func _make_sweep(f0: float, f1: float, length: float, gain: float) -> AudioStreamWAV:
	var n := int(length * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in n:
		var k := float(i) / n
		phase += TAU * lerpf(f0, f1, k) / RATE
		out[i] = sin(phase) * (1.0 - k) * minf(float(i) / 60.0, 1.0) * gain
	return _wav(out)


## Ruído filtrado (água, respingo, chiado da panela).
func _make_noise(length: float, smooth: float, gain: float) -> AudioStreamWAV:
	var n := int(length * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var y := 0.0
	for i in n:
		var k := float(i) / n
		y += (rng.randf_range(-1.0, 1.0) - y) * smooth
		out[i] = y * gain * minf(float(i) / 300.0, 1.0) * (1.0 - k) * (1.0 - k)
	return _wav(out)


## Arpejo curto de notas (moeda, colheita, conquista).
func _make_notes(midis: Array, each: float, gain: float, bright: bool = false) -> AudioStreamWAV:
	var tail := 0.25
	var n := int((each * midis.size() + tail) * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for k in midis.size():
		var freq := 440.0 * pow(2.0, (int(midis[k]) - 69) / 12.0)
		var start := int(k * each * RATE)
		for i in range(start, n):
			var t := float(i - start) / RATE
			var v := sin(TAU * freq * t) + (0.4 * signf(sin(TAU * freq * t)) if bright else 0.3 * sin(TAU * freq * 2.0 * t))
			out[i] += v * exp(-t / 0.12) * minf(t / 0.003, 1.0) * gain
	return _wav(out)
