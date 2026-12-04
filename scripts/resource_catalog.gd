extends RefCounted
class_name ResourceCatalog

const MATERIALS := {
    "wood": {"name": "Madera", "category": "raw", "unit": "kg"},
    "stone": {"name": "Piedra", "category": "raw", "unit": "kg"},
    "sand": {"name": "Arena", "category": "raw", "unit": "kg"},
    "water": {"name": "Agua", "category": "raw", "unit": "L"},
    "gypsum": {"name": "Yeso", "category": "processed", "unit": "kg"},
    "metal": {"name": "Metal", "category": "processed", "unit": "kg"},
    "food": {"name": "Alimentos", "category": "consumable", "unit": "ud"}
}

const RECIPES := {
    "plaster": {"inputs": {"gypsum": 2, "water": 1}, "output": {"plaster": 2}},
    "basic_brick": {"inputs": {"sand": 2, "water": 1}, "output": {"brick": 1}}
}
