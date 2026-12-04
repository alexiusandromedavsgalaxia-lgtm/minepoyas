extends Node
class_name SaveSystem

const SAVE_DIRECTORY := "user://saves"
const SAVE_PATH := "user://saves/world_01.save"

func save_world(data: Dictionary) -> bool:
    var absolute_dir := ProjectSettings.globalize_path(SAVE_DIRECTORY)
    var directory_error := DirAccess.make_dir_recursive_absolute(absolute_dir)
    if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
        push_error("No se pudo crear el directorio de guardado.")
        return false
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        push_error("No se pudo abrir el archivo de guardado.")
        return false
    file.store_var(data, true)
    file.close()
    return true

func load_world() -> Dictionary:
    if not FileAccess.file_exists(SAVE_PATH):
        return {}
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        return {}
    var value: Variant = file.get_var(true)
    file.close()
    if value is Dictionary:
        return value
    return {}
