#! namespace UIRuntime class UIScale

## Pixel scale for hardcoded UI sizes.
##
## In the editor this is EditorInterface.get_editor_scale(): the editor scales its theme, not its
## viewport, so fixed px values need multiplying. At runtime it is 1.0: a game that wants bigger UI
## sets Window.content_scale_factor (or display/window/stretch/scale), which already scales fixed px,
## so multiplying again would double it. Set [member override] to force a value.

## Forced scale when > 0. <= 0 means auto (editor scale, else 1.0).
static var override := -1.0

static func get_scale() -> float:
	if override > 0.0:
		return override
	# has_singleton is true in a game run from the editor binary, but get_singleton then fails:
	# is_editor_hint is the reliable "inside the editor" test.
	if Engine.is_editor_hint() and Engine.has_singleton(&"EditorInterface"):
		return Engine.get_singleton(&"EditorInterface").get_editor_scale()
	return 1.0

## [param v] scaled.
static func px(v: float) -> float:
	return v * get_scale()

## [param v] scaled and rounded, for texture sizes and stylebox thickness.
static func pxi(v: float) -> int:
	return maxi(1, roundi(v * get_scale()))
