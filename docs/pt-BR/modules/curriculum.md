# Currículo

[← Voltar ao README](../../../README.pt-BR.md) · [English](../../modules/curriculum.md)

## O que faz

Um **currículo acadêmico** feito de itens — cursos, formações, prêmios, palestras, revisões, docência,
certificados — que podem aparecer no perfil público um a um.

## Telas

| Caminho | Para quê |
| --- | --- |
| `/curriculum_items` | Lista compacta de itens, agrupada e com filtros |
| `/curriculum_items/new`, `/curriculum_items/:id` | Criar e ver um item, anexar documento, adicionar membros |
| `/curriculum_item_types` | Catálogo de tipos de item (admins) |
| `/importar-lattes`, `/importar-lattes/:id` | Importação do Currículo Lattes: lê o CV público e abre a curadoria em uma tela só |

## Modelo de dados

- `CurriculumItem` — tipo, datas, instituição (`Company`), ligação opcional com um `Event` e um `Certificate`,
  `document` anexado, `visibility` (privado, só seguidores, público), prioridade.
- `CurriculumItemType` — catálogo (ícone, nome, ordem).
- `CurriculumItemMember` — outras pessoas envolvidas (por exemplo coorganizadores).
- `LattesImport` — um CV Lattes lido, com as entradas em JSON e, para cada uma, destino, visibilidade, título parecido já existente e o registro criado.

## Regras

- As participações do usuário em eventos são sugeridas na jornada e no currículo e podem virar itens com um clique (`source_event_participant`).
- O certificado ligado a um item pode ser público ou privado; certificados privados mostram um aviso no lugar do arquivo.
- Só itens públicos aparecem no perfil público.
- **Importação do Lattes**: lê a parte pública do CV (formação, formação complementar, atuação, projetos, produções, bancas, orientações, eventos e prêmios) pela API do `busca-cv-lattes.cnpq.br`. Na curadoria cada entrada tem um seletor de destino (não importar, pesquisa ou um tipo de item do currículo) e de visibilidade; tudo começa **privado**. Títulos parecidos com algo que a pessoa já tem (coeficiente de Dice sobre o título normalizado) aparecem marcados e, acima de 85%, começam como “Não importar”. Há ações em massa por seção e para tudo. “Ler novamente” mantém escolhas e o que já foi importado; nada é importado duas vezes.

## Mapa do código

- `app/controllers/curriculum_items_controller.rb`, `curriculum_item_types_controller.rb`
- `app/models/curriculum_item*.rb`, `app/models/lattes_import.rb`
- `app/controllers/lattes_imports_controller.rb`, `app/services/lattes/` (cliente, parser, comparador de títulos, importador)
- `app/javascript/controllers/lattes_curation_controller.js`
