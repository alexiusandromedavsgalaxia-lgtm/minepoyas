extends RefCounted
class_name ResourceCatalog

const MATERIALS := {
    "wood": {"name": "Madera", "category": "raw", "unit": "kg"},
    "stone": {"name": "Piedra", "category": "raw", "unit": "kg"},
    "sand": {"name": "Arena", "category": "raw", "unit": "kg"},
    "water": {"name": "Agua", "category": "raw", "unit": "L"},
    "gypsum": {"name": "Yeso", "category": "processed", "unit": "kg"},
    "metal": {"name": "Metal", "category": "processed", "unit": "kg"},
    "food": {"name": "Alimentos", "category": "consumable", "unit": "ud"},
    "silicon": {"name": "Silicio", "category": "raw", "unit": "kg"},
    "copper": {"name": "Cobre", "category": "raw", "unit": "kg"},
    "planks": {"name": "Tablones", "category": "processed", "unit": "ud"},
    "glass": {"name": "Vidrio", "category": "processed", "unit": "ud"},
    "metal_parts": {"name": "Piezas metálicas", "category": "processed", "unit": "ud"},
    "circuit": {"name": "Circuito", "category": "technology", "unit": "ud"},
    "battery": {"name": "Batería", "category": "technology", "unit": "ud"},
    "smartphone": {"name": "Teléfono", "category": "device", "unit": "ud"}
}

const RECIPES := {
    "plaster": {"inputs": {"gypsum": 2, "water": 1}, "output": {"plaster": 2}},
    "basic_brick": {"inputs": {"sand": 2, "water": 1}, "output": {"brick": 1}}
}
