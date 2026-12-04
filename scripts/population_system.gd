extends Node
class_name PopulationSystem

signal population_changed

var residents: Array[Dictionary] = []

func create_resident(first_name: String, age: int, role: String = "resident") -> int:
    var resident := {
        "id": residents.size() + 1,
        "name": first_name,
        "age": clampi(age, 0, 120),
        "role": role,
        "activity": "home",
        "money": 0.0,
        "needs": {"hunger": 100.0, "energy": 100.0, "social": 100.0}
    }
    residents.append(resident)
    population_changed.emit()
    return int(resident["id"])

func advance_day() -> void:
    for resident in residents:
        var age := int(resident["age"])
        if age < 120:
            resident["age"] = age + 1
        var needs: Dictionary = resident["needs"]
        needs["hunger"] = maxf(0.0, float(needs["hunger"]) - 18.0)
        needs["energy"] = minf(100.0, float(needs["energy"]) + 12.0)
        resident["needs"] = needs
    population_changed.emit()
