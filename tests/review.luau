-- Exercise the actual input and lifecycle callbacks against the host simulator.
local O = X.out
local d, r, rows = O.inspect()
local v = d.campaign
local p = { x = 1, y = 2, z = 3 }
local function step(n)
    for _ = 1, n do
        for _, tick in ticks do
            tick(1 / 30)
        end
    end
end
local function action(tab, label)
    r.tab = tab
    for _, item in rows() do
        if item.run and item.name:find(label, 1, true) then
            return item.run
        end
    end
end
vise.native.available = function()
    return true
end
step(50)
actions.toggle()
step(45)
assert(S.on and not S.outFault)
pressed = "K"
step(1)
pressed = "I"
step(1)
assert(r.visible and not S.open)
pressed = "J"
step(1)
assert(S.show_hud)
pressed = ""
actions.bag()
step(1)
assert(not r.visible and S.open)
close_bag(false)
S.safe = nil
d.builds = { { x = 1, y = 2, z = 3, kind = "solar", model = "test", hp = 3 } }
v.posts = { { x = 1, y = 2, z = 3, food = 0 } }
assert(O.canMove())
S.safe = copy(p)
assert(O.canMove())
v.posts = {}
assert(not O.canMove())
d.builds = {}
print("OK | exclusive panel, post before base, local structure protection")
local m = { name = "Ana", role = "medico", hp = 100, model = "test", trust = 50, xp = 0 }
O.enroll(m)
m.order, m.infection = 12, 15
d.members = { m }
d.nextFood = 0
d.rations, d.materials = 77, 73
v.mode = 12
v.nextSocial = 0
local skill = m.skill
O.tick("player", 0.7)
assert(not action(5, "Pacto de defesa") and not action(5, "Negociar tregua"))
assert(d.rations == 77 and d.materials == 73 and m.infection == 15 and m.skill == skill)
r.order = 5
action(3, "Aplicar ordem")("player", p)
assert(not m.away)
O.succession("player")
assert(#d.members == 1 and not v.avatar)
d.members = {}
v.mode = 2
for i = 1, 7 do
    d.day = i
    S.bag.items = { { id = "snack", x = 0, y = 0, n = 1 } }
    O.succession("player")
end
assert(#v.fallen == 6 and v.fallen[1].day == 2)
action(7, "Mochila 6/6")("player", p)
assert(r.fallenIndex == 1)
local f = v.fallen[1]
O.corpse("carrier", { heir = f })
assert(f.cleared and not v.fallen[6].cleared)
action(7, "Recuperar mochila")("player", p)
assert(S.open and S.box.items == f.items)
close_bag(true)
print("OK | Alone, supply overflow, six selectable legacy bags and carrier identity")
local fuel = 0.12
X.nearest_car = function()
    return "sedan"
end
X.petrol = function()
    return 1, fuel
end
X.set_fuel = function(_, amount)
    fuel = amount
    return true
end
O.motor("sedan", 0.12)
local c = r.links.sedan
assert(X.use_can("player"))
assert(c.fuel == fuel and c.fuel > 0.12)
X.set_fuel = function()
    return false
end
assert(not X.use_can("player"))
r.links.sedan = nil
local native = vise.native.call
local dead = false
local activations = 0
vise.native.call = function(name, sig, h, ...)
    if name == "VEHICLE::GET_DRIVER_OF_VEHICLE" then
        return "occupied"
    end
    if name == "PED::IS_PED_DEAD_OR_DYING" and h == "player" then
        return dead
    end
    if name == "POPULATION::_CLEAR_AMBIENT_ROAD_POPULATION" then
        activations += 1
    end
    return native(name, sig, h, ...)
end
action(6, "Vincular")("player", p)
assert(r.links.sedan ~= c)
print("OK | refuel, failed can and occupied vehicle protection")
v.mode, v.hardcore = 3, true
dead = true
step(1)
assert(db.outbreak1.campaign.ended and v.ended)
step(4)
assert(not S.on)
dead = false
actions.toggle()
step(2)
assert(not S.on and activations == 0)
S.my_car_model = "test"
actions.reset()
step(1)
assert(v.ended)
actions.reset()
step(2)
local new = O.inspect()
assert(not new.campaign.ended and not S.safe and not S.my_car_model and not S.was_dead)
assert(not db.outbreak1.campaign.ended)
actions.toggle()
step(40)
assert(S.on and not S.outFault and not new.campaign.deaths)
print("OK | hardcore death committed before respawn, restart gate, two-step reset")
vise.native.available = function()
    return false
end
new.materials = 37
unload("shutdown")
assert(db.outbreak1.materials == 37)
S.held = { it = { id = "kit" } }
new.materials = 50
unload("shutdown")
assert(db.outbreak1.materials == 37)
print("OK | shutdown persists last tick and preserves held inventory")
