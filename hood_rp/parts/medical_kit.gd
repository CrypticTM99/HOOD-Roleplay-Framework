extends Node
## Trauma kit item and light injury flags that feed the existing medical part.
## Engine meta `hood_rp_medical_kit`. Registers item; uses medical treat op. Feature `medical_kit`.

const FEATURE := "medical_kit"
const META := &"hood_rp_medical_kit"

const ITEMS := {
	"hood_rp_trauma_kit": {
		"display_name": "Trauma kit",
		"description": "Field kit. Stops the worst of it until a real medic gets there.",
		"category": 3,
		"max_stack": 5,
		"sell_value": 40,
		"buy_price": 120,
		"illegal": false,
		"is_scrappable": false,
		"tint": Color(0.75, 0.15, 0.15),
		"icon_shape": 0,
		"mesh_kind": 1,
		"mesh_size": Vector3(0.25, 0.15, 0.2),
	},
}

var hood
var net: Node


func setup(hood_in, net_in: Node) -> void:
	hood = hood_in
	net = net_in
	Engine.set_meta(META, self)
	for id: String in ITEMS:
		if not ItemDB.has_item(StringName(id)):
			hood.items.create(StringName(id), ITEMS[id], "hood_rp")
	net.on("medical_kit_used", _on_used)


func _exit_tree() -> void:
	if Engine.has_meta(META) and Engine.get_meta(META) == self:
		Engine.remove_meta(META)


func use_on_self() -> void:
	net.request("medical", {"op": "treat", "id": "trauma_kit", "ref": "self"})


func use_on(ref: String) -> void:
	net.request("medical", {"op": "treat", "id": "trauma_kit", "ref": ref})


func _on_used(d: Variant) -> void:
	if d is Dictionary and d.get("ok"):
		hood.log_info("trauma kit applied", "hood_rp")
