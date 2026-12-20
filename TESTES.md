# Validação manual • 1.0.0

Use uma cópia do save de história e preserve o JSON do mod antes de alternar campanhas. Mantenha o jogo offline. Para reproduzir uma falha, registre a versão, modo, dia, local, quantidade de infectados, última ação e trecho correspondente de vise.log.

## Primeira sessão

- [ ] Carregue em uma rua com o mod desligado. Aguarde 30 s. F4 deve mostrar um único Leonida Outbreak. Escolha Outbreak antes de ativar.
- [ ] Confira se há trânsito no primeiro dia. Ative, feche o F4 e abra Alt + K. Verifique se a central permite navegar nas 11 páginas e fechar com Backspace.
- [ ] Em Diagnóstico, ative as ferramentas, solicite uma variante e confira o log. O pedido altera a próxima conversão ou criação disponível, sujeito ao limite. Compare 30 s com o mod ativo e inativo na mesma rua. Ticks por segundo não medem o FPS da GPU.
- [ ] Teste a perseguição ao dobrar uma esquina, a reação a disparos e faróis, o sangramento e o uso de uma bandagem. Tente fabricar e guardar itens.
- [ ] Registre o abrigo em um interior. Recrute com um lanche, teste escolta, defesa e uma expedição de 90 s. Verifique se aliados não são convertidos por engano.
- [ ] Posicione uma barricada. Verifique chão, orientação, colisão e custo. Saia a mais de 95 m e retorne. Confira se não há duplicação. Se houver falha visual, aguarde o fim da criação antes de desmontar.
- [ ] Ative um cerco e confira o efeito de dano, reparo e melhoria. Ligue gerador ou painel e observe a iluminação da base.
- [ ] Teste saque, coleta de gasolina, blindagem e reparo com um veículo descartável. Repita com um barco para verificar carga e descanso móvel.
- [ ] Saqueie uma loja e marque o endereço. Feche a mochila, salve na central, desligue e reinicie. Confira recursos, ferimentos, comunidade, estruturas e os itens restantes da loja.
- [ ] Desligue e confira trânsito, clima, polícia, HUD e limpeza de objetos. Se houver instabilidade, reduza o limite para seis.

## Em campanhas de teste separadas

- [ ] Avance os dias em Diagnóstico e confira cada transição. O avanço muda o calendário e os prazos, sem executar retroativamente todos os eventos dos dias pulados.
- [ ] Em Diplomacia, marque um setor, visite ou use o centro de comando. Faça doações, obtenha aliança e peça ajuda. Confira preços e estoque.
- [ ] Em Eventos, teste cada ocorrência separadamente. Hospital exige três eliminações na área. Em ataque ao abrigo espere o fim do cerco. No mapa, amarelo marca o objetivo, verde o jogador e vermelho as hordas.
- [ ] Teste morte com sucessor, recuperação de mochila, três pontos de Extraction e o encerramento permanente de Hardcore. O reset pelo F4 apaga o progresso.
- [ ] Em sessão longa, confira o crescimento do JSON, o desempenho e o log. Procure falhas de carregamento, de gravação ou mensagens de Outbreak pausado.

## O que já foi exercitado fora do jogo

Compilação do script montado, validação estrita contra o perfil 1.0.2.1 do VISE, testes com entidades simuladas, controles, navegação em 11 telas, 18 plantas, 8 modos, 7 fases, 13 disparos de eventos, cenários de cerco, inventários de 500 locais e 35 veículos em memória, migração, callbacks, sucessão e extração. Os testes usam funções substitutas para o motor gráfico, a persistência e as chamadas nativas. Não comprovam o comportamento do port.
