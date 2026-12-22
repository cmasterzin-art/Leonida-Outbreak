do
    S.siege, S.horde = nil, nil
    S.open, S.was_dead = false, false
    local D, R, rows, restore, advance, weather, event, social = X.out.inspect()
    local v = D.campaign
    local me, p = "player", { x = 1, y = 2, z = 3 }
    local function press(key)
        pressed = key
        X.out.input(me)
        pressed = ""
        assert(R.visible, "panel disabled on " .. key)
    end
    local draw = {
        round_rect = noop,
        rect = noop,
        width = function()
            return 1600
        end,
        height = function()
            return 900
        end,
    }
    press("K")
    for i = 1, 15 do
        assert(R.tab == i)
        assert(#rows() > 0)
        X.out.panel(draw, noop)
        press("DOWN")
        press("UP")
        press("RIGHT")
    end
    assert(R.tab == 1)
    press("RETURN")
    assert(R.proposed == 3)
    press("DOWN")
    press("RETURN")
    assert(v.mode == 3 and C.HIT_DAMAGE == 0.13)
    for mode = 1, 16 do
        v.mode = mode
        D.time = 0
        advance()
        assert(X.out.limit() >= 1)
        if mode == 1 then
            assert(X.out.roads() > 0)
        end
        if mode == 4 then
            assert(X.out.variant() == "runner")
        end
        if mode == 5 then
            assert(X.out.variant() == "normal")
        end
        if mode == 6 then
            assert(not C.HORDES)
        end
    end
    v.mode = 2
    for i, day in { 1, 4, 8, 16, 31, 61, 100 } do
        D.time = (day - 1) * 1200
        advance()
        assert(v.stage == i)
    end
    for i = 1, 8 do
        weather(i)
        assert(v.season == i)
    end
    for i = 1, 13 do
        v.event = nil
        event(i, p)
        assert(v.event.kind == i)
    end
    v.event = nil
    S.horde, S.siege = nil, nil
    D.time = 10
    advance()
    R.tab = 3
    local m = D.members[1]
    assert(m and m.age >= 19)
    R.order = 7
    rows()[3].run(me, p)
    assert(m.away == 100)
    D.time = 101
    social(me, p, 1)
    assert(not m.away and m.xp >= 5)
    R.tab = 4
    rows()[3].run()
    rows()[4].run()
    assert(R.buildAngle == 15 and R.lift == 0.25)
    R.tab = 5
    D.rations = 50
    local t = v.towns[1]
    t.x, t.y, t.z = p.x, p.y, p.z
    for i = 1, 3 do
        rows()[5].run(me, p)
    end
    rows()[6].run(me, p)
    assert(t.ally)
    rows()[7].run(me, p)
    assert(t.rescue > D.time)
    local it = { id = "snack", x = 0, y = 1, r = false, n = 2 }
    v.fallen = { { x = 1, y = 2, z = 3, items = { it }, day = 1 } }
    for i = 1, 500 do
        v.depots[tostring(i)] = { items = { it }, visited = 121 }
    end
    for i = 1, 35 do
        v.garage["model" .. i] = { hold = { w = 6, h = 5, items = { it } } }
    end
    for i = 1, 2 do
        X.out.save()
        assert(not R.saveError)
        assert(db.outbreak1.campaign.pages.depots == 3)
        D.campaign = copy(db.outbreak1.campaign)
        restore()
        v = D.campaign
        assert(X.out.depot({ idx = 440, place = { name = "shop" } }))
        assert(S.shops[440].box.items[1].n == 2)
        assert(v.garage.model31.hold.items[1].x == 0)
        assert(v.fallen[1].items[1].id == "snack")
    end
    local z = { kind = "hunter", aware = true, seenAt = -100 }
    assert(X.out.track("enemy", z, me, 40, 0, 0, 0, 0, 0, 0))
    assert(not z.aware)
    S.bag.items = { it }
    X.out.succession(me)
    assert(v.avatar == m.name and #v.fallen == 2)
    v.mode = 3
    X.out.succession(me)
    assert(v.ended and S.want_on == false)
    print(
        "OK | 15 screens, 16 modes, 7 stages, 8 weather states, 13 events, expeditions, diplomacy, save pages, tracking, succession"
    )
end
