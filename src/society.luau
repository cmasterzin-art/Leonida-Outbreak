-- A patrol is represented off screen by its sector. Only one friendly
-- visitor can be materialized at a time.
local function routine(m)
    if m.distress then
        return "Socorro"
    end
    if m.away then
        return "Viagem"
    end
    if m.order ~= 1 then
        return orders[m.order]
    end
    if R.follow then
        return "Escoltar"
    end
    if S.night and m.trait ~= "Insone" and m.role ~= "soldado" then
        return "Descanso"
    end
    if m.infection > 0 and count("enfermaria") > 0 then
        return "Tratamento"
    end
    return ({
        medico = "Enfermaria",
        mecanico = "Oficina",
        engenheiro = "Reparar",
        soldado = "Patrulhar",
        agricultor = "Plantacao",
        cacador = "Patrulhar",
    })[m.role] or "Grupo"
end
function O.duty(m)
    return routine(m)
end
local function shift(m)
    local job = routine(m)
    if D.campaign.mode == 12 or m.away or m.order ~= 1 then
        return
    end
    if job == "Descanso" then
        m.morale = math.min(100, m.morale + 2 + count("cama"))
    elseif job == "Tratamento" and D.power >= 10 and O.powered("enfermaria", D) then
        m.infection = math.max(0, m.infection - 15)
        D.power -= 10
    elseif job == "Enfermaria" and m.inventory.meds > 0 then
        for _, patient in D.members do
            if not patient.away and patient.infection > 0 and not patient.hidden then
                m.inventory.meds -= 1
                patient.infection = math.max(0, patient.infection - 25)
                record(m.name .. " tratou " .. patient.name)
                break
            end
        end
    elseif job == "Oficina" and count("oficina") > 0 and D.materials > 1 then
        D.materials -= 1
        D.campaign.parts += 1
    elseif job == "Plantacao" and count("horta") > 0 then
        D.rations += 1
    elseif job == "Reparar" then
        for _, b in D.builds do
            if b.hp < (b.maxHp or b.hp) and D.materials > 1 then
                b.hp += 1
                D.materials -= 1
                break
            end
        end
    end
    if m.trait == "Leal" then
        m.loyalty = math.max(15, m.loyalty)
    end
    if m.trait == "Altruista" and D.rations < #D.members and m.inventory.food > 0 then
        m.inventory.food -= 1
        D.rations += 1
    end
end
local function patrols(me, p)
    local v = D.campaign
    local t = v.towns[v.towns[R.zone].owner]
    local a = R.visitors[1]
    if a then
        if
            v.mode == 12
            or not v.patrols
            or a.faction ~= t.name
            or t.rep < 0
            or near(a, p) > 85
            or D.time > a.depart
            or (a.ped and (not same(a.ped, a) or is_dead(a.ped)))
        then
            removeActor(a)
            R.visitors[1] = nil
        elseif ready(a, me, p) and S.clock >= (a.watch or 0) then
            a.watch = S.clock + 4
            local threat = closestThreat(p, 25)
            if t.ally and threat then
                armed(a, true)
                attack(a.ped, threat)
            else
                ai(
                    "lure",
                    "TASK::TASK_WANDER_IN_AREA",
                    "h,v3,f32,f32,f32,b->",
                    a.ped,
                    a.x,
                    a.y,
                    a.z,
                    8,
                    1,
                    2,
                    false
                )
            end
        end
    elseif
        v.mode ~= 12
        and v.patrols
        and not (R.front and R.front.battle)
        and #R.enemies == 0
        and D.time >= (v.patrolAt or 60)
        and S.interior == 0
        and not S.in_safe
        and not S.siege
        and not S.horde
        and not v.signal
        and not v.event
    then
        v.patrolAt = D.time + 240
        if t.rep < 0 then
            raid(p)
            return
        end
        local q = atRange(p, 25)
        q.name = t.name
        local visitor = X.npc_new(q, t.name)
        visitor.faction, visitor.depart = t.name, D.time + 100
        R.visitors[1] = visitor
        record("Patrulha: " .. t.name)
    end
end
local function societyRows(row, t)
    local v = D.campaign
    row("Patrulhas locais: " .. (v.patrols and "sim" or "nao"), function()
        v.patrols = not v.patrols
    end)
    if v.mode == 12 then
        return
    end
    row("Negociar com patrulha: 1 peca por 3 provisoes", function(_, p)
        local a = R.visitors[1]
        local q = a and a.ped and point(a.ped)
        local owner = v.towns[v.towns[R.zone].owner]
        if
            not v.patrols
            or not q
            or not same(a.ped, a)
            or is_dead(a.ped)
            or near(q, p) > 6
            or a.faction ~= owner.name
            or owner.rep < 0
            or owner.stock < 3
            or v.parts < 1
        then
            toast("Aproxime-se e confira o estoque")
            return
        end
        v.parts -= 1
        owner.stock -= 3
        D.rations += 3
        owner.rep = math.min(100, owner.rep + 2)
    end)
    row("Pacto de defesa: 60 rep / 5 provisoes", function()
        if not t.ally or t.rep < 60 or D.rations < 5 then
            toast("Exige aliado e recursos")
            return
        end
        D.rations -= 5
        t.stock += 5
        t.pact = D.day + 3
        record(t.name .. " protege a base ate o dia " .. t.pact)
    end)
    row("Negociar tregua: 4 pecas", function()
        if t.rep >= 0 or v.parts < 4 then
            toast("Exige inimigo e 4 pecas")
            return
        end
        v.parts -= 4
        t.rep, t.ally = 0, false
        record("Tregua com " .. t.name)
    end)
end
