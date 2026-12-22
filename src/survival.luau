-- Compiled inside the upstream script. Only scalar data and plain records enter storage.
do
    local function installOutbreak()
        local O: any = {}
        X.out = O
        local function fresh()
            return {
                schema = 3,
                infection = 0,
                bleed = 0,
                day = 0,
                time = 0,
                morale = 65,
                members = {},
                builds = {},
                reputation = 0,
                patrol = 300,
                rations = 0,
                materials = 0,
                raids = 0,
                power = 0,
                nextFood = 180,
                migrated = 0,
                noise = 0,
                nextFish = 0,
            }
        end
        local D: any = vise.storage.get("outbreak1")
        if D == nil then
            D = fresh()
        else
            assert(type(D) == "table" and (D.schema == 1 or D.schema == 2 or D.schema == 3), "Save incompativel. Preserve o JSON")
            for k, value in fresh() do
                if k ~= "schema" then
                    assert(type(D[k]) == type(value), "Campo invalido: " .. k)
                end
            end
            if D.schema >= 2 then
                assert(type(D.campaign) == "table" and type(D.campaign.pages) == "table", "Falta indice da campanha")
            end
            if D.schema==3 then
                assert(D.campaign.regionPage and type(D.campaign.entries)=="table","Indice regional incompleto")
            end
            D.schema = 3
        end
        local R: any = {
            actors = {},
            visitors = {},
            troops = {},
            props = {},
            enemies = {},
            elapsed = 0,
            lastBite = -10,
            lastAlarm = -100,
            hp = 0,
            recipe = 1,
            job = 1,
            working = false,
            fire = false,
            follow = false,
            sale = 1,
        }
        local function near(a, b)
            return dist3(a.x, a.y, a.z, b.x, b.y, b.z)
        end
        local function point(p)
            local x, y, z = pos(p)
            if x then
                return { x = x, y = y, z = z }
            end
            return nil
        end
        local function home(p)
            return S.safe and p and near(S.safe, p) < 65
        end
        local function jobs(role)
            if D.campaign.mode==12 then return 0 end
            local n = 0
            for _, m in D.members do
                if not m.away and m.role == role and m.hp > 0 then
                    n += 1
                end
            end
            return n
        end
        local function count(kind)
            local n = 0
            for _, b in D.builds do
                if b.kind == kind and b.hp > 0 then
                    n += 1
                end
            end
            return n
        end
        local function take(id, n)
            if X.bag_count(id) < n then
                return false
            end
            X.bag_remove(id, n)
            return true
        end
        local function give(id)
            local grid = bag_grid()
            if auto_place(grid, id) then
                S.bag.items = grid.items
                return true
            end
            if S.safe and auto_place(S.locker, id) then
                return true
            end
            toast("Sem espaco na mochila ou no armario")
            return false
        end
        function O.weight()
            local w = 0
            for _, it in S.bag.items do
                local def = ITEMS[it.id]
                if def then
                    w += X.qty(it) * (if it.id == "tanica" then 6 else def.w * def.h * 0.35)
                end
            end
            return w
        end
        function O.treat(id)
            O.cure(id)
            if id == "kit" then
                D.infection, D.bleed = 0, 0
            elseif id == "bende" then
                D.bleed = 0
            elseif id == "medicine" then
                D.infection = math.max(0, D.infection - 35)
            end
        end
        function O.bite()
            if S.clock - R.lastBite < 1.6 then
                return
            end
            R.lastBite = S.clock
            D.bleed = math.min(3, D.bleed + 1)
            O.wound()
            toast(if D.infection > 0 then "Infeccao! Use kit ou remedio" else "Sangramento! Use bandagem")
        end
        function O.death()
            D.bleed, D.infection, R.hp = 0, 0, 0
            D.morale = math.max(0, D.morale - 10)
        end
        function O.noise(radius)
            D.noise = math.min(100, D.noise + radius * 0.12)
        end
        local function survival(me, p, dt)
            D.time += dt * (if D.campaign.mode == 8 then D.campaign.pace else 1)
            D.day = math.floor(D.time / 1200) + 1
            local atHome = home(p)
            local load = O.weight()
            R.load = load
            if load > 7 + S.bag.level * 4 then
                S.fatigue = math.min(100, S.fatigue + dt * 0.08)
                S.thirst = math.max(0, S.thirst - dt * 0.045)
            end
            if S.resting and jobs("medico") > 0 then
                D.bleed = 0
                D.infection = math.max(0, D.infection - dt * 0.35)
            elseif D.infection > 0 then
                D.infection = math.min(100, D.infection + dt * 0.06)
            end
            if S.resting and count("cama") > 0 then
                S.fatigue = math.max(0, S.fatigue - dt * 0.45)
            end
            if S.max_health > 0 and (D.bleed > 0 or D.infection >= 50) then
                R.damage = (R.damage or 0)
                    + dt * (D.bleed * 0.001 + math.max(0, D.infection - 45) * 0.00006) * (S.max_health - hp_floor())
                if R.damage >= 1 then
                    local hit = math.floor(R.damage)
                    R.damage -= hit
                    set_health(me, math.max(hp_floor(), S.health - hit))
                end
            end
            if atHome and (O.powered("gerador",D) or O.powered("solar",D)) then
                D.power = math.max(0, D.power - dt)
                -- Light sources are drawn locally by O.lighting.
            end
            D.nextFood -= dt
            if D.nextFood <= 0 then
                D.nextFood = 180
                local earned = jobs("agricultor") * 2 + jobs("cacador")
                if D.rations<60 then D.rations = math.min(60, D.rations + earned) end
                if D.materials<60 then D.materials = math.min(60, D.materials + jobs("mecanico")) end
                if D.campaign.mode ~= 12 then
                    local missing = math.max(0, #D.members - D.rations)
                    D.rations = math.max(0, D.rations - #D.members)
                    D.morale = clamp(D.morale + (if missing > 0 then -6 * missing else 4), 0, 100)
                    if missing > 0 then
                        toast("Falta comida no abrigo")
                    end
                end
                if
                    not O.powered("geladeira")
                    and X.bag_count("snack") > 0
                    and rand() < 0.25
                then
                    take("snack", 1)
                    toast("Um lanche estragou")
                end
            end
            local _, speed = call("ENTITY::GET_ENTITY_SPEED", "h->f32", me)
            if type(speed) == "number" and speed > 0.6 and not vehicle_of(me) then
                X.make_noise(p.x, p.y, p.z, if speed > 3.8 then 20 elseif speed > 1.5 then 8 else 3, me)
            end
            D.noise = math.max(0, D.noise - dt * 1.5)
            if
                C.HORDES
                and D.noise > 65
                and S.clock - R.lastAlarm > 100
                and not S.horde
                and not S.siege
                and not S.in_safe
            then
                R.lastAlarm = S.clock
                D.noise = 0
                D.migrated += 1
                X.horde_start(true)
            end
        end
