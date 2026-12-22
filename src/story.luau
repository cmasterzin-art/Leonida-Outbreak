-- Listen, investigate through a specific radio route, then decide. A failed
-- signal never advances the investigation. The epilogue allows free play.
local chapters = {
    {
        "A voz de Bia",
        1,
        "Mae, guardei as fitas na torre.",
        "A fita foi gravada antes do alerta oficial.",
        "Transmitir o horario",
        "Ocultar a voz de Bia",
    },
    {
        "Prontuario 14",
        2,
        "O vigia do cais foi o primeiro paciente.",
        "A medica Ana isolou uma amostra do cais.",
        "Compartilhar com Haven",
        "Entregar ao comando",
    },
    {
        "Carga fria",
        3,
        "O lacre do caminhao tem o selo do hospital.",
        "O gerador falhou durante o transporte.",
        "Avisar os refugiados",
        "Preservar a rota militar",
    },
    {
        "A ponte",
        4,
        "Ana: O exercito fechou a ponte tarde demais.",
        "A lista de evacuacao exclui os doentes.",
        "Publicar a lista",
        "Guardar vagas para a base",
    },
    {
        "Ultima frequencia",
        10,
        "Bia: Ainda ha um barco na marina.",
        "Ana confirma. O surto comecou no cais.",
        "Abrir o canal a todos",
        "Reservar o barco",
    },
}
local function storyRows(row)
    local v = D.campaign
    local index = (v.chapter or 0) + 1
    local ch = chapters[index]
    row("Arquivo do cais / " .. (index - 1) .. " de " .. #chapters)
    if ch then
        row(ch[1])
        row(ch[3])
        if v.evidence then
            row(ch[4])
            for choice = 1, 2 do
                row(ch[4 + choice], function()
                    local public = choice == 1
                    local t = v.towns[if public then 3 else 1]
                    t.rep = math.min(100, t.rep + 12)
                    v.public = (v.public or 0) + (if public then 1 else 0)
                    if public then
                        D.morale = math.min(100, D.morale + 5)
                    else
                        v.parts += 2
                    end
                    v.chapter, v.evidence = index, nil
                    v.decisions = (v.decisions or "") .. tostring(choice)
                    record(ch[4 + choice] .. " | " .. t.name .. " +12")
                end)
            end
        elseif v.signal then
            row("Conclua a rota atual pelo radio")
        else
            row("Investigar: " .. calls[ch[2]][1], function(_, p)
                if O.dispatch(ch[2], p) then
                    v.signal.chapter = index
                    O.broadcast(index)
                end
            end)
        end
    elseif v.ending then
        row("Epilogo: " .. v.ending)
        row("A campanha segue em modo livre")
    else
        local function finish(label)
            v.ending = label
            O.broadcast(
                ({
                    ["Portas abertas"] = 6,
                    ["A travessia"] = 7,
                    ["Tratamento aberto"] = 8,
                    ["Silencio no cais"] = 9,
                })[label]
            )
            record("Epilogo: " .. label)
        end
        row("Ficar e reconstruir / 2 moradores", function()
            if #D.members < 2 or not S.safe then
                toast("Registre uma base com duas pessoas")
                return
            end
            D.rations += 10
            finish("Portas abertas")
        end)
        row("Enviar as fitas por barco / 4 pecas", function()
            if v.parts < 4 then
                toast("Faltam pecas")
                return
            end
            v.parts -= 4
            v.towns[1].ally = true
            finish("A travessia")
        end)
        if (v.public or 0) >= 3 then
            row("Divulgar protocolo de Ana / enfermaria", function()
                if count("enfermaria") == 0 then
                    toast("Construa uma enfermaria")
                    return
                end
                D.infection = 0
                for _, m in D.members do
                    m.infection = 0
                end
                finish("Tratamento aberto")
            end)
        else
            row("Desligar a torre e isolar o grupo", function()
                v.patrols = false
                D.patrol += 600
                finish("Silencio no cais")
            end)
        end
    end
    O.archiveRows(row)
    for i = index - 1, 1, -1 do
        local chapter = chapters[i]
        row(chapter[1] .. " / " .. chapter[4 + tonumber(v.decisions:sub(i, i))])
        row(chapter[4])
    end
end
