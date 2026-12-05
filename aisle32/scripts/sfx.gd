extends Node
## Tiny chiptune sound effects and a looping tune, synthesized in code so the
## project ships without audio files. Swap in recorded audio any time.

const RATE := 22050

var _cache: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer

const SOUNDS := {
	"tap": [[660.0, 0.04]],
	"pop": [[880.0, 0.05]],
	"good": [[523.0, 0.07], [659.0, 0.07], [784.0, 0.10]],
	"win": [[523.0, 0.10], [659.0, 0.10], [784.0, 0.10], [1047.0, 0.28]],
	"bump": [[110.0, 0.08], [80.0, 0.10]],
	"warn": [[330.0, 0.08], [0.0, 0.04], [330.0, 0.08]],
	"faint": [[400.0, 0.08], [300.0, 0.08], [200.0, 0.08], [120.0, 0.22]],
}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 6:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)


func play(sound_name: String) -> void:
	if not SOUNDS.has(sound_name):
		return
	if not _cache.has(sound_name):
		_cache[sound_name] = _make(SOUNDS[sound_name], false)
	for p in _players:
		if not p.playing:
			p.stream = _cache[sound_name]
			p.play()
			return


func play_music() -> void:
	if _music == null or _music.playing:
		return
	if not _cache.has("_music"):
		var notes: Array = []
		var melody := [262.0, 330.0, 392.0, 330.0, 294.0, 349.0, 440.0, 349.0,
				262.0, 330.0, 392.0, 523.0, 392.0, 330.0, 294.0, 196.0]
		for f: float in melody:
			notes.append([f, 0.22])
			notes.append([0.0, 0.03])
		_cache["_music"] = _make(notes, true)
	_music.stream = _cache["_music"]
	_music.play()


func stop_music() -> void:
	if _music:
		_music.stop()


func _make(notes: Array, loop: bool) -> AudioStreamWAV:
	var data := PackedByteArray()
	for n in notes:
		var f: float = n[0]
		var count := int(RATE * float(n[1]))
		for i in count:
			var s := 0.0
			if f > 0.0:
				var phase := fmod(float(i) * f / RATE, 1.0)
				s = 0.22 if phase < 0.5 else -0.22
				s *= 1.0 - float(i) / float(count)
			var v := int(clampf(s, -1.0, 1.0) * 32767.0)
			data.append(v & 0xFF)
			data.append((v >> 8) & 0xFF)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = data.size() / 2
	return w
