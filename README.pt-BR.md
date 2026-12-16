<p align="center">
  <img src="public/img/speckhub_logo_card.svg" alt="Speck Hub" width="280">
</p>

# Speck Hub

**Uma plataforma aberta para pesquisadores planejarem, acompanharem, compartilharem e certificarem seu trabalho acadêmico.**

[Read in English](README.md)

[![Ruby](https://img.shields.io/badge/Ruby-3.4.13-CC342D?logo=ruby&logoColor=white)](https://www.ruby-lang.org/)
[![Rails](https://img.shields.io/badge/Rails-8.1.1-D30001?logo=rubyonrails&logoColor=white)](https://rubyonrails.org/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-14%2B-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Hotwire](https://img.shields.io/badge/Hotwire-Turbo%20%2B%20Stimulus-5CD8E5)](https://hotwired.dev/)
[![Bootstrap](https://img.shields.io/badge/Bootstrap-5.3-7952B3?logo=bootstrap&logoColor=white)](https://getbootstrap.com/)
[![Puma](https://img.shields.io/badge/Puma-6.6-555555)](https://puma.io/)
[![Devise](https://img.shields.io/badge/Auth-Devise%20%2B%20CanCanCan-2E7D32)](https://github.com/heartcombo/devise)
[![Storage](https://img.shields.io/badge/Storage-Active%20Storage%20%7C%20CarrierWave%20%7C%20GCS-4285F4?logo=googlecloud&logoColor=white)](docs/pt-BR/modules/storage.md)
[![PDF](https://img.shields.io/badge/PDF-Prawn-8E44AD)](https://github.com/prawnpdf/prawn)
[![i18n](https://img.shields.io/badge/i18n-English%20%7C%20Portugu%C3%AAs-0A7EA4)](config/locales)
[![Testes](https://img.shields.io/badge/testes-Minitest-success)](test)
[![Licença: PolyForm Noncommercial](https://img.shields.io/badge/Licen%C3%A7a-PolyForm%20Noncommercial%201.0.0-blue)](LICENSE)
[![Ciência Aberta](https://img.shields.io/badge/Ci%C3%AAncia-Aberta-F39C12)](#por-que-aberto)
[![PRs bem-vindos](https://img.shields.io/badge/PRs-bem--vindos-brightgreen)](CONTRIBUTING.md)

---

## Por que aberto

Pesquisa é um bem público. Mesmo assim, as ferramentas que os pesquisadores usam para organizá-la — os
projetos em andamento, as revistas e eventos-alvo, os coautores, os painéis de especialistas, os
certificados dos eventos que promovem — costumam ser fechadas, pagas ou espalhadas em planilhas.

O **Speck Hub** tenta fazer o contrário: uma plataforma **gratuita, aberta e construída em comunidade**,
em que qualquer pessoa pode ver como funciona, rodar a própria cópia, adaptar ao seu laboratório ou
universidade e devolver as melhorias. Se você acredita numa ciência **aberta, gratuita e livre**, este
projeto é para você — escrevendo Ruby, traduzindo, desenhando, testando ou só usando e contando o que falta.

## O que ele faz

- **Jornada do pesquisador** — um painel pessoal com tudo em que você está trabalhando, agrupado pelas suas categorias.
- **Projetos e portfólios de pesquisa** — da ideia à publicação, com coautores, instituições, atualizações, arquivos e importação por planilha.
- **Radar** — um calendário compartilhado de eventos e periódicos: submissão, notificação e versão final.
- **Estudos Delphi** — estudos de consenso com especialistas em rodadas, com portal do participante e resultados públicos.
- **Currículo** — um currículo acadêmico de cursos, prêmios, palestras e certificados, com privacidade por item.
- **Instituições** — organizações com papéis, permissões detalhadas, vínculos e página pública própria.
- **Eventos e certificados** — eventos, subeventos, participantes e certificados em PDF desenhados visualmente, validados por QR code.
- **Comunidade** — discussões, mensagens diretas, seguir, notificações, linha do tempo e moderação.
- **Perfis públicos** — uma página limpa e pronta para SEO por pesquisador e por instituição, com apenas o que foi publicado.

## Módulos

Cada módulo tem um documento próprio explicando o que faz, as telas, os modelos e as regras.

| Módulo | O que cobre |
| --- | --- |
| [Contas e acesso](docs/pt-BR/modules/accounts.md) | Cadastro, login, captcha, papéis, idiomas, consentimento de cookies |
| [Jornada do pesquisador](docs/pt-BR/modules/journey.md) | Painel pessoal, categorias, links do perfil |
| [Projetos de pesquisa](docs/pt-BR/modules/research-projects.md) | Projetos, portfólios, colaboradores, atualizações, importação, filtros |
| [Estudos Delphi](docs/pt-BR/modules/delphi.md) | Painéis de especialistas, rodadas, afirmações, portal, resultados |
| [Radar](docs/pt-BR/modules/radar.md) | Eventos e periódicos, prazos, fixar, acompanhar |
| [Currículo](docs/pt-BR/modules/curriculum.md) | Itens do currículo, tipos, membros, documentos, privacidade |
| [Instituições](docs/pt-BR/modules/institutions.md) | Organizações, papéis, permissões, vínculos, relações |
| [Eventos e certificados](docs/pt-BR/modules/events-certificates.md) | Eventos, participantes, editor de certificado, validação |
| [Comunidade](docs/pt-BR/modules/community.md) | Discussões, mensagens, seguir, notificações, denúncias |
| [Perfis públicos e SEO](docs/pt-BR/modules/public-profiles.md) | Páginas de pesquisadores e instituições, sitemap, robots |
| [Administração da plataforma](docs/pt-BR/modules/administration.md) | Ajuda, regras, apoiadores, cadastros base, links curtos |
| [Armazenamento de arquivos](docs/pt-BR/modules/storage.md) | Active Storage, CarrierWave, Google Cloud Storage |
| [Configuração e implantação](docs/pt-BR/configuration.md) | Variáveis de ambiente, produção, Capistrano |

## Tecnologias

| Camada | Tecnologia |
| --- | --- |
| Linguagem | Ruby 3.4.13 |
| Framework | Ruby on Rails 8.1.1 |
| Banco de dados | PostgreSQL (`pg` 1.6) |
| Front-end | Hotwire (Turbo + Stimulus), Importmap, Bootstrap 5.3, Font Awesome, Dart Sass |
| Autenticação / autorização | Devise, CanCanCan, reCAPTCHA invisível |
| Arquivos | Active Storage e CarrierWave + MiniMagick, Google Cloud Storage opcional |
| Documentos | Prawn e prawn-table (PDF), importação CSV/XLSX |
| Servidor | Puma, atrás do Nginx em produção |
| Implantação | Capistrano (rbenv + Puma) ou o Dockerfile incluído |
| Tarefas em segundo plano | Ainda não há — e-mails e PDFs rodam na hora. Uma fila (Solid Queue ou Sidekiq) é uma contribuição bem-vinda. |
| Testes | Minitest (modelos, controllers, helpers, serviços, mailers, integração) |

## Como rodar

Requisitos: Ruby 3.4.13 (rbenv ou asdf), PostgreSQL 14+ e ImageMagick. **Não** precisa de Node.js (os assets usam Importmap).

```bash
git clone https://github.com/jeffersonspeck/speckhub.git
cd speckhub
cp .env.example .env          # preencha ao menos DB_USERNAME / DB_PASSWORD
bundle install
bin/rails db:setup            # cria o banco, carrega o schema e os seeds
bin/rails server
```

Abra <http://localhost:3000>. Para tornar o primeiro usuário administrador:

```bash
bin/rails runner 'User.find_by!(email: "voce@exemplo.org").update!(role: :admin)'
```

Rodar os testes:

```bash
bin/rails test
```

Tudo que fala com serviços externos (e-mail, reCAPTCHA, Google Maps, armazenamento em nuvem) é opcional
e configurado só por variáveis de ambiente — veja [configuração](docs/pt-BR/configuration.md).
**Nenhuma chave fica neste repositório.**

## Como contribuir

Contribuições de todo tamanho são bem-vindas: relatos de erro, traduções, documentação, design, testes e
código. Leia o [CONTRIBUTING.md](CONTRIBUTING.md) para começar. Bons primeiros passos:

1. Rode o projeto localmente e abra uma issue com o que tiver ficado confuso.
2. Escolha uma issue marcada como `good first issue`.
3. Melhore uma tradução em `config/locales/*.en.yml` ou `*.pt-BR.yml`.

Problemas de segurança devem ser relatados em particular, como descrito no [SECURITY.md](SECURITY.md).

## Autoria e manutenção

O Speck Hub foi criado e é desenvolvido por **Jefferson Rodrigo Speck** — pesquisador, desenvolvedor de
software e docente do Ensino Superior, com mais de 20 anos de experiência na área de tecnologia.

- **Doutorando em Informática** no Programa de Pós-Graduação em Informática (PPGInf) da Universidade Federal
  do Paraná (UFPR), em Curitiba, com orientação do **Prof. Dr. Roberto Pereira** (PPGInf/UFPR) e coorientação
  do **Prof. Dr. Clodis Boscarioli** (PPGComp/Unioeste).
- **Mestre em Ciência da Computação** pela Universidade Estadual do Oeste do Paraná (Unioeste).
- **Pesquisador do GTIE** — Grupo de Pesquisa em Tecnologias Digitais e Ensino (Unioeste), com pesquisas na
  intersecção entre Inteligência Artificial, Engenharia de Software e Informática na Educação: modelagem do
  conhecimento, ontologias, processamento de linguagem natural e personalização de sistemas educacionais.
- **Professor na Faculdade Donaduzzi**, nas disciplinas de desenvolvimento de software, engenharia de
  software e bancos de dados dos cursos de Engenharia de Software, Ciência de Dados, Inteligência Artificial e
  Análise e Desenvolvimento de Sistemas.
- **Programador**, com experiência em front-end, back-end, arquitetura de software e bancos de dados, e
  sócio-administrador da Speck Applications e da TechCoop (Ruby on Rails, Python, Firebase).

Sua formação interdisciplinar — graduações em Análise e Desenvolvimento de Sistemas, Ciências
Contábeis (Unioeste) e Letras Português/Inglês, além
de especializações em Ciência de Dados, Alfabetização Crítica e Análise de Sistemas — deu forma a uma
plataforma pensada para as necessidades reais de pesquisadores e professores.

O Speck Hub é **mantido pela [TechCoop](https://techcoop.com.br/)** como forma de apoio à pesquisa.

## Licença

O Speck Hub é distribuído sob a **[PolyForm Noncommercial License 1.0.0](LICENSE)**.

- Você pode **usar, estudar, modificar e compartilhar** para qualquer finalidade **não comercial** —
  uso pessoal, pesquisa, ensino, universidades, instituições públicas, entidades sem fins lucrativos.
- Você **não** pode usar para **fins comerciais**, como vender, oferecer como serviço pago ou
  usar dentro de um produto com fins lucrativos.
- Mantenha as linhas `Required Notice` do [LICENSE](LICENSE) em qualquer cópia que distribuir.

Para uso comercial, entre em contato com o autor.

> Observação: por restringir o uso comercial, esta é uma licença *source-available* (código aberto para
> leitura e uso não comercial), e não uma licença open source aprovada pela OSI. Ela foi escolhida para
> manter o projeto livre para a ciência.
