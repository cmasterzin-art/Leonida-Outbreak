# Guia de teste • 2.0.0-rc.2

Use o modo história offline em um save descartável, fora de missões. A montagem usa a base [Leonida Zombie 1.1.0 de RavnVarg](https://github.com/MrInvidioso/Leonida-Zombie/tree/8332120a95ce2c3db37c70cb5584acac9b412f71). O ambiente de destino é Windows x64, GTA VI 1.0.2.1, Vodka e [VISE 0.9.1](https://github.com/letilav0/VISE/releases/tag/v0.9.1). Feche o jogo antes de instalar. O instalador requer Python 3.10+.

## Proteja o progresso

O JSON do mod vale para a instalação inteira. Faça uma cópia antes de atualizar. Se já existe uma partida, use a ferramenta externa na raiz do projeto ou do pacote extraído. Os comandos abaixo exemplificam o slot 1. Os demais são 2 e 3.

```powershell
$destino = "$HOME\Downloads\vodka-win64"
python tools/campanhas.py $destino salvar 1
python tools/campanhas.py $destino listar
```

O comando de restauração é `python tools/campanhas.py $destino restaurar 1`. Ele preserva o arquivo substituído com extensão .bak e carimbo de tempo. O gerenciador só manipula o JSON do mod. Os três slots são cópias manuais e não recebem o progresso seguinte até o próximo comando salvar.

No checkout use `python build.py --install $destino`. Nos pacotes extraídos da release ou de uso privado, use `python instalar.py $destino`. O instalador da release baixa e verifica a base e a mídia. O pacote privado já contém a montagem e pode ser usado offline. Não mantenha outra cópia do mod ou da base ativa.

A primeira gravação converte os esquemas 1 e 2 para 3. Para reverter, restaure o script, o INI e o JSON anteriores como conjunto com o jogo fechado. Versões anteriores podem sobrescrever um JSON do esquema 3. Confira o backup em `outbreak-backup` antes de abrir o jogo antigo. A restauração não recupera pedestres removidos nem desfaz gravações no save de história.

## Primeiros dez minutos

1. Abra F4 → Extensions & Custom Menus → Leonida Outbreak. Escolha Survival. Ative e feche F4. Alt+K abre a central. Use setas, Enter e Backspace. No controle, experimente LB + direcional para cima, direcional, A e B. O mundo continua correndo.
2. Com Alt+R, escolha um dos cinco canais e aceite um chamado. Vá ao marcador. Quando o indicador apontar Alt+R, abra Rádio para consultar a defesa, entregar recursos ou recolher e retornar. A opção Abandonar custa 5 de reputação. Extraction e ocorrências simultâneas ocupam o canal.
3. Em Arquivo do cais, selecione Investigar para começar a história. Cumprir a mesma missão avulsa não avança o arquivo. Escolha a resposta após cada capítulo. O relatório registra as decisões. O epílogo mantém o jogo livre.
4. Alt+M abre o mapa. Use Enter em Mochila para alternar entre até seis perdas e marque o corpo selecionado. Com o portador eliminado, vá a pé até 6 m do ponto e escolha Recuperar mochila. O Atlas, página 14, permite ligar o diretor adaptativo, mudar a semente da produção regional e conferir estoques, risco, mortes e travessia. A semente não controla o motor inteiro.
5. Em Diplomacia, ligue patrulhas para testar o visitante local e expedições com deslocamento local. Com um aliado e reputação 60, doe cinco provisões para obter defesa por três dias. Na Comunidade, selecione Grupo para deixar o morador trabalhar conforme seu ofício.
6. Em Construção, funde até três postos fora do abrigo por seis sucatas cada. O raio de construção é de 35 m por posto. O limite de 20 peças vale para todo o mapa. Teste a amostra 3D longe de pessoas. Confirme perto da peça ou cancele antes de sair. Ajustar por vizinho usa as medidas e a orientação da peça próxima.
7. Alt+V abre Veículos. O primeiro uso do motor registra um ID até o limite de 48. Carga é individual. O depósito do carro pessoal da base continua separado. Após reiniciar, selecione Registro e use Vincular antes de entrar em um carro livre do mesmo modelo. Isso também recupera o registro antigo compartilhado. Confira o ID antes de confirmar.
8. A entrega experimental requer um favorito terrestre sem vínculo, a pé até 12 m da garagem. Deixe 7 m livres à frente. A fila do VISE pode recusar a solicitação. O bloqueio de repetição após aceite dura dez minutos de simulação. Pode haver duplicação física se o veículo original estiver fora da área carregada. Não use perto de paredes, pessoas ou tráfego.
9. Os cenários físicos em Rádio, patrulhas em Diplomacia, falsa morte em Sandbox e diretor no Atlas começam desligados. Ative um por vez. A falsa morte usa a rotina de reanimação da base, requer que ela esteja ligada e que a leitura do dano descarte um tiro na cabeça.
10. Para sair, guarde o item em trânsito, feche a mochila, salve em Campanha e desligue pelo F4. Em falha de gravação, preserve JSON e vise.log antes de prosseguir.

## Como usar os sistemas da 2.0

**Enciclopédia.** Na Central, volte uma página a partir de Campanha. Selecione Assunto para avançar ou a segunda linha para voltar. A página Progresso acompanha o estado atual. Em Rádio, um sinal inacessível aceita uma troca de destino antes da chegada. O cronômetro continua correndo.

**Arquivo do cais.** Investigar inicia cada capítulo. Depois de concluir o objetivo pelo rádio, volte ao Arquivo para decidir. Três ou mais decisões públicas permitem divulgar o tratamento com uma enfermaria. Com menos de três, você pode desligar a torre. As outras opções exigem um abrigo com dois moradores ou quatro peças. A locução é sintética. Use o Arquivo para desligá-la, repetir capítulos ou desativar os clipes. As legendas continuam disponíveis. As animações dependem de `plugins/vise-vfs.asi` e `mods/stream/addon/lo_outbreak.zcd`.

**Conflito territorial.** Ative patrulhas em Diplomacia. A linha Guarnição marca o posto. Para pedir uma ofensiva, selecione um setor com controlador hostil e tenha um aliado diferente com quatro unidades de estoque. Cada lado pode manter até quatro combatentes visíveis, conforme o perfil. A batalha dura até cinco minutos e o resgate fica disponível por até dez minutos. Aproxime-se do prisioneiro e escolha Libertar. Com guardas vivos, o resgate custa três provisões.

**Energia.** O abrigo e os três postos têm reservas distintas. Painéis produzem durante o dia. O gerador abastece a rede em que foi instalado. Purificadores e cercas debitam da rede local. Os materiais, a água e as provisões da comunidade são compartilhados. A reserva de comida depositada em cada posto permanece local.

**Comboio.** Registre um veículo terrestre livre e marque Favorito. A até 40 m, escolha Designar motorista. Repita com um segundo veículo e lidere com outro carro. A escolta para quando você desembarca e termina além de 160 m. Dispense antes de assumir a direção. Para visualizar a blindagem, use Blindar e ative Grades nos blindados enquanto estiver parado. Até três veículos próximos podem receber grades.

**Base marítima.** Use um barco a até cinco metros. A instalação custa seis sucatas e três peças e inclui cozinha e carga ampliada. Pare na água e ancore. O dessalinizador consome três pontos de bateria a cada 90 s até guardar oito porções. Para pescar ou recolher a água, permaneça a menos de sete metros. A base persiste no registro do barco. A âncora, os motoristas e as grades físicas são recriados por sessão.

**Diagnóstico.** O VISE fornece tempo de script e memória a cada amostra de 30 s, quando disponíveis. Média acima de 2 ms ou uso acima de 12 MiB limita novas conversões a seis infectados e a guarnição visível a um combatente por lado. A redução termina com média abaixo de 1,3 ms e uso abaixo de 10 MiB. Esses limiares iniciais precisam de medição no jogo. Os perfis limitam a população a 6, 12, 20 ou 30. O teto efetivo também depende do modo, das configurações do mod e do diretor.
