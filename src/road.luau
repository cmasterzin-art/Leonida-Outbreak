-- Mobile services stay attached to the registered vehicle.
local function roadRows(row)
    local v = D.campaign
    local function service(label, cost, fn)
        row(label .. " / " .. cost .. " pecas", function(me, p)
            local h = X.nearest_car(me, 5)
            local c = h and vehicle(h)
            if not c or c.stripped or not pin(c) then
                toast("Aproxime-se de um veiculo")
                return
            end
            local _, speed = call("ENTITY::GET_ENTITY_SPEED", "h->f32", h)
            if type(speed) ~= "number" or speed > 0.5 then
                toast("Pare o veiculo")
                return
            end
            local price = if cost > 1 and closeTo(p, "garagem", 12) then cost - 1 else cost
            if v.parts < price then
                toast("Faltam pecas")
                return
            end
            if fn(c, h, p) then
                v.parts -= price
                R.car = c
                record(c.id .. " | " .. label)
            end
        end)
    end
    service("Trocar bateria", 1, function(c)
        if c.battery >= 99 then
            toast("Bateria em bom estado")
            return false
        end
        c.battery = 100
        return true
    end)
    service("Instalar pneu reserva", 1, function(c, h)
        if c.boat or c.tires >= 99 then
            toast("Nao precisa de pneu")
            return false
        end
        if not call("VEHICLE::SET_VEHICLE_TYRE_FIXED", "h,i32->", h, 0) then
            return false
        end
        c.tires = 100
        return true
    end)
    service("Reforcar radiador", 3, function(c)
        if c.radiator then
            toast("Radiador instalado")
            return false
        end
        c.radiator = true
        return true
    end)
    service("Instalar cozinha movel", 3, function(c)
        if not c.mobile or c.kitchen then
            toast("Requer abrigo movel sem cozinha")
            return false
        end
        c.kitchen = true
        return true
    end)
    service("Cozinhar a bordo", 0, function(c, _, p)
        if not c.kitchen or D.rations < 1 or closestThreat(p, 20) then
            toast("Requer cozinha, seguranca e 1 provisao")
            return false
        end
        D.rations -= 1
        S.hunger = math.min(100, S.hunger + 40)
        return true
    end)
    row(if v.camp then "Recolher acampamento" else "Acampar por 2 sucatas", function(me, p)
        if v.camp then
            if near(p, v.camp) > 6 then
                mark(v.camp, "Acampamento")
                return
            end
            v.camp = nil
            D.materials += 2
        elseif
            D.materials >= 2
            and not vehicle_of(me)
            and S.interior == 0
            and not closestThreat(p, 25)
        then
            v.camp = table.clone(p)
            D.materials -= 2
            record("Acampamento montado")
        else
            toast("A pe, em area segura e com 2 sucatas")
        end
    end)
    row("Dormir no acampamento", function(_, p)
        if not v.camp or near(p, v.camp) > 6 or closestThreat(p, 25) or D.rations < 1 then
            toast("Requer acampamento seguro e 1 provisao")
            return
        end
        D.rations -= 1
        S.fatigue = math.max(0, S.fatigue - 50)
        O.noise(35)
    end)
    if R.car then
        row(
            "Temperatura "
                .. math.floor(R.car.heat or 0)
                .. "% | garagem: desconto de 1 em melhorias"
        )
    end
end
