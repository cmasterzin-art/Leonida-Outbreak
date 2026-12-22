-- Exercise the actual VISE callbacks and saved state migration with no running game.
local function run()
    local function step(n)
        for _ = 1, n do
            for _, f in ticks do
                f(1 / 30)
            end
        end
    end
    vise.native.available = function()
        return true
    end
    step(50)
    assert(actions.toggle, "menu")
    actions.toggle()
    step(420)
    assert(S.on and not S.outFault, "start")
    assert(db.outbreak1.time > 0 and db.outbreak1.rations == 17)
    assert(db.outbreak1.members[1].id)
    assert(db.outbreak1.campaign.mode == 2)
    local fraction = X.out.motor("car", 0.72)
    assert(fraction < 0.72)
    X.out.fix("car")
    local D, R, rows = X.out.inspect()
    local c = D.campaign.garage["LO-1"]
    assert(c and c.engine == 100 and c.armor == 0)
    R.car = c
    R.tab = 6
    D.materials = 12
    local findCar = X.nearest_car
    X.nearest_car = function()
        return "car"
    end
    rows()[6].run("player")
    X.nearest_car = findCar
    assert(c.armor == 30 and D.materials == 8)
    X.out.motor("twin", 0.55)
    local twin = D.campaign.garage["LO-2"]
    assert(twin ~= c and twin.armor == 0 and twin.fuel ~= c.fuel and twin.hold ~= c.hold)
    local write, bank = vise.storage.set, db.outbreak1.campaign.bank
    vise.storage.set = function(k, value)
        if k == "outbreak1" then
            return false
        end
        return write(k, value)
    end
    assert(not X.out.save() and R.saveError and db.outbreak1.campaign.bank == bank)
    vise.storage.set = write
    assert(X.out.save() and db.outbreak1.schema == 2)
    print("OK | twin vehicles, failure at commit, schema 2")
    D.campaign.mode = 7
    for checkpoint = 1, 3 do
        D.campaign.exit = { x = 1, y = 2, z = 3 }
        X.out.tick("player", 0.6)
        assert(D.campaign.evac == checkpoint)
    end
    step(3)
    assert(not S.on and db.outbreak1.campaign.ended)
    print(
        "OK | alpha migration, registered tick handlers, auto-save, vehicle wear and repairs, three checkpoints and exit"
    )
end
run()
