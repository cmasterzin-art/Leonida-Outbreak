# A1.01 • referência d3766f7

Reproduzi a montagem da 1.0.0 com a base 8332120a e o pacote de mídia verificado pelo build. 31 arquivos, script de 421192 bytes, SHA-256 8a1fc6539bdc30fa37cfa07f863151c67626200c7f09e0f737a88f4f5de44c3c. luau-compile --null e os quatro grupos do test.py passaram no Linux. O mock simula entidades, não mede a GPU ou o orçamento de tempo do host.

## Fluxo e riscos por área

| Área | Conclusão e ação |
|---|---|
| build.py, integrate.py, pt.txt | A montagem por linha depende do hash fixo. Alterar a base exige revisar cada inserção e a tradução de 340 entradas. Bloquear excesso de fonte. |
| survival → storage | Crítico. Esquema desconhecido reinicia D e o próximo save pode sobrescrever a partida. Recusar a carga. Evitar páginas incompletas, resíduos e avanço da gravação da base se a campanha falhar. |
| campaign → transport | Alto. Modelo compartilhado no registro e no reconhecimento do carro pessoal da base. Handles binários não são identificadores persistentes. Usar vínculo explícito após recarga. |
| community → settlement | Alto. Entidades temporárias dependem de same e cleanup. Exercitar desaparecimento, dispensa e retorno em viagem. |
| construction → world | Médio. Props são temporários. Testar colisão e limpeza em reinícios. bands já simula cinco grupos. Escalonar percepção distante. |
| infection → events | Médio. A base já sorteia crawler lento e a campanha tem sleeper. Faltam reação a lesões e desfechos além da aproximação. |
| console → menu | Médio. Entrada pode salvar após ações de simples seleção. Limpar temporizadores e propostas ao reiniciar. Validar F4, Alt+K e troca de modo. |

O encerramento passa por stop e cleanup. Testar morte, respawn, troca de personagem, interiores e sessões longas no Windows antes de liberar. A IA e a física dependem de chamadas reais. Testar os oito modos com TESTES.md.

## Ambiente

[VISE v0.9.1](https://github.com/letilav0/VISE/tree/v0.9.1), revisão 9fea479f. plugins/luau/src/luau_config.hpp define padrão de 64 KiB para dados e 256 KiB para fonte, configuráveis até 1 MiB cada. A instalação do projeto solicita 256 e 512 KiB respectivamente. O guia modding-guide.md documenta storage.get/set/remove, handle de 16 bytes e assinaturas de natives. O levantamento vehicle-paints-cosmetics-1.0.2.1 não dá garantia de leitura da placa da entidade. Não assumir placas exclusivas. Manter a versão do host até validar outra no jogo.
