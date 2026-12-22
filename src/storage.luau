-- VISE 0.9.1 limits each key to 1024 value nodes. Store inventories compactly,
-- split maps into bounded pages and commit the new index after writing all pages.
local function packItems(items)
    local a = {}
    for _, it in items do
        table.insert(
            a,
            string.format("%s,%d,%d,%d,%d", it.id, it.x, it.y, if it.r then 1 else 0, it.n or 1)
        )
    end
    return table.concat(a, ";")
end
local function unpackItems(s)
    local items = {}
    for id, x, y, r, n in s:gmatch("([%w_]+),(%d+),(%d+),(%d+),(%d+)") do
        if ITEMS[id] then
            table.insert(
                items,
                { id = id, x = tonumber(x), y = tonumber(y), r = r == "1", n = tonumber(n) }
            )
        end
    end
    assert(packItems(items) == s, "Inventario corrompido")
    return items
end
local function restorePages()
    local v = D.campaign
    if not v or not v.pages then
        return
    end
    assert(v.bank == 1 or v.bank == 2, "Banco invalido")
    if v.regionPage then
        v.towns=vise.storage.get("lo_"..v.bank.."_regions")
        assert(type(v.towns)=="table" and #v.towns==7,"Pagina regional ausente")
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
                local box = entry.hold or entry
                box.items = unpackItems(box.items)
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
        end
        v[name] = data
    end
end
restorePages()
local function persist(base)
    O.stash()
    local snapshot = table.clone(D)
    local v = table.clone(D.campaign)
    snapshot.campaign = v
    v.pages, v.entries = {}, {}
    v.bank = if D.campaign.bank == 1 then 2 else 1
    local prefix = "lo_" .. v.bank .. "_"
    local writes = 0
    for key,value in base do
        assert(vise.storage.set(prefix.."state_"..key,value),"Falha ao gravar "..key)
        writes+=1
    end
    assert(vise.storage.set(prefix.."regions",v.towns),"Falha ao gravar regioes")
    writes+=1
    v.towns,v.regionPage=nil,true
    for name, limit in { garage = 24, depots = 180, fallen = 6 } do
        local page, n = {}, 0
        v.pages[name], v.entries[name] = 0, 0
        local function flush()
            if n == 0 then
                return
            end
            v.pages[name] += 1
            local key = "lo_" .. v.bank .. "_" .. name .. "_" .. v.pages[name]
            assert(vise.storage.set(key, page), "Sem espaco em " .. key)
            writes += 1
            page, n = {}, 0
        end
        for k, item in v[name] do
            local entry = table.clone(item)
            if entry.hold then
                entry.hold = table.clone(entry.hold)
            end
            local box = entry.hold or entry
            box.items = packItems(box.items)
            page[tostring(k)] = entry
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
    R.writes = writes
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
    if S.held then
        return false
    end
    local ok, err = pcall(persist,base)
    R.saveError = not ok
    if not ok then
        log(tostring(err))
        toast("Falha ao salvar. Consulte vise.log")
    end
    return ok
end
