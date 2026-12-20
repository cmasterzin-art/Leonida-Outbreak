# Roteiro da alpha 0.1.0

Registre o local, personagem, versão do Vodka, ação anterior e trechos de vise.log com `leonida_outbreak`. Preserve os saves originais. O mod altera entidades, clima, tráfego e comportamento de sistemas de história durante a partida. Desligar tenta reverter o estado, mas pedestres removidos e alterações já gravadas pelo jogo podem persistir.

| Teste | Resultado a conferir |
| --- | --- |
| Iniciar, esperar 30 s desligado, ativar por 30 s na mesma rua | Uma entrada de menu, HUD sem sobreposição e duas amostras no log. Os ticks por segundo medem o script. Para FPS, use o contador do jogo ou do port |
| Correr, buzinar, disparar e entrar em um carro | Alerta, perseguição e dano a pé. Observe o custo de CPU nas hordas |
| Receber um golpe de perto | Verificar sangramento e chance de infecção. Dano recebido com um infectado próximo pode ser atribuído a mordida por engano |
| Tratar, saquear, fabricar, guardar no abrigo, sair e entrar | Inventário, barras e armário preservados. A morte perde a mochila conforme as regras da base |
| Recrutar, alternar seguir e defender, armar e silenciar | Aliados não viram infectados. Conferir alvo, armas, transição entre interiores e exteriores e despawn a distância |
| Construir cada peça, sair a mais de 95 m e voltar | Conferir chão, orientação, colisão, duplicação, remoção e consumo de sucata |
| Ativar um cerco e uma incursão separadamente | Conferir dano nas defesas, armadilhas, perdas de moral e recompensa por saqueadores |
| Desligar, salvar o progresso do mod, reiniciar e reativar | Confirmar HUD, recursos, posição das estruturas e moradores. Verificar retorno do tráfego, polícia e clima ao desligar |

## Limites conhecidos

- A base anuncia VISE 0.5.2. Esta integração usa 0.9.1. O compilador e o catálogo de natives verificam nomes e parte das assinaturas. Comportamento ao vivo e compatibilidade com a instalação específica do Vodka ainda precisam de teste.
- O infectado lento usa velocidade reduzida. A animação de rastejar com lesão nas pernas não foi implementada. O dormente espera em pé. O blindado da base faz o papel de bruto.
- Os cinco grupos virtuais disparam eventos na aproximação. Não existe uma população individual persistente para o mapa inteiro. A distância audível só afeta as entidades carregadas e o nível de alerta. Não há detector separado para vidro quebrado.
- A vigia usa um contêiner, a bancada usa um palete e a armadilha usa uma caixa. A abertura do portão alterna colisão. O gerador encerra o apagão global enquanto abastecido e perto da base. O baú compartilha o armário. Não há reconstrução da malha de navegação.
- A fila de criação de objetos do VISE é assíncrona. Uma peça pode não aparecer ou demorar. O jogo pode deixar objetos se o modo for desligado durante uma criação. Aguarde a conclusão antes de desativar. Se a montagem visual falhar, desmonte para recuperar o custo.
- Saqueadores são NPCs temporários. A caravana aliada é um evento de provisões. O comando de armar consome uma caixa por ordem coletiva. Não há transferência individual de armas. O peso é estimado por espaço na mochila. A deterioração afeta lanches. A pesca é uma tentativa cronometrada.
- Ajuste o limite para seis se houver travamentos. Em caso de falha no carregamento confira o perfil 1.0.2.1, vise-luau.asi, vise-menu.asi, o tamanho máximo do script e o primeiro erro no log.
