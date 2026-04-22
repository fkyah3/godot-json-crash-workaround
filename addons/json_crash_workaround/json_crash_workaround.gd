@tool
extends EditorPlugin

const PLUGIN_NAME := "JSON Crash Workaround"

# Spine skeleton JSON has these top-level keys
const SPINE_SKELETON_KEYS := ["skeleton", "bones", "slots", "skins", "animations"]

var file_system: EditorFileSystem
var scan_timer: Timer

func _enter_tree():
	print("[%s] Plugin loaded" % PLUGIN_NAME)

	file_system = EditorInterface.get_resource_filesystem()

	# Initial cleanup on load
	_call_deferred_cleanup()

	# Watch for filesystem changes
	file_system.filesystem_changed.connect(_on_filesystem_changed)

	# Also set up a periodic scan (every 10 seconds) as safety net
	scan_timer = Timer.new()
	scan_timer.wait_time = 10.0
	scan_timer.one_shot = false
	scan_timer.timeout.connect(_scan_and_cleanup)
	add_child(scan_timer)
	scan_timer.start()

func _exit_tree():
	if file_system and file_system.filesystem_changed.is_connected(_on_filesystem_changed):
		file_system.filesystem_changed.disconnect(_on_filesystem_changed)
	if scan_timer:
		scan_timer.stop()
		scan_timer.queue_free()

func _call_deferred_cleanup():
	# Wait a bit for editor to finish loading
	await get_tree().create_timer(2.0).timeout
	_scan_and_cleanup()

func _on_filesystem_changed():
	# Small delay to let import finish before we clean up
	await get_tree().create_timer(0.5).timeout
	_scan_and_cleanup()

func _scan_and_cleanup():
	var project_path := ProjectSettings.globalize_path("res://")
	var cleaned_count := _scan_directory("res://", project_path)
	if cleaned_count > 0:
		print("[%s] Cleaned %d non-Spine JSON import file(s)" % [PLUGIN_NAME, cleaned_count])

func _scan_directory(path: String, project_path: String) -> int:
	var dir := DirAccess.open(path)
	if dir == null:
		return 0

	var cleaned := 0
	dir.list_dir_begin()
	var file_name := dir.get_next()

	while file_name != "":
		if file_name == "." or file_name == "..":
			file_name = dir.get_next()
			continue

		var full_path := path.path_join(file_name)

		if dir.current_is_dir():
			# Skip common non-project directories
			if file_name in [".git", ".godot", "addons", "bin"]:
				file_name = dir.get_next()
				continue
			cleaned += _scan_directory(full_path, project_path)
		elif file_name.ends_with(".json.import"):
			var json_path := full_path.trim_suffix(".import")
			if _should_clean_import(json_path, full_path):
				var err := DirAccess.remove_absolute(ProjectSettings.globalize_path(full_path))
				if err == OK:
					cleaned += 1
					print("[%s] Removed: %s" % [PLUGIN_NAME, full_path])
				else:
					push_warning("[%s] Failed to remove %s (error: %d)" % [PLUGIN_NAME, full_path, err])

		file_name = dir.get_next()

	return cleaned

func _should_clean_import(json_path: String, import_path: String) -> bool:
	# Check if .json file exists
	if not FileAccess.file_exists(json_path):
		return true  # Orphan .import file, clean it

	# Check if it's a Spine skeleton
	if _is_spine_skeleton(json_path):
		return false  # Keep Spine skeleton imports

	# Check the .import file content to confirm it's Spine's
	var import_content := FileAccess.get_file_as_string(import_path)
	if import_content.contains("spine") or import_content.contains("Spine"):
		return true  # Spine created an import for non-Spine JSON, clean it

	# If we can't determine, be conservative and keep it
	return false

func _is_spine_skeleton(json_path: String) -> bool:
	var file := FileAccess.open(json_path, FileAccess.READ)
	if file == null:
		return false

	var content := file.get_as_text()
	file.close()

	# Quick check: Spine skeletons start with '{' and contain specific keys
	content = content.strip_edges()
	if not content.begins_with("{"):
		return false

	# Check for spine-specific keys at top level
	for key in SPINE_SKELETON_KEYS:
		# Look for "key": or 'key':
		var pattern1 := '"%s":' % key
		var pattern2 := "'%s':" % key
		if content.contains(pattern1) or content.contains(pattern2):
			return true

	return false
