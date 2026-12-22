;(function()
    local O = X.out
    O.reset()
    local D,R,rows,restore,advance,weather,event,social = O.inspect()
    local v = D.campaign
    local p = {x=1,y=2,z=3}
    local function press(tab, label, q)
        R.tab = tab
        for _, item in rows() do
            if item.name:find(label,1,true) and item.run then
                item.run("player", q or p)
                return
            end
        end
        error("missing action " .. label)
    end
    S.siege,S.horde,S.held = nil,nil,nil
    v.parts,D.rations,D.materials = 30,30,30
    S.bag.items = {{id="kit",x=0,y=0,n=1}}
    for i=1,12 do
        assert(O.dispatch(i,p))
        local a = v.signal
        event(1,p)
        assert(not v.event)
        O.signalTick(a.q,1)
        assert(a.step == 2)
        if i == 3 then O.cleanup() end
        O.signalTick(a.q,32)
        if v.signal then
            if table.find({6,8,9,11},i) then
                press(12,"Entregar",a.q)
            else
                press(12,"Recolher",a.q)
                assert(a.step == 3)
                O.signalTick(p,1)
            end
        end
        assert(not v.signal and v.solved == i)
    end
    assert(O.dispatch(1,p))
    D.time += 361
    O.signalTick(p,1)
    assert(not v.signal and v.solved == 12)
    assert(O.save())
    print("OK | radio: 12 routes, deliveries, exclusion and timeout")
end)()
