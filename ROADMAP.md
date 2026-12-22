# Leonida Outbreak • plano de produção

Acompanhe o [estado e os impedimentos](PROGRESS.md), a [auditoria da base](docs/AUDITORIA.md) e o [roteiro manual](TESTES.md). Os números abaixo organizam o trabalho no branch. Não representam releases publicadas.

| Marco | Entrega planejada | Critério de saída |
|---|---|---|
| 1.1 Alpha 1 | Auditoria, persistência, perfis, diagnóstico, registro por veículo | Migrar e reabrir 1.0 com inventários reais, desligar sem duplicações e comparar os perfis |
| 1.1 Alpha 2 | Mobilidade, reação coletiva e evolução de grupos | Testar dano por osso, perseguição, alimentação, animações e reanimação |
| 1.1 Alpha 3 | Descobertas ambientais | Verificar terreno, colisão e limpeza por setor |
| 1.1 Betas e RC | Rádio, resgates, controle, HUD | Completar rotas no jogo e validar conflito com missões e atalhos |
| 1.2 We Are Not Alone | Rotinas, facções, patrulhas e diplomacia | Acompanhar expedição e validar aliança, hostilidade e morte |
| 1.3 Home Sweet Home | Encaixe, amostra física, postos e serviços | Validar posicionamento, cerco e persistência em três postos |
| 1.4 On The Road | Oficina, garagem e sobrevivência móvel | Recuperar veículos sem duplicação e testar embarcações |
| 1.5 The Last Hope | Investigação do cais | Percorrer as decisões e testar os quatro epílogos |
| 2.0 A New World | Atlas, economia, migração, legado e modos | Validar a enciclopédia, a dificuldade e o desempenho em sessões prolongadas |

## Referência histórica

As limitações a seguir descrevem a 1.0. Consulte [PROGRESS.md](PROGRESS.md) para o comportamento da candidata 2.0.0-rc.2.

## Escopo da versão 1.0.0

A numeração abaixo organiza o trabalho da alpha até esta compilação. Os marcos intermediários foram integrados juntos. Os testes executados foram offline.

| Etapa | Disponível para testar | Limites |
| --- | --- | --- |
| 0.2 | Tradução PT-BR das 340 entradas do dicionário, diagnóstico, inspeção de NPCs, registro e kit de testes | Termos do VISE, nomes próprios, algumas mensagens avulsas e logs permanecem nos idiomas originais. A interface usa grafia sem acentos por compatibilidade |
| 0.3 | Visão, memória, investigação da última posição, ruído, luz, sangue, atração por cadáveres, ataques a estruturas e veículos, infecção regional, fratura, sangramento, febre, tratamento e teste de moradores | Quando o osso atingido não é identificado, a região é estimada. Ferimento de outra origem pode ser atribuído a um infectado próximo. Não há tremor de câmera ou infecção secundária específica por órgão |
| 0.4 | 18 projetos com prévia em linhas, rotação a cada 15°, ajuste de altura, grade, reparo, três níveis, destruição, energia solar e iluminação local. Até 20 peças | Prévia genérica. Alguns modelos são substitutos. Abertura do portão alterna colisão. Sem recálculo da malha de navegação, encaixe preciso por arestas ou destruição das portas originais dos prédios |
| 0.5 | Seis ofícios, até seis moradores, perfis, idades, relações, moral, luto, confiança, furtos, deserções, eleições, pedidos, transformação, treinamento e 12 ordens. Mochilas de até seis mortes | Expedições e relações são simuladas. A sucessão transfere o nome, o papel e bônus após o respawn. O modelo controlado pelo jogo não troca. Um infectado próximo representa o portador dos pertences. Sem portador, procure a mochila no ponto de morte no dia seguinte |
| 0.6 | Sete facções, setores, reputação, estoque, alianças, ajuda, trocas, conflitos, extorsão e duplas de saqueadores | Territórios radiais em torno da origem da campanha. Disputas diárias a partir do dia 16 alteram o controle no mapa. As facções não mantêm exércitos permanentes nas ruas |
| 0.7 | Carga por classe, bateria, motor, pneus, alarme, vazamento, coleta de combustível, reparos, sucata, blindagem e abrigo móvel. Locais saqueados persistem, alguns exigem ferramentas, preços variam por região | Veículos do mesmo modelo compartilham condição e carga. A simulação não recria veículos estacionados. Blindagem e abrigo móvel são funcionais, sem grades visuais. A deterioração afeta lanches e componentes. Não há desgaste individual de cada item. O loot usa os locais mapeados pela base e categorias inferidas pelo nome |
| 0.8 | Sete fases nos dias 1, 4, 8, 16, 31, 61 e 100. Cinco grupos virtuais. Oito condições ambientais e treze ocorrências | Calor, enchente, incêndio e contaminação aplicam efeitos de jogo. Não alteram a física da água nem propagam fogo real. As ocorrências usam alertas, pontos, encontros, prazos e recompensas. Não há avião caindo, helicóptero em voo, navio ou comboio renderizado para cada evento |
| 0.9 | Oito modos, HUD e central com Campanha, Saúde, Comunidade, Construção, Diplomacia, Veículos, Mapa, Diário, Eventos, Sandbox e Diagnóstico | Mapa esquemático relativo à posição atual. Mochila e fabricação usam as telas da base. A central usa teclado |
| 1.0 | Integração, migração da alpha, gravação em blocos, limite de infectados, frequência de percepção por distância, testes de regressão e montagem reproduzível | Falta validação no jogo, incluindo desempenho, navegação, colisões, animações, equilíbrio de recursos e estabilidade de sessões longas |

## Diferenças entre infectados

Stalker tenta se aproximar por trás. Bloater deixa uma zona contaminada por 45 segundos. Hunter persegue por mais tempo. Swimmer detecta o jogador nadando e depende da navegação aquática do jogo. Burner causa dano de proximidade sem chamas físicas. Husk recebe mais vida. Sleeper fica imóvel até ser perturbado. Alpha chama o grupo. A animação de fingir morte e o rastejamento por lesão ainda não estão disponíveis. As variantes reutilizam modelos e animações da base.

## Estruturas e serviços

Barricada, muro, cerca e portão absorvem pressão no cerco. Cama e barraca facilitam o descanso. Duas barracas ampliam a comunidade de quatro para seis vagas. Baú e bancada compartilham o armário. Gerador e painel solar alimentam luminárias locais. A vigia e os soldados diminuem a pressão dos ataques. A armadilha pode eliminar infectados durante o cerco. O coletor acumula água, a horta gera provisões, a oficina produz peças, a enfermaria trata infecção em repouso, o comando permite negociar à distância e a geladeira energizada protege lanches.

## Código e dados

A montagem verifica o arquivo original antes de aplicar as alterações por linha. Os fragmentos em src compartilham o escopo do script gerado. Não os copie separadamente para o Vodka. Para alterar a versão da base, revise build.py e integrate.py em conjunto. A persistência da campanha usa chaves alternadas para os inventários extensos. O limite global continua sendo 256 KiB. Uma mensagem de falha de gravação exige investigar o log antes de prosseguir.
