The butane_flutter repository is a Dart workspace of Dart and Flutter packages under `packages/`: the Flutter plugin `butane` with its platform packages, the pure-Dart `butane_dart` and its BlueZ sibling, the harness and the grid assets pack.

- Format with `dart format`: the format check is `dart format --output=none --set-exit-if-changed .`.
- Test with `dart test`, run in a package. A test file ends in `_test.dart` and lies under a package's `test/` directory; the test of `<pkg>/lib/src/<rest>.dart` is `<pkg>/test/<rest>_test.dart` or `<pkg>/test/src/<rest>_test.dart`.
- Analyze with `dart analyze`; the lint configuration is the nearest `analysis_options.yaml`.
- The repository's gate is `tool/gate.sh`, run from the worktree's root. It runs the analysis and tests of `tool/ci.sh`, less the tests tagged `integration`. Platform code is built by its own toolchain, which the gate does not run. A build does not run it whole; the station's validation plan runs it.
- `flutter` cannot run in the station's sandbox, because its launcher writes to its own install. `tool/gate.sh` shows how to run Flutter's tests without it. `flutter test` cannot load a pure-Dart package: run `dart test` there.
- `pubspec_overrides.yaml` stays untracked and ignored; `tool/validate.sh` checks that and the repository's other invariants.
- Read `AGENTS.md` at the root before changing anything.
