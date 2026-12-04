extends Node
class_name PopulationSystem

signal population_changed
signal family_created(family_name: String)

var residents: Array[Dictionary] = []
var families: Array[Dictionary] = []
var next_resident_id := 1
var next_family_id := 1
var school_name := "Colegio Central"

func create_resident(first_name: String, age: int, role: String = "resident", family_id: int = 0) -> int:
    var resident := {
        "id": next_resident_id,
        "family_id": family_id,
        "name": first_name,
        "age": clampi(age, 0, 120),
        "age_progress_days": 0,
        "role": role,
        "activity": _initial_activity(age, role),
        "workplace": "",
        "money": 0.0,
        "needs": {"hunger": 100.0, "energy": 100.0, "social": 100.0}
    }
    residents.append(resident)
    next_resident_id += 1
    population_changed.emit()
    return int(resident["id"])

func create_family(family_name: String, adult_one: String, adult_two: String, child_name: String) -> int:
    var family_id := next_family_id
    next_family_id += 1
    families.append({
        "id": family_id,
        "surname": family_name,
        "home_position": Vector3(randf_range(-22.0, 22.0), 0.5, randf_range(-22.0, 22.0)),
        "members": []
    })
    var first_id := create_resident(adult_one, 34, "adult", family_id)
    var second_id := create_resident(adult_two, 32, "adult", family_id)
    var child_id := create_resident(child_name, 10, "student", family_id)
    families[-1]["members"] = [first_id, second_id, child_id]
    family_created.emit(family_name)
    population_changed.emit()
    return family_id

func _initial_activity(age: int, role: String) -> String:
    if age < 3:
        return "home"
    if age < 18 or role == "student":
        return "school"
    return "home"

func advance_day() -> void:
    for index in range(residents.size()):
        var resident: Dictionary = residents[index]
        var age := int(resident["age"])
        resident["age_progress_days"] = int(resident.get("age_progress_days", 0)) + 1
        if int(resident["age_progress_days"]) >= 365:
            if age < 120:
                resident["age"] = age + 1
            resident["age_progress_days"] = 0
        var needs: Dictionary = resident["needs"]
        needs["hunger"] = maxf(0.0, float(needs["hunger"]) - 18.0)
        needs["energy"] = minf(100.0, float(needs["energy"]) + 12.0)
        needs["social"] = maxf(0.0, float(needs["social"]) - 8.0)
        resident["needs"] = needs
        resident["activity"] = _choose_activity(resident)
        residents[index] = resident
    population_changed.emit()

func _choose_activity(resident: Dictionary) -> String:
    var age := int(resident["age"])
    if age < 18:
        return "school" if age >= 3 else "home"
    var needs: Dictionary = resident["needs"]
    if float(needs["energy"]) < 20.0:
        return "resting"
    if float(needs["hunger"]) < 25.0:
        return "eating"
    if resident["role"] == "adult":
        return "working"
    return "leisure"

func get_population_summary() -> String:
    var students := 0
    var workers := 0
    for resident in residents:
        if resident["activity"] == "school":
            students += 1
        elif resident["activity"] == "working":
            workers += 1
    return "%s habitantes · %s estudiantes · %s trabajando" % [residents.size(), students, workers]
