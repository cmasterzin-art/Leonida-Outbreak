-- A single optional route. All persistent points are plain coordinates.
local scenes = {
    { "Barreira policial", 1, 3 },
    { "Triagem", 13, 7 },
    { "Abrigo vazio", 6, 5 },
    { "Estoque militar", 4, 7 },
    { "Oficina saqueada", 15, 8 },
    { "Acampamento", 6, 12 },
    { "Posto de vigia", 11, 3 },
    { "Armazem", 7, 8 },
    { "Radio de campo", 17, 9 },
    { "Horta abandonada", 14, 3 },
    { "Gerador avariado", 9, 8 },
    { "Enfermaria", 13, 5 },
    { "Portao de quarentena", 4, 1 },
    { "Poco contaminado", 12, 1 },
    { "Ultima defesa", 2, 10 },
}
-- Name, radio channel, scene, objective, amount. Short routes end at the
-- transmitter. Delivery routes take the player back to the departure point.
local calls = {
    { "Ultima transmissao", 1, 9, "defender", 18 },
    { "Hospital silencioso", 1, 12, "retornar", 0 },
    { "Comboio perdido", 2, 4, "emboscada", 0 },
    { "Sinal militar", 2, 1, "defender", 30 },
    { "O traidor", 3, 8, "retornar", 0 },
    { "Sem combustivel", 4, 5, "pecas", 2 },
    { "Luzes na floresta", 4, 6, "defender", 12 },
    { "A ultima dose", 1, 2, "kit", 1 },
    { "Divida de sangue", 5, 13, "provisoes", 3 },
    { "Frequencia 107.3", 5, 11, "retornar", 0 },
    { "Cerco iminente", 2, 15, "sucata", 4 },
    { "O desaparecido", 3, 3, "resgate", 0 },
}
local channels = { "Emergencia", "Militar", "Comunidade", "Comercio", "Desconhecida" }
local function clearScene()
    for _, b in R.scene or {} do
        clearProp(b)
    end
    R.scene = nil
end
function O.clearScene()
    clearScene()
end
local function scenery(q, index, p)
    if not D.campaign.scenery or near(p, q) > 75 or S.interior ~= 0 then
        clearScene()
        return
    end
    if not R.scene then
        R.scene = {}
        for i = 2, 3 do
            local x = q.x + (if i == 2 then -3 else 3)
            local z = ground_z(x, q.y, q.z)
            if z and math.abs(z - q.z) < 4 then
                local plan = plans[scenes[index][i]]
                table.insert(
                    R.scene,
                    { x = x, y = q.y, z = z, model = plan[2], kind = plan[1], hp = 1, angle = 90, open = true }
                )
            end
        end
    end
    for _, b in R.scene do
        stream(b, p)
    end
end
local function missing(id)
    for _, m in D.members do
        if m.id == id then
            return m
        end
    end
end
local function closeCall(success)
    local v = D.campaign
    local a = v.signal
    if not a then
        return
    end
    local t = v.towns[a.zone]
    local m = missing(a.resident)
    if m then
        m.away, m.distress, m.order = nil, nil, 1
        m.trust = clamp(m.trust + (if success then 15 else -15), 0, 100)
        if not success then
            m.infection += 30
        end
    end
    if success then
        if a.chapter and a.chapter == (v.chapter or 0) + 1 then
            v.evidence = true
        end
        v.solved = (v.solved or 0) + 1
        v.intel = (v.intel or 0) + 1
        t.rep = math.min(100, t.rep + 8)
        if a.kind % 2 == 0 then
            D.materials += 4
        else
            D.rations += 3
        end
        record(calls[a.kind][1] .. " concluida | +1 informacao")
    else
        t.rep = math.max(-100, t.rep - 5)
        record("Sinal perdido | " .. t.name .. " -5")
    end
    clearScene()
    unmark()
    v.signal, v.nextEvent = nil, D.time + 90
end
function O.dispatch(i, p, m)
    local v = D.campaign
    if not p or v.mode == 7 or v.event or v.signal or v.ended then
        toast("Canal ocupado")
        return false
    end
    local q = atRange(p, rand_int(80, 150))
    local a = { kind = i, zone = R.zone, q = q, start = table.clone(p), step = 1, deadline = D.time
        + 360 }
    if m then
        a.resident = m.id
        m.away, m.distress = a.deadline + 5, true
    end
    clearScene()
    R.exploring = nil
    v.signal = a
    mark(q, calls[i][1] .. " | Investigue o sinal")
    return true
end
local function signalTick(p, dt)
    local a = D.campaign.signal
    if not a then
        return
    end
    local def = calls[a.kind]
    if D.time >= a.deadline or (a.resident and not missing(a.resident)) then
        closeCall(false)
        return
    end
    local dest = if a.step == 3 then a.start else a.q
    if R.route ~= dest then
        mark(dest, def[1])
    end
    scenery(a.q, def[3], p)
    if near(dest, p) > 10 then
        return
    end
    if a.step == 3 then
        closeCall(true)
        return
    end
    if a.step == 1 then
        a.step = 2
        record(scenes[def[3]][1] .. " | Consulte Radio")
        if def[4] == "emboscada" then
            raid(p)
        end
        if def[4] == "defender" then
            O.noise(110)
        end
        return
    end
    if def[4] == "defender" then
        a.held = (a.held or 0) + dt
        if a.held >= def[5] then
            closeCall(true)
        end
    elseif def[4] == "emboscada" and #R.enemies == 0 then
        closeCall(true)
    end
end
local function radioRows(row)
    local v = D.campaign
    local a = v.signal
    row("Cenarios fisicos experimentais: " .. (v.scenery and "sim" or "nao"), function()
        v.scenery = not v.scenery
        if not v.scenery then
            clearScene()
        end
    end)
    if not a then
        local q = v.towns[R.zone].site
        if q and v.scenery then
            row("Marcar " .. scenes[q.index][1] .. (if q.found then " / vazio" else ""), function()
                mark(q, scenes[q.index][1])
            end)
        end
        local ch = R.channel or 1
        row("Canal: " .. channels[ch], function()
            R.channel = ch % #channels + 1
        end)
        for i, def in calls do
            if def[2] == ch then
                row(def[1], function(_, p)
                    O.dispatch(i, p)
                end)
            end
        end
        row("Sinais resolvidos: " .. (v.solved or 0))
        return
    end
    local def = calls[a.kind]
    local op, n = def[4], def[5]
    row(def[1] .. " / " .. math.ceil(a.deadline - D.time) .. " s")
    row(scenes[def[3]][1] .. " / " .. v.towns[a.zone].name)
    if a.step ~= 2 then
        row(if a.step == 1 then "Alcance o sinal" else "Volte ao ponto de partida")
    elseif op == "defender" then
        row("Defenda a area por " .. math.ceil(n - (a.held or 0)) .. " s")
    elseif op == "emboscada" then
        row("Sobreviva aos saqueadores")
    else
        row(if n > 0 then "Entregar " .. n .. " " .. op else "Recolher e retornar", function(_, p)
            if near(p, a.q) > 10 then
                toast("Volte ao sinal")
                return
            end
            if op == "pecas" and v.parts >= n then
                v.parts -= n
            elseif op == "provisoes" and D.rations >= n then
                D.rations -= n
            elseif op == "sucata" and D.materials >= n then
                D.materials -= n
            elseif op == "kit" and take("kit", 1) then
                -- The kit has been consumed.
            elseif n > 0 then
                toast("Recursos insuficientes")
                return
            end
            if n == 0 then
                a.step = 3
                mark(a.start, "Volte ao ponto inicial")
            else
                closeCall(true)
            end
        end)
    end
    row("Abandonar (-5 reputacao)", function()
        closeCall(false)
    end)
end

-- One cached discovery per sector and stage. Discoveries coexist with the
-- radio, but never compete for the same streamed objects.
local function exploration(p)
    local v = D.campaign
    if v.signal or not v.scenery then
        return
    end
    local town = v.towns[R.zone]
    if v.event or S.interior ~= 0 or S.in_safe then
        if R.exploring then
            clearScene()
            R.exploring = nil
        end
        return
    end
    if not town.site or town.site.stage ~= v.stage then
        local q = atRange(p, 55)
        q.stage = v.stage
        q.index = (R.zone * 3 + v.stage + (v.seed or 1)) % #scenes + 1
        town.site = q
    end
    local q = town.site
    if R.exploring ~= q then
        clearScene()
        R.exploring = q
    end
    scenery(q, q.index, p)
    if not q.found and near(q, p) < 7 then
        q.found = true
        local reward = math.max(1, 5 - math.floor(v.stage / 2))
        if q.index % 3 == 0 then
            D.rations += reward
        elseif q.index % 3 == 1 then
            D.materials += reward
        else
            v.parts += 1
        end
        record("Descoberta: " .. scenes[q.index][1])
        if (town.risk or 0) > 60 then
            O.noise(200)
        end
    end
end
