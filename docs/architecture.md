# Architecture

HabitQuest uses a feature-first structure with clean dependency boundaries.

```text
lib/
  app/                Application composition and navigation
  core/               Shared platform-independent contracts and utilities
  features/<feature>/
    data/              Persistence models and repository implementations
    domain/            Entities, repository contracts, and business rules
    application/       Use cases and state orchestration
    presentation/      Flutter widgets and presentation state
```

Dependencies point inward: presentation may depend on application and domain;
data may implement domain contracts; domain code must not import Flutter,
database, or platform integration packages. Cross-feature behavior is composed
at the application layer rather than through direct presentation imports.

Platform integrations live behind contracts so that domain and application
tests remain deterministic and fully offline.

Riverpod owns composition at the application boundary. Startup services are
initialized through `AppInitializer`, allowing tests to replace database,
preferences, and platform dependencies without changing product widgets.

GoRouter generates typed route helpers for the five primary destinations and
public deep links. The stateful shell preserves each destination's navigation
state, while an application-level error screen handles unknown locations.

All presentation copy is generated from English and French ARB resources.
`LocaleController` persists an explicit language selection while a null locale
continues to follow the device setting.

`ThemeController` persists system/light/dark mode, the selected accent palette,
and reduced-motion preference. Themes are built from Material 3 color schemes;
dark mode uses intentionally designed charcoal surfaces rather than inversion.

The bundled Manrope typeface and theme extensions provide shared spacing,
radii, semantic colors, and motion durations. Reusable controls live under
`core/presentation/components`; `/components` exposes an internal gallery for
manual theme, localization, and accessibility review.

Drift owns the normalized SQLite schema and migrations. Domain-facing code uses
the `LocalDatabase` transaction boundary rather than depending on a concrete
executor. Logical dates are stored independently from UTC event timestamps,
foreign keys are enabled on every connection, and reward source keys plus
habit/date entries are unique for idempotency.

The Today feature combines reactive active-habit, bounded entry, and active
pause-period streams in its application layer. `TodayDashboardService` applies
the shared schedule engine with the persisted week start, excludes satisfied
period quotas and paused occurrences, and groups due habits by preferred time
without moving their logical dates.

`TodayHabitCard` is the shared daily action surface for every tracking type.
Binary habits complete directly, avoidance habits require confirmation,
numeric habits open a validated progress sheet, and timed habits hand off to
the persisted timer. The card remains independently tappable for habit details.
Daily completion sums completed habits as one and partial numeric/timed habits
by their clamped progress ratio, excludes skipped entries from the denominator,
and counts pending or missed scheduled habits as zero.

Habit completion awards use `GamificationService` and stable source keys. Easy,
medium, and hard completions award 10, 20, and 30 XP respectively; the unique
source key makes retries idempotent. Entry, XP, and widget-refresh writes share
the same Drift transaction so a failure rolls back the entire completion.
Levels use a 100 XP internal base and cumulative rounded thresholds from
`baseXP × level^1.5`. The calculator and localized title milestones are domain
logic; the Today card only animates the resulting in-level fraction and honors
the shared reduced-motion duration.

`StreakService` evaluates historical logical dates against each habit schedule.
Unscheduled and paused dates are ignored, skips are neutral, and an unfinished
current day receives grace. Weekly/monthly quotas advance once per successful
period. Perfect-day streaks require every non-skipped scheduled occurrence;
flexible quotas participate on the date their successful completion is stored.

Daily quests are selected deterministically from locally bundled templates by
logical date and capped to the available active habits. A qualifying new habit
completion advances the persisted quest in the same transaction; completing a
quest writes its idempotent XP reward before the outer completion commits.

Achievement definitions are bundled reference data while user progress remains
separate and reactive. Completion events calculate schedule-aware habit and
perfect-day streak metrics, total completions, and level progress inside the
completion transaction. Progress is monotonic and the first unlock timestamp is
preserved, so later corrections never revoke an earned achievement.

Today observes committed level, achievement, and daily-completion state through
a transition coordinator. Celebration events are queued to prevent overlapping
dialogs; badge events persist their seen state after presentation, while level
and perfect-day events only fire on an in-session transition. Celebration
animation uses the shared motion tokens and becomes immediate in reduced-motion
mode.

Completion feedback is a platform boundary driven by persisted haptic and sound
preferences; unavailable device feedback never invalidates a successful data
write. Today exposes a localized undo action after a completed entry. Undo runs
transactionally and removes the entry, its idempotent habit XP, any qualifying
daily-quest increment/reward, and queues a widget refresh. Earned achievements
remain monotonic and are not revoked.

The monthly history calendar derives immutable day summaries from habits,
entries, pause periods, and the saved week-start preference. Each day is replayed
using only earlier entries, so a period-quota habit remains due through the
completion that satisfies its quota and disappears from later days in that
period. Completed habits count fully, numeric and timed partial entries count
proportionally, skips are excluded, and future dates remain unscored. Localized
semantic labels expose the same status conveyed by the visual indicators.
The weekly projection uses the same replay service across month boundaries.
Selecting a day loads its scheduled occurrences reactively; editing controls
are exposed only when the date falls inside the persisted all-history,
seven-day, or today-only policy, while the application service repeats that
authorization check before every write.
Habit details derive a fixed twelve-week, week-aligned heatmap from the same
logical-date schedule rules. Heatmap cells distinguish unscheduled, paused,
skipped, missed, partial, and completed dates, while the recent-entry timeline
is sourced from the habit's persisted entries and remains independent of color.
Overview statistics use one reactive SQLite projection with scalar aggregates
for active habits, completions, XP, weekly completions, and distinct activity
days. Drift invalidates the projection when any source table changes, avoiding
full entry hydration and presentation-layer counting.
Habit-level statistics are calculated alongside the heatmap: total persisted
completions, proportional twelve-week completion rate, and the schedule-aware
current streak. Skips and pauses are neutral, and numeric/timed partial entries
contribute their clamped target ratio to the completion rate.
Completion charts query only completed-entry counts for the selected date range.
The application layer fills empty dates and groups the twelve-week range into
weekly buckets; seven- and thirty-day views retain daily resolution. The chart
is code-native, theme-aware, and exposes a localized semantic summary.
Habit history queries are scoped by habit using the existing composite
habit/date index instead of filtering the global entry stream. Timeline pages
load twenty rows at a time through keyed Riverpod futures, which reuse cached
pages and keep rendering work bounded.

Local notification scheduling resolves an IANA timezone before computing the
next wall-clock occurrence, stores the resulting UTC instant only for delivery,
and asks the native plugin to repeat by local time. Android uses inexact
allow-while-idle alarms, avoiding exact-alarm permission for ordinary reminders;
boot receivers restore schedules after reboot or app replacement. Permission
prompts remain disabled during initialization and are handled by explicit UI.
Reminder payloads are versioned JSON envelopes, and localized native actions
flow through a single coordinator. Complete uses the habit's local logical date,
snooze creates a one-off replacement, and open routes through GoRouter. Unknown
or stale action payloads fail closed without mutating habit data.
Notification permission is requested only from an explicit user action. A
persisted request marker distinguishes first-run education from denial, and the
permission controller refreshes after returning from device settings. The daily
summary synchronizer schedules only when both the preference and OS permission
are enabled; otherwise it cancels the stable native notification identifier.

Home-screen widgets consume a versioned JSON snapshot containing daily progress
and per-habit display state. Database outbox jobs are coalesced into one latest
snapshot write, processed single-flight, marked complete only after the platform
channel succeeds, and retained with incremented attempts for up to five retries.
Android persists that snapshot in app-private preferences, refreshes every
installed daily-progress and single-habit widget through `AppWidgetManager`,
and renders English/French, light/dark `RemoteViews` layouts. iOS stores the
same payload in an App Group, reloads both WidgetKit timelines, and renders
localized small and medium daily-progress or single-habit views with safe empty
states. Single-habit widgets default to the first due habit from the ordered
snapshot. Android stores a selection per
widget ID through its native configuration activity and removes it with the
widget. WidgetKit uses the ordered snapshot fallback on iOS 14+, while native
preview data keeps both platform galleries useful before first sync.
External navigation uses the allow-listed `habitquest://app` scheme. Flutter's
Router receives `/today`, `/habit/:id`, `/complete/:id`, and `/quest` paths from
Android browsable intents, iOS URL dispatch, notifications, and widget taps;
unknown paths continue through the localized safe error route.
Binary-habit widget controls open the idempotent completion route. That route
revalidates type, schedule, and current logical date before the existing atomic
repository transaction records completion and gamification effects. iOS 17+
supports the secondary widget link; older iOS widgets and unsupported Android
launchers retain the whole-widget open-app action as the fallback.

Backups use a versioned `.habitquest` container. Its canonical `data.json`
sorts table and row-object keys before hashing, while `manifest.json` records
the format/app versions, UTC export instant, SHA-256 data checksum, per-table
counts, and attachment checksums. Unknown or malformed typed fields fail closed.
Exports read every owned table inside one SQLite read transaction, assemble
`manifest.json`, `data.json`, and `attachments/` into a ZIP in memory, then hand
the artifact to the operating system's save-location picker. Cancellation
creates no partial file and the app never assumes broad storage permission.
Inspection is read-only: the selected archive stays in memory, entries are
never extracted, traversal and duplicate names fail closed, and the localized
preview shows record totals, export time, and checksum status before restore is
offered. Input and individual JSON documents are capped at 100 MiB.
Only backup format version 1 is accepted. Future versions receive a distinct
localized message; inconsistent record counts, unknown root entries, undeclared
attachments, and attachment checksum mismatches are treated as malformed.
Replace-mode restore validates the complete archive before opening one SQLite
transaction, deletes child-to-parent, inserts parent-to-child, and commits only
after every row succeeds. Any constraint or decoding failure rolls the entire
database back to its pre-import contents.
Committed `.habitquest` fixtures cover valid v1, checksum-corrupt v1, and
unsupported future v2 archives. `tool/generate_backup_fixtures.dart` rebuilds
them from the production schema contracts so compatibility tests stay explicit.
Badge share cards render from an intentionally narrow DTO containing only a
localized badge title/description, rarity, and level. A repaint-boundary
renderer produces PNG bytes; habit names, notes, dates, IDs, and user data are
not accepted by the card contract.
Rendered cards can be saved through the OS document picker or shared as an
in-memory `image/png` through the native share sheet. Picker cancellation writes
nothing, filenames are explicitly supplied, and iPad callers may provide the
required share-sheet anchor rectangle.

UTC time and UUID generation are injectable so scheduling and transactions can
be deterministic in tests. Local diagnostics emit stable event codes, redact
unapproved metadata, and become a no-op in release builds. Versioned reference
data seeds localized system categories and achievement definitions exactly once.

Flutter 3.44.7 is pinned for repeatable generation. `tool/validate.sh` is the
single local and CI entry point for dependency resolution, localization and
Drift/route generation, formatting verification, analysis, and tests.
