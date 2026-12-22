# Extensões de rádio

Acrescente registros no final dos arquivos JSON. As posições começam em 1 e são referenciadas pelas campanhas. Não reordene nem apague entradas usadas por partidas existentes. A investigação usa as rotas 1, 2, 3, 4 e 10. O resgate de moradores usa a 12. Cada catálogo admite até 80 linhas.

Em `scenes.json`, cada linha contém título e dois índices da lista de 23 projetos em construction.luau. Em `calls.json`, cada linha contém título, canal, cenário, tipo de objetivo e quantidade. Os canais de 1 a 5 são emergência, militar, comunidade, comércio e desconhecida. Exemplo de rota extra para o canal militar no posto de vigia

```json
["Manter a linha", 2, 7, "defender", 45]
```

| Objetivo | Quantidade |
|---|---|
| defender | 5 a 180 segundos |
| kit | 1 |
| pecas, provisoes, sucata | 1 a 20 |
| retornar, resgate, emboscada | 0 |

Use títulos exclusivos de até 32 caracteres sem acentos. Rode `python catalog.py` na raiz para validar e inspecionar as tabelas. Use `python build.py` para incorporar o conteúdo. A compilação rejeita canais e referências inválidos. O carregamento não executa scripts externos. Para testar outra distribuição, preserve os dois JSON e uma cópia do save correspondente.
