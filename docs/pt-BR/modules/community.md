# Comunidade

[← Voltar ao README](../../../README.pt-BR.md) · [English](../../modules/community.md)

## O que faz

A camada social: **discussões** abertas, **mensagens diretas**, **seguir** pesquisadores e instituições,
**notificações**, **linha do tempo** de atividades, página **descobrir** e **moderação** de conteúdo denunciado.

## Telas

| Caminho | Para quê |
| --- | --- |
| `/discussions` | Discussões com comentários (podem ser anônimos) e anexos |
| `/messages` | Mensagens diretas |
| `/notifications/:id` | Central de notificações |
| `/timeline` | Atividades de quem você segue |
| `/discover` | Encontrar pesquisadores, instituições e trabalhos |
| `/content_reports` | Denunciar conteúdo; moderadores analisam |

## Modelo de dados

- `Discussion` (`status` aberta / fechada / oculta) e `DiscussionComment`.
- `Message` — remetente, destinatário, `read_at`.
- `Follow` (`followable` polimórfico), `Notification` (`notifiable` polimórfico, autor da ação).
- `ContentReport` — `reportable` polimórfico, `status` pendente / em análise / tratada / descartada.

## Regras

- Discussões ocultas só aparecem para admins e masters.
- A visibilidade "só seguidores" de projetos e itens de currículo se baseia em `Follow`.
- As regras de moderação e da plataforma ficam em `PlatformRule` e são editáveis por admins.

## Mapa do código

- `app/controllers/discussion*_controller.rb`, `messages_controller.rb`, `follows_controller.rb`, `notifications_controller.rb`,
  `timeline_controller.rb`, `discover_controller.rb`, `content_reports_controller.rb`

## Ideias para contribuir

- Notificações em tempo real com Turbo Streams / Action Cable.
