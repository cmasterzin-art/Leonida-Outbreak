-- The host queues vehicle creation without returning an entity handle.
-- Never adopt a pre-existing vehicle or delete an ambiguous candidate.
local function finishDelivery(message)
    if R.delivery then
        call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", R.delivery.model)
        R.delivery = nil
        if message then
            toast(message)
        end
    end
end
local function requestDelivery(me, p, id, c)
    if
        not c.favorite
        or c.stripped
        or c.boat
        or not c.model
        or owned(id)
        or R.wreck
        or R.delivery
        or S.interior ~= 0
        or vehicle_of(me)
        or not closeTo(p, "garagem", 12)
        or D.time < (c.deliveryAt or 0)
    then
        toast("Favorito terrestre livre, a pe na garagem")
        return
    end
    local ok, fx, fy = call("ENTITY::GET_ENTITY_FORWARD_VECTOR", "h->v3", me)
    if not ok or not fx or not fy then
        return
    end
    local x, y = p.x + fx * 7, p.y + fy * 7
    local z = ground_z(x, y, p.z)
    if not z or math.abs(z - p.z) > 2 then
        toast("Escolha terreno plano")
        return
    end
    local q = { x = x, y = y, z = z + 0.5 }
    local known = {}
    for _, h in nearby_vehicles(me) do
        local pos = point(h)
        if not pos or near(q, pos) < 5 or model_of(h) == c.model then
            toast("Area ocupada ou modelo ja presente")
            return
        end
        known[h] = true
    end
    if not call("STREAMING::REQUEST_MODEL", "u64->", c.model) then
        return
    end
    R.delivery = {
        id = id,
        model = c.model,
        q = q,
        angle = math.atan2(-fx, fy),
        known = known,
        start = S.clock,
    }
    toast("Preparando entrega a 7 m")
end
local function deliveryTick(me, p)
    local a = R.delivery
    if not a then
        return
    end
    local c = D.campaign.garage[a.id]
    local q = a.q
    if
        not c
        or not c.favorite
        or c.stripped
        or owned(a.id)
        or S.interior ~= 0
        or vehicle_of(me)
        or near(q, p) > 20
        or S.clock - a.start > 10
    then
        finishDelivery("Entrega encerrada. Verifique o local")
        return
    end
    local found
    for _, h in nearby_vehicles(me) do
        local pos = point(h)
        if pos and near(q, pos) < 5 then
            if not a.queued or a.known[h] or found or driver_of(h) or model_of(h) ~= c.model then
                finishDelivery("Area ocupada. Verifique o registro")
                return
            end
            found = h
        end
    end
    if a.queued then
        if found then
            if links()[found] and links()[found].id then
                finishDelivery("Ja registrado")
                return
            end
            c.id = a.id
            links()[found], c.pos, c.seen, c.prev = c, point(found), D.time, nil
            if c.fuel then
                O.applyFuel(found, c.fuel)
            end
            finishDelivery("Entregue: " .. a.id)
        end
        return
    end
    if near(q, p) < 5 or vehicle_of(me) then
        finishDelivery("Posicao insegura")
        return
    end
    local _, ready = call("STREAMING::HAS_MODEL_LOADED", "u64->b", a.model)
    if not ready then
        return
    end
    local ok, n = call("VISE::_CREATE_VEHICLE", "u64,v3,f32->i32", a.model, q.x, q.y, q.z, a.angle)
    if not ok or (n ~= 0 and n ~= 1) then
        finishDelivery("Modelo recusado")
        return
    end
    if n == 1 then
        a.queued = true
        c.deliveryAt = D.time + 600
    end
end
