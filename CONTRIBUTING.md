# Contributing to Haikus

## Development Environment Setup

```bash
make setup
make dev
```

See the [README](README.md) for prerequisites.

## Branch Naming

Use the following prefixes:

- `feat/` -- new features
- `fix/` -- bug fixes
- `refactor/` -- code restructuring
- `docs/` -- documentation changes
- `test/` -- adding or updating tests
- `chore/` -- maintenance tasks

Example: `feat/add-item-search`

## Commit Messages

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <short summary>

<optional body>
```

Types: `feat`, `fix`, `refactor`, `docs`, `test`, `chore`, `ci`, `style`, `perf`

Examples:
```
feat(items): add search endpoint
fix(frontend): correct item form validation
docs: update API documentation
```

## Running Tests

```bash
make test           # all tests
make test-coverage  # with coverage reports
make lint           # lint all code
```

## Submitting a Pull Request

1. Create a feature branch from `main`.
2. Make your changes and write tests.
3. Run `make lint && make test` to ensure everything passes.
4. Push your branch and open a pull request against `main`.
5. Fill in the PR template with a description and test plan.
6. Request a review from at least one maintainer.

## Code Review Process

- All PRs require at least one approving review before merge.
- Address all review comments or explain why you disagree.
- Keep PRs focused -- one feature or fix per PR.
- Squash merge into `main` to keep history clean.
