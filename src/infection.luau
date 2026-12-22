local types = {
    "stalker",
    "bloater",
    "hunter",
    "swimmer",
    "burner",
    "husk",
    "sleeper",
    "alpha",
    "fresh",
    "decayed",
    "screamer",
    "armored",
    "crawler",
}
local body = { "cabeca", "tronco", "braco", "perna" }
local function hurt(me, fraction)
    if S.max_health > 0 and not S.was_dead then
        S.health = math.max(hp_floor(), S.health - (S.max_health - hp_floor()) * fraction)
        set_health(me, S.health)
    end
end
function O.variant()
    local v = D.campaign
    if R.forced then
        local k = R.forced
        R.forced = nil
        return k
    end
    if v.mode == 4 then
        return "runner"
    end
    if v.mode == 5 then
        return "normal"
    end
    if v.classic then
        return "normal"
    end
    if rand() < 0.18 then
        return if rand() < (8 - v.stage) / 8 then "fresh" else "decayed"
    end
    if R.swimming and rand() < 0.6 then
        return "swimmer"
    end
    if rand() < 0.12 + v.stage * 0.035 then
        return types[rand_int(1, #types)]
    end
    return nil
end
function O.speed(k)
    if k == "fresh" then
        return 0.96, 3
    end
    if k == "decayed" then
        return 0.35, 1
    end
    if k == "hunter" or k == "swimmer" or k == "alpha" then
        return 1, 3
    end
    if k == "husk" or k == "bloater" then
        return 0.4, 1
    end
    if k == "stalker" then
        return 0.68, 2
    end
    if D.campaign.mode == 5 then
        return 0.43, 1
    end
    return nil, nil
end
function O.infected(h, z)
    if z.kind == "husk" then
        local _, hp = call("ENTITY::GET_ENTITY_MAX_HEALTH", "h->i32", h)
        if type(hp) == "number" and hp > 0 then
            z.oldMax = hp
            call("ENTITY::SET_ENTITY_MAX_HEALTH", "h,i32->", h, hp * 3)
            set_health(h, hp * 3)
        end
    end
    z.watch = S.clock + rand() * 0.6
end
function O.corpse(h, z)
    O.stopClip(h)
    if z.heir then
        local f = z.heir
        if table.find(D.campaign.fallen, f) then
            f.cleared = true
            record("Mochila liberada. Recupere na central")
        end
        z.heir = nil
        if R.revenant == h then
            R.revenant = nil
        end
    end
    local q = point(h)
    if not q then
        return
    end
    R.scent = q
    R.scentEnd = S.clock + 24
    if z.kind == "bloater" then
        q.untilTime = D.time + 45
        D.campaign.gas = q
        record("Nuvem contaminada. Afaste-se 9 m")
    end
end
function O.lieLow(z)
    return D.campaign.ambush
        and not z.risen
        and not z.siege
        and not z.quest
        and (z.kind == "sleeper" or z.kind == "decayed")
end
function O.disturbed(h, z, x, y, height)
    if not z.waitForPlayer then
        return true
    end
    if not D.campaign.ambush or not C.RISE then
        return false
    end
    if S.clock < (z.checkAt or 0) then
        return false
    end
    z.checkAt = S.clock + 0.45
    local q = point(h)
    return q and dist3(q.x, q.y, q.z, x, y, height) < 4
end
local function search(h, q)
    call("TASK::CLEAR_PED_TASKS", "h,b->", h, true)
    ai(
        "lure",
        "TASK::TASK_WANDER_IN_AREA",
        "h,v3,f32,f32,f32,b->",
        h,
        q.x,
        q.y,
        q.z,
        3,
        1,
        2,
        false
    )
end
local function injuredLeg(h, z)
    local _, hp = call("ENTITY::GET_ENTITY_HEALTH", "h->i32", h)
    if type(hp) ~= "number" then
        return false
    end
    local lost = (z.lastHp or hp) - hp
    z.lastHp = hp
    if lost <= 0 then
        return false
    end
    local buf = buffer.create(8)
    local _, got = call("PED::GET_PED_LAST_DAMAGE_BONE", "h,buf->b", h, buf)
    if got ~= true then
        return false
    end
    for _, bone in { "SKEL_L_Calf", "SKEL_R_Calf", "SKEL_L_Thigh", "SKEL_R_Thigh" } do
        local _, idx = call("ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME", "h,str->i32", h, bone)
        if type(idx) == "number" and idx >= 0 and idx == buffer.readi32(buf, 0) then
            return true
        end
    end
    return false
end
function O.track(h, z, me, d, x, y, height, mx, my, mz)
    local k = z.kind
    O.animate(h, z, d)
    if S.clock < (z.watch or 0) then
        return z.sleeping == true
    end
    z.watch = S.clock
        + (
            if d > 40
                then ({ 2.5, 1.5, 1.2, 1 })[D.campaign.profile]
                elseif d > 15 then 0.7
                else 0.35
        )
    if d < 28 and k ~= "crawler" and D.campaign.mode ~= 4 and injuredLeg(h, z) then
        k, z.kind = "crawler", "crawler"
        call("PED::SET_PED_MOVE_RATE_OVERRIDE", "h,f32->", h, 0.29)
    end
    if
        not z.aware
        and not z.siege
        and not z.quest
        and d > 5
        and not z.lured_until
        and R.scent
        and R.scentEnd > S.clock
        and near(R.scent, { x = x, y = y, z = height }) < 2.5
    then
        if z.fed ~= R.scentEnd then
            z.fed, z.eating = R.scentEnd, S.clock + 5
            call("TASK::CLEAR_PED_TASKS", "h,b->", h, true)
        end
        O.animate(h, z, d)
        if S.clock < z.eating then
            return true
        end
    end
    local _, los = call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY", "h,h,b,b->b", h, me, true, false)
    local vision = if S.night then C.SIGHT_NIGHT else C.SIGHT
    if D.bleed > 0 then
        vision += 8
    end
    if R.light then
        vision += 18
    end
    if k == "stalker" then
        vision = 35
        if not z.aware and d > 7 and d < vision and los and not z.lured_until then
            if S.clock > (z.creep or 0) then
                z.creep = S.clock + 3
                call(
                    "TASK::TASK_GO_STRAIGHT_TO_COORD_RELATIVE_TO_ENTITY",
                    "h,h,v3,f32,i32,i32->",
                    h,
                    me,
                    0,
                    -4,
                    0,
                    1.0,
                    2800,
                    0
                )
            end
            return true
        end
    end
    if k == "dormant" or k == "sleeper" then
        vision = 4
    end
    if D.campaign.season == 8 then
        vision *= 0.65
    end
    z.sees = (los ~= false and d <= vision) or (k == "swimmer" and R.swimming and d < 55)
    if z.sees or d <= 4 then
        z.last = { x = mx, y = my, z = mz }
        z.seenAt = S.clock
    end
    if k == "swimmer" and R.swimming and d < 55 and not z.aware then
        X.become_aware(h, z, me)
    end
    if k == "sleeper" and not z.aware then
        if not z.asleep then
            call("TASK::CLEAR_PED_TASKS", "h,b->", h, true)
            z.asleep = true
        end
        z.sleeping = d > 4
        if z.sleeping then
            return true
        end
    else
        z.sleeping = false
    end
    if
        not z.aware
        and not z.sees
        and R.scent
        and R.scentEnd > S.clock
        and z.sniff ~= R.scentEnd
        and near(R.scent, { x = x, y = y, z = height }) < 24
    then
        z.sniff = R.scentEnd
        search(h, R.scent)
    end
    if z.aware then
        if not z.warned and k == "fresh" then
            z.warned = true
            X.make_noise(x, y, height, 18, me)
        end
        z.seenAt = z.seenAt or S.clock
        if
            not z.siege
            and not z.quest
            and d > 12
            and S.clock - z.seenAt > (if k == "hunter" then 28 else 7)
        then
            z.aware, z.seenAt = false, nil
            search(h, z.last or { x = mx, y = my, z = mz })
            return true
        end
        if k == "alpha" and S.clock > (z.howl or 0) then
            z.howl = S.clock + 12
            X.make_noise(x, y, height, 75, me)
        elseif k == "burner" and d < 2.5 and S.clock > (z.scorch or 0) then
            z.scorch = S.clock + 2
            hurt(me, 0.022)
            R.burn = S.clock + 4
        end
        if
            R.car
            and R.car.pos
            and near(R.car.pos, { x = x, y = y, z = height }) < 5
            and d < 7
            and S.clock > (z.hitCar or 0)
        then
            z.hitCar = S.clock + 4
            R.car.armor = math.max(0, R.car.armor - 1)
            if R.car.armor == 0 then
                R.car.body = math.max(0, R.car.body - 2)
            end
            local angle = rand() * 6.28
            call(
                "TASK::TASK_GO_STRAIGHT_TO_COORD_RELATIVE_TO_ENTITY",
                "h,h,v3,f32,i32,i32->",
                h,
                me,
                2 * math.cos(angle),
                2 * math.sin(angle),
                0,
                2,
                2500,
                0
            )
        end
        if #D.builds > 0 and d < 95 then
            for _, b in D.builds do
                if
                    not b.open
                    and (b.kind == "barricada" or b.kind == "portao" or b.kind == "cerca" or b.kind == "muro" or b.kind == "eletrica")
                    and near(b, { x = x, y = y, z = height }) < 2.5
                    and S.clock > (z.bash or 0)
                then
                    z.bash = S.clock + 3
                    b.hp = math.max(0, b.hp - 1)
                    if b.hp == 0 then
                        clearProp(b)
                    end
                    break
                end
            end
        end
    end
    return false
end
function O.wound()
    local v = D.campaign
    local region = body[rand_int(1, 4)]
    local me = player_ped()
    if me then
        local buf = buffer.create(8)
        local _, got = call("PED::GET_PED_LAST_DAMAGE_BONE", "h,buf->b", me, buf)
        if got == true then
            for i, bone in { "SKEL_Head", "SKEL_Spine2", "SKEL_R_Forearm", "SKEL_L_Calf" } do
                local _, idx = call("ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME", "h,str->i32", me, bone)
                if idx and idx >= 0 and idx == buffer.readi32(buf, 0) then
                    region = body[i]
                    break
                end
            end
        end
    end
    local wound = if rand() < 0.35 then "mordida" else "arranhao"
    v.wounds[region] = wound
    if region == "perna" and rand() < 0.42 then
        v.fracture = true
    end
    if rand() < (if wound == "mordida" then 0.68 else 0.12) then
        D.infection = math.min(100, D.infection + 15)
    end
    if v.mode == 15 and wound == "mordida" then
        v.bitten = v.bitten or D.time + 90
        record("Mordida fatal | 90 s para preparar o legado")
    end
    record(region .. " / " .. wound)
end
function O.cure(id)
    local v = D.campaign
    if id == "kit" then
        v.wounds = {}
        v.fracture = false
    elseif id == "medicine" then
        v.pain = D.time + 90
    elseif id == "bende" then
        for part, w in v.wounds do
            if w == "arranhao" then
                v.wounds[part] = nil
            end
        end
    end
end
local function medicine(me, p, dt)
    local v = D.campaign
    local gas = v.gas
    if gas and gas.untilTime > D.time and near(gas, p) < 9 then
        D.infection = math.min(100, D.infection + dt * 1.2)
    end
    if (v.pain or 0) < D.time then
        if v.fracture then
            S.fatigue = math.min(100, S.fatigue + dt * 0.14)
        end
        if D.infection >= 35 then
            S.thirst = math.max(0, S.thirst - dt * 0.12)
        end
        if D.infection >= 70 then
            S.fatigue = math.min(100, S.fatigue + dt * 0.2)
        end
    end
    if (D.infection >= 100 or (v.bitten and D.time >= v.bitten)) and S.max_health > 0 then
        set_health(me, 0)
    end
    local _, beam = call("WEAPON::IS_FLASH_LIGHT_ON", "h->b", me)
    local _, wet = call("PED::IS_PED_SWIMMING", "h->b", me)
    R.swimming = wet == true
    R.light = beam == true
    local h = vehicle_of(me)
    if h then
        local ok, lights = call("VEHICLE::_GET_HEADLIGHT_STATE", "h->u32", h)
        R.light = R.light or (if ok and type(lights) == "number" then lights > 0 else S.night)
    end
    R.lastPos = p
end
function O.succession(me)
    local v = D.campaign
    local p = R.lastPos or point(me)
    if p then
        local f = table.clone(p)
        f.items = S.bag.items
        f.name = v.avatar or "Sobrevivente"
        f.day = D.day
        table.insert(v.fallen, f)
        if #v.fallen > 6 then
            table.remove(v.fallen, 1)
        end
    end
    R.fallenIndex, R.successor, R.burn = nil, nil, nil
    v.wounds, v.fracture, v.pain = {}, false, nil
    v.deaths = (v.deaths or 0) + 1
    v.bitten = nil
    v.memorial = v.memorial or {}
    table.insert(v.memorial, "Dia " .. D.day .. " / " .. (v.avatar or "Sobrevivente"))
    if #v.memorial > 10 then
        table.remove(v.memorial, 1)
    end
    if v.mode == 3 or v.mode == 14 then
        v.ended = true
        S.want_on = false
        record("Hardcore encerrado. Reinicie no F4")
    elseif v.mode ~= 12 and #D.members > 0 then
        local idx = math.clamp(R.selected, 1, #D.members)
        local m = table.remove(D.members, idx)
        removeActor(R.actors[m])
        R.actors[m] = nil
        v.avatar = m.name
        v.career = m.role
        R.successor = true
        record("Sucessao: " .. m.name .. " / " .. m.role)
    end
    R.revenant = nil
end
function O.inherit()
    if R.successor then
        R.successor = false
        give("snack")
        give(if D.campaign.career == "medico" then "kit" else "bende")
    end
end
local function remnants(p)
    local list = D.campaign.fallen
    for i = #list, 1, -1 do
        local f = list[i]
        if not f.cleared and near(f, p) < 50 then
            if R.revenant and valid(R.revenant) and S.zombies[R.revenant] then
                break
            end
            local found = nil
            for h, z in S.zombies do
                local q = point(h)
                if not z.dead_t and not z.heir and q and near(q, f) < 35 then
                    found = h
                    break
                end
            end
            if found then
                R.revenant = found
                S.zombies[found].heir = f
                X.become_aware(found, S.zombies[found], player_ped())
                record("Infectado com os pertences de " .. f.name)
            elseif near(f, p) < 4 and D.day > f.day then
                f.cleared = true
            end
            break
        end
    end
end
