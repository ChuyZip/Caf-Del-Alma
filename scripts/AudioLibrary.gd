extends RefCounted
## Audio del juego. Si existe res://assets/audio/<nombre>.(wav|ogg|mp3) usa ese archivo;
## si no, sintetiza un AudioStreamWAV (funciona también con la reproducción por samples en Web).

const RATE: int = 22050
const DIR: String = "res://assets/audio/"

static func get_stream(id: String, loop: bool = false) -> AudioStream:
	for ext: String in ["wav", "ogg", "mp3"]:
		var path: String = "%s%s.%s" % [DIR, id, ext]
		if ResourceLoader.exists(path):
			return _prepare(load(path) as AudioStream, loop)
	return _synth(id)

static func _prepare(source: AudioStream, loop: bool) -> AudioStream:
	var stream: AudioStream = source.duplicate() as AudioStream
	if stream is AudioStreamWAV:
		var wav: AudioStreamWAV = stream as AudioStreamWAV
		if loop and wav.loop_mode == AudioStreamWAV.LOOP_DISABLED:
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			wav.loop_begin = 0
			wav.loop_end = int(wav.get_length() * wav.mix_rate)
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = loop
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = loop
	return stream

static func _synth(id: String) -> AudioStream:
	match id:
		"rain_loop":
			return _wav(_rain(4.0), true)
		"oven_loop":
			return _wav(_oven(4.0), true)
		"lofi_01":
			return _wav(_lofi([[48, 55, 59, 64], [45, 52, 55, 60], [41, 48, 52, 57], [43, 50, 53, 59]], [76, 72, 69, 71]), true)
		"lofi_02":
			return _wav(_lofi([[50, 57, 60, 65], [43, 53, 57, 59], [48, 55, 59, 64], [45, 55, 60, 64]], [77, 74, 79, 76]), true)
		"bell":
			return _wav(_tones([[0.0, 1318.5, 0.30], [0.0, 2637.0, 0.08], [0.16, 1046.5, 0.25]], 1.2, 4.0), false)
		"cup":
			return _wav(_tones([[0.0, 2093.0, 0.20], [0.0, 3322.0, 0.08]], 0.18, 28.0), false)
		"serve":
			return _wav(_tones([[0.0, 659.3, 0.22], [0.09, 880.0, 0.22], [0.18, 1108.7, 0.20]], 0.7, 7.0), false)
	push_warning("AudioLibrary: sonido desconocido '%s'" % id)
	return null

static func _wav(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples.size() * 2)
	for i: int in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = samples.size()
	return wav

## Funde la cola con el inicio para que el bucle no haga "clic".
static func _seamless(samples: PackedFloat32Array, length: int) -> PackedFloat32Array:
	var fade: int = samples.size() - length
	for i: int in fade:
		samples[i] = lerpf(samples[length + i], samples[i], float(i) / fade)
	samples.resize(length)
	return samples

static func _rain(seconds: float) -> PackedFloat32Array:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	var length: int = int(seconds * RATE)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(length + RATE / 4)
	var fast: float = 0.0
	var slow: float = 0.0
	var drop: float = 0.0
	for i: int in out.size():
		var white: float = rng.randf_range(-1.0, 1.0)
		fast += 0.45 * (white - fast)
		slow += 0.04 * (white - slow)
		if rng.randf() < 0.0016:
			drop = rng.randf_range(0.1, 0.35)
		drop *= 0.985
		out[i] = (fast - slow) * 0.30 + white * drop * 0.35
	return _seamless(out, length)

static func _oven(seconds: float) -> PackedFloat32Array:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 11
	var length: int = int(seconds * RATE)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(length + RATE / 4)
	var brown: float = 0.0
	var crackle: float = 0.0
	for i: int in out.size():
		var white: float = rng.randf_range(-1.0, 1.0)
		brown = (brown + 0.025 * white) * 0.992
		if rng.randf() < 0.00035:
			crackle = rng.randf_range(0.2, 0.6)
		crackle *= 0.97
		out[i] = brown * 0.55 + white * crackle * 0.5
	return _seamless(out, length)

static func _midi_hz(note: int) -> float:
	return 440.0 * pow(2.0, (note - 69) / 12.0)

static func _lofi(chords: Array, melody: Array) -> PackedFloat32Array:
	var chord_len: int = int(2.5 * RATE)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(chord_len * chords.size())
	for c: int in chords.size():
		var start: int = c * chord_len
		for note: int in chords[c]:
			var step: float = TAU * _midi_hz(note) / RATE
			for i: int in chord_len:
				var env: float = minf(1.0, i / (0.08 * RATE)) * (1.0 - float(i) / chord_len)
				out[start + i] += (sin(step * i) + 0.2 * sin(step * 2.0 * i)) * env * 0.075
		var lead: float = TAU * _midi_hz(melody[c]) / RATE
		var offset: int = chord_len / 2
		for i: int in chord_len - offset:
			var env: float = minf(1.0, i / (0.01 * RATE)) * exp(-3.5 * i / RATE)
			out[start + offset + i] += sin(lead * i) * env * 0.11
	return out

## Cada nota es [inicio_s, frecuencia_hz, volumen].
static func _tones(notes: Array, seconds: float, decay: float) -> PackedFloat32Array:
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(int(seconds * RATE))
	for note: Array in notes:
		var start: int = int(float(note[0]) * RATE)
		var step: float = TAU * float(note[1]) / RATE
		for i: int in out.size() - start:
			var env: float = minf(1.0, i / (0.004 * RATE)) * exp(-decay * i / RATE)
			# Desvanece el final para evitar chasquidos.
			env *= minf(1.0, (out.size() - start - i) / (0.02 * RATE))
			out[start + i] += sin(step * i) * env * float(note[2])
	return out
