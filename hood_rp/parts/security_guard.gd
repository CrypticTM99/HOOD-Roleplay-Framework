extends Node
## Security guard patrol job.
## called `hood_rp_security_guard`. Ops: security_guard {op: state | start | drop | return}. Feature `security_guard`.

const FEATURE := "security_guard"
const META := &"hood_rp_security_guard"
const MAX_DROPS := 3

var hood
var net: Node
var _state := {}
var _hud: Control = null
var _label: Label = null


func setup(hood_in, net_in: Node) -> void:
	hood = hood_in
	net = net_in
	Engine.set_meta(META, self)
	net.on("security_guard_state", _on_state)
	net.active_changed.connect(func(on: bool) -> void:
		_state = {}
		_redraw()
		if on:
			net.request("security_guard", {"op": "state"}))
	hood.ui.add_hud(_make_hud, "hood_rp")


func _exit_tree() -> void:
	if Engine.has_meta(META) and Engine.get_meta(META) == self:
		Engine.remove_meta(META)


func _on_state(d: Variant) -> void:
	_state = d if d is Dictionary else {}
	_redraw()


func start_job() -> void:
	net.request("security_guard", {"op": "start"})


func report_drop(store_id: String) -> void:
	net.request("security_guard", {"op": "drop", "store": store_id})


func return_to_station() -> void:
	net.request("security_guard", {"op": "return"})


func _make_hud() -> Control:
	_hud = Control.new()
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 14)
	_hud.add_child(_label)
	_redraw()
	return _hud


func _redraw() -> void:
	if _label == null:
		return
	if _state.is_empty() or not _state.get("active", false):
		_label.text = ""
		return
	var drops: int = int(_state.get("drops", 0))
	var target: String = str(_state.get("target", ""))
	_label.text = "Security  %d/%d  → %s" % [drops, MAX_DROPS, target]
