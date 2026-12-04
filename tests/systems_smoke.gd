extends SceneTree

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var power_script = preload("res://scripts/electricity_grid.gd")
    var power = power_script.new()
    power.register_generator("solar", 5.0)
    power.register_consumer("home", 4.0, 10)
    power.register_consumer("shop", 3.0, 2)
    power.tick(1.0)
    assert(power.powered["home"] == true)
    assert(power.powered["shop"] == false)

    var backup = power_script.new()
    backup.register_battery("backup", 10.0, 10.0, 2.0)
    backup.register_consumer("clinic", 1.0, 10)
    backup.tick(1.0)
    assert(backup.powered["clinic"] == true)
    assert(is_equal_approx(backup.batteries["backup"].charge, 9.0))

    var services_script = preload("res://scripts/building_services.gd")
    var services = services_script.new()
    services.register_building("market", "shop", Vector3.ZERO)
    services.stock_shop("market", "bread", 4, 2.0)
    var wallet := {"money": 10.0}
    var inventory := {}
    assert(services.buy("market", "bread", 2, wallet, inventory))
    assert(inventory["bread"] == 2)
    assert(is_equal_approx(wallet["money"], 6.0))

    var transit_script = preload("res://scripts/transit_network.gd")
    var transit = transit_script.new()
    transit.add_stop("north", Vector3.ZERO)
    transit.add_stop("south", Vector3(100, 0, 0))
    assert(transit.create_route("bus_1", ["north", "south"], 1.5))
    assert(transit.get_route_position("bus_1", 0.5).distance_to(Vector3(50, 0, 0)) < 0.01)

    var industry_script = preload("res://scripts/industrial_expansion.gd")
    var industry = industry_script.new()
    var factory_inventory := {"limestone": 3, "coal": 1}
    assert(industry.start_job("cement_plant", "cement", factory_inventory))
    assert(factory_inventory["limestone"] == 0)
    var factory_stores := {"cement_plant": {}}
    industry.tick(50.0, factory_stores)
    assert(factory_stores["cement_plant"]["cement"] == 2)

    var studio_script = preload("res://scripts/os_studio.gd")
    var studio = studio_script.new()
    studio.create_project("test_os", "Test OS")
    var components := {"glass": 1, "circuit": 1}
    assert(studio.add_component("test_os", "home_screen", Vector2(40, 40), components))
    assert(studio.compile_project("test_os").ok)
    assert(studio.connect_components("test_os", "home_screen_0", "home_screen_0") == false)

    print("MINEPOYAS_SYSTEMS_SMOKE_OK")
    quit()
