# Changelog

## Unreleased

## 2.14.0 (2026-12-30)

- fix: The release render now handles a file name with a quote, and only a PNG file is committed as the template thumbnail. (#68)
- fix: The release and extension update workflows ask for a GitHub App token with only the `contents` and `pull-requests` permissions they need, and no checkout keeps a token in `.git/config`. (#74)
- docs: The README examples now pass `APP_KEY` and `GH_TOKEN` by name instead of using `secrets: inherit`. (#73)
- perf: The Pages workflow no longer clones the whole history, and uploads the site once. (#70)
- perf: The TinyTeX cache is saved once a month, not at each run, and the `auto` Quarto version installs `semver` once. (#70)
- build: The release installs `decktape` at a locked version, not the latest one at the time of the run. (#69)

## 2.13.0 (2026-12-18)

- feat: The release bumps the version in `.claude-plugin/plugin.json` when an extension repository has one, and the release render skips a `skills/` folder.

## 2.12.1 (2026-12-01)

- fix: A cached TinyTeX is now updated without asking when TinyTeX has published a newer release. Before, the install waited for an answer it never got, and the release or Pages job ran until its timeout. (#64)

## 2.12.0 (2026-12-01)

- feat: The test and site renders set `QUARTO_SCHEMA_STRICT=1`, so a schema error found by quarto-lua-modules 2.15.0 or later fails the render instead of only being logged. (#62)

## 2.11.2 (2026-11-24)

- fix: The Pages deploy now waits until its artefact shows up in the artefact list, so it no longer fails when that list lags behind the upload. (#61)

## 2.11.1 (2026-11-20)

- fix: A re-run of the pages and release workflows deploys again, because each attempt names its Pages artefact after the attempt number. Before, the artefacts of failed attempts made the deploy fail. (#60)

## 2.11.0 (2026-11-19)

- feat: Add `quarto: auto`, the new default, which installs the Quarto pre-release when an extension of the project a job renders needs a newer Quarto than the latest release. The release workflow reads the root project, the pages workflow reads its `path`, and the job summary explains the choice.
- feat: Run the `_scripts/sync-extension.sh` hook of the pages workflow before Quarto is installed. A hook that calls `quarto` must move that call elsewhere.

## 2.10.0 (2026-10-28)

- refactor: Remove the `pin-files` input of the release workflow. A reusable workflow can check out its own commit with `job.workflow_sha` instead, which needs no rewrite under `.github/workflows/`. A caller that still passes `pin-files` must drop it, since `v2` now rejects the input. (#58)

## 2.9.0 (2026-10-28)

- feat: Add the `pin-files` input to the release workflow. The pins of the repository in the files it lists, such as `<repository>/.github/actions/<name>@X.Y.Z`, follow each release. (#57)

## 2.8.1 (2026-10-28)

- fix: Skip `test/` and `tests/` in the root render check of the release workflow when they hold a Quarto project, as `docs/` already is. Those test fixtures failed to render without their own configuration. (#56)

## 2.8.0 (2026-10-19)

- refactor: Write the extension manifest and CITATION.cff through the release-actions presets. (#54)

## 2.7.0 (2026-10-19)

- feat: Add the `path` input to the Pages workflow, so a caller can render and deploy a Quarto project other than `docs/`. (#53)
- perf: Fetch the whole history in the Pages workflow only when it resolves the latest version tag. (#53)

## 2.6.0 (2026-10-18)

- refactor: Remove the `setup-git-user` action, which no caller uses now that every workflow takes its token from `release-actions` `token`. (#52)

## 2.5.0 (2026-10-17)

- feat: Add the `tag` and `sha` outputs to the release workflow, so a later job of the caller can work on the release. (#51)
- feat: Add the `notes-header` input to the release workflow, a template from the caller at the start of the release body. (#51)
- refactor: Let `release-actions` v1.3.0 stop a repeated or unsafe release, and drop the steps that did this in the workflows. (#51)

## 2.4.0 (2026-10-17)

- feat: Add a `quarto-version` input to the extensions updates workflow, so a caller can run the updater on the Quarto pre-release. (#50)
- feat: Title a second project release on the same day `YYYY-MM-DD (2)`, and so on, instead of repeating the date. (#50)
- refactor: Resolve tokens with the `token` action of `release-actions`, and land the version bump and the thumbnail with its `land` action.
  The version bump pull request now comes from `release/<version>`, and a `GH_TOKEN` commits as the owner of that token. (#50)

## 2.3.0 (2026-10-16)

- fix: Stop the release when GitHub cannot say whether the tag or release exists, instead of reading the error as a free version. (#48)

## 2.2.1 (2026-10-16)

- fix: The thumbnail job no longer fails after its pull request merges. (#47)

## 2.2.0 (2026-10-16)

- fix: Refuse an existing tag or release before the version bump is pushed. (#46)
- fix: Name a missing or differently written version line before the version bump. (#46)

## 2.1.0 (2026-10-16)

- feat: Release notes of this repository now come from the changelog. (#45)

## 2.0.0 (2026-08-06)

- feat!: Skip draft pull requests in the Pages workflow, and scope the release permissions per job. (#44)

## 1.0.0 (2026-08-02)

- feat: Initial release.
