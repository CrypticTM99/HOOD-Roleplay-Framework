extends Node
## Timed code / progress minigame
## named it `hood_rp_hacking`. I can write this a little better after christmas

const FEATURE := "hacking"
const META := &"hood_rp_hacking"
const DURATION_MS := 8000
const CODE_LEN := 4

var hood
var net: Node
var _active := false
var _started_ms := 0
var _code := ""
var _entry := ""
var _hud: Control = null
var _label: Label = null


func setup(hood_in, net_in: Node) -> void:
	hood = hood_in
	net = net_in
	Engine.set_meta(META, self)
	net.on("hacking_start", _on_start)
	net.on("hacking_end", _on_end)
	net.active_changed.connect(func(on: bool) -> void:
		if not on:
			_cancel())


func _exit_tree() -> void:
	_cancel()
	if Engine.has_meta(META) and Engine.get_meta(META) == self:
		Engine.remove_meta(META)


func open() -> bool:
	## Call from another part or view when a terminal or heist step needs the minigame.
	## Returns true if the player finished in time with the correct code (server still has final say).
	if _active:
		return false
	_code = _gen_code()
	_entry = ""
	_active = true
	_started_ms = Time.get_ticks_msec()
	_show_hud()
	net.request("hacking", {"op": "start"})
	while _active:
		await get_tree().process_frame
		if Time.get_ticks_msec() - _started_ms > DURATION_MS:
			_finish(false)
			return false
	return _entry == _code


func _on_start(d: Variant) -> void:
	if d is Dictionary and d.get("code") is String:
		_code = d["code"]


func _on_end(_d: Variant) -> void:
	_cancel()


func _gen_code() -> String:
	var s := ""
	for i in CODE_LEN:
		s += str(randi() % 10)
	return s


func _show_hud() -> void:
	if _hud != null:
		return
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_CENTER)
	_hud.custom_minimum_size = Vector2(280, 80)
	_label = Label.new()
	_label.text = "CODE %s  [%s]" % [_code, _entry.lpad(CODE_LEN, "_")]
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud.add_child(_label)
	hood.ui.add_hud(func() -> Control: return _hud, "hood_rp")


func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = event.keycode
		if k >= KEY_0 and k <= KEY_9:
			_entry += str(k - KEY_0)
			if _entry.length() > CODE_LEN:
				_entry = _entry.substr(_entry.length() - CODE_LEN)
			_label.text = "CODE %s  [%s]" % [_code, _entry.lpad(CODE_LEN, "_")]
			if _entry == _code:
				_finish(true)
		elif k == KEY_BACKSPACE and _entry.length() > 0:
			_entry = _entry.substr(0, _entry.length() - 1)
			_label.text = "CODE %s  [%s]" % [_code, _entry.lpad(CODE_LEN, "_")]
		elif k == KEY_ESCAPE:
			_finish(false)


func _finish(ok: bool) -> void:
	_active = false
	net.request("hacking", {"op": "result", "ok": ok})
	_cancel()


func _cancel() -> void:
	_active = false
	_entry = ""
	if _hud != null and is_instance_valid(_hud):
		_hud.queue_free()
	_hud = null
	_label = null
