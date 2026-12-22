-- VISE 0.9.1 limits each key to 1024 value nodes. Store inventories compactly,
-- split maps into bounded pages and commit the new index after writing all pages.
local function legacyPack(items)
    local a = {}
    for _, it in items do
        table.insert(
            a,
            string.format("%s,%d,%d,%d,%d", it.id, it.x, it.y, if it.r then 1 else 0, it.n or 1)
        )
    end
    return table.concat(a, ";")
end
-- Append only. Each three printable bytes preserve item, rotation, x, y
-- and stack size. The old text format remains readable for prior saves.
local codes = string.split(
    "acqua bibita snack scatoletta crocchette razione medicine bende kit munizioni zaino borsone contanti stracci alcol nastro tanica tanica_vuota rottami polvere attrezzi esca acqua_sporca stufato energetica",
    " "
)
local indices = {}
for i, id in codes do
    indices[id] = i
end
local function packItems(items)
    local parts = { "~" }
    for _, it in items do
        local id = indices[it.id]
        local n = it.n or 1
        if
            not id
            or id > 28
            or n < 1
            or n > 12
            or it.x < 0
            or it.y < 0
            or it.x >= 16
            or it.y >= 16
        then
            return legacyPack(items)
        end
        local value = (n - 1) * 256 + it.y * 16 + it.x
        parts[#parts + 1] =
            string.char(34 + id + (if it.r then 28 else 0), 35 + value // 56, 35 + value % 56)
    end
    return table.concat(parts)
end
local function unpackItems(s)
    if s:sub(1, 1) == "~" then
        assert(#s % 3 == 1, "Inventario truncado")
        local result = {}
        for i = 2, #s, 3 do
            local id, a, b = string.byte(s, i, i + 2)
            local value = (a - 35) * 56 + b - 35
            local name = codes[(id - 35) % 28 + 1]
            assert(
                name
                    and ITEMS[name]
                    and id >= 35
                    and id <= 90
                    and a >= 35
                    and a <= 90
                    and b >= 35
                    and b <= 90
                    and value < 3072,
                "Inventario invalido"
            )
            result[#result + 1] = {
                id = name,
                r = id >= 63,
                x = value % 16,
                y = value // 16 % 16,
                n = 1 + value // 256,
            }
        end
        return result
    end
    local items = {}
    for id, x, y, r, n in s:gmatch("([%w_]+),(%d+),(%d+),(%d+),(%d+)") do
        if ITEMS[id] then
            table.insert(
                items,
                { id = id, x = tonumber(x), y = tonumber(y), r = r == "1", n = tonumber(n) }
            )
        end
    end
    assert(legacyPack(items) == s, "Inventario corrompido")
    return items
end
local function restorePages()
    local v = D.campaign
    if not v or not v.pages then
        return
    end
    assert(v.bank == 1 or v.bank == 2, "Banco invalido")
    if v.regionPage then
        v.towns = vise.storage.get("lo_" .. v.bank .. "_regions")
        assert(type(v.towns) == "table" and #v.towns == 7, "Pagina regional ausente")
    end
    for _, name in { "garage", "depots", "fallen" } do
        local n = v.pages[name]
        assert(type(n) == "number" and n >= 0 and n <= 512 and n % 1 == 0, "Indice invalido")
        local data = {}
        for i = 1, n do
            local page = vise.storage.get("lo_" .. v.bank .. "_" .. name .. "_" .. i)
            assert(
                type(page) == "table" and next(page) ~= nil,
                "Pagina de campanha ausente: " .. name
            )
            for k, entry in page do
                if name == "depots" then
                    -- Validate the compact representation without allocating a
                    -- table per item. Unpack only when the shop is visited.
                    local s = if type(entry) == "string" then entry else entry.items
                    if s:sub(1, 1) == "~" then
                        assert(#s % 3 == 1 and not s:find("[^#-Z]", 2), "Deposito invalido")
                        for offset = 2, #s, 3 do
                            local id, a, b = string.byte(s, offset, offset + 2)
                            assert(
                                codes[(id - 35) % 28 + 1] and (a - 35) * 56 + b - 35 < 3072,
                                "Item invalido"
                            )
                        end
                    else
                        s = packItems(unpackItems(s))
                    end
                    entry = { packed = s }
                else
                    local box = entry.hold or entry
                    box.items = unpackItems(box.items)
                end
                local id = if name == "fallen" then tonumber(k) else k
                assert(id and not data[id], "Registro duplicado")
                data[id] = entry
            end
        end
        if v.entries then
            local total = 0
            for _ in data do
                total += 1
            end
            assert(total == v.entries[name], "Pagina incompleta: " .. name)
            if name == "fallen" then
                assert(total <= 6, "Mochilas em excesso")
                for id = 1, total do
                    assert(data[id], "Indice de mochila invalido")
                end
            end
        end
        v[name] = data
    end
end
restorePages()
-- A set rewrites the complete JSON on disk. Skip unchanged pages in
-- the inactive bank, comparing against the actual store, not a stale cache.
local function equal(a, b)
    if a == b then
        return true
    end
    if type(a) ~= "table" or type(b) ~= "table" then
        return false
    end
    for k, v in a do
        if not equal(v, b[k]) then
            return false
        end
    end
    for k in b do
        if a[k] == nil then
            return false
        end
    end
    return true
end
local function persist(base)
    O.stash()
    local snapshot = table.clone(D)
    local v = table.clone(D.campaign)
    snapshot.campaign = v
    v.pages, v.entries = {}, {}
    v.bank = if D.campaign.bank == 1 then 2 else 1
    local prefix = "lo_" .. v.bank .. "_"
    local writes = 0
    local function write(key, value)
        if equal(value, vise.storage.get(key)) then
            return
        end
        assert(vise.storage.set(key, value), "Falha ao gravar " .. key)
        writes += 1
    end
    for key, value in base do
        write(prefix .. "state_" .. key, value)
    end
    write(prefix .. "regions", v.towns)
    v.towns, v.regionPage = nil, true
    for name, limit in { garage = 24, depots = 180, fallen = 6 } do
        local page, n = {}, 0
        v.pages[name], v.entries[name] = 0, 0
        local function flush()
            if n == 0 then
                return
            end
            v.pages[name] += 1
            local key = "lo_" .. v.bank .. "_" .. name .. "_" .. v.pages[name]
            write(key, page)
            page, n = {}, 0
        end
        for k, item in v[name] do
            local entry = table.clone(item)
            if entry.hold then
                entry.hold = table.clone(entry.hold)
            end
            local box = entry.hold or entry
            if name == "depots" then
                page[tostring(k)] = item.packed or packItems(item.items)
            else
                box.items = packItems(box.items)
                page[tostring(k)] = entry
            end
            v.entries[name] += 1
            n += 1
            if n == limit then
                flush()
            end
        end
        flush()
        v[name] = nil
    end
    assert(vise.storage.set("outbreak1", snapshot), "Falha ao gravar a campanha")
    D.campaign.bank, D.campaign.pages, D.campaign.entries = v.bank, v.pages, v.entries
    R.writes = writes + 1
    if vise.storage.keys and vise.storage.remove then
        for _, key in vise.storage.keys() do
            local name, index = key:match("^lo_" .. v.bank .. "_(%a+)_(%d+)$")
            if name and v.pages[name] and tonumber(index) > v.pages[name] then
                vise.storage.remove(key)
            end
        end
    end
end
function O.save()
    return save_state()
end
function O.commit(base)
    if S.held or S.handingOff then
        return false
    end
    local ok, err = pcall(persist, base)
    R.saveError = not ok
    if not ok then
        log(tostring(err))
        toast("Falha ao salvar. Consulte vise.log")
    end
    return ok
end
