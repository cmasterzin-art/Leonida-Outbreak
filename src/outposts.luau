local function stations()
    local v = D.campaign
    v.posts = v.posts or {}
    return v.posts
end
local function localPost(p)
    for i, post in stations() do
        if near(p, post) < 35 then
            return i, post
        end
    end
    return nil
end
function O.buildZone(p)
    return (D.campaign.mode ~= 10 and home(p)) or localPost(p) ~= nil
end
local function stationRows(row)
    local posts = stations()
    row("Postos " .. #posts .. "/3 | Fundar por 6 sucatas", function(me, p)
        if vehicle_of(me) or S.interior ~= 0 or #posts >= 3 or home(p) or D.materials < 6 then
            toast("A pe, no exterior, longe da base")
            return
        end
        for _, q in posts do
            if near(p, q) < 90 then
                toast("Posto proximo")
                return
            end
        end
        local q = table.clone(p)
        q.food = 0
        D.materials -= 6
        table.insert(posts, q)
        record("Posto " .. #posts .. " | raio de 35 m")
    end)
    for i, q in posts do
        row(
            "Marcar posto "
                .. i
                .. " / reserva "
                .. q.food
                .. " / energia "
                .. math.floor(q.power or 0),
            function()
                mark(q, "Posto " .. i)
            end
        )
    end
    row("Depositar 2 provisoes no posto", function(_, p)
        local _, q = localPost(p)
        if q and D.rations >= 2 then
            D.rations -= 2
            q.food += 2
        else
            toast("Posto ou comida ausente")
        end
    end)
    row("Comer no posto", function(_, p)
        local _, q = localPost(p)
        if q and q.food > 0 then
            q.food -= 1
            S.hunger = math.min(100, S.hunger + 35)
        else
            toast("Sem reserva local")
        end
    end)
    row("Desmobilizar posto vazio (+3 sucatas)", function(_, p)
        local i, q = localPost(p)
        if not q or q.food > 0 then
            toast("Esvazie a reserva local")
            return
        end
        for _, b in D.builds do
            if near(b, q) < 40 then
                toast("Desmonte as estruturas locais")
                return
            end
        end
        table.remove(posts, i)
        D.materials += 3
    end)
    row("Ajustar por vizinho: " .. (R.align and "sim" or "nao"), function()
        R.align = not R.align
    end)
end
local function utilities()
    local v = D.campaign
    if D.time < (v.utilityAt or 120) then
        return
    end
    v.utilityAt = D.time + 120
    if count("estufa") > 0 and v.water >= 2 then
        v.water -= 2
        D.rations += 3
    end
    for _, b in D.builds do
        if b.kind == "purificador" and b.hp > 0 and v.water >= 1 and (v.clean or 0) < 12 then
            local grid = O.powerGrid(b)
            if grid.power >= 15 then
                v.water -= 1
                grid.power -= 15
                v.clean = (v.clean or 0) + 1
            end
        end
    end
    if v.mode ~= 12 and count("quarentena") > 0 then
        for _, m in D.members do
            if not m.away and m.infection > 0 then
                m.hidden = false
                m.infection = math.max(0, m.infection - 12)
                break
            end
        end
    end
end
