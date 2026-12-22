-- Only live actors have handles. The sector keeps the garrison, battle and
-- captive across travel, shutdown and reload. Slot deaths cannot respawn.
do
    local function clear()
        for _, unit in R.troops do
            removeActor(unit)
        end
        table.clear(R.troops)
        R.front = nil
    end
    O.clearFront = clear
    local function seed(t)
        if not t.camp then
            local q = O.safePoint(t.x, t.y, t.z) or { x = t.x, y = t.y, z = t.z }
            t.camp = { x = q.x, y = q.y, z = q.z, guards = math.min(4, t.pop), owner = t.owner }
        end
        local camp = t.camp
        if camp.owner ~= t.owner and not camp.battle then
            camp.owner = t.owner
            camp.guards = math.min(3, t.pop)
            camp.dead = {}
            if R.front == camp then
                clear()
            end
        end
        camp.dead = camp.dead or {}
        return camp
    end
    local function strength(camp, start, n)
        local count = 0
        for i = start, start + n - 1 do
            if not camp.dead[tostring(i)] then
                count += 1
            end
        end
        return count
    end
    function O.frontStart(i, enemy)
        local v = D.campaign
        local t = v.towns[i]
        if not t.x or not v.towns[enemy] then
            return false
        end
        local c = seed(t)
        if
            not v.patrols
            or v.mode == 12
            or c.battle
            or c.captive
            or enemy == t.owner
            or (c.rest or 0) > D.time
        then
            return false
        end
        c.battle = { enemy = enemy, n = math.min(4, v.towns[enemy].pop), untilTime = D.time + 300 }
        if R.front == c then
            clear()
        end
        record(groups[enemy] .. " avanca sobre " .. t.name)
        return true
    end
    local function settle(t, c, winner, loser)
        local v = D.campaign
        local defeated = v.towns[loser]
        defeated.pop = math.max(2, defeated.pop - 2)
        defeated.stock = math.max(0, defeated.stock - 2)
        v.towns[winner].stock = math.min(90, v.towns[winner].stock + 2)
        t.owner, c.owner = winner, winner
        c.captive = { origin = loser, deadline = D.time + 600 }
        c.battle, c.dead, c.guards, c.rest = nil, {}, 2, D.time + 720
        v.battles = (v.battles or 0) + 1
        if R.front == c then
            clear()
        end
        record(groups[winner] .. " venceu. Prisioneiro em " .. t.name)
    end
    local function unit(me, p, c, id, side)
        local key = tostring(id)
        if c.dead[key] then
            return
        end
        local a = R.troops[id]
        if not a then
            local q = {
                x = c.x + (if id == 9 then 0 elseif id < 5 then -7 else 7),
                y = c.y + ((id - 1) % 4 - 1.5) * 3,
                z = c.z,
                name = "Posto",
            }
            a = X.npc_new(q, if id == 9 then "Prisioneiro" else groups[side])
            a.model = MERCHANT_MODELS[(side * 3 + id) % #MERCHANT_MODELS + 1]
            a.side = side
            R.troops[id] = a
        end
        if a.ped and not same(a.ped, a) then
            removeActor(a)
            R.troops[id] = nil
        elseif a.ped and is_dead(a.ped) then
            c.dead[key] = true
            removeActor(a)
            R.troops[id] = nil
            if id == 9 then
                c.captive = nil
                record("O prisioneiro morreu")
            end
        elseif ready(a, me, p) then
            if id == 9 then
                if not a.bound then
                    a.bound = true
                    call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", a.ped, true)
                end
            else
                armed(a, true)
            end
        end
    end
    function O.frontTick(me, p)
        local v = D.campaign
        if not v.patrols or v.mode == 12 then
            if R.front then
                clear()
            end
            return
        end
        local closest, range = nil, 100
        for i, t in v.towns do
            local c = seed(t)
            local b = c.battle
            local n = strength(c, 1, c.guards)
            if b then
                local invaders = strength(c, 5, b.n)
                if n == 0 or invaders == 0 or D.time >= b.untilTime then
                    local won = invaders > 0
                        and (
                            n == 0
                            or invaders + v.towns[b.enemy].stock / 20
                                > n + v.towns[t.owner].stock / 20
                        )
                    settle(t, c, if won then b.enemy else t.owner, if won then t.owner else b.enemy)
                end
            elseif c.captive and D.time >= c.captive.deadline then
                c.captive = nil
                if R.front == c then
                    clear()
                end
            elseif n < c.guards and (c.recruitAt or 0) <= D.time and not c.captive then
                if c.recruitAt and v.towns[c.owner].stock >= 2 then
                    for j = 1, c.guards do
                        if c.dead[tostring(j)] then
                            c.dead[tostring(j)] = nil
                            v.towns[c.owner].stock -= 2
                            break
                        end
                    end
                end
                c.recruitAt = D.time + 300
            end
            local d = near(c, p)
            if d < range then
                closest, range = c, d
            end
        end
        if R.front ~= closest or S.interior ~= 0 then
            clear()
        end
        if not closest or S.interior ~= 0 then
            return
        end
        local c = closest
        R.front = c
        local cap = if R.economy then 1 else ({ 1, 2, 3, 4 })[v.profile]
        local function side(first, n, faction)
            local shown = 0
            for i = first, first + n - 1 do
                if not c.dead[tostring(i)] then
                    if shown < cap then
                        unit(me, p, c, i, faction)
                    elseif R.troops[i] then
                        removeActor(R.troops[i])
                        R.troops[i] = nil
                    end
                    shown += 1
                end
            end
        end
        side(1, c.guards, c.owner)
        if c.battle then
            side(5, c.battle.n, c.battle.enemy)
        end
        if c.captive then
            unit(me, p, c, 9, c.captive.origin)
        end
        for i, a in R.troops do
            if i ~= 9 and a.ped and S.clock >= (a.next or 0) then
                a.next = S.clock + 3
                local target
                for j, other in R.troops do
                    if j ~= 9 and a.side ~= other.side and other.ped then
                        target = other.ped
                        break
                    end
                end
                local faction = v.towns[a.side]
                if not target and faction.rep < 0 and not faction.ally then
                    target = me
                end
                if not target then
                    target = closestThreat(c, 26)
                end
                if target then
                    attack(a.ped, target)
                else
                    ai(
                        "lure",
                        "TASK::TASK_WANDER_IN_AREA",
                        "h,v3,f32,f32,f32,b->",
                        a.ped,
                        a.x,
                        a.y,
                        a.z,
                        6,
                        1,
                        2,
                        false
                    )
                end
            end
        end
    end
    function O.frontRows(row, t)
        local v = D.campaign
        if not v.patrols or v.mode == 12 or not t.x then
            return
        end
        local c = t.camp
        if not c then
            return
        end
        row(
            "Guarnicao "
                .. strength(c, 1, c.guards)
                .. " | "
                .. (if c.battle then "Batalha" elseif c.captive then "Cativeiro" else "Vigia"),
            function()
                mark(c, t.name)
            end
        )
        if not c.captive then
            row("Solicitar ofensiva de aliado", function()
                for i, f in v.towns do
                    if
                        f.ally
                        and i ~= t.owner
                        and f.stock >= 4
                        and v.towns[t.owner].rep < 0
                        and O.frontStart(R.diplomat, i)
                    then
                        f.stock -= 4
                        mark(c, "Ofensiva em " .. t.name)
                        return
                    end
                end
                toast("Exige setor hostil e aliado com 4 de estoque")
            end)
        else
            row("Libertar " .. groups[c.captive.origin] .. " / 3 provisoes", function(_, p)
                local a = R.troops[9]
                local q = a and a.ped and point(a.ped)
                if
                    R.front ~= c
                    or not q
                    or not same(a.ped, a)
                    or near(p, q) > 5
                    or is_dead(a.ped)
                then
                    toast("Aproxime-se do prisioneiro")
                    return
                end
                if strength(c, 1, c.guards) > 0 then
                    if D.rations < 3 then
                        toast("Faltam provisoes")
                        return
                    end
                    D.rations -= 3
                end
                local f = v.towns[c.captive.origin]
                f.rep = math.min(100, f.rep + 20)
                f.pop = math.min(24, f.pop + 1)
                c.captive = nil
                call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", a.ped, false)
                removeActor(a)
                R.troops[9] = nil
                record("Resgate concluido | " .. f.name .. " +20")
            end)
        end
    end
end
