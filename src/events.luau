local incidents = {
    "Sobrevoo militar",
    "Aviao caido",
    "SOS no radio",
    "Comboio abandonado",
    "Motorista preso",
    "Hospital infestado",
    "Emboscada",
    "Comunidade atacada",
    "Carga aerea",
    "Navio encalhado",
    "Gerador de emergencia",
    "Evacuacao",
    "Extorsao",
}
local function weather(index)
    local v = D.campaign
    v.season = index
    v.weatherUntil = D.time + 180
    v.intensity = rand_int(1, 3)
    local key = ({ "overcast", "sun", "rain", "sun", "rain", "hurricane", "fog", "storm" })[index]
    if S.wx then
        X.wx_go(key, false)
    end
    if index == 6 or index == 8 then
        blackout_start()
    end
    record(climates[index] .. " | nivel " .. v.intensity)
end
local function incident(i, p)
    local v = D.campaign
    if v.signal or v.event or v.mode == 7 then
        toast("Evento ou extracao em andamento")
        return
    end
    local q = atRange(p, rand_int(65, 130))
    if i == 8 and S.safe then
        q = table.clone(S.safe)
    elseif i == 5 and R.abandoned then
        q = table.clone(R.abandoned)
    elseif i == 6 or i == 10 then
        local best = 750
        for _, loc in PLACES do
            local name = string.lower(loc.name)
            if
                (i == 6 and (name:find("med") or name:find("hospital")))
                or (i == 10 and name:find("marina"))
            then
                local d = near(p, loc)
                if d < best and d > 30 then
                    q = { x = loc.x, y = loc.y, z = loc.z }
                    best = d
                end
            end
        end
    end
    v.event = { kind = i, q = q, deadline = D.time + 240, kills = S.kills, entered = false }
    mark(q, incidents[i] .. " | 4 min")
    if i == 1 then
        O.noise(500)
        X.horde_start(true)
    elseif i == 8 and S.safe and not S.siege then
        X.siege_begin(90, "Ataque a comunidade")
    elseif i == 13 then
        if D.rations >= 2 then
            D.rations -= 2
            record("Pedagio dos Reapers: 2 provisoes")
        else
            raid(p)
        end
    end
end
local function scenario(me, p, dt)
    local v = D.campaign
    if D.time >= v.weatherUntil and v.weatherUntil > 0 then
        weather(1)
        v.weatherUntil = 0
    end
    if D.time >= (v.nextStorm or 480) then
        v.nextStorm = D.time + 420 + rand() * 360
        weather(rand_int(2, 8))
    end
    local level = v.intensity or 1
    R.temp = if v.season == 2 then 35 + level * 2 elseif S.night then 21 else 28
    if v.season == 2 then
        S.thirst = math.max(0, S.thirst - dt * level * 0.055)
    end
    if v.season == 3 and p.z < 2 * level then
        S.fatigue = math.min(100, S.fatigue + dt * 0.3)
        if R.car and not R.car.boat then
            R.car.battery = math.max(0, R.car.battery - dt * 0.6)
        end
    end
    if v.season == 5 and R.swimming then
        D.infection = math.min(100, D.infection + dt * 0.4)
    end
    if table.find({ 3, 5, 6, 8 }, v.season) then
        v.water = math.min(25, v.water + count("coletor") * dt / 35)
    end
    if (v.season == 4 or v.season == 6) and D.time > (v.damageAt or 0) then
        v.damageAt = D.time + 25
        if #D.builds > 0 then
            local b = D.builds[rand_int(1, #D.builds)]
            b.hp -= level
            record("Dano ambiental em " .. b.kind)
        end
    end
    if v.signal or v.mode == 7 then
        return
    end
    local e = v.event
    if not e then
        if
            D.time >= v.nextEvent
            and not S.siege
            and not S.horde
            and #R.enemies == 0
            and not (R.front and R.front.battle)
        then
            local t = v.towns[v.towns[R.zone].owner]
            incident(if t.rep < 0 and rand() < 0.4 then 7 else rand_int(1, #incidents), p)
        end
        return
    end
    if R.route ~= e.q then
        mark(e.q, incidents[e.kind])
    end
    local d = near(e.q, p)
    local i = e.kind
    if D.time > e.deadline then
        record("Prazo esgotado: " .. incidents[i])
        D.morale = math.max(0, D.morale - 2)
    else
        if i == 1 and D.time > (e.pulse or 0) then
            e.pulse = D.time + 8
            X.make_noise(e.q.x, e.q.y, e.q.z, 220, me)
        end
        if d < 35 and not e.entered then
            e.entered = true
            e.kills = S.kills
            if i == 7 then
                raid(p)
            elseif i == 6 then
                X.horde_start(true)
            elseif i == 11 then
                X.make_noise(p.x, p.y, p.z, 180, me)
            end
        end
        if
            d > 9
            or (i == 6 and S.kills - e.kills < 3)
            or (i == 8 and S.siege)
            or (i == 7 and #R.enemies > 0)
        then
            return
        end
        if i == 3 or i == 5 or i == 8 then
            D.morale = math.min(100, D.morale + 10)
            D.reputation = math.min(100, D.reputation + 8)
            give("kit")
        elseif i == 2 or i == 4 or i == 9 then
            D.materials += 4
            v.parts += 2
            give("munizioni")
        elseif i == 6 then
            give("kit")
            give("bende")
        elseif i == 11 then
            D.power += 240
        elseif i == 12 then
            v.intel = (v.intel or 0) + 1
        else
            D.rations += 3
        end
        record("Concluido: " .. incidents[i])
    end
    v.event = nil
    v.nextEvent = D.time + 200 + rand() * 180
    unmark()
end
