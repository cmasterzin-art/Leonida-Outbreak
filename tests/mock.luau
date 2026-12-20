-- A standalone Luau process with synthetic entities. No game or network access.
local db,actions,labels={},{},{}
local function noop() end
local function copy(t)
    if type(t)~="table" then return t end
    local out={}
    for k,v in t do out[k]=copy(v) end
    return out
end
local page={
    add_action=function(_,k,l,about,f) assert(not actions[k]) actions[k]=f end,
    set_label=function(_,k,v) assert(actions[k],k) labels[k]=v end
}
local function require(name)
    if name=="menu_bridge" then
        return {new=function() return {add_menu=function() return page end,sync=noop} end}
    end
    return {hud=noop,draw={},tick=noop}
end
local wet=false
local vise={
    storage={get=function(k) return copy(db[k]) end,set=function(k,v) db[k]=copy(v) return true end},
    native={available=function() return false end,handle_valid=function(h) return type(h)=="string" end,
        call=function(k,sig,...)
            if k=="PLAYER::PLAYER_PED_ID" then return "player" end
            if k=="ENTITY::GET_ENTITY_COORDS" then return 1,2,3 end
            if k=="ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS" then return 1,4.8,3 end
            if k=="ENTITY::IS_ENTITY_IN_WATER" then return wet end
            if k=="ENTITY::GET_ENTITY_SPEED" then return 0 end
            if k=="PED::IS_PED_DEAD_OR_DYING" then return false end
            if k=="ENTITY::GET_ENTITY_HEADING" then return 90 end
            return nil
        end},
    log=noop,on_tick=noop,on_unload=noop,events={on=noop},menu={poll_cmd=noop}
}
