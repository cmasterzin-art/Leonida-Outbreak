local roles = { "medico", "mecanico", "engenheiro", "cacador", "soldado", "agricultor" }
local names = { "Ada", "Rui", "Lia", "Davi", "Iara", "Luis", "Cris", "Max", "Nina", "Leo" }
local function removeActor(a)
    if not a then
        return
    end
    if a.phase == "load" or a.phase == "find" then
        call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", a.model)
    end
    if a.ped and not same(a.ped, a) then
        FRIENDS[a.ped] = nil
        a.ped = nil
    end
    X.npc_remove(a)
end
function O.owns(ped)
    for _, set in { R.actors, R.enemies, R.visitors, R.troops } do
        for _, a in set do
            if a.ped == ped then
                return true
            end
            if a.phase == "find" and a.known and not a.known[ped] and same(ped, a) then
                return true
            end
        end
    end
    return false
end
function O.cleanup()
    if O.stopCinema then
        O.stopCinema()
    end
    O.stopFleet()
    O.clearFront()
    cancelSample()
    if O.clearScene then
        O.clearScene()
    end
    for _, set in { R.actors, R.enemies, R.visitors, R.troops } do
        for _, a in set do
            removeActor(a)
        end
        table.clear(set)
    end
    for _, b in D.builds do
        clearProp(b)
    end
    R.hp, R.workbench, R.follow, R.fire, R.elapsed, R.damage = 0, false, false, false, 0, 0
    R.raidTime = nil
end
function O.reset()
    O.cleanup()
    O.stop()
    -- An interrupted reset must leave the active bank readable.
    local bank = D.campaign.bank
    D = fresh()
    O.restart()
    D.campaign.bank = bank
end
local function recruit(p)
    if D.campaign.mode == 12 then
        toast("Alone: recrutamento indisponivel")
        return
    end
    if not home(p) then
        toast("Registre um abrigo e volte a ele")
        return
    end
    if #D.members >= 4 + math.min(2, count("barraca")) then
        toast("Abrigo cheio. Monte barracas")
        return
    end
    if D.morale < 15 then
        toast("Melhore a moral com provisoes")
        return
    end
    if not take("snack", 1) and not take("scatoletta", 1) and not take("razione", 1) then
        toast("Ofereca um lanche, enlatado ou racao")
        return
    end
    local m = {
        name = names[rand_int(1, #names)],
        role = roles[R.job],
        hp = 100,
        xp = 0,
        trust = 30,
        model = MERCHANT_MODELS[rand_int(1, #MERCHANT_MODELS)],
        brave = rand() < 0.5,
    }
    O.enroll(m)
    table.insert(D.members, m)
    toast(m.name .. " entrou no grupo: " .. m.role)
end
local function ready(a, me, p)
    if a.ped and not same(a.ped, a) then
        return false
    end
    if not a.ped then
        X.npc_tick(a, me, p.x, p.y)
    end
    if not a.ped then
        return false
    end
    if not a.outfit then
        a.outfit = true
        call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", a.ped, false)
        call("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", a.ped, false)
        mute(a.ped, false)
    end
    return true
end
local function armed(a, yes)
    if a.armed == yes then
        return
    end
    if yes then
        call("WEAPON::_GIVE_WEAPON_COLLECTION_TO_PED", "h,u32,u32->", a.ped, 0xADBC0C67, 0x066532DD)
    else
        strip_weapons(a.ped)
    end
    a.armed = yes
end
local function closestThreat(p, r)
    local best = nil
    local function check(h)
        local q = point(h)
        if q and near(q, p) < r then
            best, r = h, near(q, p)
        end
    end
    for h, z in S.zombies do
        if not z.dead_t then
            check(h)
        end
    end
    for _, a in R.enemies do
        if a.ped then
            check(a.ped)
        end
    end
    return best
end
local function community(me, p, dt)
    local escortTarget = if #D.members > 0 then closestThreat(p, 24) else nil
    local guardTarget = if #D.members > 0
            and S.safe
            and near(p, S.safe) < 90
        then closestThreat(S.safe, 24 + count("vigia") * 8)
        else nil
    for i = #D.members, 1, -1 do
        local m = D.members[i]
        local follows = if m.order == 2
            then true
            elseif not m.order or m.order == 1 or m.order == 10 then R.follow
            else false
        local target = if follows then p else S.safe
        local threat = if follows then escortTarget else guardTarget
        if D.campaign.mode == 12 then
            target = nil
        elseif m.away then
            local a = D.campaign.signal
            target = if m.distress and a and a.resident == m.id then a.q else m.destination
            threat = nil
            follows = false
        end
        local a = R.actors[m]
        if a and a.ped and same(a.ped, a) and is_dead(a.ped) then
            O.mourn(m)
            removeActor(a)
            R.actors[m] = nil
            table.remove(D.members, i)
            D.morale = math.max(0, D.morale - 15)
            continue
        end
        if
            not target
            or near(p, target) > 90
            or (a and a.ped and (not same(a.ped, a) or near(point(a.ped) or p, target) > 100))
        then
            removeActor(a)
            R.actors[m] = nil
            continue
        end
        if not a then
            local origin = target
            if m.departure and m.destination and m.away and not m.distress then
                local fraction = clamp(1 - (m.away - D.time) / 90, 0, 1)
                local x = m.departure.x + (target.x - m.departure.x) * fraction
                local y = m.departure.y + (target.y - m.departure.y) * fraction
                origin = O.safePoint(x, y, target.z)
                    or (if fraction < 0.5 then m.departure else target)
            end
            a = X.npc_new({
                x = origin.x + 4 * math.cos(i),
                y = origin.y + 4 * math.sin(i),
                z = origin.z,
                name = "Base",
            }, m.name)
            a.model = m.model
            R.actors[m] = a
        end
        if ready(a, me, p) then
            if not a.restored then
                if m.savedHp then
                    set_health(a.ped, m.savedHp)
                end
                a.restored = true
            end
            local q = point(a.ped)
            local _, hp = call("ENTITY::GET_ENTITY_HEALTH", "h->i32", a.ped)
            if type(hp) == "number" then
                m.hp = hp
                m.savedHp = hp
            end
            local shooting = R.fire and m.order ~= 10
            armed(a, shooting)
            if (a.nextOrder or 0) <= S.clock and q then
                a.nextOrder = S.clock + 2.5
                if threat and (m.brave or D.morale + m.trust >= 50) then
                    attack(a.ped, threat)
                    m.xp += 1
                    m.trust = math.min(100, m.trust + 0.2)
                    if shooting then
                        X.make_noise(q.x, q.y, q.z, 70, me)
                    end
                elseif m.away and near(q, target) > 4 then
                    ai(
                        "lure",
                        "TASK::TASK_WANDER_IN_AREA",
                        "h,v3,f32,f32,f32,b->",
                        a.ped,
                        target.x,
                        target.y,
                        target.z,
                        3,
                        1,
                        2,
                        false
                    )
                    a.nextOrder = S.clock + 10
                elseif O.duty(m) == "Patrulhar" and S.safe then
                    ai(
                        "lure",
                        "TASK::TASK_WANDER_IN_AREA",
                        "h,v3,f32,f32,f32,b->",
                        a.ped,
                        S.safe.x,
                        S.safe.y,
                        S.safe.z,
                        16,
                        1,
                        2,
                        false
                    )
                elseif follows and near(q, p) > 4 then
                    ai(
                        "goto",
                        "TASK::TASK_GO_TO_ENTITY",
                        "h,h,i32,f32,f32->",
                        a.ped,
                        me,
                        -1,
                        2.5,
                        3.0
                    )
                elseif not follows and near(q, target) > 13 then
                    removeActor(a)
                    R.actors[m] = nil
                else
                    call("TASK::CLEAR_PED_TASKS", "h,b->", a.ped, true)
                end
            end
        end
    end
end
local function raid(p)
    if #R.enemies > 0 then
        return
    end
    R.raidTime = 80
    D.raids += 1
    for i = 1, 2 do
        local a =
            X.npc_new({ x = p.x + 25, y = p.y + i * 4, z = p.z, name = "Estrada" }, "Saqueador")
        table.insert(R.enemies, a)
    end
    toast("Saqueadores na area!")
end
local function factions(me, p, dt)
    D.patrol -= dt
    if
        D.patrol <= 0
        and not D.campaign.event
        and not D.campaign.signal
        and not (R.front and R.front.battle)
        and not S.siege
        and not S.horde
        and not S.in_safe
        and S.interior == 0
    then
        D.patrol = 300 + rand() * 180
        if D.campaign.mode ~= 12 and rand() < 0.5 + D.reputation / 200 then
            D.rations += 2
            D.materials += 1
            toast("Caravana local enviou 2 provisoes e sucata")
        else
            raid(p)
        end
    end
    if not R.raidTime then
        return
    end
    R.raidTime -= dt
    for i = #R.enemies, 1, -1 do
        local a = R.enemies[i]
        local dead = a.ped and same(a.ped, a) and is_dead(a.ped)
        if dead or R.raidTime <= 0 or near(p, a) > 150 then
            if dead then
                D.reputation = math.min(90, D.reputation + 5)
                D.materials += 2
                toast("Estrada segura: +2 sucatas")
            end
            removeActor(a)
            table.remove(R.enemies, i)
        elseif ready(a, me, p) and (a.nextOrder or 0) < S.clock then
            a.nextOrder = S.clock + 3
            armed(a, true)
            attack(a.ped, me)
        end
    end
end
function O.tick(me, dt)
    R.elapsed += dt
    if R.elapsed < 0.5 then
        return
    end
    dt = math.min(1, R.elapsed)
    R.elapsed = 0
    local p = point(me)
    if not p then
        return
    end
    O.campaign(me, p, dt)
    world(me, p, dt)
    survival(me, p, dt)
    defense(p, dt)
    factions(me, p, dt)
    community(me, p, dt)
end
