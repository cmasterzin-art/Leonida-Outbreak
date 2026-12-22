local function vehicle(h)
    local model = model_of(h)
    if not model then
        return
    end
    local g = links()
    if not g[h] or g[h].model ~= model then
        local _, boat = call("VEHICLE::IS_THIS_MODEL_A_BOAT", "u64->b", model)
        local _, class = call("VEHICLE::GET_VEHICLE_CLASS", "h->u32", h)
        local width = if boat
                or class == 20
                or class == 12
            then 10
            elseif class == 8 or class == 13 then 3
            else 6
        g[h] = {
            model = model,
            battery = 100,
            body = 100,
            armor = 0,
            engine = 100,
            tires = 100,
            boat = boat == true,
            leak = 0,
            hold = { name = "Carga", w = width, h = 5, items = {} },
        }
    end
    local c = g[h]
    c.pos = point(h) or c.pos
    c.seen = D.time
    return c
end
O.vehicle = vehicle
function O.protectedCar(h)
    local c = links()[h]
    return c and c.id and same(h, c)
end
function O.savedFuel(h)
    local c = links()[h]
    if c and c.id and c.model == model_of(h) then
        return c.fuel
    end
    return nil
end
function O.refueled(h, frac)
    local c = vehicle(h)
    if c then
        if not c.id then
            pin(c)
        end
        c.fuel = clamp(frac, 0, 1)
    end
    if is_my_car(h) then
        S.mycar_fuel = frac
    end
end
function O.applyFuel(h, frac)
    local cap, level = X.petrol(h)
    local prior = S.fuel[h]
    if X.set_fuel(h, frac) then
        if not prior and cap and cap > 0 and level then
            prior = { orig = level / cap }
            S.fuel[h] = prior
        end
        if prior then
            prior.last = frac
        end
        if is_my_car(h) then
            S.mycar_fuel = frac
        end
    end
end
function O.motor(h, frac)
    local car = vehicle(h)
    if not car then
        return frac
    end
    R.car = car
    if car.stripped then
        call("VEHICLE::SET_VEHICLE_ENGINE_ON", "h,b,b,b->", h, false, true, true)
        return frac
    end
    if not car.id and not R.registryFull then
        R.registryFull = not pin(car)
    end
    local _, run = call("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING", "h->b", h)
    local _, speed = call("ENTITY::GET_ENTITY_SPEED", "h->f32", h)
    local _, alarm = call("VEHICLE::IS_VEHICLE_ALARM_ACTIVATED", "h->b", h)
    if alarm then
        O.noise(120)
    end
    local distance = if type(speed) == "number" then math.abs(speed) else 0
    local _, bodyHP = call("VEHICLE::GET_VEHICLE_BODY_HEALTH", "h->f32", h)
    local _, engine = call("VEHICLE::GET_VEHICLE_ENGINE_HEALTH", "h->f32", h)
    -- Host profiles expose either normalised health or thousandths.
    if type(bodyHP) == "number" and bodyHP <= 1 then
        bodyHP *= 1000
    end
    if type(engine) == "number" and engine <= 1 then
        engine *= 1000
    end
    if type(bodyHP) == "number" and car.prev and bodyHP < car.prev then
        local damage = (car.prev - bodyHP) / 10
        car.body = math.max(0, car.body - math.max(0, damage - car.armor))
        car.armor = math.max(0, car.armor - damage)
    end
    car.prev = bodyHP
    if type(engine) == "number" then
        car.engine = math.min(car.engine, math.max(0, engine / 10))
    end
    car.battery = clamp(car.battery + (if run then 0.08 else -0.09), 0, 100)
    if not car.boat then
        car.tires = math.max(0, car.tires - distance / 1100)
        local _, flat = call("VEHICLE::IS_VEHICLE_TYRE_BURST", "h,i32,b->b", h, 0, false)
        if flat then
            car.tires = 0
        end
    end
    local elapsed = math.clamp(S.clock - (car.heatAt or S.clock), 0, 5)
    car.heatAt = S.clock
    car.heat = clamp(
        (car.heat or 0)
            + elapsed * (if distance > 35 then (if car.radiator then 0.18 else 0.65) else -1.5),
        0,
        100
    )
    local hot = if car.heat > 85 then elapsed * 0.4 else 0
    car.engine = math.max(0, car.engine - distance / 1700 - hot)
    car.leak = if car.body < 40 then 0.002 else 0
    if car.leak > 0 or distance > 1 then
        local level =
            math.max(0, frac - car.leak - distance * (if car.tires <= 0 then 0.00004 else 0.000008))
        if X.set_fuel(h, level) then
            frac = level
        end
    end
    if car.engine <= 0 or car.battery <= 0 or car.body <= 0 then
        call("VEHICLE::SET_VEHICLE_ENGINE_ON", "h,b,b,b->", h, false, true, true)
    end
    car.fuel = frac
    return frac
end
function O.fix(h)
    local c = vehicle(h)
    if c and not c.stripped then
        c.heat = 0
        c.body, c.engine, c.tires, c.battery, c.leak, c.prev = 100, 100, 100, 100, 0, nil
    end
end
local function garage(me, cmd)
    local h = X.nearest_car(me, 5)
    local c = h and vehicle(h)
    if not h or not c then
        toast("Aproxime-se de um veiculo")
        return
    end
    local v = D.campaign
    if not pin(c) then
        return
    end
    R.car = c
    if c.stripped and cmd ~= 5 then
        toast("Veiculo desmontado")
        return
    end
    if cmd == 1 then
        if
            vehicle_of(me)
            or driver_of(h)
            or is_my_car(h)
            or c.stripped
            or O.inFleet(c)
            or c.haven
        then
            toast("Escolha outro veiculo vazio")
            return
        end
        c.stripped = true
        c.battery, c.engine = 0, 0
        v.parts += 3
        O.noise(100)
        record("Desmonte: 3 pecas")
    elseif cmd == 2 then
        if v.parts < 1 then
            toast("Precisa de uma peca")
            return
        end
        if call("VEHICLE::SET_VEHICLE_FIXED", "h->", h) then
            v.parts -= 1
            O.fix(h)
            if not c.boat then
                call("VEHICLE::SET_VEHICLE_TYRE_FIXED", "h,i32->", h, 0)
            end
            toast("Reparo completo")
        end
    elseif cmd == 3 then
        if c.armor >= 100 or c.stripped then
            toast("Blindagem indisponivel")
            return
        end
        if D.materials < 4 then
            toast("Precisa de quatro sucatas")
            return
        end
        D.materials -= 4
        c.armor = math.min(100, c.armor + 30)
    elseif cmd == 4 then
        if vehicle_of(me) then
            toast("Saia do veiculo para coletar gasolina")
            return
        end
        local cap, level = X.petrol(h)
        if not cap or not level or level / cap < 0.4 or not take("tanica_vuota", 1) then
            toast("Precisa de galao vazio e tanque a 40%")
            return
        end
        local result = level / cap - 0.4
        if X.set_fuel(h, result) then
            if not give("tanica") then
                X.set_fuel(h, level / cap)
                give("tanica_vuota")
                return
            end
            S.fuel[h] = S.fuel[h] or { orig = level / cap }
            c.fuel = result
            S.fuel[h].last = result
            if is_my_car(h) then
                S.mycar_fuel = result
            end
            toast("Combustivel transferido")
        else
            give("tanica_vuota")
        end
    elseif cmd == 5 then
        if vehicle_of(me) then
            toast("Desca antes de abrir a carga")
            return
        end
        R.visible = false
        open_bag(c.hold)
    elseif cmd == 6 then
        if D.materials < 5 then
            toast("Precisa de cinco sucatas")
            return
        end
        if not c.mobile then
            c.mobile = true
            D.materials -= 5
            c.hold.w = 10
        end
        toast("Abrigo movel pronto")
    elseif cmd == 7 then
        local _, speed = call("ENTITY::GET_ENTITY_SPEED", "h->f32", h)
        if not c.mobile or not speed or speed > 0.5 or closestThreat(point(me), 20) then
            toast("Precisa de abrigo movel parado e area segura")
            return
        end
        S.fatigue = math.max(0, S.fatigue - 30)
        S.thirst = math.max(0, S.thirst - 8)
    end
end
local function observeCars(me)
    if D.time < (R.nextCar or 0) then
        return
    end
    R.nextCar = D.time + 5
    for handle, c in links() do
        if (not c.id and D.time - c.seen > 60) or not same(handle, c) then
            R.links[handle] = nil
            R.registryFull = nil
        end
    end
    local h = X.nearest_car(me, 12)
    R.car = if h then vehicle(h) else nil
    if h and not driver_of(h) then
        R.abandoned = point(h)
        local _, ring = call("VEHICLE::IS_VEHICLE_ALARM_ACTIVATED", "h->b", h)
        if ring and R.abandoned then
            local a = R.abandoned
            X.make_noise(a.x, a.y, a.z, 100, me)
        end
    end
end
