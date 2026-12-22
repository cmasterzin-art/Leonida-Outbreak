# Leonida Outbreak • 2.0.0-rc.2

**Candidata para teste no GTA VI.** Esta revisão reúne a evolução da referência `d3766f7`. O pacote local é privado. O aceite da versão estável depende da [matriz de campo](TESTES.md).

## Entregas e limites de operação

| Marco | Implementação na candidata | O que validar no jogo |
|---|---|---|
| A1.01 a A1.08 | Auditoria, perfis, CPU e memória por script, três slots externos, ID de veículo e esquema 3 com dois bancos para campanha, mochila, abrigo e demais dados de sobrevivência | Migração de um save real, reinício, custo de gravar e desativação |
| 1.1 | Fresh e Decayed, reação coletiva, lesão, reanimação, dois clipes próprios, 15 cenários, cinco deles com possibilidade de veículo avariado, 12 rotas e desvio de sinal | Postura, colisão, leitura do terreno, fila de criação, atalhos e controle |
| 1.2 | Turnos, viagens, socorro, rastreio com cão, tratados, comércio, grupos por território, baixas persistentes, ofensivas e prisioneiros | Percurso do morador, reconhecimento dos aliados, combates e resgates |
| 1.3 | 23 projetos, encaixe por medidas, teste de sobreposição, amostra, bloqueios dinâmicos de navegação, três postos com geração e consumo próprios | Dimensões, rotação, portões e desvio de pedestres após remontar |
| 1.4 | Registro e entrega, manutenção, cozinha, até dois motoristas, grades laterais opcionais e base marítima com âncora, pesca e dessalinização | Identidade dos veículos, comboio, fixação visual e física dos barcos |
| 1.5 | Cinco capítulos com escolhas, quatro finais, nove transmissões sintéticas em português com legendas, personagens e cinco cenários modulares | Volume, sincronização, presença dos personagens e continuidade após recarga |
| 2.0 | Sete setores, comércio, migração, risco, economia regional por semente, diretor adaptativo, legado, 16 modos, Atlas e enciclopédia com 13 assuntos | Dificuldade percebida, rotas de travessia e estabilidade por perfil |

As guarnições, viagens e disputas usam atores perto do jogador e simulação fora da área carregada. As construções, grades e ambientes dos capítulos usam objetos do catálogo do jogo. Os ambientes são montagens abertas temporárias, sem arquivos de interiores permanentes. As peças usam as dimensões informadas pelo motor, com medidas aproximadas enquanto o modelo carrega. Os bloqueios de navegação dependem das chamadas PATH do host.

A fila do VISE aceita ou recusa a criação de veículos sem devolver a identidade física. O mod observa o local e recusa candidatos ambíguos. Um carro avariado fica sob gestão do mundo. O vínculo após recarregar continua manual para proteger a carga de carros iguais. Distâncias, terreno e a disponibilidade dos modelos afetam o resultado.

## Revisão da RC1

A revisão cobriu os marcos da Alpha 1 à 2.0 registrados no [roadmap](ROADMAP.md). Os critérios de saída que dependem do GTA VI continuam abertos na [matriz manual](TESTES.md).

- A morte passa a ser registrada no primeiro ciclo em que é detectada. A campanha encerrada bloqueia a ativação antes de alterar o mundo. Recomeçar limpa o estado ativo após a segunda confirmação.
- O mapa permite escolher entre seis mochilas e preserva a associação com cada portador. A central e a mochila tratam os comandos separadamente.
- Alone suspende as atividades comunitárias e os pactos. Postos anteriores ao abrigo, energia, reservas, expedições e proteção por perímetro receberam correções.
- A garagem rejeita vínculos com veículos ocupados ou com entrega pendente. O combustível acompanha o registro e a âncora exige uma embarcação parada na água.
- O diretor diferencia as 99 sementes na primeira semana simulada. A recarga recupera marcadores e a validação da campanha detecta inventários e índices incompletos antes da ativação.
- O instalador verifica dependências, preserva as outras seções do INI e restaura os arquivos que substituiu se a cópia falhar. O instalador da release baixou e verificou as dependências e produziu os mesmos 41 arquivos da montagem local em Linux.
- Uma amostra de armazenamento produzida pela RC1 foi lida, salva e reaberta com a RC2. A análise estática do script de 491.227 bytes passou com `luau-analyze --solver=old` e a global do VISE declarada. O analisador padrão atingiu o limite de complexidade no script combinado.

## Evidências offline

- O script combinado compila com a CLI Luau e passa no validador estrito do VISE 0.9.1, perfil 1.0.2.1. O pacote instala 41 arquivos. Os dois clipes passam pela inspeção ZCD. Os nove WAV são PCM mono de 16 bits a 22.050 Hz.
- A suíte testa 15 páginas, 16 modos, sete etapas, oito condições ambientais, 13 ocorrências, 12 rotas e quatro finais. Inclui recarga durante missão, migração dos esquemas 1 e 2, índice incompleto, versão futura, falha na gravação da mochila e interrupção antes da troca de banco.
- O teste de capacidade preenche 767 locais com 24 itens por local e 48 veículos com 50 posições cada, além de seis moradores e 20 estruturas. O componente C++ ScriptStorage do VISE reabriu o JSON de aproximadamente 182 KB e rejeitou uma escrita acima de 256 KiB. O tamanho varia com o conteúdo.
- A simulação executa 216 mil quadros a 30 Hz sintéticos e três ciclos de desligamento. O teste regional percorre 99 sementes por 180 dias. Dos 693 setores ao final, 228 ficaram com risco de até 70 e 465 acima de 70. Esse cenário usa as mesmas condições iniciais e nenhuma intervenção do jogador.
- Sete testes Python cobrem instalação, recuperação e validação dos slots, integridade do pacote e extensões do catálogo. As chamadas de jogo são simuladas. Nenhuma medição de FPS ou sessão de GTA VI foi realizada aqui.
