extends Node
## Functional building registry: shops, homes, workplaces and public services.
signal building_registered(building_id: String, kind: String)
signal purchase_completed(shop_id: String, item_id: String, quantity: int)

var buildings: Dictionary = {}
var shop_stock: Dictionary = {}

func register_building(id: String, kind: String, world_position: Vector3, electricity_kw: float = 0.0) -> void:
    buildings[id] = {"kind": kind, "position": world_position, "electricity": maxf(0.0, electricity_kw), "open": true}
    if kind == "shop":
        shop_stock[id] = {}
    if electricity_kw > 0.0:
        get_node_or_null("/root/ElectricityGrid").register_consumer("building:" + id, electricity_kw, 6)
    building_registered.emit(id, kind)

func stock_shop(shop_id: String, item_id: String, quantity: int, price: float) -> void:
    if not shop_stock.has(shop_id):
        return
    shop_stock[shop_id][item_id] = {"quantity": maxi(0, quantity), "price": maxf(0.0, price)}

func buy(shop_id: String, item_id: String, quantity: int, wallet: Dictionary, inventory: Dictionary) -> bool:
    if quantity <= 0 or not shop_stock.has(shop_id) or not shop_stock[shop_id].has(item_id):
        return false
    if buildings.has(shop_id) and float(buildings[shop_id].electricity) > 0.0 and not bool(get_node_or_null("/root/ElectricityGrid").powered.get("building:" + shop_id, false)):
        return false
    var item: Dictionary = shop_stock[shop_id][item_id]
    var total := float(item.price) * quantity
    if int(item.quantity) < quantity or float(wallet.get("money", 0.0)) < total:
        return false
    wallet["money"] = float(wallet.get("money", 0.0)) - total
    inventory[item_id] = int(inventory.get(item_id, 0)) + quantity
    item.quantity = int(item.quantity) - quantity
    shop_stock[shop_id][item_id] = item
    purchase_completed.emit(shop_id, item_id, quantity)
    return true

func building_at(position: Vector3, radius: float = 5.0) -> String:
    for id in buildings:
        if buildings[id].position.distance_to(position) <= radius:
            return str(id)
    return ""
