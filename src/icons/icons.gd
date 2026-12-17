#! namespace UIRuntime class Icons

## Runtime-safe icon lookup. In the editor, names resolve against the editor theme's EditorIcons.
## Outside it (an exported app, a game) there is no editor theme, so they resolve against a
## registry the host fills with register_icons(). Unknown names return null, never an error,
## so callers can assign the result to Button.icon unconditionally.
## Never names EditorInterface directly: export templates don't register editor classes, and a
## script that mentions one fails to compile there.

const EDITOR_ICONS = &"EditorIcons"

static var _registry:Dictionary[StringName, Texture2D] = {}
static var _modulated_cache:Dictionary = {}


## name -> Texture2D. Later registrations replace earlier ones.
static func register_icons(icons:Dictionary) -> void:
	for icon_name in icons:
		var texture = icons[icon_name]
		if texture is Texture2D:
			_registry[StringName(icon_name)] = texture
	_modulated_cache.clear()

static func register_icon(icon_name:StringName, texture:Texture2D) -> void:
	register_icons({icon_name: texture})

static func has_icon(icon_name:StringName) -> bool:
	var editor_theme = _get_editor_theme()
	if editor_theme != null and editor_theme.has_icon(icon_name, EDITOR_ICONS):
		return true
	return _registry.has(icon_name)

static func get_icon(icon_name:StringName) -> Texture2D:
	var editor_theme = _get_editor_theme()
	if editor_theme != null and editor_theme.has_icon(icon_name, EDITOR_ICONS):
		return editor_theme.get_icon(icon_name, EDITOR_ICONS)
	return _registry.get(icon_name)

## get_icon(), else fallback_name's icon.
static func get_icon_or(icon_name:StringName, fallback_name:StringName) -> Texture2D:
	var icon = get_icon(icon_name)
	return icon if icon != null else get_icon(fallback_name)

## The icon tinted to color * brightness (alpha kept), for flat white glyphs like the editor's
## colored icons. Cached per name, color and brightness.
static func get_icon_modulated(icon_name:StringName, color:=Color.WHITE, brightness:=0.8) -> Texture2D:
	var key = [icon_name, color, brightness]
	if _modulated_cache.has(key):
		return _modulated_cache[key]
	var icon = get_icon(icon_name)
	if icon == null:
		return null
	var tint = color * brightness
	tint.a = 1.0
	var image = icon.get_image()
	if image == null:
		return icon
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	for y in image.get_height():
		for x in image.get_width():
			var pixel = image.get_pixel(x, y)
			image.set_pixel(x, y, Color(tint.r, tint.g, tint.b, pixel.a))
	var texture = ImageTexture.create_from_image(image)
	_modulated_cache[key] = texture
	return texture

## Icon for an object's class, walking up to the nearest class with an icon, else "Node".
static func get_class_icon(object:Object) -> Texture2D:
	if object == null:
		return get_icon(&"Node")
	var cls:StringName = object.get_class()
	while cls != &"":
		var icon = get_icon(cls)
		if icon != null:
			return icon
		cls = ClassDB.get_parent_class(cls)
	return get_icon(&"Node")

static func get_visibility_icon(is_visible:bool) -> Texture2D:
	return get_icon(&"GuiVisibilityVisible" if is_visible else &"GuiVisibilityHidden")


static func _get_editor_theme() -> Theme:
	if not Engine.is_editor_hint() or not Engine.has_singleton(&"EditorInterface"):
		return null
	return Engine.get_singleton(&"EditorInterface").get_editor_theme()
