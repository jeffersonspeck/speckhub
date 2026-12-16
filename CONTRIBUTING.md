# Contributing to Speck Hub

*Versão em português abaixo.*

Thank you for helping build open, free tools for science! Every contribution counts — code, tests,
translations, documentation, design, bug reports and ideas.

## How to contribute

1. **Open an issue first** for anything bigger than a small fix, so we can agree on the approach.
2. **Fork** the repository and create a branch: `git checkout -b feature/short-description`.
3. **Set up** the project as described in the [README](README.md#getting-started).
4. **Write tests** for your change (`test/`) and make sure the whole suite passes: `bin/rails test`.
5. **Keep both languages** — every new text goes to `config/locales/*.en.yml` **and** `*.pt-BR.yml`.
6. **Run the linters**: `bin/rubocop` and `bin/brakeman`.
7. **Open a pull request** describing what changed and why, with screenshots for UI changes.

## Guidelines

- Follow the existing style: Rails conventions, Hotwire (Turbo + Stimulus), Bootstrap 5.
- Permissions go through `Ability` (CanCanCan); never trust parameters for authorisation.
- Do not commit secrets, `.env`, keys, uploaded files or editor / AI-assistant settings.
- Update the module document in `docs/modules/` (and `docs/pt-BR/modules/`) when behaviour changes.
- Be kind. We follow the spirit of the [Contributor Covenant](https://www.contributor-covenant.org/).

## License of contributions

By contributing you agree that your contribution is licensed under the project's
[PolyForm Noncommercial License 1.0.0](LICENSE) and that the maintainers may use it in the project.

---

# Contribuindo com o Speck Hub

Obrigado por ajudar a construir ferramentas abertas e gratuitas para a ciência! Toda contribuição conta —
código, testes, traduções, documentação, design, relatos de erro e ideias.

## Como contribuir

1. **Abra uma issue antes** para qualquer coisa maior que uma correção pequena, para combinarmos o caminho.
2. **Faça um fork** e crie um branch: `git checkout -b feature/descricao-curta`.
3. **Prepare o ambiente** como no [README](README.pt-BR.md#como-rodar).
4. **Escreva testes** (`test/`) e garanta que a suíte inteira passa: `bin/rails test`.
5. **Mantenha os dois idiomas** — todo texto novo vai em `config/locales/*.en.yml` **e** `*.pt-BR.yml`.
6. **Rode os linters**: `bin/rubocop` e `bin/brakeman`.
7. **Abra um pull request** explicando o que mudou e por quê, com prints para mudanças de tela.

## Orientações

- Siga o estilo do projeto: convenções do Rails, Hotwire (Turbo + Stimulus), Bootstrap 5.
- Permissões passam pelo `Ability` (CanCanCan); nunca confie em parâmetros para autorização.
- Não faça commit de segredos, `.env`, chaves, arquivos enviados ou configurações de editor / assistentes de IA.
- Atualize o documento do módulo em `docs/modules/` (e `docs/pt-BR/modules/`) quando o comportamento mudar.
- Seja gentil. Seguimos o espírito do [Contributor Covenant](https://www.contributor-covenant.org/).

## Licença das contribuições

Ao contribuir, você concorda que sua contribuição é licenciada sob a
[PolyForm Noncommercial License 1.0.0](LICENSE) do projeto e que os mantenedores podem usá-la no projeto.
