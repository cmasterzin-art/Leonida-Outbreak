-- Use the live catalogs so extension entries appear without a second index.
do
    local sections = {
        "Sobrevivencia",
        "Infectados",
        "Projetos",
        "Moradores",
        "Faccoes",
        "Frota",
        "Radio",
        "Cenarios",
        "Ocorrencias",
        "Clima",
        "Modos",
        "Historia",
        "Progresso",
    }
    local descriptions = {
        "Tenta cercar por tras",
        "Deixa gas por 45 s",
        "Persegue por mais tempo",
        "Detecta nadadores",
        "Queima de perto",
        "Vida triplicada",
        "Acorda de perto",
        "Alerta a horda",
        "Rapido e recente",
        "Lento, pode levantar",
        "Atrai pelo grito",
        "Resiste a dano",
        "Rasteja apos lesao",
    }
    local use = {
        "Absorve ataques",
        "Protege o perimetro",
        "Bloqueia passagem",
        "Abre ou fecha",
        "Recupera no repouso",
        "Amplia a comunidade",
        "Acesso ao armario",
        "Fabricacao",
        "Alimenta a rede",
        "Defesa de cerco",
        "Reduz pressao",
        "Armazena agua",
        "Trata em repouso",
        "Produz provisoes",
        "Produz pecas",
        "Energia diurna",
        "Diplomacia remota",
        "Conserva lanches",
        "Consome 10 por ataque",
        "Cultivo com agua",
        "Filtra com energia",
        "Isola e trata",
        "Entregas e descontos",
    }
    local rules = {
        "Colapso gradual",
        "Sobrevivencia livre",
        "Morte permanente",
        "Corredores",
        "Lentos",
        "Ondas na base",
        "Tres sinais e fuga",
        "Regras ajustaveis",
        "Infeccao progressiva",
        "Vida na estrada",
        "Apagao continuo",
        "Sem recrutamento",
        "Ataque a cada 7 noites",
        "Escassez e morte final",
        "Mordida fatal em 90 s",
        "Visite os 7 setores",
    }
    function O.guideRows(row)
        local v = D.campaign
        local k = R.guide or 1
        row("Assunto " .. k .. "/" .. #sections .. " | " .. sections[k], function()
            R.guide = k % #sections + 1
            R.cursor = 1
        end)
        row("Voltar ao assunto anterior", function()
            R.guide = (k - 2) % #sections + 1
            R.cursor = 1
        end)
        if k == 1 then
            for _, s in
                {
                    "Alt+I / mochila e fabricacao",
                    "Alt+K / central | F4 / abrigo",
                    "Sangue e luz aumentam a deteccao",
                    "Use bandagens para estancar",
                    "Febre a partir de 35% de infeccao",
                    "Saude / remedios e talas",
                    "Atraia inimigos para longe da base",
                    "Descanso com cama reduz fadiga",
                    "Monte uma enfermaria com energia",
                    "Agua limpa / purificador e energia",
                    "Mochila no local da morte ou portador",
                    "A central nao pausa o tempo",
                }
            do
                row(s)
            end
        elseif k == 2 then
            row("Comum / segue som e movimento")
            row("Corredor / perigoso a noite")
            row("Dormente / evite passar perto")
            for i, name in types do
                row(name .. " / " .. descriptions[i])
            end
        elseif k == 3 then
            row("Custo em sucata / funcao")
            for i, b in plans do
                row(b[1] .. " (" .. b[3] .. ") / " .. use[i])
            end
        elseif k == 4 then
            row("Grupo / turno conforme o oficio")
            for i, name in roles do
                row(name .. " / " .. ({ "trata", "pecas", "repara", "ronda", "vigia", "horta" })[i])
            end
            for i, name in orders do
                row("Ordem " .. i .. " / " .. name)
            end
        elseif k == 5 then
            for _, t in v.towns do
                row(
                    t.name
                        .. " / reputacao "
                        .. math.floor(t.rep)
                        .. (if t.ally then " / aliada" else "")
                )
                row("Controle / " .. groups[t.owner])
            end
            row("Pacto / alianca, reputacao 60 e comida")
            row("Cativeiro / resgate em ate 10 min")
        elseif k == 6 then
            for _, s in
                {
                    "Alt+V / ate 48 registros",
                    "Vincule antes de entrar no carro",
                    "Garagem / a pe, deixe 7 m livres",
                    "Comboio / dois favoritos sem condutor",
                    "Chame a ate 40 m e lidere de carro",
                    "Acima de 160 m a escolta termina",
                    "Grades / equipe blindagem e pare",
                    "Base no barco / 6 sucatas, 3 pecas",
                    "Ancore na agua para pescar",
                    "Cada agua custa 3 de bateria",
                }
            do
                row(s)
            end
        elseif k == 7 then
            for _, a in calls do
                row(channels[a[2]] .. " / " .. a[1])
                row(
                    "  "
                        .. a[4]
                        .. (if a[5] > 0 then " " .. a[5] else "")
                        .. (if a[4] == "defender" then " s" else "")
                )
            end
        elseif k == 8 then
            for i, s in scenes do
                row(i .. " / " .. s[1] .. " / " .. plans[s[2]][1] .. " + " .. plans[s[3]][1])
            end
        elseif k == 9 then
            for i, name in incidents do
                row(
                    name
                        .. " / "
                        .. (
                            if i == 6
                                then "3 abates"
                                elseif i == 7 then "venca o ataque"
                                elseif i == 8 then "resista"
                                else "va ao local"
                        )
                )
            end
        elseif k == 10 then
            for i, name in climates do
                row(name .. (if i == v.season then " / atual" else ""))
            end
            for i, name in stages do
                row("Dia " .. ({ 1, 4, 8, 16, 31, 61, 100 })[i] .. " / " .. name)
            end
        elseif k == 11 then
            for i, name in modes do
                row(name .. " / " .. rules[i])
            end
        elseif k == 12 then
            for i, a in chapters do
                row(i .. " / " .. a[1])
                if i <= (v.chapter or 0) then
                    row(a[if v.decisions:sub(i, i) == "1" then 5 else 6])
                else
                    row("Investigue pelo Arquivo do cais")
                end
            end
            row(v.ending or "Epilogo pendente")
        else
            row("Dia " .. D.day .. " / " .. stages[v.stage])
            row("Sinais resolvidos " .. (v.solved or 0))
            row("Batalhas concluidas " .. (v.battles or 0))
            row("Travessia " .. (v.miles or 0) .. "/7")
            row("Capitulos " .. (v.chapter or 0) .. "/5")
            row("Mortes " .. (v.deaths or 0))
            row("Projetos ativos " .. #D.builds .. "/20")
            row("Postos " .. #(v.posts or {}) .. "/3")
        end
    end
end
