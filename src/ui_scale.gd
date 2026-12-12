#! namespace UIRuntime class UIScale

const UEngine = preload("uid://d3ly5y4q2tx57") #! resolve UtilR.UEngine

## Pixel scale for hardcoded UI sizes: UEngine.get_ui_scale(), i.e. the editor scale in the editor,
## else the util_r/runtime_ui_scale project setting (UEngine.UI_SCALE_SETTING), else 1.0.

static func get_scale() -> float:
	return UEngine.get_ui_scale()

## [param v] scaled.
static func px(v: float) -> float:
	return v * get_scale()

## [param v] scaled and rounded, for texture sizes and stylebox thickness.
static func pxi(v: float) -> int:
	return maxi(1, roundi(v * get_scale()))
