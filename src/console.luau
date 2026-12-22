local tabs = {
    "Campanha",
    "Saude",
    "Comunidade",
    "Construcao",
    "Diplomacia",
    "Veiculos",
    "Mapa",
    "Diario",
    "Eventos",
    "Sandbox",
    "Diagnostico",
    "Radio",
    "Arquivo do cais",
    "Atlas",
    "Enciclopedia",
}
local function yes(b)
    return if b then "sim" else "nao"
end
local function nextOf(i, list)
    return i % #list + 1
end
local function pct(n)
    return math.floor(n * 100 + 0.5) .. "%"
end
local function level(n)
    return if n >= 2 then 0.5 else n + 0.25
end
local function member()
    return D.members[R.selected]
end
local function rows()
    local v = D.campaign
    local t = v.towns[R.diplomat]
    local m = member()
    local c = R.car
    local b = plans[R.recipe]
    local list = {}
    local function row(name, fn)
        table.insert(list, { name = name, run = fn })
    end
    local function action(id)
        return function()
            O.action(id)
        end
    end
    if R.tab == 1 then
        row("Modo proposto    " .. modes[R.proposed or v.mode], function()
            R.proposed = nextOf(R.proposed or v.mode, modes)
        end)
        row("Aplicar modo sem apagar progresso", function(me)
            if v.signal then
                toast("Encerre o sinal de radio")
                return
            end
            if v.hardcore or v.bitten then
                toast("Hardcore exige reinicio")
                return
            end
            if v.mode == R.proposed or not R.proposed then
                return
            end
            v.mode = R.proposed
            if v.mode == 3 or v.mode == 14 then
                v.hardcore = true
            end
            v.event, v.exit, v.evac = nil, nil, 0
            unmark()
            S.horde_next = nil
            advance()
            daily(me, point(me), 0)
            record("Modo " .. modes[v.mode])
        end)
        row("Personagem    " .. (v.avatar or "Sobrevivente"))
        row("Etapa    " .. stages[v.stage] .. "   /   Dia " .. D.day)
        row("Temperatura    " .. (R.temp or 28) .. " C    /    " .. climates[v.season])
        row("Lider    " .. (if v.chief == "" then "Sem eleicao" else v.chief))
        row("Ondas    " .. v.wave .. "    /    Sinais    " .. v.evac .. "/3")
        row(
            "Resumo: "
                .. D.rations
                .. " provisoes / moral "
                .. math.floor(D.morale)
                .. " / "
                .. #D.members
                .. " pessoas"
        )
        row("Salvar agora", function()
            R.manualSave = true
        end)
    elseif R.tab == 2 then
        for _, part in body do
            row(part .. "    " .. (v.wounds[part] or "sem ferida"))
        end
        row("Fratura    " .. yes(v.fracture) .. "    /    Sangramento    " .. D.bleed)
        row(
            "Febre    "
                .. yes(D.infection >= 35)
                .. "    /    Infeccao    "
                .. math.floor(D.infection)
                .. "%"
        )
        row("Analgesia    " .. math.max(0, math.ceil((v.pain or 0) - D.time)) .. " s")
        for _, id in { "bende", "medicine", "kit" } do
            row("Usar " .. ITEMS[id].nome .. "    x" .. X.bag_count(id), function(me)
                if X.bag_count(id) > 0 and use_item(id, me) then
                    take(id, 1)
                else
                    toast("Item indisponivel")
                end
            end)
        end
    elseif R.tab == 3 then
        row(
            "Morador    " .. (if m then m.name .. ", " .. m.age .. " / " .. m.role else "Nenhum"),
            function()
                R.selected = R.selected % math.max(1, #D.members) + 1
            end
        )
        row("Ordem proposta    " .. orders[R.order or 1], function()
            R.order = nextOf(R.order or 1, orders)
        end)
        row("Aplicar ordem ao morador", function()
            resident(m, 1)
        end)
        if m then
            row(m.trait .. "  /  " .. orders[m.order] .. "  /  " .. m.xp .. " XP")
            row(string.format("Moral %d   Lealdade %d   Pericia %d", m.morale, m.loyalty, m.skill))
            row(
                (m.friend or "Sem vinculo")
                    .. "    Afinidade "
                    .. m.relation
                    .. "   Vida "
                    .. math.floor(m.hp)
            )
            row(
                "Testar com remedio   /   " .. (if m.hidden then "?" else m.infection .. "%"),
                function()
                    resident(m, 2)
                end
            )
            row("Tratar com kit ou reserva    x" .. m.inventory.meds, function()
                resident(m, 3)
            end)
            row("Pedido    " .. ITEMS[({ "acqua", "bende", "munizioni" })[m.task]].nome, function()
                resident(m, 4)
            end)
        end
        if m then
            row("Rotina: " .. routine(m))
            if m.destination then
                row("Marcar expedicao", function()
                    mark(m.destination, m.name)
                end)
            end
        end
        row("Cao: rastrear ponto de saque", function(_, p)
            local h = S.dog and S.dog.ped
            local q = h and valid(h) and point(h)
            if not q or near(q, p) > 10 then
                toast("Chame o cao")
                return
            end
            local best, dist = nil, 300
            for i, loc in PLACES do
                local d = near(loc, p)
                if d < dist and O.remaining(i) then
                    best, dist = loc, d
                end
            end
            if best then
                mark(best, "Rastro: " .. best.name)
                O.noise(45)
            else
                toast("Sem rastro a 300 m")
            end
        end)
        row("Recrutar    " .. roles[R.job], action("hire"))
        row("Trocar oficio da proxima vaga", action("role"))
    elseif R.tab == 4 then
        row(
            "Projeto    "
                .. b[1]
                .. "   /   "
                .. math.max(1, b[3] - math.min(1, jobs("engenheiro")))
                .. " sucatas",
            action("plan")
        )
        row("Previa    " .. yes(R.preview), function()
            R.preview = not R.preview
        end)
        row("Girar 15 graus    " .. R.buildAngle, function()
            R.buildAngle = (R.buildAngle + 15) % 360
        end)
        row("Altura    " .. R.lift .. " m", function()
            R.lift = if R.lift >= 3 then -0.5 else R.lift + 0.25
        end)
        row("Encaixe em grade    " .. yes(R.snap), function()
            R.snap = not R.snap
        end)
        row("Construir    " .. #D.builds .. "/20", action("build"))
        row("Usar mais proxima", action("use"))
        row("Reparar    1 sucata", function(_, p)
            work(p, false)
        end)
        row("Melhorar    3 sucatas", function(_, p)
            work(p, true)
        end)
        row("Desmontar", action("remove"))
        row("Coletar agua    " .. math.floor(v.water), function(_, p)
            if
                home(p)
                and v.water >= 1
                and give(if v.season == 5 then "acqua_sporca" else "acqua")
            then
                v.water -= 1
            end
        end)
        stationRows(row)
        sampleRows(row)
    elseif R.tab == 5 then
        row("Faccao    " .. t.name, function()
            R.diplomat = nextOf(R.diplomat, groups)
        end)
        row("Controle    " .. groups[t.owner] .. "    /    Pop. " .. t.pop)
        row("Reputacao " .. t.rep .. "    Estoque " .. t.stock .. "    Alianca " .. yes(t.ally))
        for i, name in
            {
                "Marcar setor",
                "Doar 2 provisoes",
                "Firmar alianca",
                "Pedir ajuda",
                "Trocar sucata por alimento",
                "Declarar guerra",
            }
        do
            row(name, function(_, p)
                diplomacy(i, p)
            end)
        end
        societyRows(row, t)
        O.frontRows(row, t)
    elseif R.tab == 6 then
        if c then
            row(string.format("Motor %d   Bateria %d   Pneus %d", c.engine, c.battery, c.tires))
            row(
                string.format(
                    "Casco %d   Blindagem %d   Combustivel %d%%",
                    c.body,
                    c.armor,
                    (c.fuel or 0) * 100
                )
            )
        else
            row("Nenhum veiculo proximo")
        end
        row("Pecas    " .. v.parts .. "    Sucata    " .. D.materials)
        for i, name in
            {
                "Retirar pecas",
                "Reparar    1 peca",
                "Blindar    4 sucatas",
                "Coletar gasolina",
                "Carga",
                "Montar abrigo movel    5 sucatas",
                "Descansar",
            }
        do
            row(name, function(me)
                garage(me, i)
            end)
        end
        registryRows(row)
        roadRows(row)
        O.fleetRows(row)
    elseif R.tab == 7 then
        local i = math.clamp(R.fallenIndex or #v.fallen, 1, math.max(1, #v.fallen))
        local f = v.fallen[i]
        row("Setor    " .. groups[R.zone] .. "    Horda    " .. (R.nearest or 0) .. " m")
        if f then
            row(
                "Mochila "
                    .. i
                    .. "/"
                    .. #v.fallen
                    .. " | Dia "
                    .. f.day
                    .. " | "
                    .. #f.items
                    .. " itens",
                function()
                    R.fallenIndex = i % #v.fallen + 1
                end
            )
        end
        row("Marcar corpo selecionado", function()
            if f then
                mark(f, "Pertences de " .. f.name)
            end
        end)
        row("Recuperar mochila", function(me, p)
            if vehicle_of(me) or not f or not f.cleared or near(p, f) > 6 then
                toast("Elimine o portador e aproxime-se a 6 m")
                return
            end
            R.visible = false
            open_bag({ w = 8, h = 5, items = f.items, name = f.name })
        end)
        row("Marcar objetivo", function()
            if v.exit then
                mark(v.exit, "Extracao")
            elseif v.event then
                mark(v.event.q, incidents[v.event.kind])
            end
        end)
        row("Exibir hordas: " .. yes(not R.hideBands), function()
            R.hideBands = not R.hideBands
        end)
    elseif R.tab == 8 then
        for i = #v.book, 1, -1 do
            row(v.book[i])
        end
        if #list == 0 then
            row("Sem entradas")
        end
    elseif R.tab == 9 then
        row("Clima    " .. climates[R.climate], function()
            R.climate = nextOf(R.climate, climates)
        end)
        row("Aplicar clima", function()
            weather(R.climate)
        end)
        row("Ocorrencia    " .. incidents[R.challenge], function()
            R.challenge = nextOf(R.challenge, incidents)
        end)
        row("Iniciar ocorrencia", function(_, p)
            incident(R.challenge, p)
        end)
        row("Horda", function()
            X.horde_start(true)
        end)
        row("Saqueadores", action("raid"))
        row("Cerco", action("siege"))
        row("Apagao", function()
            if S.bo.on then
                blackout_end(false)
            else
                blackout_start()
            end
        end)
    elseif R.tab == 10 then
        row("Falsa morte por proximidade: " .. yes(v.ambush), function()
            v.ambush = not v.ambush
        end)
        row("Apenas comuns    " .. yes(v.classic), function()
            v.classic = not v.classic
        end)
        row("Ajustes aplicados no modo Sandbox")
        for _, it in
            {
                { "Recursos", "supply" },
                { "Populacao hostil", "aggression" },
                { "Necessidades", "needs" },
                { "Tempo de campanha", "pace" },
            }
        do
            local key = it[2]
            row(it[1] .. "    " .. pct(v[key]), function()
                v[key] = level(v[key])
                advance()
            end)
        end
        row("Cercos    " .. yes(v.defense), function()
            v.defense = not v.defense
            advance()
        end)
    elseif R.tab == 15 then
        O.guideRows(row)
    elseif R.tab == 14 then
        atlasRows(row)
    elseif R.tab == 13 then
        storyRows(row)
    elseif R.tab == 12 then
        radioRows(row)
    else
        row("Diagnostico ativo    " .. yes(R.dev), function()
            R.dev = not R.dev
        end)
        row("Ticks/s    " .. (R.rate or "-") .. "    /    Pico ms    " .. (R.worst or "-"))
        row("Infectados    " .. S.alive_n .. "/" .. O.limit() .. "    Residentes    " .. #D.members)
        local profiles = { "Economico", "Equilibrado", "Alto", "Extremo" }
        row("Perfil    " .. profiles[v.profile] .. " / teto " .. O.limit(), function()
            v.profile = nextOf(v.profile, profiles)
        end)
        if R.cpu then
            row(
                string.format(
                    "CPU %.2f ms / %.1f MiB / economia %s",
                    R.cpu,
                    R.ram / 1024,
                    yes(R.economy)
                )
            )
        end
        if R.tickUs then
            row("Host VISE / ultimo tick " .. R.tickUs .. " us / chaves " .. R.keyCount)
        end
        row("Paginas gravadas " .. (R.writes or 0) .. " / falha " .. yes(R.saveError))
        if R.dev then
            row("Restaurar necessidades", function()
                S.hunger, S.thirst, S.fatigue = 100, 100, 0
            end)
            row("Adiantar expedicoes", function()
                for _, person in D.members do
                    if person.away then
                        person.away = D.time
                    end
                end
            end)
            row("Reputacao local +10", function()
                local town = v.towns[R.zone]
                town.rep = math.min(100, town.rep + 10)
            end)
            row("Limpar atores e objetos do Outbreak", O.cleanup)
            row("Avancar um dia", function()
                D.time += 1200
                advance()
            end)
            row("Suprimentos", function()
                D.materials += 20
                D.rations += 10
                give("kit")
                give("snack")
            end)
            row("Variante    " .. types[R.variant], function()
                R.variant = nextOf(R.variant, types)
            end)
            row("Pedir infectado", function()
                R.forced = types[R.variant]
                R.nextSpawn = 0
                toast("Variante para o proximo infectado")
            end)
            row("Inspecionar NPCs no log", function()
                for h, z in S.zombies do
                    log(z.kind .. " alerta=" .. yes(z.aware) .. " visao=" .. yes(z.sees))
                end
            end)
            row("Simular ferimento", function()
                O.bite()
            end)
        end
    end
    return list
end
O.requestDelivery = requestDelivery
function O.stop()
    finishDelivery()
    R.exploring = nil
    clearScene()
    unmark()
    R.abandoned, R.proposed, R.hunted, R.nextSpawn, R.revenant = nil, nil, nil, nil, nil
    R.visible, R.preview, R.dev = false, false, false
    R.lastLaw, R.civil, R.forced = nil, nil, nil
    R.nextCar, R.lastPos, R.car, R.scent = nil, nil, nil, nil
end
function O.restart()
    R.links, R.registryFull, R.carIndex, R.bandTime = nil, nil, nil, nil
    R.fallenIndex, R.successor, R.burn, R.order, R.channel = nil, nil, nil, nil, nil
    initCampaign()
    advance()
end
function O.captions(page)
    page:set_label("ob_mode", "Modo antes de ativar   /   " .. modes[D.campaign.mode])
    page:set_label("ob_panel", "Central | " .. modes[D.campaign.mode] .. " | Alt+K")
end
function O.campaign(me, p, dt)
    if R.sample then
        if near(p, R.sample) > 15 or not R.visible or R.tab ~= 4 then
            cancelSample()
        else
            stream(R.sample, p)
        end
    end
    daily(me, p, dt)
    director(p)
    medicine(me, p, dt)
    social(me, p, dt)
    patrols(me, p)
    O.frontTick(me, p)
    O.postPower(p, dt)
    utilities()
    scenario(me, p, dt)
    signalTick(p, dt)
    exploration(p)
    O.cinema(me, p)
    O.fleetTick(me, p)
    deliveryTick(me, p)
    observeCars(me)
    remnants(p)
end
local function input(me)
    local pad = {
        UP = "DPAD_UP",
        DOWN = "DPAD_DOWN",
        LEFT = "DPAD_LEFT",
        RIGHT = "DPAD_RIGHT",
        RETURN = "A",
        BACKSPACE = "B",
    }
    local function key(name)
        return if pad[name] then btn(pad[name], name) else vise.input.just_pressed(name)
    end
    if S.open or S.talk or S.was_dead or is_dead(me) then
        R.visible = false
        return
    end
    if vise.input.pad_is_down("LB") and vise.input.pad_just_pressed("DPAD_UP") then
        R.visible = not R.visible
        S.show_hud = true
        return
    end
    if vise.input.is_down("ALT") and (key("R") or key("V") or key("M")) then
        R.tab = if key("R") then 12 elseif key("V") then 6 else 7
        R.cursor, R.visible, S.show_hud = 1, true, true
    elseif vise.input.is_down("ALT") and key("K") then
        R.visible = not R.visible
        S.show_hud = true
    end
    if not R.visible then
        return
    end
    block_game()
    if key("BACKSPACE") then
        R.visible = false
        return
    end
    if key("LEFT") then
        R.tab = (R.tab - 2) % #tabs + 1
        R.cursor = 1
    elseif key("RIGHT") then
        R.tab = nextOf(R.tab, tabs)
        R.cursor = 1
    end
    local list = rows()
    R.cursor = math.clamp(R.cursor, 1, #list)
    if key("UP") then
        R.cursor = (R.cursor - 2) % #list + 1
    elseif key("DOWN") then
        R.cursor = nextOf(R.cursor, list)
    elseif key("RETURN") and list[R.cursor].run then
        local p = point(me)
        if p then
            list[R.cursor].run(me, p)
            if S.open then
                R.visible = false
            end
            if R.tab ~= 15 then
                save_state()
            end
            if R.manualSave and not R.saveError and not S.held then
                toast("Progresso enviado ao VISE")
            end
            R.manualSave = nil
        end
    end
    if not R.sample and R.preview and R.tab == 4 and S.clock > (R.previewAt or 0) then
        R.previewAt = S.clock + 0.1
        local p = point(me)
        if p and O.buildZone(p) and not vehicle_of(me) and #D.builds < 20 then
            construct(me, p, true)
        end
    end
end
function O.lighting()
    if R.lastPos then
        local lit = 0
        for _, b in D.builds do
            if
                b.hp > 0
                and near(b, R.lastPos) < 65
                and O.powerGrid(b).power > 0
                and (b.kind == "vigia" or b.kind == "gerador" or b.kind == "comando")
            then
                call(
                    "GRAPHICS::DRAW_LIGHT_WITH_RANGE",
                    "v3,i32,i32,i32,f32,f32->",
                    b.x,
                    b.y,
                    b.z + 2.3,
                    255,
                    215,
                    147,
                    11,
                    2.5
                )
                lit += 1
                if lit >= 4 then
                    break
                end
            end
        end
    end
    local gas = D.campaign.gas
    if gas and gas.untilTime > D.time and R.lastPos and near(gas, R.lastPos) < 35 then
        call(
            "GRAPHICS::DRAW_LIGHT_WITH_RANGE",
            "v3,i32,i32,i32,f32,f32->",
            gas.x,
            gas.y,
            gas.z + 0.5,
            135,
            229,
            68,
            8,
            1.4
        )
    end
end
function O.panelOpen()
    return R.visible
end
function O.input(me)
    O.lighting()
    local ok, err = pcall(input, me)
    if not ok then
        R.visible = false
        log("Central: " .. tostring(err))
    end
end
function O.panel(draw, text)
    O.subtitle(draw, text)
    local ev = D.campaign.event
    local a = D.campaign.signal
    if a and not R.visible and R.lastPos then
        local q = if a.step == 3 then a.start else a.q
        local label = if a.step == 2
            then "ALT+R"
            elseif a.step == 3 then "Voltar"
            else calls[a.kind][1]
        draw.round_rect(draw.width() - 480, 112, 450, 44, 8, { 8, 19, 22, 0.85 })
        text(
            string.format(
                "%s / %d m / %d s",
                label,
                near(q, R.lastPos),
                math.max(0, a.deadline - D.time)
            ),
            draw.width() - 465,
            123,
            16,
            { 238, 218, 170, 1 }
        )
    end
    if not R.visible then
        if ev and R.lastPos then
            local msg = string.format(
                "%s   /   %d m   /   %d s",
                incidents[ev.kind],
                near(ev.q, R.lastPos),
                math.max(0, ev.deadline - D.time)
            )
            if ev.kind == 6 then
                msg ..= "   " .. math.max(0, S.kills - ev.kills) .. "/3"
            end
            draw.round_rect(draw.width() - 480, 112, 450, 44, 8, { 8, 19, 22, 0.85 })
            text(msg, draw.width() - 465, 123, 16, { 238, 218, 170, 1 })
        end
        return
    end
    local list = rows()
    local x, y = draw.width() - 530, math.max(24, (draw.height() - 550) / 2)
    local mint = { 105, 231, 191, 1 }
    local muted = { 167, 190, 191, 1 }
    draw.round_rect(x, y, 500, 540, 14, { 8, 19, 22, 0.96 })
    draw.rect(x + 20, y + 20, 40, 4, mint)
    text(
        string.format("LEONIDA   /   OUTBREAK       %02d  DE  %02d", R.tab, #tabs),
        x + 20,
        y + 34,
        15,
        mint
    )
    text(tabs[R.tab], x + 20, y + 58, 28, { 245, 249, 247, 1 })
    local first = math.max(1, R.cursor - 10)
    for i = first, math.min(#list, first + 10) do
        local yy = y + 103 + (i - first) * 34
        local current = i == R.cursor
        if current then
            draw.round_rect(x + 14, yy, 472, 32, 5, { 0, 104, 88, 0.85 })
        end
        text(
            list[i].name,
            x + 24,
            yy + 5,
            16,
            if current then { 255, 255, 255, 1 } else muted,
            { max_width = 452 }
        )
    end
    if R.tab == 7 and R.lastPos then
        local function dot(q, size, col)
            local xx = x + 250 + clamp((q.x - R.lastPos.x) / 9, -201, 201)
            local yy = y + 350 - clamp((q.y - R.lastPos.y) / 9, -86, 86)
            draw.rect(xx, yy, size, size, col)
        end
        draw.rect(x + 22, y + 250, 456, 202, { 2, 10, 12, 1 })
        for _, t in D.campaign.towns do
            if t.x then
                dot(t, 7, muted)
            end
        end
        for _, b in (if R.hideBands then {} else D.bands or {}) do
            dot(b, 6, { 242, 83, 65, 1 })
        end
        if R.route then
            dot(R.route, 10, { 248, 200, 79, 1 })
        end
        dot(R.lastPos, 8, mint)
        text("Verde: voce    Vermelho: hordas    Ouro: alvo", x + 24, y + 455, 14, muted)
    end
    text("Esq/Dir paginas    Cima/Baixo selecionar", x + 20, y + 487, 15, muted)
    text("Enter confirmar    Backspace fechar", x + 20, y + 509, 15, mint)
end
