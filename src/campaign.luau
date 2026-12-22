-- One JSON-compatible campaign per profile. Old alpha saves are upgraded in memory.
local modes = {
    "Outbreak",
    "Survival",
    "Hardcore",
    "28 Days",
    "The Walking Dead",
    "Last Stand",
    "Extraction",
    "Sandbox",
    "Patient Zero",
    "Nomad",
    "Blackout",
    "Alone",
    "Blood Moon",
    "No Hope",
    "One Bite",
    "The Long Road",
}
local stages = { "Surto", "Colapso", "Escassez", "Comunidades", "Disputa", "Fome", "Ruinas" }
local groups = {
    "Guarda Nacional",
    "Reapers",
    "Haven",
    "Blackwater",
    "Ultima Fe",
    "Mercadores Livres",
    "Exilados",
}
local climates = {
    "Normal",
    "Calor",
    "Enchente",
    "Incendio",
    "Agua contaminada",
    "Furacao",
    "Neblina",
    "Tempestade",
}
local orders = {
    "Grupo",
    "Escoltar",
    "Defender",
    "Patrulhar",
    "Comida",
    "Medicamentos",
    "Explorar",
    "Reparar",
    "Plantacao",
    "Silencio",
    "Resgatar",
    "Treinar",
}
local function initCampaign()
    D.campaign = D.campaign
        or {
            mode = 2,
            book = {},
            towns = {},
            depots = {},
            garage = {},
            wounds = {},
            fallen = {},
            wave = 0,
            evac = 0,
            season = 1,
            nextEvent = 90,
            weatherUntil = 0,
            water = 0,
            parts = 0,
            cargo = 0,
            chief = "",
            supply = 1,
            aggression = 1,
            needs = 1,
            pace = 1,
            defense = true,
            serial = 0,
        }
    local v = D.campaign
    for i, name in groups do
        if not v.towns[i] then
            v.towns[i] = {
                name = name,
                rep = ({ 10, -60, 40, -25, -15, 35, 0 })[i],
                stock = 20 + i * 3,
                pop = 8 + i,
                owner = i,
            }
        end
    end
    v.profile = v.profile or 2
    assert(
        modes[v.mode] and v.profile >= 1 and v.profile <= 4 and v.profile % 1 == 0,
        "Modo ou perfil invalido"
    )
    for _, field in { "garage", "depots", "fallen", "book", "wounds", "towns" } do
        assert(type(v[field]) == "table", "Campo de campanha invalido: " .. field)
    end
    local function position(q)
        return type(q) == "table"
            and type(q.x) == "number"
            and type(q.y) == "number"
            and type(q.z) == "number"
    end
    for _, town in v.towns do
        assert(
            type(town.name) == "string"
                and type(town.rep) == "number"
                and (not v.origin or position(town)),
            "Setor incompleto"
        )
        if town.site then
            assert(position(town.site) and scenes[town.site.index], "Cenario ausente no catalogo")
        end
        if town.camp then
            local c = town.camp
            assert(
                position(c) and v.towns[c.owner] and type(c.guards) == "number",
                "Guarnicao invalida"
            )
            if c.battle then
                assert(
                    v.towns[c.battle.enemy]
                        and type(c.battle.n) == "number"
                        and type(c.battle.untilTime) == "number",
                    "Batalha invalida"
                )
            end
            if c.captive then
                assert(
                    v.towns[c.captive.origin] and type(c.captive.deadline) == "number",
                    "Cativeiro invalido"
                )
            end
        end
        assert(
            v.towns[town.owner] and type(town.stock) == "number" and type(town.pop) == "number",
            "Setor invalido"
        )
    end
    if v.event then
        assert(
            not v.signal
                and position(v.event.q)
                and type(v.event.kind) == "number"
                and v.event.kind % 1 == 0
                and v.event.kind >= 1
                and v.event.kind <= 13
                and type(v.event.deadline) == "number",
            "Ocorrencia invalida"
        )
    end
    for _, post in v.posts or {} do
        assert(position(post) and type(post.food) == "number", "Posto invalido")
    end
    if v.chapter then
        assert(
            v.chapter >= 1
                and v.chapter <= 5
                and type(v.decisions) == "string"
                and #v.decisions == v.chapter
                and not v.decisions:find("[^12]"),
            "Arquivo invalido"
        )
    end
    if v.signal then
        local a = v.signal
        assert(
            a.kind >= 1
                and calls[a.kind]
                and (not a.chapter or (a.chapter == (v.chapter or 0) + 1 and a.chapter <= 5))
                and a.step >= 1
                and a.step <= 3
                and v.towns[a.zone]
                and position(a.q)
                and position(a.start)
                and type(a.deadline) == "number",
            "Sinal invalido"
        )
    end
    R.selected, R.diplomat, R.tab, R.cursor = 1, 1, 1, 1
    R.buildAngle, R.lift, R.snap = 0, 0, false
    R.climate, R.sun, R.visible = 1, 0, false
    R.route, R.preview, R.ping, R.car, R.lost = nil, nil, nil, nil, nil
    R.roll, R.challenge, R.zone, R.variant = 0, 1, 1, 1
end
initCampaign()
local function record(msg)
    local book = D.campaign.book
    table.insert(book, string.format("D%03d  %s", math.max(1, D.day), msg))
    if #book > 32 then
        table.remove(book, 1)
    end
    log(msg)
    toast(msg)
end
local function advance()
    local v = D.campaign
    D.day = math.floor(D.time / 1200) + 1
    local d = D.day
    local level = if d <= 3
        then 1
        elseif d <= 7 then 2
        elseif d <= 15 then 3
        elseif d <= 30 then 4
        elseif d <= 60 then 5
        elseif d < 100 then 6
        else 7
    if v.stage and v.stage ~= level then
        record("Fase: " .. stages[level])
        S.horde_next = nil
    end
    v.stage = level
    local m = v.mode
    v.scarcity = math.clamp(
        (1 - 0.095 * (level - 1)) * (if m == 3 then 0.5 elseif m == 8 then v.supply else 1),
        0.15,
        1.8
    )
    v.factor = if m == 3 then 1.85 elseif m == 8 then v.needs else 1
    if m == 14 then
        v.scarcity, v.factor = 0.15, 2
    end
    if m == 10 and R.car and R.car.mobile then
        v.factor = 0.65
    end
    C.SIEGE = m ~= 10 and (m ~= 8 or v.defense)
    C.HORDES = m ~= 6
    C.SIGHT_NIGHT = if v.season == 7 then 12 else 30
    C.SIGHT = if v.season == 7 then 9 else 20
    C.HIT_DAMAGE = if m == 3 then 0.13 else 0.06
    C.RUNNER_CHANCE = if m == 4 then 1 elseif m == 5 then 0 else 0.12
    C.NIGHT_RUNNERS = if m == 5 then 0 else 2.5
    C.SIEGE_CHANCE_MIN = 0.04 + level * 0.02
    C.HORDE_EVERY_MIN = math.max(4, 24 - level * 3)
    C.HORDE_EVERY_MAX = C.HORDE_EVERY_MIN + 12
    R.roads = if m == 9 and d <= 3
        then 0.8
        elseif m == 1 and level <= 2 then (if level == 1 then 0.55 else 0.18)
        else 0
    R.multiplier = if m == 9
        then math.min(1, d / 8)
        elseif m == 1 then math.min(1, 0.25 * level)
        elseif m == 8 then v.aggression
        else 1
end
advance()
function O.canStart()
    if D.campaign.ended then
        S.want_on = false
        record("Campanha encerrada. Reinicie pelo F4.")
        return false
    end
    return true
end
function O.begin(me)
    advance()
    if D.campaign.mode == 3 or D.campaign.mode == 14 then
        D.campaign.hardcore = true
    end
    R.lastLaw = R.roads == 0
    if R.lastLaw then
        law_off(me, true)
    end
end
function O.roads()
    return R.roads or 0
end
function O.limit()
    return math.clamp(
        math.floor(C.MAX_ZOMBIES * (R.multiplier or 1) * (D.campaign.pressure or 1)),
        1,
        if R.economy then 6 else ({ 6, 12, 20, 30 })[D.campaign.profile]
    )
end
function O.needs()
    return D.campaign.factor
end
function O.surface()
    return R.roads > 0
end
function O.beforeScan(h)
    if not O.surface() or X.is_arcade(h) or S.zombies[h] then
        return false
    end
    if is_cop(h) or vehicle_of(h) then
        return true
    end
    R.civil = R.civil or {}
    if not R.civil[h] then
        R.civil[h] = rand()
    end
    return R.civil[h] > 0.23 * D.campaign.stage
end
function O.stash()
    local v = D.campaign
    for id, entry in S.shops do
        v.depots[tostring(id)] = { packed = packItems(entry.box.items) }
        if entry.box ~= S.box then
            S.shops[id] = nil
        end
    end
end
function O.depot(t)
    local v = D.campaign
    local key = tostring(t.idx)
    local old = v.depots[key]
    if S.shops[t.idx] then
        return true
    end
    if old then
        local items = if old.packed then unpackItems(old.packed) else old.items
        S.shops[t.idx] = { t = S.clock, box = { name = t.place.name, w = 6, h = 4, items = items } }
        return true
    end
    if t.idx % 7 == 0 and not take("attrezzi", 1) and not take("rottami", 2) then
        toast("Trancado. Leve ferramentas ou duas sucatas")
        return false
    end
    return true
end
function O.remaining(idx)
    local entry = S.shops[idx]
    if entry then
        return #entry.box.items > 0
    end
    local d = D.campaign.depots[tostring(idx)]
    if d and d.packed then
        return #d.packed > 1
    end
    return not d or #d.items > 0
end
function O.enrich(box, place)
    local name = string.lower(place.name)
    local id = if name:find("med")
            or name:find("pharm")
            or name:find("hospital")
        then "kit"
        elseif name:find("police") or name:find("gun") or name:find("army") then "munizioni"
        elseif name:find("garage") or name:find("auto") then "attrezzi"
        elseif name:find("marina") then "acqua"
        elseif name:find("farm") then "scatoletta"
        elseif place.kind == "gas" then "tanica"
        else "snack"
    if rand() < D.campaign.scarcity * 0.7 then
        auto_place(box, id)
    end
end
function O.rolls(n)
    return math.clamp(math.floor(n * D.campaign.scarcity + rand()), 0, 6)
end
function O.price(base)
    local v = D.campaign
    local t = v.towns[R.zone]
    local f = math.clamp((1.15 - t.rep / 350 - t.stock / 300) / v.scarcity, 0.55, 3.5)
    return math.max(500, math.ceil(base * f / 500) * 500)
end
local function mark(loc, msg)
    if not loc or not loc.x then
        return
    end
    blip_remove(R.ping)
    R.ping = blip_at(loc.x, loc.y, loc.z)
    R.route = loc
    record(msg)
end
local function unmark()
    blip_remove(R.ping)
    R.ping, R.route = nil, nil
end
local function atRange(p, r)
    local a = rand() * math.pi * 2
    local x, y = p.x + r * math.cos(a), p.y + r * math.sin(a)
    local z = ground_z(x, y, p.z) or p.z
    return O.safePoint(x, y, z) or { x = x, y = y, z = z }
end
local function daily(me, p, dt)
    local v = D.campaign
    advance()
    if R.lastLaw ~= (R.roads == 0) then
        if D.campaign.mode == 3 or D.campaign.mode == 14 then
            D.campaign.hardcore = true
        end
        R.lastLaw = R.roads == 0
        law_off(me, R.lastLaw)
        if R.lastLaw then
            ai("traffic", "POPULATION::DISABLE_AMBIENT_ROAD_POPULATION", "b,b->", true, true)
        else
            ai("traffic", "POPULATION::ENABLE_AMBIENT_ROAD_POPULATION", "->")
        end
    end
    if not v.origin then
        v.origin = table.clone(p)
        local used = {}
        for i, t in v.towns do
            local a = 2 * math.pi * i / #groups
            t.x, t.y, t.z = p.x + math.cos(a) * 850, p.y + math.sin(a) * 850, p.z
            local best, score = nil, 1200
            for _, loc in PLACES do
                local d = near(t, loc)
                if loc.z and d < score and near(loc, p) > 230 then
                    local spaced = true
                    for _, other in used do
                        if near(loc, other) < 230 then
                            spaced = false
                            break
                        end
                    end
                    if spaced then
                        best, score = loc, d
                    end
                end
            end
            if best then
                t.x, t.y, t.z = best.x, best.y, best.z
            end
            table.insert(used, t)
        end
    end
    local best = math.huge
    for i, t in v.towns do
        local distance = near(p, t)
        if distance < best then
            best, R.zone = distance, i
        end
    end
    if not C.SIEGE and S.siege_at then
        S.siege_at = nil
    end
    if v.lastDay ~= D.day then
        v.lastDay = D.day
        local a = rand_int(1, #groups)
        local b = a % #groups + 1
        local t, u = v.towns[a], v.towns[b]
        if
            D.day >= 16
            and not (t.camp and (t.camp.battle or t.camp.captive))
            and not (u.camp and (u.camp.battle or u.camp.captive))
        then
            if v.patrols and v.mode ~= 12 and (t.rep < -10 or u.rep < -10) then
                O.frontStart(a, u.owner)
            elseif t.rep < -10 or u.rep < -10 then
                local winner, loser = t, u
                if u.pop + u.stock > t.pop + t.stock then
                    winner, loser = u, t
                end
                loser.pop = math.max(2, loser.pop - 2)
                loser.owner = winner.owner
                winner.stock += 3
                record(groups[winner.owner] .. " tomou o setor de " .. loser.name)
            else
                t.stock += 2
                u.stock += 2
                if t.rep >= 50 then
                    D.rations += 2
                end
            end
        end
        if D.day >= 8 and not S.bo.on and D.power <= 0 then
            blackout_start()
        end
    end
    if
        v.mode == 6
        and not S.siege
        and not S.horde
        and S.in_safe
        and S.safe
        and D.time >= (v.nextWave or 0)
    then
        v.wave += 1
        C.SIEGE_TARGET = math.min(4 + v.wave, C.MAX_ZOMBIES)
        X.siege_begin(55 + 5 * v.wave, "Onda " .. v.wave)
        v.nextWave = D.time + 115 + 5 * v.wave
    elseif v.mode ~= 6 then
        C.SIEGE_TARGET = 6
    end
    if v.mode == 7 and not v.ended and #PLACES > 0 then
        if not v.exit then
            local location = PLACES[math.max(1, math.floor(#PLACES * (v.evac + 1) / 4))]
            v.exit = { x = location.x, y = location.y, z = location.z }
        end
        if R.route ~= v.exit then
            mark(v.exit, "Extracao. Alcance o ponto marcado")
        end
        if near(p, v.exit) < 15 then
            v.evac += 1
            unmark()
            v.exit = nil
            if v.evac >= 3 then
                record("Evacuacao concluida!")
                v.ended = true
                S.want_on = false
            else
                record("Sinal de radio " .. v.evac .. "/3")
                X.horde_start(true)
            end
        end
    end
end
