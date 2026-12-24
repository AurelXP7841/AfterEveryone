class_name Sfx
## Joue assets/audio/sfx/<nom>.mp3|ogg|wav. Silencieux si le fichier manque.

static func make(parent: Node, id: String, volume := 0.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.volume_db = volume
	for ext in ["mp3", "ogg", "wav"]:
		var path := "res://assets/audio/sfx/%s.%s" % [id, ext]
		if ResourceLoader.exists(path):
			p.stream = load(path)
			break
	parent.add_child(p)
	return p

## Un coup bref, coupé après « limit » secondes.
static func play(parent: Node, id: String, volume := 0.0, limit := 2.5) -> void:
	var p := make(parent, id, volume)
	if not p.stream:
		p.queue_free()
		return
	p.play()
	p.finished.connect(p.queue_free)
	parent.get_tree().create_timer(limit).timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free())

## Boucle : on la lance ou on la coupe avec run().
static func loop(parent: Node, id: String, volume := 0.0) -> AudioStreamPlayer:
	var p := make(parent, id, volume)
	p.finished.connect(p.play)
	return p

static func run(p: AudioStreamPlayer, on: bool) -> void:
	if not p.stream:
		return
	if on and not p.playing:
		p.play()
	p.stream_paused = not on
