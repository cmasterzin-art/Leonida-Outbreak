-- Virtual bands stay on the map as coordinates until they enter the local event radius.
local function bands(p, dt)
    D.bands = D.bands or {}
    if #D.bands == 0 then
        for i = 1, 5 do
            local a = i * 1.256637
            table.insert(D.bands, {
                x = p.x + math.cos(a) * (155 + i * 47),
                y = p.y + math.sin(a) * (155 + i * 47),
                dir = a + 1.8,
            })
        end
    end
    R.bandTime = (R.bandTime or 0) + dt
    if R.bandTime < 2 then
        return
    end
    local step = R.bandTime
    R.bandTime = 0
    local nearest = math.huge
    for i, b in D.bands do
        local dx, dy = p.x - b.x, p.y - b.y
        local d = math.sqrt(dx * dx + dy * dy)
        nearest = math.min(nearest, d)
        if d > 700 then
            b.x, b.y = p.x + 420 * math.cos(b.dir), p.y + 420 * math.sin(b.dir)
            b.dir += 2.4
        elseif d < 65 and not S.horde and not S.siege and D.time >= (D.cooldown or 0) then
            if S.in_safe and S.safe and C.SIEGE then
                X.siege_begin(C.SIEGE_SECONDS, "Uma horda encontrou o abrigo")
            else
                X.horde_start(true)
            end
            D.cooldown = D.time + 240
            D.migrated += 1
            b.x, b.y = p.x + 480 * math.cos(i), p.y + 480 * math.sin(i)
        else
            local town = D.campaign.towns[(i + D.day) % #D.campaign.towns + 1]
            if D.campaign.adaptive and town.x and d > 180 and (town.risk or 0) > 50 then
                b.dir = math.atan2(town.y - b.y, town.x - b.x)
            end
            if d < math.max(90, D.noise * 5) then
                b.dir = math.atan2(dy, dx)
            end
            local speed = if S.night then 1.9 else 0.9
            speed *= 1 + ((D.campaign.stage or 1) - 1) * 0.12
            b.x += math.cos(b.dir) * speed * step
            b.y += math.sin(b.dir) * speed * step
        end
    end
    R.nearest = math.floor(nearest)
end
-- When local pedestrian density is low, queue one arcade model at a time.
local function reinforce(p)
    local a = S.arcade
    if not a or a.off or not a.pend or S.grace or S.in_safe or S.interior ~= 0 then
        return
    end
    if S.clock < (R.nextSpawn or 0) or count_alive() + #a.pend >= zombie_cap() then
        return
    end
    R.nextSpawn = S.clock + (if S.horde then 1.25 else 3.5)
    local model = X.ARCADE[rand_int(1, #X.ARCADE)]
    local _, ready = call("STREAMING::HAS_MODEL_LOADED", "u64->b", model)
    if not ready then
        return
    end
    local angle = rand() * 6.283185
    local x, y = p.x + math.cos(angle) * 36, p.y + math.sin(angle) * 36
    local z = X.ground_z(x, y, p.z)
    if not z or math.abs(z - p.z) > 8 or X.safe_dist(x, y) < C.SAFE_RADIUS then
        return
    end
    if a.created >= 10 and (a.seen or 0) == 0 then
        return
    end
    local ok, n = call("VISE::_CREATE_PED", "u64,v3,f32->i32", model, x, y, z + 0.5, angle)
    if ok and n == 1 then
        a.created += 1
        table.insert(a.pend, S.clock)
    end
end
local function world(me, p, dt)
    reinforce(p)
    local _, explosion =
        call("FIRE::IS_EXPLOSION_IN_SPHERE", "i32,v3,f32->b", -1, p.x, p.y, p.z, 350)
    if explosion == true and S.clock > (R.blast or 0) then
        R.blast = S.clock + 3
        X.make_noise(p.x, p.y, p.z, 350, me)
        O.noise(350)
    end
    if C.HORDES then
        bands(p, dt)
    end
end
function O.gun(me, silenced)
    if silenced then
        return C.SHOT_NOISE_SILENCED
    end
    local _, weapon = call("WEAPON::GET_SELECTED_PED_WEAPON", "h->u32", me)
    if type(weapon) == "number" then
        local _, group = call("WEAPON::GET_WEAPONTYPE_GROUP", "u32->i32", weapon)
        if group == 0x39D5C192 then
            return 200
        end
    end
    return C.SHOT_NOISE
end
function O.sample(dt)
    if R.mode ~= S.on then
        R.mode = S.on
        R.frames = 0
        R.total = 0
        R.peak = 0
    end
    if dt <= 0 then
        return
    end
    R.frames += 1
    R.total += dt
    R.peak = math.max(R.peak, dt)
    if R.total >= 30 then
        if vise.perf and vise.perf.stats then
            local ok, snapshot = pcall(vise.perf.stats)
            if ok and snapshot then
                for _, stat in snapshot.scripts or {} do
                    if stat.name:lower():find("leonida_outbreak", 1, true) then
                        R.cpu, R.ram = stat.avg_ms, stat.memory_kb
                        if R.cpu > 2 or R.ram > 12288 then
                            R.economy = true
                        elseif R.cpu < 1.3 and R.ram < 10240 then
                            R.economy = false
                        end
                        log(
                            string.format(
                                "CPU %.2f ms / max %.2f ms / %.0f KiB / economia %s",
                                R.cpu,
                                stat.max_ms,
                                R.ram,
                                tostring(R.economy)
                            )
                        )
                        break
                    end
                end
            end
        end
        if vise.stats then
            local ok, stats = pcall(vise.stats)
            if ok and stats then
                R.tickUs, R.keyCount = stats.last_tick_us, stats.storage_keys or 0
            end
        end
        log(
            string.format(
                "amostra | ativo=%s ticks/s=%.1f pico_ms=%.1f infectados=%d moradores=%d estruturas=%d",
                tostring(S.on),
                R.frames / R.total,
                R.peak * 1000,
                S.alive_n,
                #D.members,
                #D.builds
            )
        )
        R.rate, R.worst = math.floor(R.frames / R.total + 0.5), math.floor(R.peak * 1000 + 0.5)
        R.frames, R.total, R.peak = 0, 0, 0
    end
end
function O.canMove()
    for _, b in D.builds do
        if not S.safe or O.powerGrid(b) ~= D or near(b, S.safe) >= 65 then
            continue
        end
        toast("Desmonte as estruturas antes de mudar a base")
        return false
    end
    return true
end
