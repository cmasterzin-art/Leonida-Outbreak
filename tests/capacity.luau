-- Emit a synthetic large campaign as JSON for the real VISE host storage test.
local function encode(value)
    if type(value) == "string" then
        assert(not value:find("[%c]"))
        return '"' .. value:gsub("\\", "\\\\"):gsub('"', '\\"') .. '"'
    end
    if type(value) ~= "table" then
        return tostring(value)
    end
    local parts = {}
    if #value > 0 then
        for _, v in ipairs(value) do
            table.insert(parts, encode(v))
        end
        return "[" .. table.concat(parts, ",") .. "]"
    end
    for key, v in value do
        table.insert(parts, encode(tostring(key)) .. ":" .. encode(v))
    end
    return "{" .. table.concat(parts, ",") .. "}"
end
local O = X.out
local d, r = O.inspect()
local v = d.campaign
O.campaign("player", { x = 1, y = 2, z = 3 }, 1)
for i = 1, 6 do
    local m = { role = "medico", hp = 100, name = "Ana", trust = 50, xp = 0, model = "test" }
    O.enroll(m)
    table.insert(d.members, m)
end
for i = 1, 20 do
    d.builds[i] = {
        kind = "muro",
        hp = 12,
        maxHp = 12,
        level = 3,
        model = "0x0123456789ABCDEF",
        x = i,
        y = 1,
        z = 3,
        angle = 90,
        cost = 4,
        lift = 0,
    }
end
for i = 1, 767 do
    local items = {}
    for j = 0, 23 do
        items[j + 1] = { id = "snack", x = j % 6, y = j // 6, n = 3, r = j % 2 == 0 }
    end
    v.depots[tostring(i)] = { items = items }
end
for i = 1, 48 do
    O.motor("car" .. i, 0.8)
    local c = r.links["car" .. i]
    c.favorite, c.mobile, c.kitchen, c.radiator, c.armor = true, true, true, true, 100
    c.hold.w = 10
    for j = 1, 50 do
        c.hold.items[j] = { id = "snack", x = (j - 1) % 10, y = math.floor((j - 1) / 10), n = 1 }
    end
end
for i = 1, 3 do
    assert(O.save())
end
assert(r.writes == 1, "unchanged pages were rewritten")
local _, _, _, restore = O.inspect()
d.campaign = copy(db.outbreak1.campaign)
restore()
assert(not d.campaign.depots["767"].items and O.remaining(767))
assert(O.depot({ idx = 767, place = { name = "shop" } }))
local restored = S.shops[767].box.items
assert(
    restored[1].r
        and not restored[2].r
        and restored[24].n == 3
        and restored[24].x == 5
        and restored[24].y == 3
)
assert(d.campaign.garage["LO-48"].hold.items[50].x == 9)
local data = encode(db)
assert(#data <= 262144)
print(data)
