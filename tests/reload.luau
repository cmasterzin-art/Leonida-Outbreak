local first = boot()
local d, r = first.inspect()
first.motor("veh", 0.82)
first.motor("car", 0.20)
assert(first.dispatch(2, { x = 0, y = 0, z = 0 }))
local a = d.campaign.signal
first.signalTick(a.q, 1)
assert(a.step == 2 and first.save())
local second = boot()
local nextD, nextR, rows = second.inspect()
assert(nextD.campaign.signal.step == 2 and not nextR.links)
local garage = nextD.campaign.garage
assert(garage["LO-1"].fuel > garage["LO-2"].fuel)
local k = "lo_" .. nextD.campaign.bank .. "_garage_1"
local backup = copy(db[k])
db[k]["LO-2"] = nil
local ok, err = pcall(boot)
assert(not ok and tostring(err):find("Pagina incompleta"))
db[k] = backup
second.reset()
local setter = vise.storage.set
vise.storage.set = function(name, value)
    if name == "outbreak1" then
        return false
    end
    return setter(name, value)
end
assert(not second.save())
vise.storage.set = setter
local recovered = boot()
assert(recovered.inspect().campaign.garage["LO-2"])
print("OK | cold reload mid-mission, partial-page rejection, interrupted reset")

local old = copy(db.outbreak1)
local v = old.campaign
local prefix = "lo_" .. v.bank .. "_"
old.schema = 2
v.regionPage = nil
v.towns = copy(db[prefix .. "regions"])
for _, k in
    { "survival", "cane", "bag", "mycar", "stash", "locker", "safehouse", "mycar_fuel", "config" }
do
    db[k] = copy(db[prefix .. "state_" .. k])
end
db.bag = { level = 1, items = { { id = "kit", x = 0, y = 0 } } }
db[prefix .. "garage_1"]["LO-2"].hold.items = "snack,0,0,0,2"
db.outbreak1 = old
local upgraded = boot()
local state = upgraded.inspect()
assert(state.schema == 3 and state.campaign.signal.step == 2 and upgraded.save())
assert(state.campaign.garage["LO-2"].hold.items[1].n == 2)
local active = db.outbreak1.campaign.bank
assert(active ~= v.bank and db.outbreak1.schema == 3)
local bag = "lo_" .. active .. "_state_bag"
assert(db[bag].items[1].id == "kit")
local before = state.rations
state.rations += 7
upgraded.base.bag.items = {}
vise.storage.set = function(k, val)
    if k:find("_state_bag") then
        return false
    end
    return setter(k, val)
end
assert(not upgraded.save())
vise.storage.set = setter
assert(db.outbreak1.campaign.bank == active and boot().inspect().rations == before)
db[bag] = nil
local success, reason = pcall(boot)
assert(not success and tostring(reason):find("Estado ausente: bag", 1, true))
print("OK | schema 2 -> 3, legacy inventory, failed bag write and missing active bag")
db[bag] = false
success, reason = pcall(boot)
assert(not success and tostring(reason):find("Inventario ausente: bag", 1, true))
db[bag] = { level = 1, items = {} }
local regions = "lo_" .. active .. "_regions"
db[regions][1].camp =
    { owner = 1, guards = 1, x = 1, y = 2, z = 3, battle = { enemy = 99, n = 2, untilTime = 110 } }
success, reason = pcall(boot)
assert(not success and tostring(reason):find("Batalha invalida", 1, true))
print("OK | reject invalid active inventory and unknown battle faction before play")
