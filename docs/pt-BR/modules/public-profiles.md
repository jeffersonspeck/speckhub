# Perfis públicos e SEO

[← Voltar ao README](../../../README.pt-BR.md) · [English](../../modules/public-profiles.md)

## O que faz

Dá a cada pesquisador e instituição uma **página pública, amigável a buscadores**, que mostra só o que foi
escolhido para publicar.

## Telas

| Caminho | Para quê |
| --- | --- |
| `/p/:slug` | Página do pesquisador: bio, links, pesquisas publicadas (autores em ordem, onde foi submetida, instituição), currículo público |
| `/p/:slug/trabalhos/:id` | Página de um trabalho publicado |
| `/meu-perfil` | Prévia da sua página pública |
| `/instituicao/:slug` | Página da instituição |
| `/profile_seo_setting/edit` | Configurações gerais de SEO (admins) |
| `/sitemap.xml`, `/robots.txt` | Gerados para os buscadores |

## Regras

- Pesquisas aparecem só quando **públicas e publicadas**; itens de currículo só quando **públicos**.
- Os links do perfil são normalizados por `PublicProfiles::ExternalLinks`.
- As visualizações são contadas por perfil.

## Mapa do código

- `app/controllers/public_profiles_controller.rb`, `public_company_profiles_controller.rb`, `seo_controller.rb`
- `app/helpers/public_profiles_helper.rb`, `app/services/public_profiles/`
