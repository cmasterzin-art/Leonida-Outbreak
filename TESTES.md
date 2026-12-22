# Validação manual • 2.0.0-rc.2

Use uma cópia do save de história e preserve o JSON do mod antes de alternar campanhas. Mantenha o jogo offline. Para reproduzir uma falha, registre a versão, modo, dia, local, quantidade de infectados, última ação e trecho correspondente de vise.log.

## Primeira sessão

- [ ] Carregue em uma rua com o mod desligado. Aguarde 30 s. F4 deve mostrar um único Leonida Outbreak. Escolha Outbreak antes de ativar.
- [ ] Confira se há trânsito no primeiro dia. Ative, feche o F4 e abra Alt + K. Verifique se a central permite navegar nas 15 páginas e fechar com Backspace.
- [ ] Em Diagnóstico, ative as ferramentas, solicite uma variante e confira o log. O pedido altera a próxima conversão ou criação disponível, sujeito ao limite. Compare 30 s com o mod ativo e inativo na mesma rua. Ticks por segundo não medem o FPS da GPU.
- [ ] Teste a perseguição ao dobrar uma esquina, a reação a disparos e faróis, o sangramento e o uso de uma bandagem. Tente fabricar e guardar itens.
- [ ] Registre o abrigo em um interior. Recrute com um lanche, teste escolta, defesa e uma expedição de 90 s. Verifique se aliados não são convertidos por engano.
- [ ] Posicione uma barricada. Verifique chão, orientação, colisão e custo. Saia a mais de 95 m e retorne. Confira se não há duplicação. Se houver falha visual, aguarde o fim da criação antes de desmontar.
- [ ] Ative um cerco e confira o efeito de dano, reparo e melhoria. Ligue gerador ou painel e observe a iluminação da base.
- [ ] Teste saque, coleta de gasolina, blindagem e reparo com um veículo descartável. Repita com um barco para verificar carga e descanso móvel.
- [ ] Saqueie uma loja e marque o endereço. Feche a mochila, salve na central, desligue e reinicie. Confira recursos, ferimentos, comunidade, estruturas e os itens restantes da loja.
- [ ] Desligue e confira trânsito, clima, polícia, HUD e limpeza de objetos. Se houver instabilidade, reduza o limite para seis.

## Regressões da RC1

- [ ] Em uma cópia de campanha da RC1, reabra o inventário e confira o abrigo, os veículos e o capítulo em curso. Salve e reabra mais uma vez.
- [ ] Abra a mochila pelo F4. Alterne entre mochila e central com teclado e controle. Verifique se apenas um painel recebe cada comando.
- [ ] Funde um posto antes de registrar o primeiro abrigo. Teste o consumo de cada rede e confira se o abrigo pode ser registrado.
- [ ] Em Alone, confira se os moradores ficam suspensos e os pactos bloqueados. Volte a Survival e verifique o histórico.
- [ ] Morra em dois locais e selecione a primeira mochila no Mapa. Recupere o conteúdo e confira a segunda após salvar.
- [ ] Em uma cópia descartável de Hardcore, desligue após a morte e antes de renascer. Confirme que a campanha permanece encerrada ao reabrir e que só a segunda confirmação de Recomeçar a apaga.
- [ ] Tente vincular um carro ocupado e depois um com entrega pendente. Confira que o registro e o combustível do veículo original continuam intactos.

## Em campanhas de teste separadas

- [ ] Avance os dias em Diagnóstico e confira cada transição. O avanço muda o calendário e os prazos, sem executar retroativamente todos os eventos dos dias pulados.
- [ ] Em Diplomacia, marque um setor, visite ou use o centro de comando. Faça doações, obtenha aliança e peça ajuda. Confira preços e estoque.
- [ ] Em Eventos, teste cada ocorrência separadamente. Hospital exige três eliminações na área. Em ataque ao abrigo espere o fim do cerco. No mapa, amarelo marca o objetivo, verde o jogador e vermelho as hordas.
- [ ] Teste morte com sucessor, recuperação de mochila, três pontos de Extraction e o encerramento permanente de Hardcore. O reset pelo F4 apaga o progresso.
- [ ] Em sessão longa, confira o crescimento do JSON, o desempenho e o log. Procure falhas de carregamento, de gravação ou mensagens de Outbreak pausado.

## Novidades da candidata 2.0

- [ ] Em Arquivo do cais, confira animações e locução. Force Crawler em Diagnóstico. Confira o movimento no chão plano, em escadas e após uma lesão. Observe um infectado distraído perto de um cadáver. Desligue os clipes e compare.
- [ ] Ative cenários em Rádio. Teste Comboio perdido em uma área livre e depois em área ocupada. Verifique que um veículo anterior não sofre dano. Teste a troca de destino antes de alcançar o sinal.
- [ ] Em Diplomacia, ative patrulhas. Visite uma guarnição, solicite uma ofensiva e salve no meio da batalha. Reabra, confira as baixas e liberte o prisioneiro a até cinco metros antes de dez minutos.
- [ ] Construa em dois postos e ligue apenas um deles. Confira as reservas e o purificador à noite. Abra, feche e remova um portão com um pedestre em movimento.
- [ ] Registre dois carros livres como favoritos. Designe os motoristas, lidere com um terceiro veículo, pare e dispense. Verifique combustível, freio, colisões e limpeza. Ligue as grades em um blindado parado e teste a remoção.
- [ ] Instale a base em barco parado na água, ancore, aguarde 90 segundos, recolha água, pesque e solte a âncora. Confira a bateria e o inventário após reiniciar.
- [ ] Nos capítulos, verifique o elenco e o cenário de cada local. Confira fala, legenda e repetição da gravação. Em cada final ouça a última transmissão. Com locução desligada, confira a legenda.
- [ ] Abra Enciclopédia pela esquerda a partir de Campanha. Percorra os 13 assuntos e confira a evolução da história, dos grupos e dos registros.
- [ ] Em Diagnóstico, confira os dados de CPU e memória após 30 s. Observe se a economia reduz o teto durante sobrecarga. Monitore travamentos ao salvar e ao visitar áreas densas.

## Matriz adicional para Windows e VISE

Execute em campanha separada. Registre versão do host, local, modo, duração, tamanho do JSON e linhas relevantes de vise.log. Registre FPS pelo jogo ou por medição externa. Os tempos do VISE pertencem aos scripts.

- [ ] Instalar sobre cópia da 1.0. Conferir backup, materiais, moradores, carga, nomes e mapas. Reiniciar e restaurar um slot. Verificar retorno à 1.0 com JSON antigo.
- [ ] Fazer três ciclos de ativação. Trocar personagem com mod desligado. Verificar que não sobraram blips, objetos, atores ou estado de iluminação do mod.
- [ ] Comparar Economico, Equilibrado, Alto e Extremo no mesmo percurso. Executar sessões de 30 e 120 minutos sem erros ou crescimento indefinido de entidades.
- [ ] Verificar dois veículos do mesmo modelo, porta-malas, combustível, cadastro, reabertura e perda da entidade. Testar entrega em área vazia e ocupada. Conferir se o motor aceitou uma única entrega.
- [ ] Validar comportamento de infectado ferido na perna, ruído coletivo e falsa morte com e sem tiro na cabeça. Testar dispersão após curva.
- [ ] Ativar cenários em rádio. Reentrar na região, conferir que o saque só ocorre uma vez por fase. Confirmar terreno alcançável e ausência de objetos presos após sair.
- [ ] Percorrer as doze rotas e os cinco capítulos, salvar entre etapas, falhar, tentar de novo e conferir quatro finais em cópias distintas.
- [ ] Testar comércio com patrulha, pacto de defesa, resgate, morte de morador e retorno sem duplicação. Verificar cão e distância de rastreio.
- [ ] Construir nos três postos. Cancelar e confirmar amostras, testar alturas, portões, cerca energizada, perda de energia e desmontagem.
- [ ] Conferir as regras dos 16 modos no README e controle no menu, mochila e combate. Validar 7 paradas de The Long Road em diferentes origens.
Em caso de falha de gravação, preserve o JSON, o backup e o vise.log. A falha de escrita já foi injetada na suíte offline. Veja [os resultados](PROGRESS.md).
