-- Raw handles stay in R. Cars only observed in passing are transient.
local function links()
    R.links = R.links or {}
    return R.links
end
local function owned(id)
    for h, c in links() do
        if c.id == id then
            return h
        end
    end
    return nil
end
local function pin(c)
    if c.id then
        return true
    end
    local v = D.campaign
    local n = 0
    for _ in v.garage do
        n += 1
    end
    if n >= 48 then
        toast("Garagem cheia. Libere um registro vazio")
        return false
    end
    repeat
        v.carSerial = (v.carSerial or 0) + 1
        c.id = "LO-" .. v.carSerial
    until not v.garage[c.id]
    v.garage[c.id] = c
    return true
end
local function registryRows(row)
    local v = D.campaign
    local ids = {}
    for id in v.garage do
        table.insert(ids, id)
    end
    table.sort(ids)
    local id = ids[R.carIndex or 1] or ids[1]
    local saved = v.garage[id]
    row("Proximo: " .. (R.car and R.car.id or "sem registro") .. " | Registrar", function(me)
        local h = X.nearest_car(me, 5)
        local c = h and O.vehicle(h)
        if c and pin(c) then
            R.car = c
            toast(c.id)
        end
    end)
    if not saved then
        return
    end
    row("Registro " .. id .. " / carga " .. #saved.hold.items, function()
        R.carIndex = (table.find(ids, id) or 1) % #ids + 1
    end)
    row("Vincular ao veiculo proximo do mesmo modelo", function(me)
        local h = X.nearest_car(me, 5)
        local c = h and O.vehicle(h)
        if
            not c
            or c.id
            or owned(id)
            or driver_of(h)
            or vehicle_of(me) == h
            or R.delivery
            or (saved.model or id) ~= c.model
        then
            toast("Use outro carro livre do modelo original")
            return
        end
        saved.model, saved.id, saved.prev = c.model, id, nil
        saved.pos, saved.seen = c.pos, D.time
        links()[h], R.car = saved, saved
        if saved.fuel then
            O.applyFuel(h, saved.fuel)
        end
        record("Veiculo recuperado " .. id)
    end)
    O.convoyRow(row, id, saved)
    row("Entrega experimental a 7 m / garagem", function(me, p)
        O.requestDelivery(me, p, id, saved)
    end)
    row("Favorito: " .. (saved.favorite and "sim" or "nao"), function()
        if O.inFleet(saved) then
            toast("Dispense o motorista ou solte a ancora")
            return
        end
        saved.favorite = not saved.favorite
    end)
    row("Marcar ultima posicao", function()
        if saved.pos then
            mark(saved.pos, id)
        end
    end)
    row("Liberar registro vazio sem melhorias", function()
        if
            R.delivery
            or O.inFleet(saved)
            or saved.radiator
            or #saved.hold.items > 0
            or saved.mobile
            or saved.favorite
            or (saved.armor or 0) > 0
        then
            toast("Registro protegido")
            return
        end
        v.garage[id], saved.id, R.registryFull = nil, nil, nil
        R.carIndex = 1
    end)
end
