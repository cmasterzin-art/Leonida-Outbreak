-- Models from the VISE 0.9.1 prop catalog. Coordinates persist, entity handles do not.
local Debug = require("debug_draw")
local plans = {
    { "barricada", "0x1D71E0F5D51E087C", 2, 8 }, -- vise-validate: model-hash
    { "muro", "0x983B8D30B690BFD1", 4, 16 }, -- vise-validate: model-hash
    { "cerca", "0xA2DD189E093C81CC", 2, 6 }, -- vise-validate: model-hash
    { "portao", "0xEABC4F89E12BF7B5", 3, 10 }, -- vise-validate: model-hash
    { "cama", "0x5DDABF666E415D68", 2, 3 }, -- vise-validate: model-hash
    { "barraca", "0x8EF83E9EE18038F0", 3, 4 }, -- vise-validate: model-hash
    { "bau", "0x2A71F7A123023D41", 3, 5 }, -- vise-validate: model-hash
    { "bancada", "0x6B147F8A2361EFA9", 3, 5 }, -- vise-validate: model-hash
    { "gerador", "0x773BC1823B5D119C", 5, 5 }, -- vise-validate: model-hash
    { "armadilha", "0x4A612B3815105B03", 2, 4 }, -- vise-validate: model-hash
    { "vigia", "0x37A9BC8371C02112", 5, 8 }, -- vise-validate: model-hash
    { "coletor", "0xF3C2D20892EEA9C5", 3, 6 }, -- vise-validate: model-hash
    { "enfermaria", "0x19C2760689784D5C", 4, 5 }, -- vise-validate: model-hash
    { "horta", "0x1E3B6033A4BCA6CB", 3, 4 }, -- vise-validate: model-hash
    { "oficina", "0x8DFAAB9CEE48F691", 5, 8 }, -- vise-validate: model-hash
    { "solar", "0x4FE8189F121216A9", 6, 6 }, -- vise-validate: model-hash
    { "comando", "0x4B2CDD1DAED389E9", 5, 8 }, -- vise-validate: model-hash
    { "geladeira", "0x1867364B73ECF974", 4, 7 }, -- vise-validate: model-hash
}
for _, spec in
    {
        { "eletrica", 3, 6, 10 },
        { "estufa", 14, 5, 5 },
        { "purificador", 12, 5, 5 },
        { "quarentena", 13, 6, 8 },
        { "garagem", 15, 6, 8 },
    }
do
    table.insert(plans, { spec[1], plans[spec[2]][2], spec[3], spec[4] })
end
local function closeTo(p, kind, r)
    if not p then
        return false
    end
    for _, b in D.builds do
        if b.kind == kind and b.hp > 0 and near(p, b) < r then
            return true
        end
    end
    return false
end
local function same(h, b)
    if not valid(h) then
        return false
    end
    local ok, v = call("ENTITY::GET_ENTITY_MODEL", "h->u64", h)
    return ok and type(v) == "string" and type(b.model) == "string" and v:upper() == b.model:upper()
end
local function find(b)
    for _, mission in { true, false } do
        local ok, h = call(
            "OBJECT::GET_CLOSEST_OBJECT_OF_TYPE",
            "v3,f32,u64,u64,b->h",
            b.x,
            b.y,
            b.z,
            1.25,
            b.model,
            0,
            mission
        )
        if ok and same(h, b) then
            return h
        end
    end
    return nil
end
local function clearProp(b)
    local e = R.props[b]
    if not e then
        return
    end
    O.navigation(b, e, true)
    if e.h and same(e.h, b) then
        call("OBJECT::DELETE_OBJECT", "buf->", handle_buf(e.h))
    end
    call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", b.model)
    R.props[b] = nil
end
local function stream(b, p)
    local e = R.props[b]
    if near(b, p) > 95 or b.hp <= 0 then
        clearProp(b)
        return
    end
    if e and e.h then
        if same(e.h, b) then
            return
        end
        O.navigation(b, e, true)
        R.props[b] = nil
        return
    end
    if not e then
        R.props[b] = { start = S.clock }
        call("STREAMING::REQUEST_MODEL", "u64->", b.model)
    elseif e.queued then
        local h = find(b)
        if h then
            e.h = h
            call("ENTITY::SET_ENTITY_HEADING", "h,f32->", h, math.rad(b.angle))
            if not b.lift or b.lift == 0 then
                call("ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY", "h,b->b", h, false)
            end
            call("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, not b.open, true, false)
            O.navigation(b, e)
            call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, true)
            call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", b.model)
        elseif S.clock - e.start > 12 then
            e.failed = true
            e.queued = false
        end
    elseif not e.failed then
        local _, ready = call("STREAMING::HAS_MODEL_LOADED", "u64->b", b.model)
        if ready and not find(b) then
            local ok, n =
                call("VISE::_CREATE_OBJECT", "u64,v3,b->i32", b.model, b.x, b.y, b.z, false)
            e.queued = ok and n == 1
            -- The VISE queue is shared by sets, structures and armor panels.
            e.failed = not ok or (n ~= 0 and n ~= 1) or (n == 0 and S.clock - e.start > 8)
        elseif S.clock - e.start > 8 then
            e.failed = true
        end
    end
    if e and e.failed and not e.warned then
        e.warned = true
        toast("Falha visual: " .. b.kind .. ". Desmonte para recuperar material.")
        call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", b.model)
    end
end
local function construct(me, p, preview)
    if R.sample then
        toast("Confirme ou cancele a amostra")
        return
    end
    if not O.buildZone(p) or vehicle_of(me) then
        toast("Construa a pe na base ou no posto")
        return
    end
    if #D.builds >= 20 then
        toast("Limite de 20 estruturas")
        return
    end
    local plan = plans[R.recipe]
    local cost = math.max(1, plan[3] - math.min(1, jobs("engenheiro")))
    local ok, x, y, z =
        call("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3", me, 0, 2.8, 0)
    if not ok or not x then
        toast("Posicao indisponivel")
        return
    end
    local _, angle = call("ENTITY::GET_ENTITY_HEADING", "h->f32", me)
    angle = (math.deg(angle or 0) + R.buildAngle) % 360
    if R.snap then
        x, y = math.round(x / 2.5) * 2.5, math.round(y / 2.5) * 2.5
        angle = math.round(angle / 15) * 15
    end
    if R.align then
        x, y, angle = O.align(x, y, z - 0.85 + R.lift, angle, plan[2])
    end
    z += R.lift
    local b = {
        lift = R.lift,
        maxHp = plan[4],
        level = 1,
        kind = plan[1],
        model = plan[2],
        x = x,
        y = y,
        z = z - 0.85,
        angle = angle or 0,
        hp = plan[4],
        cost = cost,
    }
    local occupied = not O.buildZone(b) or not not find(b)
    for _, a in D.builds do
        if O.overlap(a, b) then
            occupied = true
        end
    end
    if preview then
        local eligible = not occupied and D.materials + X.bag_count("rottami") >= cost
        if Debug.box then
            Debug.box(
                { x, y, b.z + O.bounds(b.model)[3] / 2 },
                O.bounds(b.model),
                { color = if eligible then "green" else "red", heading = angle, seconds = 0.13 }
            )
        end
        return if eligible then b else nil
    end
    if occupied then
        toast("Local ocupado")
        return
    end
    local need = math.max(0, cost - D.materials)
    if need > 0 and not take("rottami", need) then
        toast("Falta sucata: " .. need)
        return
    end
    D.materials = math.max(0, D.materials - cost)
    table.insert(D.builds, b)
    toast("Construido: " .. b.kind)
    return nil
end
local function interact(p, remove)
    local iBest, d = nil, 5
    for i, b in D.builds do
        local r = near(p, b)
        if r < d then
            iBest, d = i, r
        end
    end
    if not iBest then
        toast("Aproxime-se da estrutura")
        return
    end
    local b = D.builds[iBest]
    if remove then
        local e = R.props[b]
        if e and e.queued and not e.h then
            toast("Aguarde a montagem")
            return
        end
        D.materials += if e and e.failed then b.cost else math.floor(b.cost / 2)
        clearProp(b)
        table.remove(D.builds, iBest)
        toast("Desmontado: " .. b.kind)
    elseif b.kind == "portao" then
        b.open = not b.open
        local e = R.props[b]
        if e and same(e.h, b) then
            O.navigation(b, e)
            call("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", e.h, not b.open, true, false)
        end
        toast(if b.open then "Passagem livre" else "Passagem fechada")
    elseif b.kind == "purificador" then
        local v = D.campaign
        if (v.clean or 0) > 0 and give("acqua") then
            v.clean -= 1
        else
            toast("Sem agua filtrada ou espaco")
        end
    elseif b.kind == "gerador" then
        if take("tanica", 1) then
            O.powerGrid(b).power += 300
            give("tanica_vuota")
            toast("Gerador +5 min")
        else
            toast("Leve gasolina")
        end
    elseif b.kind == "bau" or b.kind == "bancada" then
        open_bag(S.locker)
    elseif b.kind == "cama" or b.kind == "barraca" then
        if S.siege or S.safe_threat and S.safe_threat > 0 then
            toast("Ha perigo por perto")
            return
        end
        S.fatigue = math.max(0, S.fatigue - 40)
        S.thirst = math.max(0, S.thirst - 10)
        toast("Descanso curto")
    else
        toast(b.kind .. " | resistencia " .. b.hp)
    end
end
local function defense(p, dt)
    R.workbench = closeTo(p, "bancada", 4)
    for _, b in D.builds do
        stream(b, p)
    end
    for i = #D.builds, 1, -1 do
        if D.builds[i].hp <= 0 then
            clearProp(D.builds[i])
            table.remove(D.builds, i)
        end
    end
    if not S.siege then
        R.wave = 0
        return
    end
    R.wave = (R.wave or 0) + dt
    if R.wave < 5 then
        return
    end
    R.wave = 0
    local force = 0
    for h, z in S.zombies do
        if z.dead_t == nil and z.siege then
            force += 1
            local q = point(h)
            if q then
                for _, b in D.builds do
                    if
                        (
                            b.kind == "armadilha"
                            or (b.kind == "eletrica" and O.powerGrid(b).power >= 10)
                        )
                        and b.hp > 0
                        and near(q, b) < 3
                    then
                        if b.kind == "eletrica" then
                            O.powerGrid(b).power -= 10
                        end
                        set_health(h, 0)
                        b.hp -= 1
                        break
                    end
                end
            end
        end
    end
    for _, t in D.campaign.towns do
        if D.campaign.mode ~= 12 and t.ally and (t.pact or 0) > D.day then
            force -= 1
        end
    end
    local towers = 0
    for _, b in D.builds do
        if b.kind == "vigia" and b.hp > 0 and O.powerGrid(b) == D then
            towers += 1
        end
    end
    force = math.max(0, force - jobs("soldado") - towers)
    for i = #D.builds, 1, -1 do
        local b = D.builds[i]
        if
            S.safe
            and near(S.safe, b) < 65
            and O.powerGrid(b) == D
            and not b.open
            and table.find({ "barricada", "cerca", "muro", "portao", "eletrica" }, b.kind)
            and force > 0
        then
            local hit = math.min(force, b.hp)
            b.hp -= hit
            force -= hit
        end
        if b.hp <= 0 then
            clearProp(b)
            table.remove(D.builds, i)
            toast("Perda: " .. b.kind)
        end
    end
    if force > 0 then
        D.morale = math.max(0, D.morale - force)
        D.rations = math.max(0, D.rations - 1)
    end
end

-- A fixed, non-colliding sample at the selected location. A confirmed piece
-- takes ownership of the exact streamed object. Avoid creating a second one.
local function cancelSample()
    if R.sample then
        clearProp(R.sample)
        R.sample = nil
    end
end
local function sampleRows(row)
    row("Amostra 3D experimental / fixar posicao", function(me, p)
        if R.sample then
            toast("Confirme ou cancele a amostra")
            return
        end
        local b = construct(me, p, true)
        if b then
            b.open = true
            R.sample = b
            stream(b, p)
        else
            toast("Requer local livre e material")
        end
    end)
    if not R.sample then
        return
    end
    row("Confirmar amostra " .. R.sample.kind, function(me, p)
        local b = R.sample
        local e = R.props[b]
        if
            not e
            or not e.h
            or not same(e.h, b)
            or vehicle_of(me)
            or near(b, p) > 6
            or not O.buildZone(b)
            or #D.builds >= 20
        then
            toast("Aguarde a previa e aproxime-se a 6 m")
            return
        end
        for _, other in D.builds do
            if O.overlap(b, other) then
                toast("Local ocupado")
                return
            end
        end
        local need = math.max(0, b.cost - D.materials)
        if need > 0 and not take("rottami", need) then
            toast("Falta sucata")
            return
        end
        D.materials = math.max(0, D.materials - b.cost)
        b.open = false
        O.navigation(b, e)
        call("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", e.h, true, true, false)
        table.insert(D.builds, b)
        R.sample = nil
        toast("Construido: " .. b.kind)
    end)
    row("Cancelar amostra", cancelSample)
end
