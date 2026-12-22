# Guia de teste • 2.0.0-dev.1

Use o modo história offline em um save descartável, fora de missões. A montagem usa a base [Leonida Zombie 1.1.0 de RavnVarg](https://github.com/MrInvidioso/Leonida-Zombie/tree/8332120a95ce2c3db37c70cb5584acac9b412f71). O ambiente de destino é Windows x64, GTA VI 1.0.2.1, Vodka e [VISE 0.9.1](https://github.com/letilav0/VISE/releases/tag/v0.9.1). Feche o jogo antes de instalar. O instalador requer Python 3.10+.

## Proteja o progresso

O JSON do mod vale para a instalação inteira. Faça uma cópia antes de atualizar. Se já existe uma partida, use a ferramenta externa na raiz do projeto ou do pacote extraído. Os comandos abaixo exemplificam o slot 1. Os demais são 2 e 3.

```powershell
$destino = "$HOME\Downloads\vodka-win64"
python tools/campanhas.py $destino salvar 1
python tools/campanhas.py $destino listar
```

O comando de restauração é `python tools/campanhas.py $destino restaurar 1`. Ele preserva o arquivo substituído com extensão .bak e carimbo de tempo. O gerenciador só manipula o JSON do mod. Os três slots são cópias manuais e não recebem o progresso seguinte até o próximo comando salvar.

No checkout use `python build.py --install $destino`. No pacote privado já montado use `python instalar.py $destino`. Não mantenha outra cópia do mod ou da base ativa.

A primeira gravação converte o esquema 1 para 2. Para reverter, restaure o script, o INI e o JSON anteriores como conjunto com o jogo fechado. A 1.0 pode sobrescrever um JSON de esquema 2. Confira o backup em `outbreak-backup` antes de abrir o jogo antigo. A restauração não recupera pedestres removidos nem desfaz gravações no save de história.

## Primeiros dez minutos

1. Abra F4 → Extensions & Custom Menus → Leonida Outbreak. Escolha Survival. Ative e feche F4. Alt+K abre a central. Use setas, Enter e Backspace. No controle, experimente LB + direcional para cima, direcional, A e B. O mundo continua correndo.
2. Com Alt+R, escolha um dos cinco canais e aceite um chamado. Vá ao marcador. Quando o indicador apontar Alt+R, abra Rádio para consultar a defesa, entregar recursos ou recolher e retornar. A opção Abandonar custa 5 de reputação. Extraction e ocorrências simultâneas ocupam o canal.
3. Em Arquivo do cais, selecione Investigar para começar a história. Cumprir a mesma missão avulsa não avança o arquivo. Escolha a resposta após cada capítulo. O relatório registra as decisões. O epílogo mantém o jogo livre.
4. Alt+M abre o mapa. O Atlas, última página, permite ligar o diretor adaptativo, mudar a semente da produção regional e conferir estoques, risco, mortes e travessia. A semente não controla o motor inteiro.
5. Em Diplomacia, ligue patrulhas para testar o visitante local e expedições representadas no destino. Com um aliado e reputação 60, doe cinco provisões para obter defesa por três dias. Na Comunidade, selecione Grupo para deixar o morador trabalhar conforme seu ofício.
6. Em Construção, funde até três postos fora do abrigo por seis sucatas cada. O raio de construção é de 35 m por posto. O limite de 20 peças vale para todo o mapa. Teste a amostra 3D longe de pessoas. Confirme perto da peça ou cancele antes de sair. Ajustar por vizinho usa distância fixa de 2,5 m.
7. Alt+V abre Veículos. O primeiro uso do motor registra um ID até o limite de 48. Carga é individual. O depósito do carro pessoal da base continua separado. Após reiniciar, selecione Registro e use Vincular antes de entrar em um carro livre do mesmo modelo. Isso também recupera o registro antigo compartilhado. Confira o ID antes de confirmar.
8. A entrega experimental requer um favorito terrestre sem vínculo, a pé até 12 m da garagem. Deixe 7 m livres à frente. A fila do VISE pode recusar a solicitação. O bloqueio de repetição após aceite dura dez minutos de simulação. Pode haver duplicação física se o veículo original estiver fora da área carregada. Não use perto de paredes, pessoas ou tráfego.
9. Os cenários físicos em Rádio, patrulhas em Diplomacia, falsa morte em Sandbox e diretor no Atlas começam desligados. Ative um por vez. A falsa morte usa a rotina de reanimação da base, requer que ela esteja ligada e que a leitura do dano descarte um tiro na cabeça.
10. Para sair, guarde o item em trânsito, feche a mochila, salve em Campanha e desligue pelo F4. Em falha de gravação, preserve JSON e vise.log antes de prosseguir.
