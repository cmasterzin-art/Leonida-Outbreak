local function soak()
    vise.native.available = function()
        return true
    end
    local function step(n)
        for i = 1, n do
            for _, f in ticks do
                f(1 / 30)
            end
        end
    end
    step(50)
    local d, r = X.out.inspect()
    for n = 1, 3 do
        actions.toggle()
        step(45)
        assert(S.on and not S.outFault)
        actions.toggle()
        step(45)
        assert(not S.on and not next(r.actors) and not next(r.props))
    end
    actions.toggle()
    for i = 1, 120 do
        step(1800)
        assert(S.on and not S.outFault and not r.saveError, "minute " .. i)
    end
    assert(d.time > 6500 and db.outbreak1.time > 6500)
    print("OK | 3 shutdowns, 216000 synthetic frames at 30 Hz, campaign seconds", d.time)
end
soak()
