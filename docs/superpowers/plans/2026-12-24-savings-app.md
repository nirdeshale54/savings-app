# Savings Chart App Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** An Android app that records savings and shows them as daily, weekly and monthly bar charts and a box chart challenge.

**Architecture:** Pure Dart logic (periods, totals) under a `ChangeNotifier` controller, which saves all data as one JSON document. Screens only read the controller and call its methods.

**Tech Stack:** Flutter (stable channel), `shared_preferences`, hand-drawn bar chart widgets (no chart package), GitHub Actions.

**Spec:** `docs/superpowers/specs/2026-12-24-savings-app-design.md`

## Global Constraints

- Android only. English only. No account, network or cloud features. No sample data.
- Whole rupees, shown with Indian grouping: `Rs 12,000`, `Rs 1,00,000`. Entry amount 1 to 1,000,000.
- Local dates, no future dates. Weeks start on Sunday.
- Default goals: 400 daily, 2800 weekly, 12000 monthly. Default base: 50. Boxes: 30, 52, 12.
- Colours: teal `#0b5d52`, below goal `#8fc7bb`, background `#f4f6f5`, goal line dashed `#b45309`. Touch targets at least 44 px.
- Application ID `com.savingschart.app` (never change it after the first install).
- Signing key never enters the repository.
- The design workspace cannot download Flutter. Every `flutter` command runs in GitHub Actions (push, then read the run) or on the owner's computer. Never report a test as passing without that output.
- Every commit ends with the session's attribution lines.

## Review Focus

1. A box tapped twice quickly: ends unticked with no duplicate or orphan entry (Task 3).
2. Stored data that cannot be read: show an error and never overwrite it (Task 3).
3. App left open past midnight, then resumed: "today" and the charts move to the new day (Task 4).
4. Amount typed as `1,000`, `0`, empty, `12.5` or `1000001`: commas accepted, the rest refused with a message (Task 4).
5. Large system font: the 52-box grid and chart labels do not overflow (Task 5).

---

### Task 1: Project, tests in CI, signed APK

**Files:** Create `savings_app/` (`flutter create --platforms=android --org com.savingschart --project-name app`), `.github/workflows/build.yml`, `.gitignore`, `savings_app/README.md`; modify `savings_app/android/app/build.gradle.kts`; test `savings_app/test/smoke_test.dart`.

**Interfaces:** Produces the Dart package name `app`, and a workflow that runs `flutter analyze`, `flutter test`, then uploads an APK.

The owner's computer or the first CI run must generate the `flutter create` files. In CI-only mode, use a one-off manual workflow that runs `flutter create` and commits the result.

- [ ] **Step 1:** Create the repository and project as above. `.gitignore` covers `*.jks`, `*.keystore`, `key.properties`.
- [ ] **Step 2:** Write the smoke test:

```dart
testWidgets('app starts', (tester) async {
  await tester.pumpWidget(const MaterialApp(home: Text('Savings')));
  expect(find.text('Savings'), findsOneWidget);
});
```

- [ ] **Step 3:** Owner creates the key, keeps two copies, and adds repository secrets `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`. README lists these steps:
  `keytool -genkeypair -v -keystore savings.jks -keyalg RSA -keysize 2048 -validity 10000 -alias savings`
- [ ] **Step 4:** Release signing in Gradle reads `android/key.properties`, and the build fails if it is missing (no debug-key fallback).
- [ ] **Step 5:** Workflow: checkout, Java 17 (temurin), `subosito/flutter-action` stable, `flutter pub get`, `flutter analyze`, `flutter test`, write the keystore and `key.properties` from secrets, `flutter build apk --release --build-number=${{ github.run_number }}`, upload `app-release.apk`.
- [ ] **Step 6:** Push. Expected: run is green and the APK installs on the phone.
- [ ] **Step 7:** Commit `chore: set up app and signed APK build`.

### Task 2: Models, money format, periods

**Files:** Create `lib/models.dart`, `lib/format.dart`, `lib/logic/periods.dart`; tests `test/format_test.dart`, `test/periods_test.dart` (paths under `savings_app/`).

**Interfaces (Produces):**
- `enum Period { daily, weekly, monthly }` with `int get barCount` (7, 6, 6) and `int get boxCount` (30, 52, 12)
- `BoxRef(Period tab, int number, int round)`
- `Entry(String id, int amount, DateTime date, {BoxRef? box})`, `toJson()`, `Entry.fromJson(Map<String, dynamic>)`; date stored `yyyy-MM-dd`
- `String rupees(int amount)`
- `DateTime periodStart(Period p, DateTime day)`
- `List<Bar> buildBars(List<Entry> entries, Period p, DateTime today)`, oldest first; `Bar(DateTime start, int total)`
- `Summary summarize(List<Bar> bars, Period p, int goal, DateTime? firstEntry, DateTime today)`; `Summary(int total, int best, int? average, int met, int finished)`

- [ ] **Step 1:** Write failing tests:

```dart
expect(rupees(12000), 'Rs 12,000');
expect(rupees(100000), 'Rs 1,00,000');
expect(periodStart(Period.weekly, DateTime(2026,12,24)), DateTime(2026,12,20));
expect(periodStart(Period.weekly, DateTime(2026,12,20)), DateTime(2026,12,20));
expect(periodStart(Period.monthly, DateTime(2026,12,24)), DateTime(2026,12,1));
final entries = [Entry('a', 500, DateTime(2026,12,22)), Entry('b', 100, DateTime(2026,12,24))];
final bars = buildBars(entries, Period.daily, DateTime(2026,12,24));
expect(bars.map((b) => b.total), [0,0,0,0,500,0,100]);
final s = summarize(bars, Period.daily, 400, DateTime(2026,12,22), DateTime(2026,12,24));
expect([s.total, s.best, s.average, s.met, s.finished], [600,500,250,1,2]);
final none = summarize(buildBars([], Period.daily, DateTime(2026,12,24)), Period.daily, 400, null, DateTime(2026,12,24));
expect([none.average, none.finished], [null,0]);
// month bars across a year boundary
expect(buildBars([], Period.monthly, DateTime(2027,1,31)).first.start, DateTime(2026,8,1));
```

- [ ] **Step 2:** Run `flutter test`. Expected: fail, symbols undefined.
- [ ] **Step 3:** Implement. Step dates with the `DateTime(y, m, d - n)` constructor, not `Duration`. Average is rounded.
- [ ] **Step 4:** Run `flutter test`. Expected: pass.
- [ ] **Step 5:** Commit `feat: add savings models and period totals`.

### Task 3: Storage and controller

**Files:** Create `lib/data/store.dart`, `lib/state/savings_controller.dart`; test `test/controller_test.dart`.

**Interfaces:**
- Consumes: Task 2.
- Produces:
  - `AppData(List<Entry> entries, Map<Period,int> goals, Map<Period,int> bases, Map<Period,int> rounds)`
  - `abstract class SavingsStore { Future<AppData> load(); Future<void> save(AppData data); }`; `PrefsStore` (key `savings_v1`); `MemoryStore` for tests. Unreadable data throws `FormatException`.
  - `SavingsController(SavingsStore store, {DateTime Function() now}) extends ChangeNotifier`: `load()`, `entries` (newest first), `today`, `loadError`, `goal(p)`, `base(p)`, `addSaving(int amount, DateTime date)`, `deleteEntry(String id)`, `toggleBox(Period p, int n)`, `isTicked(p, n)`, `boxSaved(p)`, `boxDone(p)`, `boxTarget(p)`, `bool isBaseLocked(p)`, `Future<bool> setBase(p, int)`, `setGoal(p, int)`, `startAgain(p)`. All mutations return `Future`.

- [ ] **Step 1:** Write failing tests (`c` is a loaded controller, today 2026-12-24):

```dart
await c.toggleBox(Period.daily, 2);
expect([c.entries.single.amount, c.boxSaved(Period.daily), c.isTicked(Period.daily, 2)], [100,100,true]);
expect(await c.setBase(Period.daily, 80), false);
await c.deleteEntry(c.entries.single.id);
expect(c.isTicked(Period.daily, 2), false);

await c.toggleBox(Period.daily, 3);
await c.startAgain(Period.daily);
expect([c.entries.length, c.boxDone(Period.daily)], [1,0]);

expect(c.boxTarget(Period.weekly), 68900);

final before = c.entries.length;
await Future.wait([c.toggleBox(Period.monthly, 1), c.toggleBox(Period.monthly, 1)]);
expect([c.entries.length, c.isTicked(Period.monthly, 1)], [before,false]);

expect(() => c.addSaving(0, c.today), throwsArgumentError);
expect(() => c.addSaving(10, DateTime(2026,12,25)), throwsArgumentError);
// data survives a new controller on the same store
// corrupt stored text: load() sets loadError, and the text is unchanged
// a failing save leaves entries as they were and rethrows
```

- [ ] **Step 2:** Run `flutter test`. Expected: fail.
- [ ] **Step 3:** Implement. Change memory before awaiting the save, chain saves in order, and roll back if one fails. While `loadError` is set, refuse all mutations.
- [ ] **Step 4:** Run `flutter test`. Expected: pass.
- [ ] **Step 5:** Commit `feat: save savings and box ticks on the phone`.

### Task 4: Charts screen and Add saving

**Files:** Create `lib/ui/charts_screen.dart`, `lib/ui/bar_chart.dart`, `lib/ui/add_saving_sheet.dart`, `lib/ui/theme.dart`; modify `lib/main.dart`; test `test/charts_screen_test.dart`.

**Interfaces:** Consumes Task 3. Produces `ChartsScreen(SavingsController c)`, `int? parseAmount(String text)`, `ThemeData appTheme()`.

- [ ] **Step 1:** Write failing tests:

```dart
expect(parseAmount('1,000'), 1000);
for (final bad in ['', '0', '12.5', '1000001', 'abc']) { expect(parseAmount(bad), null); }
// empty app: shows 'Rs 0' and a dash for the average
// add 500 through the sheet: heading 'Rs 500'
// Weekly tab: heading still 'Rs 500', goal text contains 'Rs 2,800'
// tap a bar: its date and amount are shown
// edit goal to 600: goal text contains 'Rs 600'
// advance the fake clock one day and send AppLifecycleState.resumed: today's bar is 0
```

- [ ] **Step 2:** Run `flutter test`. Expected: fail.
- [ ] **Step 3:** Implement following the mockup layout: tabs, total card, chart, Average and Best, "Add saving" button. Chart scale is `max(goal, best)`. The sheet has amount and date (default today, latest today), with error text `Enter a whole amount from 1 to 10,00,000`. Tapping the goal text edits the goal. Show `loadError` in place of the screen.
- [ ] **Step 4:** Run `flutter test`. Expected: pass.
- [ ] **Step 5:** Commit `feat: add charts screen`.

### Task 5: Box chart screen

**Files:** Create `lib/ui/box_screen.dart`; test `test/box_screen_test.dart`.

**Interfaces:** Consumes Task 3, `appTheme()`. Produces `BoxScreen(SavingsController c)`.

- [ ] **Step 1:** Write failing tests:

```dart
// Daily shows 30 boxes; box 30 reads '1,500'; target 'Rs 23,250'
// tap box 2: 'Rs 100 saved'; tap again: 'Rs 0 saved'
// base edit is disabled while a box is ticked
// 'Start again' asks to confirm; Cancel keeps ticks; confirm clears them
// Weekly tab at TextScaler.linear(2.0) on 360x640: tester.takeException() is null
```

- [ ] **Step 2:** Run `flutter test`. Expected: fail.
- [ ] **Step 3:** Implement: columns 5, 6, 3; scrollable grid; boxes at least 48 high; label and amount scale down to fit.
- [ ] **Step 4:** Run `flutter test`. Expected: pass.
- [ ] **Step 5:** Commit `feat: add box chart`.

### Task 6: History, navigation, release check

**Files:** Create `lib/ui/history_screen.dart`; modify `lib/main.dart`, `savings_app/README.md`; test `test/history_test.dart`.

**Interfaces:** Consumes Tasks 3 to 5. Produces `HistoryScreen(SavingsController c)` and a bottom `NavigationBar`: Charts, Box chart, History.

- [ ] **Step 1:** Write failing tests:

```dart
// empty: 'No savings yet'
// two entries listed newest date first
// delete asks to confirm; Cancel keeps; Delete removes
// deleting a box entry unticks that box on the Box chart tab
```

- [ ] **Step 2:** Run `flutter test`. Expected: fail.
- [ ] **Step 3:** Implement. README gains install steps and the warning that uninstalling can erase records.
- [ ] **Step 4:** Push. Expected: analyze and tests pass, APK uploaded.
- [ ] **Step 5:** On a phone: install, add a saving, force stop and reopen, install a newer build over it. Expected: records remain.
- [ ] **Step 6:** Commit `feat: add history and navigation`.
