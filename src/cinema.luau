-- Short, finite clip leases. Requests cannot outlive the owner indefinitely.
do
    local active = {}
    local captions = {
        {
            "Central do cais. Bia deixou uma fita na torre.",
            "Encontre a gravacao antes que percam o sinal.",
        },
        {
            "O primeiro paciente era o vigia do cais.",
            "Procure o prontuario 14. Ana assinou a ficha.",
        },
        { "A carga saiu de madrugada. Procure o lacre do hospital.", "Cuidado com os saqueadores." },
        { "A ponte fechou tarde demais.", "Proteja a posicao enquanto copiamos a lista." },
        { "Ainda ha um barco na marina.", "Leve o relatorio de Ana ao ponto de partida." },
        { "A base ficou de pe.", "Abrimos as portas para quem dormiu la fora." },
        { "O barco partiu com as fitas.", "Quem receber a mensagem, avise as outras cidades." },
        { "O protocolo de Ana esta no ar.", "Todas as comunidades podem iniciar o tratamento." },
        { "Estamos desligando a torre.", "Boa sorte a quem ficou." },
    }
    function O.stopClip(h)
        local clip = active[h]
        if clip then
            active[h] = nil
            if vise.anim and valid(h) then
                pcall(vise.anim.stop, h, "lo_outbreak", clip.name, 0.15)
            end
        end
    end
    function O.animate(h, z, d)
        local clip = active[h]
        local name
        if vise.anim and not D.campaign.noClips and d < 26 and not z.dead_t then
            if z.eating and S.clock < z.eating and not z.aware and d > 5 then
                name = "feed"
            elseif z.kind == "crawler" then
                name = "crawl"
            end
        end
        if clip and clip.name ~= name then
            O.stopClip(h)
            clip = nil
        end
        if not name or (clip and clip.untilTime > S.clock) or (z.noAnimUntil or 0) > S.clock then
            return
        end
        local duration = if name == "crawl" then 1400 else 1800
        local ok, res = pcall(vise.anim.play, h, "lo_outbreak", name, {
            secondary = true,
            movable = true,
            upper_body = false,
            loop = false,
            auto_request = true,
            duration_ms = duration,
            blend_in = 0.12,
            blend_out = 0.12,
            timeout = 1,
        })
        if ok and res and res.status ~= "unavailable" then
            active[h] = { name = name, untilTime = S.clock + duration / 1000 - 0.08 }
        else
            z.noAnimUntil = S.clock + 30
        end
    end
    function O.broadcast(i)
        if not i then
            return
        end
        R.transmission = i
        R.subtitleEnd = S.clock + 7
        if not D.campaign.quiet then
            X.play("leonida_outbreak/radio/" .. i .. ".wav")
        end
    end
    function O.subtitle(draw, text)
        if not R.transmission or S.clock >= R.subtitleEnd then
            return
        end
        local lines = captions[R.transmission]
        local x, y = 40, draw.height() - 166
        draw.round_rect(x, y, 580, 80, 10, { 6, 16, 20, 0.9 })
        for i, line in lines do
            text(line, x + 18, y + 13 + 26 * (i - 1), 16, { 235, 241, 220, 1 })
        end
    end
    function O.archiveRows(row)
        local v = D.campaign
        row("Locucao: " .. (v.quiet and "desligada" or "ligada"), function()
            v.quiet = not v.quiet
        end)
        row("Animacoes: " .. (v.noClips and "desligadas" or "ligadas"), function()
            v.noClips = not v.noClips
        end)
        for i = 1, (v.chapter or 0) do
            row("Ouvir " .. chapters[i][1], function()
                O.broadcast(i)
            end)
        end
    end
    local function strikeSet()
        for _, b in R.stageProps or {} do
            clearProp(b)
        end
        removeActor(R.visitors.story)
        R.visitors.story, R.stageProps, R.shot, R.shotPoint = nil, nil, nil, nil
    end
    function O.stopCinema()
        for h in active do
            O.stopClip(h)
        end
        R.transmission = nil
        strikeSet()
    end
    -- Open-front sets with two side walls, a backdrop, and a chapter prop.
    -- Everything is temporary; stage decoration has collisions disabled.
    function O.cinema(me, p)
        for h in active do
            if not S.zombies[h] then
                O.stopClip(h)
            end
        end
        local v = D.campaign
        local a = v.signal
        if not a or not a.chapter or a.step == 3 or S.interior ~= 0 or near(a.q, p) > 65 then
            if R.shot then
                strikeSet()
            end
            return
        end
        local q = a.q
        if R.shot ~= a or R.shotPoint ~= q then
            strikeSet()
            R.shot, R.shotPoint = a, q
            R.stageProps = {}
            local sets = {
                { { 2, 0, 4, 0 }, { 2, -2.8, 2, 90 }, { 2, 2.8, 2, 90 }, { 17, 0, 2, 0 }, {
                    9,
                    -1.6,
                    2,
                    0,
                } },
                { { 2, 0, 4, 0 }, { 2, -2.8, 2, 90 }, { 13, 1.8, 2, 90 }, { 5, -1.6, 1, 90 }, {
                    5,
                    -1.6,
                    -1,
                    90,
                } },
                { { 3, -3, 2, 90 }, { 3, 3, 2, 90 }, { 7, -1.3, 2, 0 }, { 7, 1.3, 2, 0 }, {
                    9,
                    -2,
                    -2,
                    0,
                } },
                { { 1, -3, -2, 20 }, { 1, 3, -2, -20 }, { 3, -3, 2, 90 }, { 3, 3, 2, 90 }, {
                    17,
                    0,
                    3,
                    0,
                } },
                { { 2, 0, 4, 0 }, { 3, -3, 2, 90 }, { 8, 0, 2, 0 }, { 7, 2, 2, 0 }, { 17, -2, 2, 0 } },
            }
            for _, slot in sets[a.chapter] do
                local x, y = q.x + slot[2], q.y + slot[3]
                local z = ground_z(x, y, q.z)
                if z and math.abs(z - q.z) < 3 then
                    local plan = plans[slot[1]]
                    table.insert(
                        R.stageProps,
                        { x = x, y = y, z = z, hp = 1, angle = slot[4], model = plan[2], kind = plan[1], open = true }
                    )
                end
            end
            local who = ({ "Bia", "Ana", "Motorista", "Ana", "Bia" })[a.chapter]
            if v.mode ~= 12 then
                local n =
                    X.npc_new({ x = q.x + 1, y = q.y, z = q.z, name = chapters[a.chapter][1] }, who)
                n.model = MERCHANT_MODELS[if who == "Bia" then 1 elseif who == "Ana" then 2 else 3]
                R.visitors.story = n
            end
        end
        for _, b in R.stageProps do
            stream(b, p)
        end
        local n = R.visitors.story
        if n and ready(n, me, p) and not is_dead(n.ped) then
            if not n.spoke and near(p, q) < 12 then
                n.spoke = true
                record(n.name .. " | " .. chapters[a.chapter][4])
                ai(
                    "goto",
                    "TASK::TASK_GO_TO_ENTITY",
                    "h,h,i32,f32,f32->",
                    n.ped,
                    me,
                    3500,
                    2.8,
                    1.0
                )
            end
        end
    end
end
