# MVP software audit

This audit covers the automated, host-verifiable portion of Stage 7.10. Device
profiling and store-release checks remain intentionally outside this stage.
On 2026-08-10, `flutter analyze` completed without findings and the serial full
suite completed with 186 passing tests.

## Performance gates

- The Today domain projection is exercised with 500 active habits and 100,000
  historical entries and must finish within 500 ms. Entries and pause periods
  are indexed by habit once before schedule and streak evaluation.
- Habit-history paging is exercised against 500 habits and 100,000 persisted
  entries and must finish within three seconds, including its reactive query and
  a paged query.
- Backup parsing rejects archives and individual JSON documents above 100 MiB,
  avoiding unbounded in-memory inspection.
- Cold launch below three seconds, completion feedback below 100 ms, and native
  widget/notification behavior require profiling on representative Android and
  iOS hardware and are part of the owner's device acceptance pass.

## Privacy-log gates

- Production builds use `NoopAppLogger`; local diagnostics exist only in debug
  builds.
- Log events are a closed enum of stable codes, so user-provided names, notes,
  file contents, and exception messages cannot become event names.
- Metadata accepts only allow-listed numeric or boolean operational fields.
  Identifiers, strings, unknown keys, and error details are redacted; only the
  exception runtime type is retained.
- The audit test supplies a habit identifier, note, password, and exception
  message and asserts that none reaches the log sink.

Run `flutter test test/core/foundation_services_test.dart
test/features/today/application/today_dashboard_performance_test.dart
test/features/history/data/habit_history_performance_test.dart` and
`flutter analyze` to repeat the focused gates. Run
`flutter test --concurrency=1` for the complete deterministic suite; serial
execution prevents the 100,000-row fixtures from starving widget animation
clocks on constrained development hosts.
