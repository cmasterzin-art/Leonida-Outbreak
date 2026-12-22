local traits = { "Altruista", "Impulsivo", "Reservado", "Leal", "Insone", "Oportunista" }
function O.enroll(m)
    local v = D.campaign
    if m.id then
        return
    end
    v.serial += 1
    m.id, m.age, m.trait = v.serial, rand_int(19, 65), traits[rand_int(1, #traits)]
    m.order, m.infection, m.skill, m.relation, m.task = 1, 0, rand_int(30, 75), 0, rand_int(1, 3)
    m.morale, m.hunger, m.loyalty = 65, 100, 50
    m.inventory = { food = 1, meds = 0 }
end
for _, m in D.members do
    O.enroll(m)
end
function O.mourn(m)
    for _, other in D.members do
        if other.friend == m.name and (other.relation or 0) > 0 then
            other.morale = math.max(0, other.morale - 20)
            other.grief = D.time + 240
        end
    end
    record(m.name .. " morreu defendendo o grupo")
end
local function repair(b, upgrade)
    b.level = b.level or 1
    b.maxHp = b.maxHp or math.max(b.hp, 6)
    local cost = if upgrade then 3 else 1
    if upgrade and b.level >= 3 then
        toast("Nivel maximo")
        return
    end
    if not upgrade and b.hp >= b.maxHp then
        toast("Estrutura intacta")
        return
    end
    if D.materials < cost then
        toast("Falta sucata na base")
        return
    end
    D.materials -= cost
    if upgrade then
        b.level += 1
        b.maxHp += 6
    end
    b.hp = b.maxHp
    record(b.kind .. " | nivel " .. b.level .. " | resistencia " .. b.hp)
end
local function work(p, upgrade)
    local best, dist = nil, 5
    for _, b in D.builds do
        if near(p, b) < dist then
            best, dist = b, near(p, b)
        end
    end
    if best then
        repair(best, upgrade)
    else
        toast("Aproxime-se da estrutura")
    end
end
local function assign(m)
    if m.away then
        toast("Aguarde o retorno")
        return
    end
    m.order = R.order or 1
    if table.find({ 5, 6, 7, 11 }, m.order) then
        m.away = D.time + 90
        if D.campaign.patrols and R.lastPos then
            m.departure = table.clone(R.lastPos)
            m.destination = atRange(R.lastPos, 70)
        end
        record(m.name .. " partiu em expedicao")
    else
        record(m.name .. " / " .. orders[m.order])
    end
end
local function expedition(m, p)
    m.away, m.destination, m.departure = nil, nil, nil
    if rand() * 100 > m.skill + 38 then
        if not m.distress and O.dispatch(12, p, m) then
            return
        end
        m.infection += 25
        m.hidden = m.trait == "Reservado"
        record(m.name .. " voltou ferido")
    elseif m.order == 5 then
        D.rations += 4
    elseif m.order == 6 then
        m.inventory.meds += 2
    elseif m.order == 7 then
        D.materials += 3
        local t = D.campaign.towns[m.sector or R.zone]
        t.rep = math.min(100, t.rep + 5)
        record(m.name .. " explorou " .. t.name)
    elseif
        D.campaign.mode ~= 12
        and m.order == 11
        and #D.members < 4 + math.min(2, count("barraca"))
    then
        local n = {
            name = names[rand_int(1, #names)],
            role = roles[rand_int(1, #roles)],
            model = MERCHANT_MODELS[1],
            hp = 100,
            xp = 0,
            trust = 25,
            brave = true,
        }
        O.enroll(n)
        table.insert(D.members, n)
        record("Resgate de " .. n.name)
    end
    m.order = 1
    m.xp += 5
    record(m.name .. " voltou ao grupo")
end
local function social(me, p, dt)
    local v = D.campaign
    if not S.night then
        for _, b in D.builds do
            if b.kind == "solar" and b.hp > 0 and O.powerGrid(b) == D then
                D.power = math.min(3600, D.power + dt * 2 * (b.level or 1))
            end
        end
    end
    if S.resting and O.powered("enfermaria", D) then
        D.infection = math.max(0, D.infection - dt)
    end
    if D.time >= (v.nextCrop or 240) then
        v.nextCrop = D.time + 240
        D.rations += count("horta") * 2
        if count("oficina") > 0 then
            v.parts += 1
        end
    end
    if v.mode == 12 then
        return
    end
    local turn = D.time >= (v.nextSocial or 90)
    if turn then
        v.nextSocial = D.time + 90
    end
    for i = #D.members, 1, -1 do
        local m = D.members[i]
        O.enroll(m)
        if m.away and not m.distress and D.time >= m.away then
            expedition(m, p)
        end
        if m.away or not turn then
            continue
        end
        shift(m)
        m.hunger = clamp(m.hunger + (if D.rations > 0 then 10 else -15), 0, 100)
        m.morale =
            clamp((m.morale + D.morale) / 2 + (if m.trait == "Insone" then -4 else 1), 0, 100)
        if m.infection > 0 then
            m.infection += 10
        end
        if S.siege and not m.away and rand() < 0.15 then
            m.infection += 20
            m.hidden = m.trait == "Reservado"
        end
        if m.order == 8 then
            for _, b in D.builds do
                if b.hp < (b.maxHp or 6) then
                    repair(b, false)
                    break
                end
            end
        elseif m.order == 9 and count("horta") > 0 then
            D.rations += 2
        elseif m.order == 12 then
            m.skill = math.min(100, m.skill + 4)
        end
        local other = D.members[i % #D.members + 1]
        if other and other ~= m then
            m.friend = other.name
            local conflict = rand() < (if m.trait == "Impulsivo" then 0.48 else 0.18)
            m.relation = clamp(m.relation + (if conflict then -9 else 4), -100, 100)
            if conflict then
                D.morale = math.max(0, D.morale - 2)
                record("Discussao entre " .. m.name .. " e " .. other.name)
            end
        end
        m.loyalty = clamp(m.loyalty + (m.morale - 45) / 9 + m.relation / 30, 0, 100)
        if m.infection >= 100 or m.loyalty < 8 then
            local a = R.actors[m]
            local h = a and a.ped
            if m.infection >= 100 and h and same(h, a) then
                FRIENDS[h] = nil
                blip_remove(a.blip)
                zombify(h, me)
                if S.zombies[h] then
                    X.become_aware(h, S.zombies[h], me)
                end
                record(m.name .. " virou infectado")
            else
                removeActor(a)
                if m.trait == "Oportunista" then
                    D.materials = math.max(0, D.materials - 3)
                    raid(p)
                end
                record(m.name .. " deixou o grupo")
            end
            R.actors[m] = nil
            table.remove(D.members, i)
        end
    end
    if turn then
        local high, chosen = -1, ""
        for _, m in D.members do
            local vote = m.trust + m.loyalty + m.relation + m.xp / 10
            if vote > high then
                high, chosen = vote, m.name
            end
        end
        if chosen ~= v.chief then
            v.chief = chosen
            if chosen ~= "" then
                record("Lider eleito: " .. chosen)
            end
        end
    end
    R.selected = math.clamp(R.selected, 1, math.max(1, #D.members))
end
local function resident(m, cmd)
    if D.campaign.mode == 12 or (m and m.away) then
        toast("Morador indisponivel")
        return
    end
    if not m then
        toast("Recrute no abrigo pelo F4")
        return
    end
    if cmd == 1 then
        m.sector = R.diplomat
        assign(m)
    elseif cmd == 2 then
        if not take("medicine", 1) then
            toast("Exige analgesico")
            return
        end
        m.hidden = false
        record(m.name .. " | infeccao " .. m.infection .. "%")
    elseif cmd == 3 then
        if m.inventory.meds > 0 then
            m.inventory.meds -= 1
        elseif not take("kit", 1) then
            toast("Exige kit medico")
            return
        end
        m.infection, m.hidden = 0, false
        m.trust = math.min(100, m.trust + 8)
    else
        local item = ({ "acqua", "bende", "munizioni" })[m.task]
        if take(item, 1) then
            m.trust = math.min(100, m.trust + 15)
            D.morale = math.min(100, D.morale + 3)
            m.task = m.task % 3 + 1
            record("Pedido atendido. Confianca +15")
        else
            toast("Leve " .. ITEMS[item].nome)
        end
    end
end
local function diplomacy(cmd, p)
    local t = D.campaign.towns[R.diplomat]
    if not t.x then
        toast("Aguarde o carregamento do mapa")
        return
    end
    if cmd == 1 then
        mark(t, "Setor " .. t.name)
        return
    end
    if near(t, p) > 160 and count("comando") == 0 then
        toast("Visite o setor ou construa o comando")
        return
    end
    if D.campaign.mode == 12 then
        toast("Alone: diplomacia suspensa")
        return
    end
    if cmd == 2 then
        if D.rations < 2 then
            toast("Faltam duas provisoes")
            return
        end
        D.rations -= 2
        t.stock += 2
        t.rep = math.min(100, t.rep + 12)
    elseif cmd == 3 then
        if t.rep < 40 then
            toast("Exige reputacao 40")
            return
        end
        t.ally = true
    elseif cmd == 4 then
        if not t.ally or t.stock < 4 or D.time < (t.rescue or 0) then
            toast("Ajuda indisponivel")
            return
        end
        t.stock -= 4
        D.rations += 3
        D.materials += 2
        t.rescue = D.time + 300
    elseif cmd == 5 then
        local cost = if t.ally then 1 else 3
        if D.materials < cost or t.stock < 1 or t.rep < 0 then
            toast("Troca indisponivel")
            return
        end
        D.materials -= cost
        t.stock -= 1
        D.rations += 2
    elseif cmd == 6 then
        t.rep = -80
        t.ally = false
        t.pact = nil
        raid(p)
    end
    record(t.name .. " | reputacao " .. t.rep)
end
