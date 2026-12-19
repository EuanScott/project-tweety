# Security Policy

## Supported versions

This is a playground project with no releases. Only the latest commit on `main` gets security fixes.

## Reporting a vulnerability

Do not open a public issue for a vulnerability.

Report it privately through GitHub:

1. Go to the [Security tab](https://github.com/EuanScott/project-tweety/security) of this repository.
2. Select **Report a vulnerability**.
3. Describe the problem, the affected files or dependency, and the steps to reproduce it.

Only the maintainer can read the report. You and the maintainer can discuss the fix in the same private advisory.

## What to expect

This project has one maintainer, who works on it in spare time. The maintainer aims to reply within 7 days. The reply
says whether the report is accepted. The advisory credits you, unless you ask for no credit.

## Scope

In scope: the code in this repository, its dependencies and its GitHub Actions workflows.

Out of scope: the Firebase API keys in these files:

- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
- `lib/core/firebase/firebase_options.constants.dart`

Firebase client keys are not secrets. Each key is restricted to this app's identity, as
[ADR-0013](docs/decisions/0013-firebase-config-committed-with-restricted-keys.md) records. Report a key only if you can
use it from outside this app.

## How the project protects its dependencies

### Vulnerability scanning

The [Security workflow](.github/workflows/security.yml) runs
[OSV-Scanner](https://google.github.io/osv-scanner/). It runs on every push to
`main`, on every pull request, and every Monday. It compares each
`pubspec.lock` and the iOS Swift package lockfiles with the Open Source
Vulnerabilities ([OSV](https://osv.dev/)) database. The weekly run finds
vulnerabilities that were published after the code last changed. The results
go to the repository Security tab.

The scan does not cover the Android Gradle dependencies. OSV-Scanner reads only
Gradle lockfiles, and the Android build has none.

### Dependency updates

[Dependabot](.github/dependabot.yml) proposes updates every week for pub (the
app, both packages, and the design system example), Gradle, and GitHub
Actions. Dependabot waits 7 days after a version is published. A compromised
release is usually found and removed in that time.

Each workflow action is pinned to an exact commit, not to a version tag.
Someone can move a tag to different code. Nobody can move a commit. Each
workflow gives its GitHub token read access only. It adds write access only
where a job needs it.

### OpenSSF Scorecard

The Open Source Security Foundation (OpenSSF) Scorecard badge in the README
grades how the project is run. It checks practices such as pinned
dependencies, token permissions, a security policy, and dependency updates.
The expected score is about 6 to 7 out of 10.

Two checks score low on purpose:

- **Code-Review** scores 0. It counts changes that a second person approved in
  a pull request.
- **Branch-Protection** scores low. It wants `main` to require pull requests
  and reviews.

This project has one maintainer, who commits directly to `main` (see
[How changes reach `main`](CONTRIBUTING.md#how-changes-reach-main)). A pull
request with no second reviewer adds work but no review. The project accepts
the lower score.

[ADR-0018](docs/decisions/0018-supply-chain-security-checks-in-ci.md) explains
the design.
