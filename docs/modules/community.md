# Community

[← Back to README](../../README.md) · [Português](../pt-BR/modules/community.md)

## What it does

The social layer: open **discussions**, **direct messages**, **following** researchers and institutions,
**notifications**, a **timeline** of activity, a **discover** page and **moderation** of reported content.

## Screens

| Path | Purpose |
| --- | --- |
| `/discussions` | Discussions with comments (optionally anonymous) and attachments |
| `/messages` | Direct messages |
| `/notifications/:id` | Notification centre |
| `/timeline` | Activity of people and institutions you follow |
| `/discover` | Find researchers, institutions and work |
| `/content_reports` | Report content; moderators review it |

## Data model

- `Discussion` (`status` open / closed / hidden) and `DiscussionComment`.
- `Message` — sender, recipient, `read_at`.
- `Follow` (polymorphic `followable`), `Notification` (polymorphic `notifiable`, actor).
- `ContentReport` — polymorphic `reportable`, `status` pending / reviewing / actioned / dismissed.

## Rules

- Hidden discussions are visible only to admins and masters.
- Visibility "followers only" on projects and curriculum items is based on `Follow`.
- Moderation and platform rules are described in `PlatformRule` and editable by admins.

## Code map

- `app/controllers/discussion*_controller.rb`, `messages_controller.rb`, `follows_controller.rb`, `notifications_controller.rb`,
  `timeline_controller.rb`, `discover_controller.rb`, `content_reports_controller.rb`

## Ideas for contributors

- Real-time notifications with Turbo Streams / Action Cable.
