-- Handles and attached objects belong to this session only.
do
    local escort = {}
    local panels = {}
    local function detach(h)
        local pair = panels[h]
        if not pair then
            return
        end
        for _, b in pair do
            clearProp(b)
        end
        panels[h] = nil
    end
    local function release(i)
        local e = escort[i]
        if e then
            if e.braked and same(e.h, e.c) then
                call("VEHICLE::SET_VEHICLE_HANDBRAKE", "h,b->", e.h, false)
            end
            removeActor(e.driver)
            R.visitors[e.key] = nil
            escort[i] = nil
        end
    end
    local function unmoor()
        local m = R.moor
        if m and same(m.h, m.c) then
            call("VEHICLE::SET_BOAT_ANCHOR", "h,b->", m.h, false)
        end
        R.moor = nil
    end
    function O.stopFleet()
        for i = 1, 2 do
            release(i)
        end
        for h in panels do
            detach(h)
        end
        unmoor()
    end
    local function plates(h, c, p, q)
        if not panels[h] then
            local _, speed = call("ENTITY::GET_ENTITY_SPEED", "h->f32", h)
            if not speed or speed > 0.5 then
                return
            end
            local size = O.bounds(c.model)
            local x = clamp(size[1] / 2, 0.65, 1.6)
            local height = clamp(size[3] * 0.25, 0.25, 0.8)
            local pair = {}
            for i, sign in { -1, 1 } do
                local ok, sx, sy, sz = call(
                    "ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS",
                    "h,v3->v3",
                    h,
                    sign * (x + 1.6),
                    0,
                    height
                )
                if not ok or not sz then
                    return
                end
                pair[i] = {
                    x = sx,
                    y = sy,
                    z = sz,
                    hp = 1,
                    angle = 0,
                    lift = 1,
                    kind = "grade",
                    model = plans[3][2],
                    open = true,
                    side = sign * x,
                    height = height,
                }
            end
            panels[h] = pair
        end
        for _, b in panels[h] do
            local e = R.props[b]
            if not b.pinned then
                if near(q, b) > 6 then
                    detach(h)
                    return
                end
                stream(b, p)
                e = R.props[b]
                if e and e.h then
                    call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", e.h, false)
                    local ok = call(
                        "ENTITY::ATTACH_ENTITY_TO_ENTITY",
                        "h,h,i32,v3,v3,b,b,b,b,i32->",
                        e.h,
                        h,
                        -1,
                        b.side,
                        0,
                        b.height,
                        0,
                        0,
                        math.pi / 2,
                        false,
                        false,
                        false,
                        false,
                        2
                    )
                    if not ok then
                        clearProp(b)
                    end
                    b.pinned = true
                end
            elseif e and e.h then
                local _, attached = call("ENTITY::IS_ENTITY_ATTACHED_TO_ENTITY", "h,h->b", e.h, h)
                if attached == false then
                    clearProp(b)
                end
            end
        end
    end
    local function assign(me, p, h, c)
        local q = point(h)
        if
            not q
            or near(p, q) > 40
            or c.boat
            or c.stripped
            or c.engine <= 0
            or driver_of(h)
            or not same(h, c)
            or h == vehicle_of(me)
            or D.campaign.mode == 12
        then
            return false
        end
        if not c.fuel then
            local cap, level = X.petrol(h)
            if cap and cap > 0 and level then
                c.fuel = clamp(level / cap, 0, 1)
            end
        end
        if not c.fuel or c.fuel <= 0 or c.battery <= 0 or c.body <= 0 then
            return false
        end
        local i = if not escort[1] then 1 else 2
        if escort[i] then
            return false
        end
        local a =
            X.npc_new({ x = q.x + 2, y = q.y, z = q.z, name = "Comboio" }, "Motorista " .. c.id)
        local key = "convoy" .. i
        R.visitors[key] = a
        escort[i] = { driver = a, h = h, c = c, key = key, deadline = S.clock + 22 }
        return true
    end
    function O.fleetTick(me, p)
        local v = D.campaign
        local lead = vehicle_of(me)
        for i, e in escort do
            local h, a = e.h, e.driver
            local q = valid(h) and point(h)
            local drv = q and driver_of(h)
            if
                v.mode == 12
                or not q
                or near(q, p) > 160
                or links()[h] ~= e.c
                or not same(h, e.c)
                or e.c.stripped
                or e.c.engine <= 0
                or e.c.body <= 0
                or e.c.battery <= 0
                or lead == h
                or (a.ped and (not same(a.ped, a) or is_dead(a.ped)))
                or (drv and drv ~= a.ped)
                or (not drv and S.clock > e.deadline)
            then
                release(i)
            elseif ready(a, me, p) then
                if not drv then
                    call("VEHICLE::SET_VEHICLE_HANDBRAKE", "h,b->", h, true)
                    call("PED::SET_PED_INTO_VEHICLE", "h,h,i32->", a.ped, h, -1)
                    e.braked = true
                elseif not lead or near(p, q) < 9 + i * 4 or (e.c.fuel or 1) <= 0 then
                    if not e.braked then
                        call("TASK::CLEAR_PED_TASKS", "h,b->", a.ped, true)
                        call("VEHICLE::SET_VEHICLE_HANDBRAKE", "h,b->", h, true)
                    end
                    e.braked = true
                elseif S.clock >= (e.next or 0) then
                    e.next = S.clock + 2
                    e.braked = false
                    call("VEHICLE::SET_VEHICLE_HANDBRAKE", "h,b->", h, false)
                    local ok, x, y, z = call(
                        "ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS",
                        "h,v3->v3",
                        lead,
                        0,
                        -i * 8,
                        0
                    )
                    if ok and z then
                        call(
                            "TASK::TASK_VEHICLE_DRIVE_TO_COORD",
                            "h,h,v3,f32,i32,u64,i32,f32,f32->",
                            a.ped,
                            h,
                            x,
                            y,
                            z,
                            15,
                            0,
                            0,
                            786603,
                            5.0,
                            2.0
                        )
                        if e.c.fuel then
                            e.c.fuel = math.max(0, e.c.fuel - 0.0006)
                            O.applyFuel(h, e.c.fuel)
                        end
                        e.c.pos = q
                    end
                end
            end
        end
        for h in panels do
            local c = links()[h]
            local q = valid(h) and point(h)
            if
                not v.grilles
                or not q
                or near(p, q) > 45
                or not c
                or c.armor <= 0
                or not same(h, c)
            then
                detach(h)
            end
        end
        if v.grilles then
            local n = 0
            for h in panels do
                n += 1
            end
            for h, c in links() do
                if c.armor > 0 and not c.boat and (panels[h] or n < 3) and same(h, c) then
                    local q = point(h)
                    if q and near(p, q) < 35 then
                        if not panels[h] then
                            n += 1
                        end
                        plates(h, c, p, q)
                    end
                end
            end
        end
        local m = R.moor
        if m then
            if not same(m.h, m.c) or links()[m.h] ~= m.c then
                unmoor()
                return
            end
            local _, wet = call("ENTITY::IS_ENTITY_IN_WATER", "h->b", m.h)
            local _, speed = call("ENTITY::GET_ENTITY_SPEED", "h->f32", m.h)
            if not wet or not speed or speed > 0.5 then
                unmoor()
                return
            end
            local c = m.c
            if D.time >= (c.distillAt or 0) then
                c.distillAt = D.time + 90
                if c.battery >= 3 and (c.fresh or 0) < 8 then
                    c.battery -= 3
                    c.fresh = (c.fresh or 0) + 1
                end
            end
        end
    end
    function O.inFleet(c)
        for _, e in escort do
            if e.c == c then
                return true
            end
        end
        return R.moor and R.moor.c == c
    end
    function O.convoyRow(row, id, saved)
        local slot
        for i, e in escort do
            if e.c == saved then
                slot = i
            end
        end
        row(
            if slot then "Dispensar motorista " .. id else "Comboio: designar motorista " .. id,
            function(me, p)
                if slot then
                    release(slot)
                    return
                end
                local h = owned(id)
                if not h or not saved.favorite or not assign(me, p, h, saved) then
                    toast("Escolha favorito livre ate 40 m. Limite 2")
                else
                    record("Motorista chamado | " .. id)
                end
            end
        )
    end
    function O.fleetRows(row)
        local v = D.campaign
        row("Grades nos blindados: " .. (v.grilles and "sim" or "nao"), function()
            v.grilles = not v.grilles
        end)
        row("Dispensar comboio", function()
            for i = 1, 2 do
                release(i)
            end
        end)
        row("Base maritima: instalar / 6 sucatas e 3 pecas", function(me)
            local h = X.nearest_car(me, 5)
            local c = h and vehicle(h)
            if c then
                local _, speed = call("ENTITY::GET_ENTITY_SPEED", "h->f32", h)
                if not speed or speed > 0.5 then
                    toast("Pare o barco")
                    return
                end
            end
            if
                not c
                or not c.boat
                or c.stripped
                or c.haven
                or D.materials < 6
                or v.parts < 3
                or not pin(c)
            then
                toast("Use barco sem base e confira recursos")
                return
            end
            D.materials -= 6
            v.parts -= 3
            c.haven, c.mobile, c.kitchen, c.fresh = true, true, true, 0
            c.hold.w = 10
            record("Base maritima instalada | " .. c.id)
        end)
        row(if R.moor then "Levantar ancora" else "Ancorar a base", function(me)
            if R.moor then
                unmoor()
                return
            end
            local h = X.nearest_car(me, 5)
            local c = h and links()[h]
            if not c or not c.haven or not same(h, c) then
                toast("Aproxime-se de uma base maritima")
                return
            end
            local _, speed = call("ENTITY::GET_ENTITY_SPEED", "h->f32", h)
            local _, water = call("ENTITY::IS_ENTITY_IN_WATER", "h->b", h)
            if not water or not speed or speed > 0.5 then
                toast("Pare o barco na agua")
                return
            end
            if call("VEHICLE::SET_BOAT_ANCHOR", "h,b->", h, true) then
                R.moor = { h = h, c = c }
                c.distillAt = D.time + 90
            end
        end)
        if R.moor then
            local m = R.moor
            row("Recolher agua dessalinizada: " .. m.c.fresh, function(_, p)
                local q = same(m.h, m.c) and point(m.h)
                if q and near(p, q) < 7 and m.c.fresh > 0 and give("acqua") then
                    m.c.fresh -= 1
                end
            end)
            row("Pescar na base ancorada", function(_, p)
                local q = same(m.h, m.c) and point(m.h)
                if not q or near(p, q) > 7 or D.time < D.nextFish then
                    toast("Aguarde perto da base")
                    return
                end
                D.nextFish = D.time + 90
                D.rations += 1
                record("Pesca embarcada | +1 provisao")
            end)
        end
    end
end

-- The host returns queue status only. Leave ownership to the world. Never
-- delete traffic, never modify an occupied or ambiguous candidate.
do
    local sedan = "0xBF0A70C52349C98F" -- vise-validate: model-hash
    function O.cancelWreck()
        if R.wreck then
            call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", sedan)
            R.wreck = nil
        end
    end
    function O.wreck(q, index, p)
        local a = R.wreck
        if a and (a.site ~= q or S.clock - a.start > 8 or near(p, q) > 45) then
            O.cancelWreck()
            return
        end
        if
            not a
            and (
                q.accident
                or R.delivery
                or near(p, q) > 38
                or near(p, q) < 14
                or not table.find({ 1, 4, 5, 11, 13 }, index)
            )
        then
            return
        end
        local me = player_ped()
        if not me then
            return
        end
        if not a then
            local x, y = q.x, q.y + 6
            local z = ground_z(x, y, q.z)
            if not z or math.abs(q.z - z) > 1.8 or not O.safePoint(x, y, z) then
                return
            end
            if not call("STREAMING::REQUEST_MODEL", "u64->", sedan) then
                return
            end
            a = { site = q, start = S.clock, x = x, y = y, z = z + 0.3, known = {} }
            R.wreck = a
        end
        local found
        for _, h in nearby_vehicles(me) do
            local pos = point(h)
            if not pos or near(pos, a) < 5 then
                if
                    not pos
                    or not a.sent
                    or a.known[h]
                    or found
                    or driver_of(h)
                    or vehicle_of(me) == h
                    or model_of(h) ~= string.upper(sedan)
                    or O.protectedCar(h)
                    or is_my_car(h)
                then
                    q.accident = true
                    O.cancelWreck()
                    return
                end
                found = h
            elseif not a.sent then
                a.known[h] = true
            end
        end
        if found then
            local ok, speed = call("ENTITY::GET_ENTITY_SPEED", "h->f32", found)
            if ok and speed and speed < 0.5 then
                call("VEHICLE::SET_VEHICLE_ENGINE_HEALTH", "h,f32->", found, 0.24)
                local car = vehicle(found)
                if car then
                    car.engine, car.body, car.battery = 24, 35, 15
                end
            end
            O.cancelWreck()
        elseif not a.sent then
            if near(p, a) < 8 then
                O.cancelWreck()
                return
            end
            local _, ready = call("STREAMING::HAS_MODEL_LOADED", "u64->b", sedan)
            if not ready then
                return
            end
            local ok, n =
                call("VISE::_CREATE_VEHICLE", "u64,v3,f32->i32", sedan, a.x, a.y, a.z, 0.83)
            if ok and n == 1 then
                a.sent, q.accident = true, true
            elseif not ok or n ~= 0 then
                q.accident = true
                O.cancelWreck()
            end
        end
    end
end
