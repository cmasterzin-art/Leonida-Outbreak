local O = X.out
O.reset()
local D, R, rows, restore, advance, weather, event, social = O.inspect()
local v = D.campaign
local p = { x = 1, y = 2, z = 3 }
local function press(tab, label, q)
    R.tab = tab
    for _, item in rows() do
        if item.name:find(label, 1, true) and item.run then
            item.run("player", q or p)
            return
        end
    end
    error("missing action " .. label)
end
S.siege, S.horde, S.held = nil, nil, nil
v.parts, D.rations, D.materials = 30, 30, 30
S.bag.items = { { id = "kit", x = 0, y = 0, n = 1 } }
for i = 1, 12 do
    assert(O.dispatch(i, p))
    local a = v.signal
    event(1, p)
    assert(not v.event)
    O.signalTick(a.q, 1)
    assert(a.step == 2)
    if i == 3 then
        O.cleanup()
    end
    O.signalTick(a.q, 32)
    if v.signal then
        if table.find({ 6, 8, 9, 11 }, i) then
            press(12, "Entregar", a.q)
        else
            press(12, "Recolher", a.q)
            assert(a.step == 3)
            O.signalTick(p, 1)
        end
    end
    assert(not v.signal and v.solved == i)
end
assert(O.dispatch(1, p))
D.time += 361
O.signalTick(p, 1)
assert(not v.signal and v.solved == 12)
assert(O.save())
print("OK | radio: 12 routes, deliveries, exclusion and timeout")
for chapter = 1, 5 do
    press(13, "Investigar")
    local a = v.signal
    assert(a.chapter == chapter)
    O.signalTick(a.q, 1)
    if chapter == 3 then
        O.cleanup()
    end
    O.signalTick(a.q, 35)
    if v.signal then
        press(12, "Recolher", a.q)
        O.signalTick(p, 1)
    end
    assert(v.evidence)
    press(13, ({ "Transmitir", "Compartilhar", "Avisar", "Publicar", "Abrir o canal" })[chapter])
    assert(v.chapter == chapter and not v.evidence)
end
assert(O.save())
D.campaign = copy(db.outbreak1.campaign)
restore()
v = D.campaign
assert(v.public == 5 and v.decisions == "11111")
D.builds = { { kind = "enfermaria", hp = 4 } }
D.members = { { infection = 50 }, { infection = 0 } }
D.infection = 10
press(13, "Divulgar")
assert(v.ending == "Tratamento aberto" and D.infection == 0 and D.members[1].infection == 0)
v.ending = nil
press(13, "Ficar")
assert(v.ending == "Portas abertas")
v.ending = nil
press(13, "Enviar")
assert(v.ending == "A travessia")
v.ending, v.public = nil, 0
press(13, "Desligar")
assert(v.ending == "Silencio no cais")
D.members, D.builds = {}, {}
print("OK | investigation, restore, decisions and four endings")
S.interior = 0
local far = { x = 301, y = 2, z = 3 }
press(4, "Fundar", far)
assert(#v.posts == 1 and O.buildZone(far))
press(4, "Depositar", far)
assert(v.posts[1].food == 2)
S.hunger = 0
press(4, "Comer no posto", far)
assert(S.hunger == 35)
v.mode = 10
assert(not O.buildZone(p) and O.buildZone(far))
v.mode = 11
O.campaign("player", p, 1)
assert(S.bo.on)
v.mode = 16
for i, t in v.towns do
    O.campaign("player", t, 1)
    assert(v.miles == i)
end
v.mode = 2
local car = O.vehicle("car")
local originalCar, originalCall = X.nearest_car, vise.native.call
X.nearest_car = function()
    return "car"
end
vise.native.call = function(name, ...)
    if name == "ENTITY::GET_ENTITY_SPEED" then
        return 0
    end
    return originalCall(name, ...)
end
car.mobile = true
press(6, "Instalar cozinha")
assert(car.kitchen)
press(6, "Cozinhar")
assert(S.hunger == 75)
press(6, "Reforcar radiador")
assert(car.radiator)
X.nearest_car, vise.native.call = originalCar, originalCall
local m = { role = "medico", hp = 100, name = "Ana", trust = 50, xp = 0, model = "test" }
D.members = { m }
O.enroll(m)
assert(O.dispatch(12, p, m))
assert(m.away and m.distress)
O.signalTick(v.signal.q, 1)
press(12, "Recolher", v.signal.q)
O.signalTick(p, 1)
assert(not m.away and not m.distress and m.trust == 65)
print("OK | post, modes, seven stops, mobile kitchen, resident rescue")
v.adaptive = true
for day = 1, 120 do
    D.time = day * 1200
    O.campaign("player", p, 1)
    assert(v.simDay == day + 1 and v.pressure >= 0.55 and v.pressure <= 1.55)
    for _, t in v.towns do
        assert(t.stock >= 0 and t.pop >= 2)
    end
end
for i = 1, 20 do
    table.insert(D.builds, {
        kind = "muro",
        model = "test",
        level = 3,
        hp = 8,
        maxHp = 12,
        lift = 0,
        angle = 45,
        x = i,
        y = 2,
        z = 3,
        cost = 4,
        open = false,
    })
end
for i = 2, 6 do
    local member = copy(m)
    member.id = i
    table.insert(D.members, member)
end
for i = 2, 48 do
    O.motor("car" .. i, 0.8)
end
assert(O.save())
print(
    "OK | 120 daily transitions, 6 residents, 20 structures, 48 cars; root nodes",
    size(db.outbreak1, 0)
)
local oldNearby, oldGround = nearby_vehicles, ground_z
local spawned, requests = {}, 0
nearby_vehicles = function()
    return spawned
end
ground_z = function()
    return p.z
end
vise.native.call = function(name, sig, h, ...)
    if name == "ENTITY::GET_ENTITY_FORWARD_VECTOR" then
        return 1, 0, 0
    end
    if name == "ENTITY::GET_ENTITY_COORDS" and h == "delivery" then
        return 8, 2, 3.5
    end
    if name == "STREAMING::HAS_MODEL_LOADED" then
        return true
    end
    if name == "VISE::_CREATE_VEHICLE" then
        requests += 1
        if requests == 1 then
            return 0
        end
        return 1
    end
    return originalCall(name, sig, h, ...)
end
D.builds = { { kind = "garagem", x = 1, y = 2, z = 3, hp = 8 } }
R.links = {}
car.favorite = true
O.requestDelivery("player", p, car.id, car)
assert(R.delivery)
for i = 1, 4 do
    O.deliveryTick("player", p)
end
assert(requests == 2)
spawned = { "delivery" }
O.deliveryTick("player", p)
assert(not R.delivery and R.links.delivery == car)
O.requestDelivery("player", p, car.id, car)
assert(not R.delivery)
nearby_vehicles, ground_z, vise.native.call = oldNearby, oldGround, originalCall
print("OK | garage queue busy, single accepted request, rebind, duplicate refused")
O.reset()
D, R, rows = O.inspect()
v = D.campaign
D.materials = 40
R.visible = true
S.in_safe = false
press(4, "Amostra 3D")
assert(R.sample and D.materials == 40)
press(4, "Cancelar amostra")
assert(not R.sample and D.materials == 40)
press(4, "Amostra 3D")
local sample = R.sample
local prop = R.props[sample]
prop.h = "sample"
vise.native.call = function(k, sig, h, ...)
    if k == "ENTITY::GET_ENTITY_MODEL" and h == "sample" then
        return sample.model
    end
    return originalCall(k, sig, h, ...)
end
press(4, "Confirmar amostra")
assert(not R.sample and #D.builds == 1 and D.materials == 38)
vise.native.call = originalCall
v.scenery = true
v.nextEvent = D.time + 300
O.campaign("player", p, 1)
local site = v.towns[R.zone].site
assert(site and not site.found)
R.zone = 1
for _, t in v.towns do
    t.site = site
end
O.campaign("player", site, 1)
assert(site.found)
local total = D.rations + D.materials + v.parts
O.campaign("player", site, 1)
assert(total == D.rations + D.materials + v.parts)
v.ambush = true
assert(O.lieLow({ kind = "sleeper" }) and not O.lieLow({ kind = "sleeper", risen = true }))
C.RISE = true
assert(O.disturbed("z", { waitForPlayer = true }, 1, 2, 3))
assert(not O.disturbed("z", { waitForPlayer = true }, 100, 2, 3))
local native = vise.native.call
vise.native.call = function(k, sig, h, a, ...)
    if k == "PED::GET_PED_LAST_DAMAGE_BONE" then
        buffer.writei32(a, 0, 7)
        return true
    end
    if k == "ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME" then
        return 7
    end
    return native(k, sig, h, a, ...)
end
local z = { kind = "normal", lastHp = 215, aware = false }
O.track("z", z, "player", 12, 1, 2, 3, 12, 2, 3)
assert(z.kind == "crawler")
vise.native.call = native
S.bag.items = { { id = "acqua", x = 1, y = 1, n = 2 } }
local set = vise.storage.set
vise.storage.set = function(k, t)
    if k:match("_state_bag$") then
        return false
    end
    return set(k, t)
end
save_state()
assert(R.saveError)
vise.storage.set = set
save_state()
assert(not R.saveError)
print("OK | preview, discoveries, ambush, leg damage, base save error and retry")

-- Exercise mode rules and the controller path, not just their menu entries.
O.reset()
D, R, rows = O.inspect()
v = D.campaign
v.mode = 9
D.time = 0
advance()
assert(O.roads() == 0.8 and O.limit() <= 2)
D.time = 4 * 1200
advance()
assert(O.roads() == 0)
v.mode = 12
local before = #D.members
O.action("hire")
assert(#D.members == before)
v.mode = 13
S.night, S.in_safe, S.horde, S.siege = true, false, nil, nil
D.time = 6 * 1200
O.campaign("player", p, 1)
assert(v.bloodDay == 7 and S.horde)
S.horde = nil
O.campaign("player", p, 1)
assert(not S.horde)
v.mode = 14
advance()
assert(v.scarcity == 0.15 and v.factor == 2)
O.succession("player")
assert(v.ended and S.want_on == false)
O.reset()
D, R, rows = O.inspect()
v = D.campaign
v.mode = 15
for i = 1, 100 do
    if v.bitten then
        break
    end
    O.wound()
end
assert(v.bitten == D.time + 90)
O.cure("kit")
assert(v.bitten)
O.succession("player")
assert(not v.bitten and v.deaths == 1)
local button, down = vise.input.pad_just_pressed, vise.input.pad_is_down
local testKey = "DPAD_UP"
vise.input.pad_just_pressed = function(k)
    return k == testKey
end
vise.input.pad_is_down = function(k)
    return k == "LB"
end
S.was_dead, S.talk = false, nil
O.input("player")
assert(R.visible)
testKey = "DPAD_LEFT"
O.input("player")
assert(R.tab == 15)
testKey = "B"
O.input("player")
assert(not R.visible)
vise.input.pad_just_pressed, vise.input.pad_is_down = button, down
print("OK | outbreak progression, isolation, blood moon, permanent death, bite and controller")
