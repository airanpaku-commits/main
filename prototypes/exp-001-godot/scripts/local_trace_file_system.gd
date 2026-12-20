class_name LocalTraceFileSystem
extends RefCounted

func write_text(path: String, content: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(content)
	file.flush()
	var ok := file.get_error() == OK
	file.close()
	return ok

func read_text(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "text": ""}
	var content := file.get_as_text()
	var ok := file.get_error() == OK
	file.close()
	return {"ok": ok, "text": content}

func rename_file(source: String, destination: String) -> bool:
	var source_path := ProjectSettings.globalize_path(source)
	var destination_path := ProjectSettings.globalize_path(destination)
	return DirAccess.rename_absolute(source_path, destination_path) == OK

func remove_file(path: String) -> bool:
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(path)) == OK

func exists(path: String) -> bool:
	return FileAccess.file_exists(path)

func ensure_directory(path: String) -> bool:
	return DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path)) == OK

func list_files(path: String) -> Dictionary:
	var absolute_path := ProjectSettings.globalize_path(path)
	if not DirAccess.dir_exists_absolute(absolute_path):
		return {"ok": false, "entries": []}
	var entries: Array[String] = []
	for entry in DirAccess.get_files_at(absolute_path):
		entries.append(entry)
	entries.sort()
	return {"ok": true, "entries": entries}

func file_size(path: String) -> int:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return -1
	var size := file.get_length()
	file.close()
	return size
