"""Patches for the SHA-256 pinned 1.1.0 source. All line numbers are one-based."""
import json
import re
from pathlib import Path

def localize(s):
    translations={}
    for line in (Path(__file__).parent/'src/pt.txt').read_text(encoding='utf8').splitlines():
        n,text=line.split(' ',1)
        for i,value in enumerate(text.split('|'),int(n)):
            assert i not in translations, i
            translations[i]=value
    assert set(translations)==set(range(209,549))
    for i,value in translations.items():
        prefix,quoted=s[i-1].rsplit(' = ',1)
        old=json.loads(quoted.rstrip(','))
        assert re.findall(r'%\d*[ds%]',old)==re.findall(r'%\d*[ds%]',value), i
        value=old[:len(old)-len(old.lstrip())]+value.strip()+old[len(old.rstrip()):]
        s[i-1]=prefix+' = '+json.dumps(value,ensure_ascii=False)+','
    for n in range(553,557): s[n-1]=''
    s[556]='    return "en" -- PT-BR dictionary uses the upstream translation slot'
    s[5798]='    page:set_label("lang","Idioma: PT-BR")'
    s[5799]=''
    s[5827]='    act("lang","Idioma: PT-BR","Textos do Outbreak em portugues.","lang")'
    for n in range(5938,5944): s[n-1]=''
    version = (Path(__file__).parent/'VERSION').read_text().strip()
    s[5937]=f'            toast("Leonida Outbreak {version} | PT-BR")'

def integrate(s,after,replace):
    localize(s)
    def line(n,code):
        s[n-1]=code
    for n in range(1057,1064): line(n,'')
    line(1064,'    return X.out.limit()')
    line(1355,'')
    line(2163,'')
    line(1356,'    return X.out.remaining(idx)')
    replace(1260,'rand_int(r[1], r[2])','X.out.rolls(rand_int(r[1], r[2]))')
    line(5429,'    local price = X.out.price(PRICES[it.id] or 1000)')
    line(6617,'            local price = X.out.price(PRICES[focus.id] or 1000)')
    after(5633,'        if not X.out.depot(t) then return end')
    line(5635,'        if s == nil then')
    after(5636,'            X.out.enrich(s.box,t.place)')
    replace(5755,"k * dt","k * dt * X.out.needs()")
    replace(5756,"k * dt","k * dt * X.out.needs()")
    after(1931,'        if X.out.beforeScan(ped) then continue end')
    replace(5020,'if not n.known[p] then','if not n.known[p] and not FRIENDS[p] then')
    after(2006,'        if X.out.protectedCar(veh) then continue end')
    after(2000,'    if X.out.surface() then return end')
    for i in range(2295,2298): replace(i,'0.0','X.out.roads()')
    line(2805,'    X.out.begin(me)')
    after(2808,'    if not X.out.surface() then')
    after(2811,'    end')
    line(3888,'    if not X.out.surface() then law_off(me,true) end')
    line(6308,'        if not X.out.surface() then call("PLAYER::CLEAR_PLAYER_WANTED_LEVEL","h->",me) end')
    line(6309,'')  # Never clear the criminal record periodically.
    line(2878,'        if not X.out.surface() then law_off(me,false) end')
    after(1362, """    local header=vise.storage.get("outbreak1")
    local function read(k)
        if type(header)=="table" and header.schema==3 then
            local bank=header.campaign and header.campaign.bank
            assert(bank==1 or bank==2,"Banco invalido")
            local value=vise.storage.get("lo_"..bank.."_state_"..k)
            assert(value~=nil,"Estado ausente: "..k)
            if k=="bag" or k=="stash" or k=="locker" then
                assert(type(value)=="table" and type(value.items)=="table","Inventario ausente: "..k)
                for _,it in value.items do
                    assert(type(it)=="table" and ITEMS[it.id] and type(it.x)=="number" and type(it.y)=="number","Item invalido: "..k)
                end
            elseif k=="config" or k=="survival" then
                assert(type(value)=="table","Estado invalido: "..k)
            end
            return value
        end
        return vise.storage.get(k)
    end""")
    for n in (1363,1372,1376,1403,1408,1428,1432,1436):
        replace(n,'vise.storage.get(', 'read(')
    after(1473,'    put("mycar",if S.my_car_model then {model=S.my_car_model} else false)\n    return X.out.commit(base)')
    line(5501,'')
    for n in (1449,1455,1456,1461,1466,1467,1468,1469):
        replace(n, 'vise.storage.set(', 'put(')
    after(1575,'    local special=X.out.variant()\n    if special then return special end')
    after(1603,'    local rate,blend=X.out.speed(kind)\n    if rate then return rate,blend end')
    after(1655,'    X.out.infected(ped,z)')
    after(2099,'    X.out.corpse(ped,z)')
    after(2110,'    if hs==false and X.out.lieLow(z) then\n        z.waitForPlayer=true\n        z.rise_at=S.clock+3\n        return\n    end')
    replace(2170,'S.clock >= z.rise_at','S.clock >= z.rise_at and X.out.disturbed(ped,z,mx,my,mz)')
    after(2203,'        if X.out.track(ped,z,me,d,px,py,pz,mx,my,mz) then continue end')
    line(2225,'        elseif not z.aware and (z.sees or d<=C.HEAR_ALWAYS) then')
    after(1736,'    X.out.stopClip(ped)')
    after(1740,'    if z and z.oldMax then call("ENTITY::SET_ENTITY_MAX_HEALTH","h,i32->",ped,z.oldMax) end')
    # Commit a death before the first possible shutdown, even if the player
    # never respawns in this session. The placement is after close_bag().
    after(6203, '''            X.out.succession(me)
            X.out.death()
            new_bag()
            X.out.inherit()
            S.last_run=S.survived
            S.survived=0
            save_state()''')
    replace(6209, 'fmt_time(S.survived)', 'fmt_time(S.last_run or S.survived)')
    line(6211,'        S.last_run=nil')
    after(2796,'    if not X.out.canStart() then return end')
    line(6232,'    elseif not X.out.panelOpen() then')
    replace(6146, 'if alt_key("J") then','if not X.out.panelOpen() and alt_key("J") then')
    after(5863,'                if X.out.panelOpen() then X.out.action("panel") end')
    after(5978, '''                if S.on then turn_off(player_ped()) end
                S.auto_wait,S.want_on,S.open_req,S.was_dead,S.last_run=nil,nil,nil,false,nil
                S.my_car,S.my_car_model,S.mycar_fuel=nil,nil,nil
                S.safe,S.dog=nil,nil
                S.horde_next,S.last_hp=nil,nil''')
    line(2971,'        local saved = X.out.savedFuel(veh)\n        if saved ~= nil then X.set_fuel(veh,saved) elseif is_my_car(veh) then')
    after(3011,'    frac=X.out.motor(veh,frac)')
    after(3059,'    X.out.fix(veh)')
    line(3107,'    if not X.set_fuel(veh, math.min(1,before+C.CAN_FUEL)) then return false end')
    after(3109,'    if after<=before then return false end')
    after(3110,'    X.out.refueled(veh,after)')
    after(6141,'        if S.on and me then X.out.input(me) end')
    after(6364, '''        if _reason=="shutdown" and S.on and not S.held then
            pcall(save_state)
            return
        end
        if _reason=="reload" then S.handingOff=true end''')
    after(6904,'        X.out.panel(Draw,txt)')
    after(5818,'    act("ob_mode","Modo","Com o mod desligado, alterne o modo antes de iniciar.","ob_mode")')
    after(5821,'    act("bag","Mochila","Alt + I. Feche a central para abrir.","bag")\n    act("ob_panel","Central de campanha","Alt + K abre a central. Feche F4 para navegar.","ob_panel")')
    after(5801,'    X.out.captions(page)')
    after(5979,'                table.clear(S.shops)')
    after(2834,'    X.out.stop()')

    # Personal stash follows explicit registration only. A second identical model
    # must never inherit the personal fuel or the trunk automatically.
    for i in range(5475,5479): line(i,'')
    line(5472, '    if S.my_car == veh and model_of(veh) == S.my_car_model then')
    after(5499,'    if veh ~= S.my_car then S.mycar_fuel = nil end')
