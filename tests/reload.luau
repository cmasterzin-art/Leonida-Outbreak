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
