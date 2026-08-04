# HabitQuest

HabitQuest is a private, playful, offline-first habit tracker for Android and
iOS. The application is being implemented incrementally from the product and
UI/UX specifications, with every completed feature validated and committed as
an atomic change.

## Current foundation

The Flutter entry point initializes framework and platform error boundaries
before mounting the application. Development builds surface uncaught errors in
the local debug console; release builds do not emit potentially private data.
The source tree follows the feature-first boundaries documented in
[`docs/architecture.md`](docs/architecture.md).
Riverpod composes replaceable application services and gates the first product
screen on explicit asynchronous initialization.

## Development

```sh
flutter pub get
flutter analyze
flutter test
```

Run the same generation, formatting, analyzer, and test gate used by CI:

```sh
./tool/validate.sh
```
