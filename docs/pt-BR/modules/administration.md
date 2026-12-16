# Administração da plataforma

[← Voltar ao README](../../../README.pt-BR.md) · [English](../../modules/administration.md)

## O que faz

Ferramentas para quem mantém uma instância: **ajuda** contextual, **regras da plataforma**, página **sobre**,
**apoiadores**, **cadastros base** e **links curtos com QR code**.

## Telas

| Caminho | Para quê |
| --- | --- |
| `/help_contents` | Textos de ajuda por tela e idioma, mostrados num widget (`/help/:key`) |
| `/platform_rules` | Regras e limites da plataforma |
| `/about_content/edit` | Conteúdo da página "sobre nós" |
| `/supporters` | Apoiadores e parceiros exibidos nas páginas públicas |
| `/research_project_types`, `/contributor_roles`, `/curriculum_item_types`, `/profile_link_types` | Cadastros base |
| `/links` | Links curtos com QR code (`/qrcode/:token`) |
| `/hub`, `/speck`, `/about`, `/sobre-nos` | Páginas públicas de apresentação |

## Regras

- Essas telas são para admins (`role: admin`), exceto os links, que as instituições também gerenciam.
- Os itens dos cadastros podem ser reordenados e ativados / desativados.

## Mapa do código

- `app/controllers/help_contents_controller.rb`, `platform_rules_controller.rb`, `about_contents_controller.rb`, `supporters_controller.rb`,
  `links_controller.rb`, `static_pages_controller.rb`
