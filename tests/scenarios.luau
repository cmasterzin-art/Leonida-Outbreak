local function state()
    save_state()
    return db.outbreak1
end
local function click(id)
    actions["ob_" .. id]()
    do_pending()
    menu_labels()
end
assert(C.MAX_ZOMBIES == 10 and not C.AUTO_START and not S.on)
menu_build()
assert(labels.toggle == "Ativar Outbreak")
for i = 1, 16 do
    click("mode")
end
assert(state().campaign.mode == 2)
click("hire")
assert(#state().members == 0)
S.on = true
S.safe = { x = 1, y = 2, z = 3, interior = 1 }
S.bag.items = { { id = "snack", n = 2, x = 1, y = 1 }, { id = "rottami", n = 3, x = 2, y = 1 } }
click("hire")
assert(#state().members == 1 and state().members[1].role == "medico")
assert(X.bag_count("snack") == 1)
click("supplies")
assert(state().rations == 3 and X.bag_count("snack") == 0)
click("role")
click("hire")
assert(#state().members == 1)
click("build")
assert(#state().builds == 1 and X.bag_count("rottami") == 1)
click("build")
assert(#state().builds == 1 and X.bag_count("rottami") == 1)
click("remove")
assert(#state().builds == 0 and state().materials == 1)
X.out.bite()
X.out.bite()
assert(state().bleed == 1)
X.out.treat("kit")
assert(state().bleed == 0 and state().infection == 0)
X.out.tick("player", 0.6)
assert(state().time == 0.6 and state().day == 1)
wet = true
click("fish")
assert(state().nextFish > 60)
click("follow")
assert(labels.ob_follow == "Ordem: seguir")
X.out.cleanup()
assert(#state().members == 1 and state().rations == 3)
X.out.reset()
assert(#state().members == 0 and state().materials == 0 and state().rations == 0)
S.siege = nil
S.in_safe = true
click("siege")
assert(S.siege and S.siege.t > 0)
S.siege = nil
for i = 1, 400 do
    S.clock += 0.5
    X.out.tick("player", 0.5)
end
assert(state().time == 200)
X.out.noise(800)
S.in_safe = false
X.out.tick("player", 1)
assert(S.horde and S.horde.phase == "warn")
print(
    "OK | scene initialization, controls, economy, building, wounds, fishing, orders, cleanup, siege, survival and noise"
)
assert(#state().bands == 5 and state().migrated == 1)
S.horde = nil
click("kit")
local supply = state().materials
click("kit")
assert(supply == 15 and state().materials == supply)
for i = 1, 23 do
    click("build")
    local b = state().builds[1]
    assert(b and b.hp > 0 and #b.model == 18)
    assert(not X.out.canMove())
    click("remove")
    assert(X.out.canMove())
    click("plan")
    if state().materials < 6 then
        X.out.reset()
        click("kit")
    end
end
X.out.reset()
S.bag.items = { { id = "snack", n = 3, x = 1, y = 1 } }
click("role")
click("hire")
assert(state().members[1].role == "engenheiro")
click("kit")
click("build")
assert(state().builds[1].cost == 1)
S.siege = { t = 100 }
S.zombies.fake = { siege = true, aware = true, misses = 0, kind = "normal", near_t = 0, hit_t = 0 }
for _ = 1, 10 do
    S.clock += 0.5
    X.out.tick("player", 0.5)
end
assert(state().builds[1].hp == 7)
S.zombies.fake = nil
X.out.cleanup()
assert(state().builds[1].hp == 7)
for _ = 1, 320 do
    X.out.sample(0.1)
end
assert(X.out.gun("player", true) == 40 and X.out.gun("player", false) == 120)
print("OK | virtual groups, starter kit, 23 plans, engineer, siege damage, telemetry")
