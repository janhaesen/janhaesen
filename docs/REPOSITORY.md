# Repository Guide

This document is the repository-focused companion to the profile-oriented `README.md`.

## Purpose

This repository is a personal engineering toolkit with reusable standards, templates, and lightweight automation for day-to-day development work.

## Structure

- Root-level files and scripts are for **shared repository governance**.
- **`terminal/`** contains portable shell and editor configuration, its installer, and installation tests.
- **`docs/`** contains repository documentation and reusable workflow examples for other repositories.

## Repository Assets

| File | Description |
|------|-------------|
| [`ENGINEERING_CHANGE_CHECKLIST.md`](../ENGINEERING_CHANGE_CHECKLIST.md) | Checklist for planning, implementing, validating, and rolling out changes safely. |
| [`.gitignore`](../.gitignore) | Ignore rules for macOS, editors, temporary files, and local secrets. |
| [`.editorconfig`](../.editorconfig) | Shared formatting defaults across editors. |
| [`CONTRIBUTING.md`](../CONTRIBUTING.md) | Contribution workflow, quality expectations, and local validation guidance. |
| [`.github/PULL_REQUEST_TEMPLATE.md`](../.github/PULL_REQUEST_TEMPLATE.md) | PR structure for context, validation, and risk communication. |
| [`.github/ISSUE_TEMPLATE/bug_report.md`](../.github/ISSUE_TEMPLATE/bug_report.md) | Structured bug report template. |
| [`.github/ISSUE_TEMPLATE/feature_request.md`](../.github/ISSUE_TEMPLATE/feature_request.md) | Structured feature request template. |
| [`.github/CODEOWNERS`](../.github/CODEOWNERS) | Default code ownership and review routing. |
| [`scripts/hooks/commit-msg`](../scripts/hooks/commit-msg) | Enforces Conventional Commits on commit message subjects. |
| [`scripts/hooks/pre-commit`](../scripts/hooks/pre-commit) | Fast local guardrails for staged markdown and shell files before commit. |
| [`scripts/install-hooks.sh`](../scripts/install-hooks.sh) | Installs all versioned hooks from `scripts/hooks/`. |
| [`scripts/uninstall-hooks.sh`](../scripts/uninstall-hooks.sh) | Removes installed hook symlinks and restores backups. |
| [`scripts/check.sh`](../scripts/check.sh) | Full local repository hygiene checks. |
| [`scripts/bootstrap.sh`](../scripts/bootstrap.sh) | One-step setup: installs hooks and runs local checks. |
| [`terminal/`](../terminal/) | Portable zsh, Starship and terminal tools configuration, backup-aware installer, doctor and isolated installation tests. |
| [`terminal/vim/`](../terminal/vim/) | Shared Vim and IdeaVim settings, IntelliJ action mappings, and macOS key-repeat setup. |
| [`terminal/config/iterm2/`](../terminal/config/iterm2/) | Native iTerm automatic profiles with one SSH appearance and Git transport exclusions. |
| [`terminal/coaching/`](../terminal/coaching/) | Portable coaching guide, personal Codex installer and rollback instructions. |
| [`terminal/tests/coaching.sh`](../terminal/tests/coaching.sh) | Tests personal setup in a temporary home and verifies that project instructions stay unchanged. |
| [`.github/workflows/repo-hygiene.yml`](../.github/workflows/repo-hygiene.yml) | CI safety net that executes `scripts/check.sh` on PRs and pushes to `main`. |

## Reusable Workflow Examples

These are reference files, not active workflows in this repository. Copy them into a target repository's `.github/workflows/` directory and adapt its versioning and checks.

| File | Description |
|---------|-------------|
| [`docs/release-pr.yml`](./release-pr.yml) | Run checks, create a versioned release branch, and open a release PR. |
| [`docs/release-tag.yml`](./release-tag.yml) | Tag a merged release PR and create a GitHub Release. |
| [`docs/release-workflow-pattern.yml`](./release-workflow-pattern.yml) | Combined release PR, merge, tag, and publication reference pattern. |

## Quick Start

```bash
./scripts/bootstrap.sh
```

This command:

1. Installs all hooks from `scripts/hooks/`.
2. Runs `scripts/check.sh` to validate shell syntax, executable permissions, terminal installation, Markdown whitespace, and commit hooks.

## Daily Workflow

```bash
# optional after first clone
./scripts/install-hooks.sh

# check the installed terminal configuration
./terminal/doctor.sh

# before opening a PR
./scripts/check.sh

# run terminal installation tests directly
./terminal/tests/install.sh
```

## Commit Policy

Conventional Commit format:

```text
<type>[(<scope>)][!]: <description>
```

Allowed types:

- `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `chore`, `build`, `ci`, `revert`

Examples:

```text
feat(auth): add OAuth2 login
fix(parser): handle empty input
chore(repo): add bootstrap script
feat!: redesign public API
```

## Hook Overview

- `commit-msg`: validates commit message format.
- `pre-commit`: runs fast checks on staged files:
  - markdown trailing whitespace check
  - `bash -n` syntax checks for staged `.sh` files

## Uninstall Hooks

```bash
./scripts/uninstall-hooks.sh
```

## Related Docs

- Profile README: [`README.md`](../README.md)
- Contribution guide: [`CONTRIBUTING.md`](../CONTRIBUTING.md)
- Engineering checklist: [`ENGINEERING_CHANGE_CHECKLIST.md`](../ENGINEERING_CHANGE_CHECKLIST.md)
- Terminal setup: [`terminal/README.md`](../terminal/README.md)
