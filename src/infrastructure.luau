-- Measurements are metres. The editor persists degrees, the host consumes radians.
do
    local sizes = {}
    function O.bounds(model)
        if sizes[model] then
            return sizes[model]
        end
        local low, high = buffer.create(32), buffer.create(32)
        local ok = call("MISC::GET_MODEL_DIMENSIONS", "u64,buf,buf->", model, low, high)
        local bounds = {}
        if ok then
            for i = 1, 3 do
                local span = buffer.readf32(high, (i - 1) * 4) - buffer.readf32(low, (i - 1) * 4)
                if not (span > 0.01 and span < 60) then
                    break
                end
                bounds[i] = span
            end
        end
        if #bounds == 3 then
            sizes[model] = bounds
            return bounds
        end
        -- Dimensions may not resolve until the asset has streamed.
        return { 2.4, 0.65, 1.3 }
    end
    local function axes(b)
        local r = math.rad(b.angle or 0)
        local c, s = math.cos(r), math.sin(r)
        local box = O.bounds(b.model)
        return { { c, s, box[1] / 2 }, { -s, c, box[2] / 2 } }
    end
    function O.overlap(a, b)
        if math.abs(a.z - b.z) >= math.max(O.bounds(a.model)[3], O.bounds(b.model)[3]) then
            return false
        end
        local u, w = axes(a), axes(b)
        local function projection(box, ax)
            local function dot(v)
                return math.abs(v[1] * ax[1] + v[2] * ax[2]) * v[3]
            end
            return dot(box[1]) + dot(box[2])
        end
        for _, axis in { u[1], u[2], w[1], w[2] } do
            if
                math.abs((b.x - a.x) * axis[1] + (b.y - a.y) * axis[2])
                >= projection(u, axis) + projection(w, axis)
            then
                return false
            end
        end
        return true
    end
    function O.align(x, y, z, angle, model)
        local best, tx, ty = 2.3, x, y
        local size = O.bounds(model)
        for _, a in D.builds do
            for i, axis in axes(a) do
                local offset = axis[3] + size[i] / 2 + 0.04
                for _, sign in { -1, 1 } do
                    local sx, sy = a.x + axis[1] * offset * sign, a.y + axis[2] * offset * sign
                    local distance = dist3(sx, sy, a.z, x, y, z)
                    if distance < best then
                        best, tx, ty, angle = distance, sx, sy, a.angle
                    end
                end
            end
        end
        return tx, ty, angle
    end
    local walls = { muro = true, cerca = true, portao = true, barricada = true, eletrica = true }
    function O.navigation(b, e, clear)
        if not e or not walls[b.kind] then
            return
        end
        if clear or b.open or not e.h then
            if e.nav then
                call("PATH::REMOVE_NAVMESH_BLOCKING_OBJECT", "i32->", e.nav)
                e.nav = nil
            end
        elseif not e.nav and not e.tried then
            local s = O.bounds(b.model)
            local ok, id = call(
                "PATH::ADD_NAVMESH_BLOCKING_OBJECT",
                "v3,v3,f32,u64,i32->i32",
                b.x,
                b.y,
                b.z + s[3] / 2,
                s[1],
                math.max(s[2], 0.25),
                s[3],
                math.rad(b.angle),
                0,
                7
            )
            if ok and type(id) == "number" and id >= 0 then
                e.nav = id
            else
                e.tried = true
            end
        end
    end
    function O.safePoint(x, y, z)
        local out = buffer.create(32)
        local ok, found =
            call("PATH::GET_SAFE_COORD_FOR_PED", "v3,b,buf,i32->b", x, y, z, true, out, 0)
        if ok and found then
            local q = {
                x = buffer.readf32(out, 0),
                y = buffer.readf32(out, 4),
                z = buffer.readf32(out, 8),
            }
            if dist3(x, y, z, q.x, q.y, q.z) < 27 then
                return q
            end
        end
        return nil
    end
    function O.powerGrid(b)
        for _, post in D.campaign.posts or {} do
            if near(post, b) < 35 then
                post.power = post.power or 0
                return post
            end
        end
        return D
    end
    function O.powered(kind, grid)
        for _, b in D.builds do
            if b.hp > 0 and b.kind == kind then
                local g = O.powerGrid(b)
                if (not grid or grid == g) and g.power > 0 then
                    return g
                end
            end
        end
        return nil
    end
    function O.postPower(p, dt)
        local v = D.campaign
        for _, post in v.posts or {} do
            local solar, consumers = 0, 0
            for _, b in D.builds do
                if b.hp > 0 and near(post, b) < 35 then
                    if b.kind == "solar" then
                        solar += b.level or 1
                    elseif b.kind == "eletrica" or b.kind == "vigia" or b.kind == "comando" then
                        consumers += 1
                    end
                end
            end
            local drain = if near(p, post) < 35 then 1 else 0
            post.power = clamp(
                (post.power or 0)
                    + dt * ((if S.night then 0 else solar * 2) - drain - consumers * 0.1),
                0,
                3600
            )
        end
    end
end
