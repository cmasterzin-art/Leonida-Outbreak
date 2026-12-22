local commands = {
            { "role", "Escolher oficio", "Alterne o oficio da proxima pessoa." },
            { "hire", "Recrutar no abrigo", "Leve 1 lanche, enlatado ou racao na mochila." },
            { "follow", "Ordem da equipe", "Alterne entre escolta e defesa da base." },
            {
                "fire",
                "Armas da equipe",
                "Uma caixa de municao por ordem de armar. O barulho atrai infectados.",
            },
            { "supplies", "Doar comida", "Um lanche rende 3 provisoes. Melhora moral e reputacao." },
            { "trade", "Trocar 2 provisoes por agua", "No abrigo. Use a mochila ou o armario." },
            { "plan", "Escolher projeto", "Alterne a estrutura. Engenheiro reduz o custo." },
            { "build", "Construir a frente", "A pe, ate 65 m do abrigo. Use sucata da base ou da mochila." },
            { "use", "Usar estrutura", "Ate 5 m. Portao, descanso, bau, bancada ou gerador." },
            { "remove", "Desmontar mais proxima", "Ate 5 m. Recupera metade do custo em sucata." },
            { "hunt", "Coletar caca", "Procure um jacare abatido a menos de 4 m." },
            {
                "kit",
                "Teste: suprimentos iniciais",
                "Uma vez por campanha. Itens para testar o grupo e a construcao.",
            },
            { "fish", "Pescar", "Entre na agua. Uma tentativa por minuto." },
            { "raid", "Evento: saqueadores", "Dois inimigos armados perto de voce. Use ao ar livre." },
            { "siege", "Evento: ataque ao abrigo", "Dentro da area segura. Proteja a comunidade." },
            { "report", "Relatorio da base", "Resumo do grupo, materiais e reputacao." },
        }
        function O.menu(act)
            for _, c in commands do
                act("ob_" .. c[1], c[2], c[3], "ob_" .. c[1])
            end
            act("wave", "Evento: horda", "Aviso de 8 segundos.", "horde_now")
            act("dark", "Evento: apagao", "Liga ou desliga o blecaute.", "blackout_now")
        end
        function O.labels(page)
            local plan = plans[R.recipe]
            page:set_label("ob_role", "Oficio: " .. roles[R.job])
            page:set_label("ob_hire", "Recrutar | grupo: " .. #D.members)
            page:set_label("ob_follow", if R.follow then "Ordem: seguir" else "Ordem: defender")
            page:set_label("ob_fire", if R.fire then "Equipe armada" else "Equipe em silencio")
            page:set_label(
                "ob_plan",
                "Projeto: "
                    .. plan[1]
                    .. " | sucata "
                    .. math.max(1, plan[3] - math.min(1, jobs("engenheiro")))
            )
            page:set_label(
                "ob_report",
                "Moral " .. math.floor(D.morale) .. " | comida " .. D.rations .. " | sucata " .. D.materials
            )
            page:set_label("toggle", if S.on then "Desligar Outbreak" else "Ativar Outbreak")
            page:set_label(
                "safe",
                if S.safe then "Mudar abrigo para ca" else "Registrar abrigo neste interior"
            )
            page:set_label("max", "Limite de infectados: " .. C.MAX_ZOMBIES)
        end
        function O.action(cmd)
            if cmd == "mode" then
                local v = D.campaign
                if S.on or v.signal or v.ended or (v.mode == 3 and v.hardcore) then
                    toast("Desligue antes. Hardcore iniciado exige reinicio")
                    return
                end
                v.mode = nextOf(v.mode, modes)
                v.exit, v.evac, v.event, R.proposed = nil, 0, nil, nil
                advance()
                return
            end
            if cmd == "panel" then
                R.visible = not R.visible
                S.show_hud = true
                return
            end
            if cmd == "role" then
                R.job = R.job % #roles + 1
                return
            end
            if cmd == "plan" then
                R.recipe = R.recipe % #plans + 1
                return
            end
            local me = player_ped()
            if not S.on or not me or is_dead(me) or S.open or S.talk then
                toast("Ative o mod e feche a mochila")
                return
            end
            local p = point(me)
            if not p then
                return
            end
            if cmd == "hire" then
                recruit(p)
            elseif cmd == "follow" then
                R.follow = not R.follow
            elseif cmd == "fire" then
                if R.fire then
                    R.fire = false
                elseif #D.members > 0 and take("munizioni", 1) then
                    R.fire = true
                else
                    toast("Recrute alguem e leve municao")
                end
            elseif cmd == "build" then
                construct(me, p)
            elseif cmd == "remove" or cmd == "use" then
                interact(p, cmd == "remove")
            elseif cmd == "supplies" then
                if home(p) and take("snack", 1) then
                    D.rations += 3
                    D.morale = math.min(100, D.morale + 5)
                    D.reputation = math.min(90, D.reputation + 2)
                else
                    toast("Leve um lanche ao abrigo")
                end
            elseif cmd == "trade" then
                if home(p) and D.rations >= 2 then
                    if give("acqua") then
                        D.rations -= 2
                    end
                else
                    toast("Leve duas provisoes ao abrigo")
                end
            elseif cmd == "kit" then
                if D.starter then
                    toast("Suprimentos ja recebidos")
                    return
                end
                D.starter = true
                D.materials += 15
                D.rations += 6
                for _, id in { "snack", "snack", "snack", "munizioni", "bende", "kit", "acqua" } do
                    give(id)
                end
                toast("Kit experimental: +15 sucatas e +6 provisoes")
            elseif cmd == "hunt" then
                R.hunted = R.hunted or {}
                for _, h in nearby_peds(me) do
                    local q = point(h)
                    if
                        q
                        and near(p, q) < 4
                        and is_dead(h)
                        and not R.hunted[h]
                        and X.dog_model_of(h) == "0xe16499eb1b7a6734" -- vise-validate: model-hash
                    then
                        R.hunted[h] = true
                        D.rations += 3 + jobs("cacador")
                        toast("Caca coletada para a comunidade")
                        return
                    end
                end
                toast("Nenhum jacare abatido perto")
            elseif cmd == "fish" then
                local _, wet = call("ENTITY::IS_ENTITY_IN_WATER", "h->b", me)
                if wet ~= true or D.time < D.nextFish then
                    toast("Entre na agua e aguarde o intervalo de 60 s")
                else
                    D.nextFish = D.time + 60
                    if rand() < 0.6 then
                        S.hunger = math.min(100, S.hunger + 15)
                        toast("Pescou! +15 de saciedade")
                    else
                        toast("O peixe escapou")
                    end
                end
            elseif cmd == "raid" then
                if S.interior == 0 and not S.in_safe then
                    raid(p)
                else
                    toast("Saia do abrigo")
                end
            elseif cmd == "siege" then
                if S.safe and S.in_safe and not S.siege and not S.horde then
                    X.siege_begin(C.SIEGE_SECONDS, "Defenda o abrigo!")
                else
                    toast("Entre no abrigo sem uma horda ativa")
                end
            elseif cmd == "report" then
                local namesList = {}
                for _, m in D.members do
                    table.insert(namesList, m.name .. " (" .. m.role .. ", " .. m.xp .. " XP)")
                end
                toast(
                    "Horda "
                        .. (R.nearest or 0)
                        .. " m | Reputacao "
                        .. D.reputation
                        .. " | Estruturas "
                        .. #D.builds
                        .. " | Energia "
                        .. math.floor(D.power)
                        .. " s"
                )
                toast(if #namesList > 0 then table.concat(namesList, ", ") else "Sem moradores")
            end
        end
        function O.hud(draw, text)
            draw.round_rect(30, 154, 316, 82, 12, { 8, 18, 20, 0.77 })
            text(
                string.format("OUTBREAK   /   DIA %02d    |    %d NO GRUPO", D.day, #D.members),
                44,
                162,
                15,
                { 123, 223, 192, 1 }
            )
            text(
                string.format("Infeccao %d%%   Sangramento %d", math.floor(D.infection), D.bleed),
                44,
                186,
                14,
                if D.bleed > 0 or D.infection > 0 then { 255, 130, 100, 1 } else { 217, 225, 224, 1 }
            )
            text(
                string.format(
                    "%.1f / %d kg    Ruido %d%%",
                    R.load or 0,
                    7 + S.bag.level * 4,
                    math.floor(D.noise)
                ),
                44,
                207,
                14,
                { 240, 210, 152, 1 }
            )
        end
        function O.bench()
            return R.workbench
        end
    end
    installOutbreak()
end
