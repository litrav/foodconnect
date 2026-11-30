# Uso de inteligência artificial neste projeto

Este projeto (FoodConnect, A3 de Banco de Dados, Anhembi Morumbi, 2026-2) foi desenvolvido por **Pedro Henrique Trofino Queiroz** e **João Vitor Dias Freire**, com apoio do assistente de IA **Claude** (Anthropic), usado por meio do Claude Code.

Declaramos isso por transparência. O Manifesto Ânima para o Uso da IA pede transparência sobre as ferramentas usadas e deixa a responsabilidade pelo resultado final com quem assina o trabalho. As orientações da A3 não tratam do tema.

## Por que há commits assinados por "Claude"

Os commits listados abaixo, feitos de 16/11/2026 em diante, têm "Claude" como autor, porque foram criados pelo assistente a pedido dos alunos. O campo de autor do GitHub registra quem fez o commit; não significa que o projeto inteiro tenha sido feito pelo assistente. Cada um traz a linha `Co-Authored-By: Claude`. O histórico foi mantido como está, sem reescrita. Os commits anteriores a 16/11/2026 são dos alunos.

| Commit | Data | O que o Claude fez |
|---|---|---|
| 907cd14 | 16/11/2026 | Login com usuário e senha, indicadores mês a mês (view `vw_indicadores_mensais`) e página "Por que importa" |
| 8b54294 | 26/11/2026 | Procedure `sp_renovar_demo` e script para renovar os lotes de demonstração |
| d2b74b9 | 28/11/2026 | Correção: avisar quando a sessão expira, em vez de falhar em silêncio |
| 9de7ea3 | 30/11/2026 | Triggers e auditoria (`08`), perfis DCL (`09`), índices (`10`) e script de backup e recuperação |
| e963a3f, 5f892fe e commits seguintes | 30/11/2026 | Este arquivo (`AI_USE.md`) e a linha no README |

## Onde o Claude ajudou

- Modelagem e SQL: sugestões de modelo, escrita dos scripts (tabelas, views, procedures, previsão por média móvel ponderada, triggers, perfis, índices, backup).
- Código: o site e as telas foram desenvolvidos pelos alunos. O Claude fez alterações pontuais, que aparecem nos commits acima: login e indicadores mensais (907cd14, inclui arquivos do `frontend/`) e o aviso de sessão expirada (d2b74b9, `frontend/js/app.js` e `util.js`).
- Publicação: roteiro de implantação na Oracle Cloud.
- Documentos: rascunho dos checkpoints e do relatório final, do banner, do roteiro e das falas do vídeo e do vídeo visual.

## O que é dos alunos

- Escolha do tema, do escopo e das decisões do projeto.
- Criação e configuração da conta, da rede, do banco e da máquina virtual na Oracle Cloud.
- Execução, testes e conferência dos resultados; revisão e aprovação de tudo o que entrou no repositório e nos documentos.
- Apresentação do projeto e gravação do vídeo.

Os alunos respondem pelo conteúdo entregue e conseguem explicá-lo. Todos os dados do banco são de teste (fictícios).
