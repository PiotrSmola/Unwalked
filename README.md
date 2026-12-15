# Unwalked

Unwalked is an offline walking app for **Android 7.0 and later**. Pick a distance, find a loop that takes you down unfamiliar streets and see how much of the neighbourhood you have explored. The app includes a practice map and the city centres of all 18 of Poland’s provincial capitals.

<p>
  <img src="docs/screenshots/rzeszow-pin.png" width="270" alt="A planned walk in Rzeszów with the city badge pinned above the map">
  <img src="docs/screenshots/gaps.png" width="270" alt="A loop through unexplored streets on the practice map">
</p>

## Choose your language

Unwalked supports **English** and **Polish**. It follows your device language by default. If your device uses another language, the app falls back to English.

Tap the gear icon and open **Settings → Language** (**Ustawienia → Język**). Choose **English** or **Polski** to switch immediately. The app remembers your choice after you close it. Choose **System** (**Systemowy**) to follow your device again. City and street names keep their local spelling.

## Take your first walk

1. **Try the practice map.** Choose **Loop A** and tap **Simulate walk**. You can try it without GPS. Save the walk to add 1,400 m of new streets and bring coverage from 59.1% to 90.9%. Walking the same loop again adds distance but no new streets.
2. **Choose a city.** Tap the map name and select a city centre, such as **Rzeszów · Centre**. Each map has its own history. Press and hold to move the start. Tap a street segment to see its details or exclude it from future routes.
3. **Plan a loop.** Pick a distance from 300 m to 10 km. The planner looks for loops within 10% of your target and favours unexplored streets. If it finds no suitable loop, try another start or distance. Check signs and access conditions as you walk.
4. **Record your walk.** Tap **Start walk** and allow precise location access. Pause, resume or finish in the app or from the Android notification if notifications are enabled.
5. **Review the result.** Choose **Save walk** or **Discard**. You can delete saved walks in **History**. Open **Discoveries** to see your weekly goal, explorer level and badges.

## Explore nearby streets and find your way back

**Fill nearby gaps** looks for unexplored segments near your starting point. The distance you choose is a limit for the entire walk, including the return. The route can take you down a dead end and back. If there are no new streets within reach, move the start or increase the distance.

During a GPS walk, tap **Find another way back** below the map. The app plans a route to your first reliable GPS position and tries to avoid retracing your steps. It shows the distance back, how much is new and how much you have already walked. If the street layout limits your options, you may need to retrace part of the route.

Tap **Recalculate** if you leave the suggested route. **Exit return mode** keeps the walk recording.

<p>
  <img src="docs/screenshots/gps.png" width="230" alt="The blue GPS marker shows the walker outside the planned loop">
  <img src="docs/screenshots/return.png" width="230" alt="A route back to the start showing new and retraced distances">
</p>

## Review your progress

Open **History** or tap the layers icon on the map to see how your walks have changed the map.

- **Map timeline** lets you replay your walks in order, step through them one at a time or drag the slider to a particular walk.
- **Heatmap** colours each segment by how often you walked it up to that point. Tap a segment to see its count and the date you first explored it. Walking to the end of a street and back counts as two passes and one discovery.

Open **History → Reports** to see distance, new streets, active days, walking time, your longest walk and badges earned that month or year. Tap a bar on the yearly chart or a month in the list to see the daily breakdown. Each walk counts towards the local date it started.

<p>
  <img src="docs/screenshots/timeline.png" width="230" alt="Map timeline paused after the eleventh walk">
  <img src="docs/screenshots/heat.png" width="230" alt="Five colours show how often each street was walked">
  <img src="docs/screenshots/year.png" width="230" alt="Yearly distance chart, activity totals and badges earned">
</p>

The Rzeszów screenshots use simulated GPS positions and a sample history of 27 walks. A fresh installation starts with an empty history.

## Explorer levels and badges

Your **Explorer level** is separate for each map. Earn 1 XP for every 10 m of newly explored streets and another 1 XP for every 100 m walked. Partial distances carry over between walks. Level 2 starts at 100 XP and level 3 at 300 XP.

### 18 regional badges

Explore **25 distinct segments** in a city to earn its badge. You can do this over several walks. Regional badges are shared across maps. Tap another city’s badge and choose **Open city map** to plan a walk there.

![The 18 regional badges featuring landmarks and local traditions from Poland’s provincial capitals](docs/screenshots/cities.png)

### 20 classic badges

Classic badges track distance, discoveries, regular walks and coverage on each map. You can take breaks between qualifying days or weeks. The practice map starts at 59.1% coverage, so its 25% and 50% badges are already available. City maps start at zero.

[View all 20 classic badges](docs/screenshots/badges.png)

### Pin your favourites

Open **Discoveries** and tap a badge to see its requirements and your progress. Select **Pin to map** to display the badge next to the app name. On narrow screens the badges move to a separate row.

Each map has room for **up to four badges**. If all slots are full, choose which badge to replace. To free a slot, tap a pinned badge on the map and select **Unpin badge**.

<p>
  <img src="docs/screenshots/level.png" width="230" alt="Explorer level, weekly goal and classic badges">
  <img src="docs/screenshots/region.png" width="230" alt="The Rzeszów badge showing the Tadeusz Mazowiecki Bridge">
  <img src="docs/screenshots/other-city.png" width="230" alt="A badge earned in Rzeszów is also available on the Bydgoszcz map">
</p>

Walks saved before an update still count. Deleting a walk recalculates your progress and removes any pinned badges you no longer qualify for.

## Privacy and backups

Unwalked keeps raw GPS samples in a private draft until you save or discard the walk. If the app closes unexpectedly, you can recover the draft. Saved history contains matched segment IDs, timing and statistics. Signal gaps and uncertain matches can reduce the distance credited as explored. Each segment counts towards coverage once, in either direction.

In **Settings**, use **Export backup** or **Import backup** to transfer your history, preferences and pinned badges in a JSON file. The file preserves the order of your pins. It excludes raw GPS coordinates, but segment IDs can reveal where you walked. Store it securely. Import checks the file’s checksum, skips identical walks and replaces your settings with the imported preferences.

## Build and test

The project uses Flutter 3.50.3, Dart 3.14.3, JDK 21 and Android SDK 36. Run the following commands from the repository root with an Android device or emulator connected.

```bash
bash tool/check.sh
flutter run
```

The check script installs locked dependencies, generates localisation and Drift files, checks formatting, runs static analysis and executes the Flutter tests.

To build an APK after the checks, run `flutter build apk --release --no-pub`. The output is `build/app/outputs/flutter-apk/app-release.apk`. Without a configured release key, the build uses the Android debug key. Field testing and an upgrade that preserves existing walk history still need verification on a physical phone.

## Licences and project notes

- [Application licence (GPL v3)](LICENSE) · [Manrope font licence](assets/fonts/OFL.txt)
- Map data © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), distributed under [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/). See [derived databases, sources and coverage](assets/cities/README.md) for each map.
- Project notes in Polish include [test results](docs/STATUS.md), the [roadmap](docs/PLAN.md), [technical design](docs/REALIZACJA.md) and [build and signing instructions](docs/WARSZTAT.md).
