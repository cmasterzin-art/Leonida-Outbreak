-- Sector update is independent of frame rate. A daily seed controls local
-- production and migration only, not the game's global random stream.
local function regionDay(v)
    local seed = v.seed or 1
    for i, t in v.towns do
        -- Mix the complete seed before mapping to eleven outcomes. Reducing
        -- the seed modulo eleven directly gave 99 choices only 11 histories.
        local state = bit32.bxor(seed * 2654435761, i * 2246822519, D.day * 3266489917)
        state = bit32.bxor(state, bit32.lshift(state, 13))
        state = bit32.bxor(state, bit32.rshift(state, 17))
        local roll = bit32.bxor(state, bit32.lshift(state, 5)) % 11
        local need = math.ceil(t.pop / 4)
        local production = if roll < 3 then 1 else 2 + roll % 4
        if t.stock < 6 and t.pop <= 8 then
            production += 1
        end
        t.stock = clamp(t.stock + production - need, 0, 90)
        local delta = if t.stock == 0
            then 9
            elseif t.stock > 20 then -6
            elseif t.stock >= 10 then -3
            else 2
        t.risk = clamp((t.risk or 15) + delta + v.stage - 3, 0, 100)
        local nextTown = v.towns[i % #v.towns + 1]
        if t.stock > 12 and nextTown.stock < 5 and t.rep >= 0 and nextTown.rep >= 0 then
            t.stock -= 2
            nextTown.stock += 2
        end
        if t.pop > 2 and (t.risk > 75 or t.stock == 0) and nextTown.pop < 24 then
            t.pop -= 1
            nextTown.pop += 1
        elseif t.stock > 18 and roll == 1 then
            t.pop = math.min(24, t.pop + 1)
        end
    end
    v.simDay = D.day
end
local function director(p)
    local v = D.campaign
    if v.simDay ~= D.day then
        regionDay(v)
    end
    if D.time >= (v.assess or 0) then
        local t = v.towns[R.zone]
        local distress = D.infection / 100 + D.bleed / 10 + S.fatigue / 200
        local pressure = 0.85 + (t.risk or 0) / 200 + D.noise / 300 - distress / 2
        if v.signal or v.event or S.siege or #R.enemies > 0 then
            pressure -= 0.2
        end
        v.pressure = if v.adaptive then clamp(pressure, 0.55, 1.55) else 1
        v.assess = D.time + 20
    end
    if v.mode == 11 then
        if not S.bo.on then
            blackout_start()
        end
        S.bo.end_t = S.clock + 3
    elseif
        v.mode == 13
        and S.night
        and D.day % 7 == 0
        and not v.event
        and not v.signal
        and v.bloodDay ~= D.day
        and not S.siege
        and not S.horde
    then
        v.bloodDay = D.day
        if S.safe and S.in_safe then
            X.siege_begin(120, "Lua de sangue")
        else
            X.horde_start(true)
        end
    elseif v.mode == 16 and (v.miles or 0) < 7 then
        local i = (v.miles or 0) + 1
        local t = v.towns[i]
        if not v.signal and not v.event and R.route ~= t then
            mark(t, "Estrada " .. i .. "/7: " .. t.name)
        end
        if near(p, t) < 90 then
            v.miles = i
            D.rations += 2
            v.parts += 1
            if R.route == t then
                unmark()
            end
            if i == 7 then
                record("Travessia concluida | +10 pecas")
                v.parts += 10
            end
        end
    end
end
local function atlasRows(row)
    local v = D.campaign
    row("Diretor adaptativo: " .. (v.adaptive and "sim" or "nao"), function()
        v.adaptive = not v.adaptive
        v.assess = 0
    end)
    row(
        "Pressao "
            .. math.floor((v.pressure or 1) * 100)
            .. "% / travessia "
            .. (v.miles or 0)
            .. "/7"
    )
    row("Semente regional " .. (v.seed or 1) .. " / trocar", function()
        v.seed = (v.seed or 1) % 99 + 1
    end)
    row("Legado " .. (v.deaths or 0) .. " mortes / " .. D.migrated .. " hordas")
    row("Transmissoes " .. (v.solved or 0) .. " / arquivo " .. (v.chapter or 0) .. "/5")
    for _, t in v.towns do
        row(
            t.name
                .. " / "
                .. t.pop
                .. " pessoas / "
                .. t.stock
                .. " itens / risco "
                .. (t.risk or 0),
            function()
                if t.x then
                    mark(t, t.name)
                end
            end
        )
    end
    for _, name in v.memorial or {} do
        row(name)
    end
end
