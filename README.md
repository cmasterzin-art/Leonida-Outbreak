# Leonida Outbreak

**Alpha 0.1.0 • GTA VI 1.0.2.1 • Windows x64 • Vodka • VISE 0.9.1**

Extensão de sobrevivência para o modo história offline, baseada no [Leonida Zombie 1.1.0 de RavnVarg](https://github.com/MrInvidioso/Leonida-Zombie/tree/8332120a95ce2c3db37c70cb5584acac9b412f71). A proposta de comunidades e defesa vem do [Simple Zombies de sollaholla](https://www.gta5-mods.com/scripts/simple-zombies). Sem testes dentro do jogo. Use um save separado, fora de missões. Não use online.

## Primeira partida

1. Abra o Vodka pelo launcher habitual e carregue o modo história. Espere até ter controle do personagem em mundo aberto.
2. Aperte **F4 → Extensions & Custom Menus → Leonida Outbreak → Ativar Outbreak**. O atalho alternativo é **Alt + Z**. Se o overlay da NVIDIA interceptar a combinação, use o F4.
3. Verifique se o painel mostra infecção, sangramento, peso e ruído. O limite inicial é de dez infectados controlados. A população aparece gradualmente e depende do local e do carregamento dos modelos.
4. Para um teste rápido, escolha **Teste: suprimentos iniciais** no menu. É opcional e só pode ser usado uma vez por campanha. Dá 15 sucatas, 6 provisões e tenta colocar alimentos, munição, curativos e água na mochila ou no armário.
5. Entre em um imóvel acessível e registre o abrigo. Selecione **Ofício** e **Recrutar**. O grupo consome provisões. Use **Ordem** para seguir ou defender. A ordem de armar consome uma caixa de munição.
6. Saia do imóvel e fique a menos de 65 m do abrigo. Escolha o projeto e mande construir. A peça fica a 2,8 m à frente. Aproxime-se a até 5 m para usar ou desmontar. As estruturas precisam ser desmontadas antes de mudar o abrigo.
7. Experimente os eventos de horda, apagão, ataque ao abrigo e saqueadores separadamente. Desligue no F4 antes de trocar de personagem, carregar um save ou iniciar uma missão.

| Tecla | Ação |
| --- | --- |
| F4 | Menu do VISE e ações do Outbreak |
| Alt + Z | Ativar ou desligar |
| Alt + I | Mochila |
| Alt + J | Mostrar ou ocultar HUD |
| E | Interagir ou saquear |
| Q / E | Trocar de painel na mochila e acessar crafting |
| Enter / R / U | Pegar ou colocar, girar, usar |
| Delete / Backspace | Descartar item ou fechar mochila |

A extensão usa português e preserva os textos originais em inglês ou italiano na mochila, missões e parte das opções. O botão de reset confirmado duas vezes também zera o progresso da comunidade.

## Sistemas

| Fase | Implementação |
| --- | --- |
| 0 | Instalação sobre VISE, limite de fonte de 512 KiB, armazenamento de 256 KiB e amostras locais de frequência dos ticks |
| 1 | Modelos de arcade e pedestres controlados pela base, perseguição, combate e ruído. O Outbreak acrescenta reforços, dormentes, infectados lentos e limite configurável de 6 a 30 |
| 2 | Mochila, loot, bancada, fome, sede e fadiga originais. Peso aumenta o desgaste. Bandagens estancam sangramento, medicamentos reduzem infecção e kits tratam ambos. Pesca na água e coleta de jacaré abatido |
| 3 | Supressão de trânsito e polícia, carros abandonados, combustível, apagões, tempestades, hordas e cinco grupos virtuais em movimento. Tiros, movimento e explosões afetam o alerta |
| 4 | Até seis moradores, trabalhos, moral, confiança, experiência, morte permanente, saqueadores, caravanas, comércio, construção e cercos |

O médico trata ferimentos em repouso. O mecânico gera sucata. O engenheiro economiza uma sucata por peça. Caçadores e agricultores geram provisões. Soldados reduzem a pressão dos ataques. Cada barraca abre uma vaga adicional, até duas. O turno de produção e alimentação dura três minutos de simulação. O dia do painel dura vinte minutos de simulação.

## Montagem reproduzível

Use Python 3.10+ e o [VISE Runner Bundle 0.9.1](https://github.com/letilav0/VISE/releases/tag/v0.9.1). O pacote de Windows usado tem SHA-256 `22237d6acde43eb4e04fc2fcad8d23ce2191569620d764fead37f52ffe84a0b9`. Instale o VISE conforme [o guia do projeto](https://github.com/letilav0/VISE/blob/v0.9.1/docs/getting-started.md) na pasta que contém vodka.exe. Não misture outro carregador ou uma segunda cópia do mod.

Com o jogo fechado, na raiz deste repositório, execute em PowerShell.

```powershell
python build.py --install "$HOME\Downloads\vodka-win64"
```

Sem `--install`, a montagem fica em `build/scripts`. Para usar arquivos locais, passe `--source CAMINHO_DO_LUAU --archive CAMINHO_DO_ZIP`. O montador verifica os hashes do script e do ZIP do autor. Lê os bytes do atlas e dos 29 WAV listados em media.json sem executar o instalador. Combina os fragmentos em src dentro do mesmo escopo Luau da base. O script gerado e os recursos são locais. Não envie a pasta build ao GitHub. O repositório contém apenas as alterações, testes e instruções. Respeite os direitos do autor ao distribuir derivados.

## Validação offline

Após montar, rode com a CLI [Luau](https://github.com/luau-lang/luau/releases) e o checkout do VISE 0.9.1.

```powershell
luau-compile --null build/scripts/leonida_outbreak.luau
python test.py luau
python ../VISE/scripts/validate-luau-scripts.py --strict --check --max-source-bytes 524288 build/scripts
python ../VISE/scripts/vise-manage.py doctor --target "$HOME\Downloads\vodka-win64"
```

Os testes exercitam o script combinado com entidades simuladas e armazenamento em memória. O diagnóstico pode sinalizar vise.ini modificado porque o montador aumenta dois limites. O arquivo original fica em `outbreak-backup/vise.ini`.

## Dados e remoção

O progresso do mod usa `scripts/.data/leonida_outbreak.json` pelo VISE. A base salva periodicamente e ao desligar. Faça uma cópia antes de redefinir a campanha. Para desativar de forma permanente, desligue o modo, feche o jogo e mova `scripts/leonida_outbreak.luau` e a pasta `scripts/leonida_outbreak` para fora de scripts. O VISE permanece instalado. Restaure o INI do backup somente se não tiver ajustes posteriores.

Veja o [roteiro de validação](TESTES.md) para os limites da alpha e os dados úteis ao diagnosticar erros.
