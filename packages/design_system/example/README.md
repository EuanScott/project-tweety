# design_system component gallery

The component gallery is a Flutter web app. It shows every adaptive control in
`design_system` twice, side by side: once as Material (Android) and once as
Cupertino (iOS). Use it to check how a control looks without running the full
`project_tweety` app.

[ADR-0005](../../../docs/decisions/0005-design-system-example-app-location.md)
explains why the gallery is inside the package.

## Run the gallery

From this folder, run:

```sh
flutter pub get
flutter run -d chrome
```

The gallery is a proof of concept for development only. It has no automated
tests and no deployment. The
[component gallery spec](https://github.com/EuanScott/project-tweety/issues/15)
gives the full scope and the work that is not done yet.
