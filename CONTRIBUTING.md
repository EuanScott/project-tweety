# Contributing to Project Tweety

This guide tells you how to work on Project Tweety: how changes reach `main`,
what the git hooks do, how the version changes, and which checks to run. To
get the app running first, follow the [quick start](README.md#quick-start).

## How changes reach `main`

The project uses
[trunk-based development](https://trunkbaseddevelopment.com/). Every change
goes straight to `main`. There are no long-lived branches.

The maintainer uses
[Git Flow](https://www.gitkraken.com/learn/git/git-flow) at work, with its
separate develop and release branches. This project has one maintainer and no
releases, so those branches add steps but give nothing back. Trunk-based
development keeps `main` as the only version of the code.

How you send a change depends on your access:

- **If you have write access**, commit directly to `main`. Make each commit
  small and complete, so `main` always builds.
- **If you do not have write access**, fork the repository and open a pull
  request against `main`. The maintainer reviews it and merges it.

Dependabot also opens pull requests for dependency updates. The Architecture
Decision Record (ADR)
[ADR-0018](docs/decisions/0018-supply-chain-security-checks-in-ci.md) explains
why.

## Write Conventional Commit messages

Write every commit message as a
[Conventional Commit](https://www.conventionalcommits.org/):

```text
type(scope): subject
```

For example: `fix(navigation): forget the signed-out page after sign-out`.

The type matters, because it sets the version. See
[How the version changes](#how-the-version-changes).

## Set up a clone once

Turn on the repository's git hooks:

```sh
git config core.hooksPath .githooks
```

Git does not copy hook settings with a clone. If you skip this step, no hook
runs, and the version does not change when you commit.

## What runs when you commit

`.githooks/pre-commit` runs on every commit. First it runs the four repository
validators. These are the four `dart run tool/...` commands in
[Check your change before you push](#check-your-change-before-you-push).
Together, they check:

- the line budgets of the `AGENTS.md` files
- that the links in the Markdown files resolve
- the word budgets of the agent skills
- the structure of the ADRs
- that each Dart file name has a valid role, as
  [`CODING_STANDARDS.md`](CODING_STANDARDS.md) defines

When the commit stages Dart files, the hook then runs
`flutter analyze --no-fatal-infos` and `tool/hooks/bloc_lint.sh` on those files
only. A warning or an error blocks the commit. An info message prints, but it
does not block the commit.

`bloc lint` applies the `bloc:` rules in `analysis_options.yaml`.
`flutter analyze` ignores those rules. `bloc_tools` is a pinned development
dependency, so `flutter pub get` installs it.

To skip the hook, run `git commit --no-verify`. Continuous integration (CI) on
GitHub Actions runs the same checks on the whole project, so the build still
fails.

The hook has three limits:

- It reads the files in your working tree, not the staged versions. If you
  stage only part of a file, the hook checks the whole file as it is on disk.
- It does not report a problem in an unstaged file that your staged change
  breaks. CI finds that problem.
- It needs `dart` and `flutter` on your `PATH`. A git app with a graphical
  interface may not provide them.

## How the version changes

`pubspec.yaml` holds the version. You do not edit it by hand. After each
commit, `.githooks/post-commit` reads the Conventional Commit type and amends
the commit with the matching version bump:

| Commit type                                                      | Bump                                            |
|------------------------------------------------------------------|-------------------------------------------------|
| `feat`, `feature`                                                | minor                                           |
| `fix`, `perf`                                                    | patch                                           |
| `!` marker or `BREAKING CHANGE:` footer                          | minor while the major is `0`, otherwise major   |
| any other type (`chore`, `docs`, `refactor`, `test`, `ci`, ...)  | none                                            |

The amend has two effects:

- The commit hash that `git commit` prints is out of date. Run `git log -1` to
  get the real hash.
- `--no-verify` does not skip this hook, because git does not pass that flag to
  `post-commit`. To skip the bump, run `NO_VERSION_BUMP=1 git commit ...`.

If you change the version by hand in the same commit, the hook does not bump
it again. To set `1.0.0` or to correct a version, edit `pubspec.yaml` by hand
in the commit.

The version badge in the README reads `pubspec.yaml` from `main`. So the badge
updates when you push, with no separate release step.

[ADR-0009](docs/decisions/0009-conventional-commit-driven-versioning.md)
explains the design, including why `pre-commit` and `commit-msg` cannot do the
bump. The mapping is in `tool/hooks/bump_version.sh`.

## Check your change before you push

Run these checks from the repository root:

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze --no-fatal-infos
tool/hooks/bloc_lint.sh lib test packages
dart run tool/agent_context/validate.dart
dart run tool/skills/validate.dart
dart run tool/decisions/adr.dart check
dart run tool/naming/naming.dart check
flutter test
```

To run one test file:

```sh
flutter test test/path_test.dart
```

CI runs the same checks, except formatting. CI fails on any analysis warning,
analysis error, or bloc warning. An info message never fails the build.
[ADR-0010](docs/decisions/0010-pre-commit-analysis-and-ci-enforcement.md)
explains why.

The native Android and iOS database test needs a real device or a simulator:

```sh
flutter test integration_test/logs_sqlite_smoke.flow_test.dart -d <device-id>
```

The [testing guide](docs/testing/README.md) explains what belongs in `test/`,
`integration_test/`, and `test_driver/`.

## Run the app without sign-in

To skip Google sign-in on any emulator or simulator, start the app from the dev
entrypoint:

```sh
flutter run -t lib/main_dev.dart
```

The app opens signed in as a made-up dev Account. You need no Firebase
emulator and no extra setup.

- Log entries save to the device database as usual.
- A Sync confirms each change but sends nothing to Firestore. A Download adds
  nothing.
- Sign-out and sign-in work, without Google.

To work on real sign-in, Sync, or the Firestore rules, use `lib/main.dart`, the
default target.

The dev entrypoint runs only in debug builds. In any other build mode, it
throws an error before the app starts. You then see a blank screen and the
error in the log. Release builds start from `lib/main.dart`, which never
imports the dev code. `test/dev/dev_code_isolation.flow_test.dart` fails if any
other file in `lib/` imports `lib/dev/`.

## Generate the API docs

The project uses Dart doc comments for its API docs. To generate them:

```sh
dart doc --output doc/api
```

Then open them:

```sh
open doc/api/index.html
```

Git ignores the `doc/api/` folder.
