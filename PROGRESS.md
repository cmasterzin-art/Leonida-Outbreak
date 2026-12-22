# Leonida Outbreak • 2.0.0-dev.1

**Estado de produção** | Build experimental montada e testada offline. Sem aprovação no jogo. A base de referência é d3766f7. Os sistemas de várias etapas convivem no branch de desenvolvimento. As etapas intermediárias não são versões estáveis.

## O que entrou e o que falta

| Frente | Implementado no branch | Pendências relevantes |
|---|---|---|
| A1.01 a A1.08 | Auditoria, esquema 2, três slots externos, perfis, diagnóstico, veículos com IDs, gravação em dois bancos e testes | Validação de sessão no Windows, orçamento de CPU e memória, recuperação em falhas reais. As chaves da base são gravadas separadamente |
| 1.1 | Fresh e Decayed, lesão na perna, reação ao ruído, pausa em cadáver, reanimação próxima, 15 combinações de cenário, 12 rotas, controle e atalhos | Crawler usa velocidade reduzida. Faltam animações específicas e cenas completas de acidentes. Os cenários reutilizam objetos. A navegação não garante que todo marcador seja alcançável |
| 1.2 | Turnos, socorro em viagem, morador no destino, visitante, comércio local, pacto, trégua e rastreio com cão | A viagem entre pontos é simulada. Faltam grupos permanentes de facções, prisioneiros e guerras presenciais em escala maior |
| 1.3 | Cinco projetos novos, encaixe por vizinho, amostra com modelo, três postos, energia e cuidados | Peças reutilizam modelos. Sem ajuste individual das malhas, redes elétricas por posto ou recálculo de navegação |
| 1.4 | Vínculo manual, entrega em garagem, radiador, manutenção, cozinha e acampamento | Falta validar fila e identidade física. Comboios, blindagem visual e bases marítimas dedicadas seguem pendentes |
| 1.5 | Cinco capítulos escritos, duas decisões por capítulo e quatro epílogos possíveis em jogo livre | Narrativa textual. Personagens com atuação física, gravações de voz e interiores próprios não estão incluídos |
| 2.0 | Diretor opcional, sete setores, comércio e migração diários, memorial, semente regional, Atlas, oito modos adicionais | O Atlas resume o mundo. O catálogo JSON permite acrescentar rotas e cenários. Faltam enciclopédia completa e balanceamento de campanha. Validação final bloqueada pelo ambiente |

## Resultados reproduzíveis

A montagem usa o código e a mídia verificados da base. A CLI Luau compila o script. O validador estrito do VISE 0.9.1 para GTA VI 1.0.2.1 não identificou erros nem avisos. O teste Python instala em diretório temporário e recupera uma cópia após corrupção. Não há GTA VI, Vodka nem runtime gráfico Windows neste ambiente Linux.

O teste Luau simula chamadas do motor. Ele cobre as 14 telas, as regras de modos, rádio, escolhas, carregamento durante uma missão, rejeição de versão futura e páginas ausentes ou parciais. A prova de capacidade cobre seis moradores, 20 construções e 48 carros. Outra prova cobre 500 locais, 35 carros e inventários paginados. O mock verifica nós por chave. Ele não reproduz o limite global em bytes do arquivo real. A sessão sintética executa 216 mil quadros com delta de 1/30 s e três desligamentos. A simulação regional testa 120 mudanças de dia separadamente.

O próximo marco de aprovação é a matriz de [testes de campo](TESTES.md) no host alvo. Não publique uma release estável enquanto houver pendências de conteúdo ou falhas críticas de integridade, instalação, navegação ou desempenho.
