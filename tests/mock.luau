-- A standalone Luau process with synthetic entities. No game or network access.
local db, actions, labels = {}, {}, {}
local pressed = ""
local ticks = {}
local unload
local function size(t, depth)
    assert(depth <= 8)
    local n = 1
    if type(t) == "table" then
        for k, v in t do
            n += size(v, depth + 1)
        end
    elseif type(t) == "string" then
        assert(#t <= 16384)
    end
    return n
end
local function noop(...) end
local function copy(t)
    if type(t) ~= "table" then
        return t
    end
    local out = {}
    for k, v in t do
        out[k] = copy(v)
    end
    return out
end
local mockPage = {
    add_action = function(_, k, l, about, f)
        assert(not actions[k])
        actions[k] = f
    end,
    set_label = function(_, k, v)
        assert(actions[k], k)
        labels[k] = v
    end,
}
local function require(name)
    if name == "menu_bridge" then
        return {
            new = function()
                return {
                    add_menu = function()
                        return mockPage
                    end,
                    sync = noop,
                    is_dirty = function()
                        return false
                    end,
                }
            end,
        }
    end
    return { hud = noop, draw = {}, tick = noop }
end
local wet = false
local vise = {
    audio = { play = noop },
    memory = {
        read = function(address, bytes)
            return nil
        end,
    },
    input = {
        pad_axis = function(axis)
            return 0
        end,
        pad_is_down = function(k)
            return false
        end,
        pad_just_pressed = function(k)
            return false
        end,
        just_pressed = function(key)
            return key == pressed
        end,
        is_down = function(key)
            return key == "ALT"
        end,
    },
    storage = {
        keys = function()
            local keys = {}
            for key in db do
                table.insert(keys, key)
            end
            return keys
        end,
        remove = function(key)
            db[key] = nil
            return true
        end,
        get = function(k)
            return copy(db[k])
        end,
        set = function(k, v)
            assert(size(v, 0) <= 1024, k)
            db[k] = copy(v)
            return true
        end,
    },
    native = {
        available = function()
            return false
        end,
        handle_valid = function(h)
            return type(h) == "string"
        end,
        call = function(k, sig, ...)
            if k == "PLAYER::PLAYER_PED_ID" then
                return "player"
            end
            if k == "ENTITY::DOES_ENTITY_EXIST" then
                return true
            end
            if k == "ENTITY::GET_ENTITY_COORDS" then
                return 1, 2, 3
            end
            if k == "ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS" then
                return 1, 4.8, 3
            end
            if k == "ENTITY::IS_ENTITY_IN_WATER" then
                return wet
            end
            if k == "ENTITY::GET_ENTITY_SPEED" then
                return 10
            end
            if k == "ENTITY::GET_ENTITY_MODEL" then
                return "0x1234567890123456"
            end
            if k == "ENTITY::GET_ENTITY_HEALTH" or k == "ENTITY::GET_ENTITY_MAX_HEALTH" then
                return 200
            end
            if k == "PED::IS_PED_DEAD_OR_DYING" then
                return false
            end
            if k == "ENTITY::GET_ENTITY_HEADING" then
                return 90
            end
            return nil
        end,
    },
    joaat = function(name)
        return 1
    end,
    log = noop,
    on_tick = function(f)
        table.insert(ticks, f)
    end,
    on_unload = function(handler)
        unload = handler
    end,
    events = { on = noop },
    menu = { poll_cmd = noop },
}
