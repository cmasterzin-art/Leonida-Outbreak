# Validação manual • 2.0.0-dev.1

Use uma cópia do save de história e preserve o JSON do mod antes de alternar campanhas. Mantenha o jogo offline. Para reproduzir uma falha, registre a versão, modo, dia, local, quantidade de infectados, última ação e trecho correspondente de vise.log.

## Primeira sessão

- [ ] Carregue em uma rua com o mod desligado. Aguarde 30 s. F4 deve mostrar um único Leonida Outbreak. Escolha Outbreak antes de ativar.
- [ ] Confira se há trânsito no primeiro dia. Ative, feche o F4 e abra Alt + K. Verifique se a central permite navegar nas 14 páginas e fechar com Backspace.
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

Compilação do script montado, validação estrita contra o perfil 1.0.2.1 do VISE, testes com entidades simuladas, controles, navegação em 14 telas, 23 plantas, 16 modos, 7 fases, 13 disparos de eventos, cenários de cerco, inventários de 500 locais e 35 veículos em memória, migração, callbacks, sucessão e extração. Os testes usam funções substitutas para o motor gráfico, a persistência e as chamadas nativas. Não comprovam o comportamento do port.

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
- [ ] Provocar falha de gravação apenas em cópia descartável. Verificar aviso, banco anterior e restauração após fechar o jogo.
