local O = X.out
O.reset()
local D, R, rows, _, advance = O.inspect()
local v = D.campaign
local p = { x = 1, y = 2, z = 3 }
local function press(tab, label, loc)
    R.tab = tab
    for _, r in rows() do
        if r.run and r.name:find(label, 1, true) then
            r.run("player", loc or p)
            return
        end
    end
    error(label)
end
S.held, S.siege, S.horde, S.interior = nil, nil, nil, 0
O.campaign("player", p, 1)
for i = 1, 13 do
    press(15, "Assunto")
    assert(#rows() > 3 and R.guide == i % 13 + 1)
end
press(15, "anterior")
assert(R.guide == 13)
local cost = 3
vise.perf = {
    stats = function()
        return {
            scripts = {
                { name = "leonida_outbreak.luau", avg_ms = cost, max_ms = 4, memory_kb = 1024 },
            },
        }
    end,
}
O.sample(31)
assert(R.economy and O.limit() <= 6)
cost = 1
O.sample(31)
assert(not R.economy)
local baseline = copy(v.towns)
local safest, danger = 0, 0
local histories = {}
for seed = 1, 99 do
    local history = {}
    v.towns = copy(baseline)
    v.seed = seed
    for day = 1, 180 do
        D.time = 1200 * (day - 1)
        advance()
        O.regionDay(v)
        if day <= 7 then
            for _, town in v.towns do
                table.insert(history, town.stock)
            end
        end
        for _, t in v.towns do
            assert(
                t.pop >= 2
                    and t.pop <= 24
                    and t.stock >= 0
                    and t.stock <= 90
                    and t.risk >= 0
                    and t.risk <= 100
            )
            if day == 180 then
                if t.risk > 70 then
                    danger += 1
                else
                    safest += 1
                end
            end
        end
    end
    local key = table.concat(history, ",")
    assert(not histories[key], "duplicate first-week seed")
    histories[key] = true
end
assert(safest > 0 and danger > 0)
print(
    "OK | 13 guide sections, CPU control, 99 x 180 days; final sectors under/over 70 risk",
    safest,
    danger
)
v.towns = baseline
local native, ground, nearby, nearest = vise.native.call, ground_z, nearby_vehicles, X.nearest_car
ground_z = function()
    return 3
end
local spawned = {}
nearby_vehicles = function()
    return spawned
end
local brakes, drive, navRemoved, anchored, damage, seat = nil, 0, false, false, 0, nil
local m = "0x1234567890123456"
local sedan = "0xBF0A70C52349C98F"
local lead
vise.native.call = function(name, sig, h, ...)
    local args = { ... }
    if name == "PATH::GET_SAFE_COORD_FOR_PED" then
        local out = args[4]
        buffer.writef32(out, 0, h)
        buffer.writef32(out, 4, args[1])
        buffer.writef32(out, 8, args[2])
        return true
    elseif name == "PATH::ADD_NAVMESH_BLOCKING_OBJECT" then
        return 10
    elseif name == "PATH::REMOVE_NAVMESH_BLOCKING_OBJECT" then
        navRemoved = h == 10
    elseif name == "ENTITY::GET_ENTITY_MODEL" and h == "wreck" then
        return sedan
    elseif name == "ENTITY::GET_ENTITY_COORDS" and h == "wreck" then
        return 21, 8, 3
    elseif name == "ENTITY::GET_ENTITY_COORDS" and h == "convoy" then
        return 28, 3, 3
    elseif name == "STREAMING::HAS_MODEL_LOADED" then
        return true
    elseif name == "VISE::_CREATE_VEHICLE" then
        return 1
    elseif name == "VEHICLE::SET_VEHICLE_ENGINE_HEALTH" then
        damage += 1
    elseif name == "ENTITY::GET_ENTITY_SPEED" then
        return 0
    elseif name == "ENTITY::IS_ENTITY_IN_WATER" then
        return true
    elseif name == "VEHICLE::SET_BOAT_ANCHOR" then
        anchored = args[1]
    elseif name == "VEHICLE::SET_VEHICLE_HANDBRAKE" then
        brakes = args[1]
    elseif name == "PED::GET_VEHICLE_PED_IS_USING" then
        return lead
    elseif name == "VEHICLE::GET_DRIVER_OF_VEHICLE" then
        return seat
    elseif name == "PED::SET_PED_INTO_VEHICLE" then
        seat = h
    elseif name == "TASK::TASK_VEHICLE_DRIVE_TO_COORD" then
        drive += 1
    elseif name == "VEHICLE::GET_VEHICLE_ENGINE_HEALTH" then
        return 0.91
    end
    return native(name, sig, h, ...)
end
local b = { x = 1, y = 2, z = 3, angle = 90, kind = "muro", hp = 1, model = m }
local e = { h = "prop" }
assert(O.overlap(b, copy(b)))
local far = copy(b)
far.x = 50
assert(not O.overlap(b, far))
O.navigation(b, e)
assert(e.nav == 10)
b.open = true
O.navigation(b, e)
assert(navRemoved and not e.nav)
v.posts = { { x = 1, y = 2, z = 3, power = 0 } }
D.power = 72
D.builds = { { x = 2, y = 2, z = 3, kind = "solar", hp = 1 } }
S.night = false
O.postPower(p, 1)
assert(v.posts[1].power == 1 and D.power == 72 and O.powerGrid(far) == D)
D.builds = {}
local q = { x = 21, y = 2, z = 3 }
spawned = { "wreck" }
O.wreck(copy(q), 1, p)
assert(not R.wreck and damage == 0)
spawned = {}
O.wreck(q, 4, p)
assert(R.wreck and q.accident)
spawned = { "wreck" }
O.wreck(q, 4, p)
assert(not R.wreck and damage == 1 and R.links.wreck.engine == 24)
spawned = {}
print("OK | obstacle removal, isolated grid, overlap and accident ownership")
local clips = {}
vise.anim = {
    play = function(h, dict, name, opts)
        assert(dict == "lo_outbreak" and opts.duration_ms > 0)
        table.insert(clips, name)
        return { status = "playing" }
    end,
    stop = function()
        table.insert(clips, "stop")
    end,
}
O.animate("z", { kind = "crawler" }, 10)
O.animate("z", { eating = S.clock + 4 }, 10)
O.stopClip("z")
assert(table.concat(clips, "-") == "crawl-stop-feed-stop")
O.broadcast(7)
assert(R.transmission == 7)
assert(O.dispatch(1, p))
press(12, "inacessivel")
assert(v.signal.rerouted)
v.signal.chapter = 1
O.cinema("player", v.signal.q)
assert(R.visitors.story and #R.stageProps == 5)
O.stopCinema()
assert(not R.stageProps and not R.visitors.story)
v.signal = nil
v.patrols = true
local t = v.towns[1]
t.x, t.y, t.z = p.x, p.y, p.z
R.diplomat = 1
assert(O.frontStart(1, 2))
local camp = t.camp
for i = 1, camp.guards do
    camp.dead[tostring(i)] = true
end
O.frontTick("player", p)
assert(t.owner == 2 and camp.captive and R.front == camp)
R.troops[9].ped, R.troops[9].model = "prisoner", m
D.rations = 4
press(5, "Libertar")
assert(not camp.captive and D.rations == 1 and not R.troops[9])
O.clearFront()
print("OK | crawl and feed, set, reroute, territorial victory and rescue")
O.motor("convoy", 0.82)
local c = R.links.convoy
assert(c.engine > 90 and c.engine < 92)
c.favorite = true
press(6, "designar motorista")
local a = R.visitors.convoy1
assert(a and O.inFleet(c))
a.ped, a.model = "driver", m
O.fleetTick("player", p)
assert(brakes and seat == "driver")
lead = "lead"
O.fleetTick("player", p)
assert(not brakes and drive == 1 and c.fuel < 0.82)
lead = nil
O.fleetTick("player", p)
press(6, "Dispensar comboio")
assert(not brakes and not O.inFleet(c))
seat = nil
X.nearest_car = function()
    return "boat"
end
local boat = O.vehicle("boat")
boat.boat = true
D.materials, v.parts = 6, 3
press(6, "Base maritima")
press(6, "Ancorar")
assert(anchored and boat.haven and D.materials == 0 and v.parts == 0)
D.time += 91
O.fleetTick("player", p)
assert(boat.fresh == 1 and boat.battery == 97)
O.cleanup()
assert(not anchored)
ground_z, nearby_vehicles, vise.native.call, X.nearest_car = ground, nearby, native, nearest
print("OK | convoy driver, fuel, handbrake, boat, desalination and shutdown")
