# Project Tweety

[![Version](https://img.shields.io/badge/dynamic/yaml?url=https%3A%2F%2Fraw.githubusercontent.com%2FEuanScott%2Fproject-tweety%2Fmain%2Fpubspec.yaml&query=%24.version&label=version&color=blue)](pubspec.yaml)
[![Flutter](https://img.shields.io/badge/dynamic/yaml?url=https%3A%2F%2Fraw.githubusercontent.com%2FEuanScott%2Fproject-tweety%2Fmain%2Fpubspec.yaml&query=%24.environment.flutter&label=flutter&logo=flutter&color=02569B)](pubspec.yaml)
[![Dart](https://img.shields.io/badge/dynamic/yaml?url=https%3A%2F%2Fraw.githubusercontent.com%2FEuanScott%2Fproject-tweety%2Fmain%2Fpubspec.yaml&query=%24.environment.sdk&label=dart&logo=dart&color=0175C2)](pubspec.yaml)
[![CI](https://github.com/EuanScott/project-tweety/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/EuanScott/project-tweety/actions/workflows/ci.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/EuanScott/project-tweety/badge)](https://scorecard.dev/viewer/?uri=github.com/EuanScott/project-tweety)
[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/16425/badge)](https://www.bestpractices.dev/projects/16425)

Project Tweety is a Flutter app for Android and iOS. You sign in with Google
and keep a Log of short entries on your device. When you ask for a Sync, the
app sends your changes to Firestore. When you sign in on another device, a
Download adds your log entries to that device. The app has light and dark themes, seven theme colours, and
three languages.

<p>
  <img src="docs/design/images/sign_in_light.png" alt="Sign-in screen in light mode: Dash wading in teal water under a daytime sky, above the Project Tweety title and a Sign in with Google button" width="300">
  &nbsp;&nbsp;
  <img src="docs/design/images/sign_in_dark.png" alt="Sign-in screen in dark mode: the same scene at night with a crescent moon and stars" width="300">
</p>

<p><sub>Sign-in screen design, light and dark. See the <a href="docs/design/visual_style.md">visual style guide</a>.</sub></p>

## Why this project exists

I use this project to try ideas and to solve problems that block me in my day
job. The app is small on purpose, so the engineering around it can be the
focus. These are the main things it tries:

- **Commit-driven versioning.** The commit message sets the version in
  `pubspec.yaml`. There is no release step. See the Architecture Decision
  Record
  [ADR-0009](docs/decisions/0009-conventional-commit-driven-versioning.md).
- **One design system for two platforms.** Each control chooses Material on
  Android and Cupertino on iOS. See the
  [`design_system` package](packages/design_system/README.md).
- **Local-first data with a manual Sync.** Log entries save to SQLite first.
  Firestore gets a change only when the person asks for a Sync.
- **Supply-chain checks for a one-person project.** See
  [`SECURITY.md`](SECURITY.md).
- **Docs that people and AI agents both use.** The main source folders
  have a `README.md` for people and an `AGENTS.md` for agents.

## Quick start

You need Flutter `3.47.8` (Dart `3.13.7`). To install Flutter, follow the
[Flutter install guide](https://docs.flutter.dev/get-started/install).

1. Get the dependencies:

   ```sh
   flutter pub get
   ```

2. Turn on the repository's git hooks. Do this once for each clone:

   ```sh
   git config core.hooksPath .githooks
   ```

3. Start the app signed in as a made-up dev Account. This works on any
   emulator or simulator, and it needs no Google sign-in and no Firebase
   setup:

   ```sh
   flutter run -t lib/main_dev.dart
   ```

4. Run the tests:

   ```sh
   flutter test
   ```

To work on real sign-in, Sync, or the Firestore rules, start from
`lib/main.dart`, the default target. The dev entrypoint and the full list of
checks are in [`CONTRIBUTING.md`](CONTRIBUTING.md).

## Find your way around

How to work on the project:

- [Contributing](CONTRIBUTING.md): the git workflow, the hooks, the versioning,
  and the full list of checks
- [Security policy](SECURITY.md): how to report a vulnerability, and the
  supply-chain checks
- [Coding standards](CODING_STANDARDS.md)
- [Glossary](GLOSSARY.md): the meaning of Log entry, Sync, Account, and the
  other domain terms

How the code is organised:

- [Source map](docs/source_map.md): where each part of the app lives
- [Core services](lib/core/README.md)
- [Storage: the SQLite database and preferences](lib/core/storage/README.md)
- [Data layer](lib/data/README.md)
- [Domain layer](lib/domain/README.md)
- [App navigation: routes, deep links, and the launch gate](lib/presentation/navigation/README.md)
- [`navigation` package](packages/navigation/README.md)
- [`design_system` package](packages/design_system/README.md) and its
  [component gallery](packages/design_system/example/README.md)

Guides and decisions:

- [Docs index](docs/README.md)
- [Testing guide](docs/testing/README.md)
- [Navigation testing](docs/testing/navigation.md)
- [Architecture Decision Records](docs/decisions/README.md)
- [Interactive architecture diagram on GitDiagram](https://gitdiagram.com/euanscott/project-tweety)
