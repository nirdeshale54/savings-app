# Savings chart app: design

Date: 24 December 2026. Status: draft for approval. Size: a project.

## Intent
An Android app in Flutter for recording savings and seeing them grow. It turns the four mockup screens (Daily, Weekly, Monthly, Box chart) into a working app.
Assumption: for the owner, family and friends. No sign-up. Each phone keeps its own records.

## Goals
- Record a saving, see it in the charts straight away, and keep it after closing or updating the app.
- Daily, weekly and monthly bar charts against a goal.
- Box chart challenge: box N is worth N x base amount.

## Not included
Accounts, cloud sync or backup, bank links, reminders, iPhone, Play Store release (possible later).

## Must not happen
Losing records on restart or update. Totals that disagree between screens.

## Approaches
1. Installable web app: quickest, no build tools, but clearing browser data can erase records.
2. Flutter Android app: true app with a natural route to the Play Store, but needs Android build tools. **Chosen by the owner.**
Native Kotlin was left out: little gain for simple charts, and no route to iPhone.

## Screens and rules
Items marked (proposed) were not discussed and can be changed.

**Money and dates** (proposed): whole rupees, shown as "Rs 12,000". Entry amount 1 to 1,000,000. Dates use the phone's local date. Weeks start on Sunday. No future dates.

**Charts** (Daily, Weekly, Monthly tabs)
- Last 7 days, 6 weeks, 6 months, including the current one. Empty periods show as zero.
- Heading total is the sum of the bars shown. Tap a bar to see its date and amount.
- Goal line. Defaults Rs 400 a day, 2,800 a week, 12,000 a month, each editable (proposed). A bar is "Goal met" when amount >= goal, and the current goal applies to past periods too.
- "Average" and "met X of Y" cover only the bars shown and use only finished periods, from the period of the earliest entry. With none, show a dash. "Best" is the highest bar shown.

**Add saving** (proposed): amount and date (today by default).

**History** (proposed): list of entries, newest first, with delete and a confirm step. To correct a mistake, delete and add again.

**Box chart** (Daily 30, Weekly 52, Monthly 12 boxes)
- Box N = N x base. Base defaults to Rs 50 (proposed: editable per tab, locked while any box in that tab is ticked).
- The boxes are a challenge counter, not calendar days: box 5 can be ticked at any time.
- (proposed) Ticking a box adds a saving of that amount dated today, so it appears in the charts. Unticking removes that saving. Deleting it in History unticks the box.
- Shows amount saved, boxes done and target (base x count x (count + 1) / 2).
- (proposed) "Start again" clears that tab's boxes after a confirm step. Savings already recorded stay in the charts and History.

**Empty app:** starts with no records. The mockups' sample amounts are not shipped.

**Look:** follow the mockups (teal #0b5d52, light background #f4f6f5, amber dashed goal line, touch targets of at least 44 px). Navigation: Charts, Box chart, History. English only.

## Data
- Entry: id, amount, date, and for box entries the tab, box number and round.
- Settings: three goals, three base amounts, current round per tab.
- Stored on the phone. A box is ticked when an entry exists for its tab, number and current round.

## Building and delivery
- Flutter cannot be downloaded or an APK built in the workspace used for this design (its network blocks Flutter, pub.dev and Google's Android hosts). (proposed) Build the APK with GitHub Actions in a GitHub repository; building on the owner's computer is the alternative.
- Sign every release with the same key, kept outside the repository (as a GitHub secret for Actions). A different key forces an uninstall, which erases records. (proposed) The owner creates the key and keeps the master copy and a backup, because a GitHub secret cannot be read back.
- Uninstalling the app can erase records; say so to the people who get it.

## Tests
Automated: date grouping (week and month edges), totals, averages, box tick/untick/delete/start again. Manual on a phone: install, restart, update over the old version with records kept.

## Left to the builder
Storage package, chart drawing, state management, project layout, minimum Android version.
