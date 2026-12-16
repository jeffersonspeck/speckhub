# Projetos de pesquisa

[← Voltar ao README](../../../README.pt-BR.md) · [English](../../modules/research-projects.md)

## O que faz

Acompanha cada pesquisa **da ideia à publicação**: status, onde foi submetida, quem escreveu, quais
instituições participam, arquivos, imagens e um registro de atualizações. Projetos podem ser agrupados em
**portfólios** (por exemplo uma tese formada por vários artigos).

## Telas

| Caminho | Para quê |
| --- | --- |
| `/research_projects` | Lista com barra de busca e filtros (status, autor, tipo, portfólio, categoria, autoria, visibilidade, datas). Os últimos filtros usados ficam guardados em cookie. |
| `/research_projects/:id` | Página do projeto: dados, colaboradores, instituições, atualizações e comentários, arquivos, radar, estudos Delphi |
| `/research_portfolios` | Portfólios, com o mesmo esquema de busca |
| Botão Importar + "?" | Importação em lote por CSV/XLSX; o "?" explica o modelo e oferece um exemplo para baixar (`public/modelos/modelo-importacao-pesquisas.csv`) |

## Modelo de dados

- `ResearchProject` — `status`: ideia → pesquisando → escrevendo → submetido → aprovado → publicado (ou rejeitado / arquivado);
  `visibility`: privado, só seguidores, público; periódico / evento, DOI, datas (submissão, aceite, versão final…).
- `ResearchPortfolio` — agrupa projetos; tem um `ResearchProjectType`.
- `ResearchContributor` (polimórfico) — autores em ordem, com um `ContributorRole`; pode ser usuário cadastrado ou só nome e e-mail;
  `status` pendente / aceito / recusado.
- `ResearchInstitution` (polimórfico) — liga projetos e portfólios a instituições (`Company`).
- `ResearchProjectUpdate` + `ResearchProjectUpdateComment` — diário de progresso com discussão.
- Arquivos e imagens pelo Active Storage; imagens do editor de texto guardadas como arquivos `EditorImage`.

## Regras

- Um projeto aparece no perfil público só quando é **público e publicado** (`ResearchProject.publicly_listed`).
- Colaboradores recebem um alerta por e-mail e podem aceitar ou recusar; pendentes são vinculados automaticamente quando alguém se cadastra com o mesmo e-mail.
- A importação por planilha roda em `ResearchProjects::SpreadsheetImporter`; o modelo de exemplo é coberto por teste.

## Mapa do código

- `app/controllers/research_projects_controller.rb`, `research_portfolios_controller.rb`, `research_contributors_controller.rb`, `research_project_updates_controller.rb`
- `app/controllers/concerns/remembered_filters.rb`
- `app/services/research_projects/spreadsheet_importer.rb`, `app/services/research_contributors/link_pending_by_email.rb`
- `app/mailers/research_contributor_mailer.rb`, `research_project_update_mailer.rb`

## Ideias para contribuir

- Busca por DOI / Crossref para preencher os metadados.
- Exportação BibTeX e RIS.
