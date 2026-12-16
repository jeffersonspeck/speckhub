# Instituições

[← Voltar ao README](../../../README.pt-BR.md) · [English](../../modules/institutions.md)

## O que faz

Universidades, laboratórios, grupos de pesquisa e outras organizações (`Company` no código). Membros
entram com um papel, e os papéis carregam **permissões detalhadas** para cada área da instituição.

## Telas

| Caminho | Para quê |
| --- | --- |
| `/companies` | Instituições das quais você faz parte; criar uma nova |
| `/companies/:id` | Página da instituição: eventos, certificados, radar, links, membros |
| `/companies/:id/company_users` | Membros e pedidos de vínculo |
| `/companies/:id/company_roles` | Papéis e a matriz de permissões |
| `/companies/:id/company_relationships` | Instituições mãe / filhas (por exemplo universidade → departamento) |
| `/instituicao/:slug` | Página pública da instituição |

## Modelo de dados

- `Company` — nome, sigla, logo (CarrierWave), slug público e campos de SEO.
- `CompanyUser` — vínculo com um `CompanyRole`; pode ser pedido pelo usuário e aceito pela instituição.
- `CompanyRole` + `CompanyRolePermission` — permissões por recurso e ação (ver, listar, editar…).
- `CompanyRelationship` — hierarquia entre instituições.

## Regras

- `user.company_permission?(company, resource, action)` é a verificação única usada pelo `Ability`.
- Papéis "solicitáveis" podem ser pedidos pelo usuário; os demais são atribuídos pelos gestores.
- Várias telas exigem uma instituição selecionada (`require_selected_company!`).

## Mapa do código

- `app/controllers/compan*_controller.rb`, `public_company_profiles_controller.rb`
- `app/models/company*.rb`
