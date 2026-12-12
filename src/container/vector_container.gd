#! namespace UIRuntime class VectorContainer
extends PanelContainer

const LineSlider = preload("uid://dgkq7atn21a7j") #! resolve UIRuntime.LineSlider
const UIScale = preload("../ui_scale.gd")

## Slider presets. All apply to both Vector2 and Vector3; ROTATION is per-axis degrees.
enum Mode{
	ROTATION,
	POSITION,
	SCALE,
	DIRECTION,
	CUSTOM
}

static func vector3(_mode:Mode=Mode.CUSTOM, vertical:=false) -> Vector3Container:
	var container = Vector3Container.new()
	container.vertical = vertical
	container.mode = _mode
	return container

static func vector2(_mode:Mode=Mode.CUSTOM, vertical:=false) -> Vector2Container:
	var container = Vector2Container.new()
	container.vertical = vertical
	container.mode = _mode
	return container


class Vector3Container extends _AxesContainer:
	var x = LineSlider.new()
	var y = LineSlider.new()
	var z = LineSlider.new()

	func get_sliders() -> Array[LineSlider]:
		return [x, y, z]

	func get_value():
		return Vector3(x.value, y.value, z.value)

	func _components(v) -> Array:
		return [v.x, v.y, v.z]

	func _from_float(f:float):
		return Vector3(f, f, f)


class Vector2Container extends _AxesContainer:
	var x = LineSlider.new()
	var y = LineSlider.new()

	func get_sliders() -> Array[LineSlider]:
		return [x, y]

	func get_value():
		return Vector2(x.value, y.value)

	func _components(v) -> Array:
		return [v.x, v.y]

	func _from_float(f:float):
		return Vector2(f, f)


## Shared body of the vector containers. Subclasses supply the sliders and the vector packing.
class _AxesContainer extends PanelContainer:

	var vertical:=false
	var mode:Mode = Mode.ROTATION
	var axes_container:BoxContainer

	var panel_sb:StyleBoxFlat

	var link_button:Button
	var linked_icon:Texture2D
	var unlinked_icon:Texture2D
	var _link_toggled:= false

	## A value set before _ready: applied once the sliders have their ranges, instead of the mode default.
	var _pending_value = null
	var _built := false

	signal value_changed(new_value)

	# --- subclass hooks ---
	func get_sliders() -> Array[LineSlider]:
		return []

	func get_value():
		return null

	## The vector as an Array of floats, in get_sliders() order.
	func _components(_v) -> Array:
		return []

	## A vector with every component set to [param _f].
	func _from_float(_f:float):
		return null

	# ---

	func _ready() -> void:
		var colors = Data.get_colors()

		var ed_interface = Engine.get_singleton(&"EditorInterface") if Engine.is_editor_hint() else null
		if is_instance_valid(ed_interface):
			var thm = ed_interface.get_editor_theme()
			panel_sb = thm.get_stylebox("panel", "Panel")
			if not is_instance_valid(linked_icon):
				linked_icon = thm.get_icon("Instance", "EditorIcons")
			if not is_instance_valid(unlinked_icon):
				unlinked_icon = thm.get_icon("Unlinked", "EditorIcons")
		else:
			if not is_instance_valid(panel_sb):
				panel_sb = StyleBoxFlat.new()

		add_theme_stylebox_override("panel", panel_sb)
		if vertical:
			axes_container = VBoxContainer.new()
		else:
			axes_container = HBoxContainer.new()
		add_child(axes_container)
		axes_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var sliders = get_sliders()
		var axes = ["x", "y", "z"]
		for i in range(sliders.size()):
			var _name = axes[i]
			var spin = sliders[i]

			spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			spin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			spin.value_changed.connect(_on_value_changed)
			spin.prefix = _name
			spin.prefix_color = colors[_name]

			spin.allow_greater = true
			spin.allow_lesser = true
			spin.step = 0.1
			match mode:
				Mode.ROTATION:
					spin.step = 0.1
					spin.suffix = "°"
					spin.min_value = -360
					spin.max_value = 360
					spin.allow_greater = false
					spin.allow_lesser = false
				Mode.POSITION:
					spin.show_slider = false
					spin.step = 0.1
					spin.suffix = "m"
					spin.min_value = -100
					spin.max_value = 100
				Mode.SCALE:
					spin.show_slider = false
					spin.step = 0.05
					spin.allow_lesser = false
					spin.min_value = 0.05
					spin.max_value = 10
				Mode.DIRECTION:
					spin.show_slider = false
					spin.step = 0.01
					spin.min_value = -1
					spin.max_value = 1
					spin.allow_greater = false
					spin.allow_lesser = false
				_:pass

			axes_container.add_child(spin)
			if not vertical and i < sliders.size() - 1:
				var spacer = Control.new()
				axes_container.add_child(spacer)
				spacer.custom_minimum_size.x = UIScale.px(4)

		_built = true
		var initial = _from_float(1.0 if mode == Mode.SCALE else 0.0)
		if _pending_value != null:
			initial = _pending_value
			_pending_value = null
		set_value_no_signal(initial)

		if mode == Mode.SCALE:
			link_button = Button.new()
			_link_toggled = true
			link_button.flat = true
			_set_link_icon()
			link_button.pressed.connect(_on_link_toggled)
			axes_container.add_child(link_button)

	func _on_value_changed(_new_value:float):
		if mode == Mode.SCALE:
			if _link_toggled:
				set_value_no_signal(_from_float(_new_value))

		value_changed.emit(get_value())

	## Before _ready the value is held and applied after the sliders get their mode ranges.
	func set_value_no_signal(v):
		if not _built:
			_pending_value = v
			return
		var parts = _components(v)
		var sliders = get_sliders()
		for i in range(sliders.size()):
			sliders[i].set_value_no_signal(parts[i])

	func set_value(v):
		set_value_no_signal(v)
		value_changed.emit(get_value())

	func _on_link_toggled():
		_link_toggled = not _link_toggled
		_set_link_icon()
		if _link_toggled:
			_on_value_changed(get_sliders()[0].value)

	func _set_link_icon():
		link_button.icon = linked_icon if _link_toggled else unlinked_icon


class Data:
	static func get_colors():
		var colors = {}
		var ed_interface = Engine.get_singleton(&"EditorInterface") if Engine.is_editor_hint() else null
		if is_instance_valid(ed_interface):
			var thm = ed_interface.get_editor_theme()
			colors["x"] = thm.get_color("axis_x_color", "Editor")
			colors["y"] = thm.get_color("axis_y_color", "Editor")
			colors["z"] = thm.get_color("axis_z_color", "Editor")
		else:
			colors["x"] = Color(0.788, 0.18, 0.278)
			colors["y"] = Color(0.478, 0.749, 0.02)
			colors["z"] = Color(0.118, 0.208, 0.302)
		return colors
