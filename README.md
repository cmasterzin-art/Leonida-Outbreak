# Leonida Outbreak • 2.0.0-rc.2

**Candidata para testes no jogo** · Windows x64 · GTA VI 1.0.2.1 · Vodka · VISE 0.9.1

Campanha de sobrevivência offline construída sobre [Leonida Zombie 1.1.0 de RavnVarg](https://github.com/MrInvidioso/Leonida-Zombie/tree/8332120a95ce2c3db37c70cb5584acac9b412f71). A proposta de comunidades e defesa foi inspirada pelo [Simple Zombies de sollaholla](https://www.gta5-mods.com/scripts/simple-zombies).

A versão inclui sistemas experimentais e eventos simulados. [Consulte o escopo de cada etapa](ROADMAP.md) e o [roteiro de testes](TESTES.md). Use um save separado, fora de missões. A desativação não consegue devolver todos os pedestres removidos nem desfazer alterações já gravadas pelo jogo. Não use online.

**Antes de atualizar** leia o [guia de migração e operação](docs/GUIA.md) e o [estado da implementação](PROGRESS.md). Faça backup do JSON da versão anterior. O script antigo pode substituir o formato novo ao salvar.

## Instalação pela release

Baixe o arquivo terminado em `-installer.zip` da [RC2](https://github.com/cmasterzin-art/Leonida-Outbreak/releases/tag/v2.0.0-rc.2) e extraia tudo em uma pasta separada. Com Python 3.10+ e VISE 0.9.1 instalado com vise-vfs, feche o jogo e abra o PowerShell na pasta extraída. Ajuste o caminho do Vodka e execute o comando.

```powershell
python instalar.py "$HOME\Downloads\vodka-win64"
```

O instalador obtém a base e a mídia do autor no GitHub, confere os hashes e monta os arquivos localmente. O pacote privado terminado em `-local.zip` aceita o mesmo comando sem precisar baixar a base.

## Primeira sessão

1. Carregue o modo história e espere ter o controle do personagem em uma rua.
2. Use **F4 → Extensions & Custom Menus → Leonida Outbreak**. Com o mod desligado, selecione o modo antes de ativar. O padrão é **Survival**, para preservar a experiência da alpha. Para acompanhar o colapso da cidade desde o começo, escolha **Outbreak** em uma campanha nova.
3. Ative o mod e feche o F4. Pressione **Alt + K** para abrir a central. Setas esquerda e direita mudam de página. Setas para cima e para baixo selecionam a linha. Enter executa uma ação e Backspace fecha. O mundo continua em movimento.
4. Para testar rapidamente, use **F4 → Teste de suprimentos iniciais**. O kit opcional dá 15 sucatas e 6 provisões, além dos itens que couberem. O diagnóstico oferece suprimentos adicionais.
5. Registre um abrigo dentro de um imóvel pelo F4. Escolha um ofício e recrute com um alimento na mochila. Na central, escolha um morador, selecione a ordem e confirme em **Aplicar ordem**. A ordem Explorar usa o setor selecionado em Diplomacia.
6. Saia do imóvel e permaneça a até 65 m da base. Em Construção, ligue a prévia, ajuste o ângulo e a altura e confirme. Use ou desmonte a peça a até 5 m. Uma grade verde verifica os critérios do mod, mas não garante espaço livre no cenário.
7. Antes de trocar de personagem, iniciar uma missão, carregar outro save ou atualizar, feche a mochila, desligue o mod e aguarde a gravação.

| Atalho | Função |
| --- | --- |
| F4 | Menu VISE, configuração de início, abrigo, cachorro e ordens coletivas |
| Alt + Z | Ativar ou desligar. Se conflitar com outro overlay, use F4 |
| Alt + R / V / M | Rádio, veículos e mapa |
| LB + direcional para cima | Central no controle, navegação pelo direcional e A/B |
| Alt + K | Central de campanha com 15 páginas |
| Alt + I / Alt + J | Mochila / visibilidade do HUD |
| E | Interagir ou saquear |
| Q / E | Trocar de painel na mochila e acessar a bancada |
| Enter / R / U | Pegar ou colocar, girar, usar |
| Delete / Backspace | Descartar ou fechar a mochila |

## Escolha de modo

| Modo | Regra |
| --- | --- |
| Outbreak | Mantém parte do trânsito e dos civis nos primeiros sete dias. A supressão policial entra na fase seguinte |
| Survival | Cidade em colapso desde o início e progressão normal |
| Hardcore | Mais dano, fome, sede e escassez. Morrer encerra a campanha. Depois de iniciado, exige reset para sair |
| 28 Days | Infectados novos são corredores |
| The Walking Dead | Infectados novos lentos |
| Last Stand | Defenda o abrigo em ondas crescentes. Registre um abrigo e fique na área segura |
| Extraction | Passe por três pontos de rádio. Chegar ao último encerra a campanha |
| Sandbox | Ajuste recursos, população, necessidades, velocidade do calendário e cercos automáticos |
| Patient Zero | Trânsito nos três primeiros dias e crescimento do limite de infectados até o oitavo dia |
| Nomad | Construção nos postos avançados e consumo menor perto do abrigo móvel |
| Blackout | Apagão mantido durante o modo |
| Alone | Suspende recrutamento, turnos, presença de moradores, pactos e patrulhas amigáveis. O histórico da comunidade permanece |
| Blood Moon | Horda ou cerco na noite de cada sétimo dia |
| No Hope | Escassez extrema e morte permanente. Depois de iniciado exige reset para sair |
| One Bite | Mordida inicia prazo fatal de 90 segundos. Curativos não cancelam a contagem |
| The Long Road | Atravesse os sete setores na ordem indicada para receber recursos |

Um dia de campanha dura 20 minutos de simulação no ritmo padrão. Trocar de modo mantém dias, comunidade e recursos, mas pode cancelar o evento ou rota em curso. **Recomeçar** no F4 requer duas confirmações, desliga o mod e apaga o progresso do mod. Faça uma cópia primeiro.

## Persistência e reversão

O VISE salva em `scripts/.data/leonida_outbreak.json`. O arquivo é compartilhado pelas partidas que usam essa instalação. A migração lê os esquemas 1 e 2. A primeira gravação bem-sucedida ativa o esquema 3. As páginas alteradas do banco inativo são gravadas antes da troca de índice. O mod salva periodicamente, após ações e ao desligar. A gravação é adiada enquanto um item está sendo movido. O diagnóstico registra ticks no arquivo `vise.log` do Vodka.

O instalador copia a versão anterior, o INI e o JSON existente para `outbreak-backup/before-2.0.0-rc.2-<hash>` quando substitui um script diferente. Para reverter, feche o jogo, preserve o JSON atual em outro local e restaure o script e o INI desse backup. Restaure também o JSON anterior se houver. O pacote acrescenta nove falas sintéticas e o dicionário de animações `mods/stream/addon/lo_outbreak.zcd`. Remova apenas esse dicionário ao desinstalar os clipes. Para desativar permanentemente, mova o script e a pasta de recursos do Outbreak para fora de scripts. O VISE permanece instalado.

## Montagem reproduzível

Use Python 3.10+ e o [VISE Runner Bundle 0.9.1](https://github.com/letilav0/VISE/releases/tag/v0.9.1). O pacote de Windows usado tem SHA-256 `22237d6acde43eb4e04fc2fcad8d23ce2191569620d764fead37f52ffe84a0b9`. Instale o VISE conforme [o guia do projeto](https://github.com/letilav0/VISE/blob/v0.9.1/docs/getting-started.md) na pasta que contém vodka.exe. Não misture outro carregador ou uma segunda cópia do mod.

Com o jogo fechado, na raiz deste repositório, execute em PowerShell.

```powershell
python build.py --install "$HOME\Downloads\vodka-win64"
```

Sem `--install`, a montagem fica em `build/scripts` e `build/mods`. Para carregar os clipes, mantenha `plugins/vise-vfs.asi` do VISE instalado. Para usar arquivos locais, passe `--source CAMINHO_DO_LUAU --archive CAMINHO_DO_ZIP`. O montador verifica os hashes do script e do ZIP do autor. Lê os bytes do atlas e dos 29 WAV listados em media.json sem executar o instalador. Combina os fragmentos em src dentro do mesmo escopo Luau da base. O script gerado e os recursos são locais. Não envie a pasta build ao GitHub. O repositório inclui o código de adaptação, as novas animações e falas, os testes e as instruções. Respeite os direitos do autor ao distribuir derivados.

## Validação offline

Após montar, rode com a CLI [Luau](https://github.com/luau-lang/luau/releases) e o checkout do VISE 0.9.1.

```powershell
luau-compile --null build/scripts/leonida_outbreak.luau
python test.py luau
python -m unittest discover tests
python ../VISE/scripts/validate-luau-scripts.py --strict --check --max-source-bytes 524288 build/scripts
python ../VISE/scripts/vise-manage.py doctor --target "$HOME\Downloads\vodka-win64"
```

Os testes exercitam o script combinado com entidades simuladas. Em Linux com g++ e C++20, `python3 test.py luau ../VISE` também compila o componente de armazenamento do VISE e testa a leitura e a recuperação em disco. O diagnóstico pode sinalizar vise.ini modificado porque o montador aumenta dois limites. O arquivo original fica em `outbreak-backup/vise.ini`.

Para criar o instalador de distribuição, rode `python tools/release.py`. Após os testes, gere o pacote privado com `python tools/pacote.py`. Mantenha o ZIP e os arquivos gerados fora do GitHub. O guia incluído explica os comandos de backup e a instalação local.

Para criar novas chamadas e cenários sem editar Luau, consulte [Extensões de rádio](content/README.md).

## Recursos da campanha

Os clipes de rastejamento e alimentação foram criados para o projeto. O comando `python tools/animacoes.py ../VISE` gera e inspeciona o dicionário ZCD com as ferramentas do VISE 0.9.1. As nove transmissões usam voz sintética em português do Brasil, com [Piper pt_BR-faber-medium](https://huggingface.co/rhasspy/piper-voices/tree/main/pt/pt_BR/faber/medium). Para refazer a locução, use Piper com o módulo `piper_tts`, FFmpeg e `python tools/vozes.py caminho/voz.onnx` com o arquivo `voz.onnx.json` ao lado do modelo. Os recursos finais já acompanham o código-fonte. A instalação dispensa essas ferramentas.
