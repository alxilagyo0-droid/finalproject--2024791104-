# Sashank Kitchen — Recipe Explorer

A Flutter app for the **Mobile App Design (Semester 2026-2)** final project.
Browse recipes by category, search meals by name, read the full recipe, and keep
favorites on the device. Recipe data and images come from
[TheMealDB](https://www.themealdb.com/).

| | |
|---|---|
| **Student** | Kc Sashank |
| **Student ID** | 2024591089 |
| **App name** | Sashank Kitchen (berry theme, custom “SK” launcher icon) |
| **Course** | Mobile App Design · Semester 2026-2 |
| **Repository** | `mobile-app-final- 2024591089` |

## Screenshots

Captured on the Android emulator (Pixel 10 Pro XL) with the berry theme.

| Home — categories + area chips | Recipe detail | Favorites — saved on the device |
|---|---|---|
| <img src="docs/screenshots/home.png" width="240" alt="Home screen with category grid and area chips" /> | <img src="docs/screenshots/detail.png" width="240" alt="Recipe detail with ingredients, measures and instructions" /> | <img src="docs/screenshots/favorites.png" width="240" alt="Favorites tab listing saved recipes" /> |

---

## 1. Features

### Required features (all implemented)

| Requirement | Where it lives | Notes |
|---|---|---|
| Home screen with all categories in a grid (image + name) | `lib/screens/home_screen.dart` | 2-column `SliverGrid`, tap opens the meal list; area chips on top |
| Meal list for a category (thumbnail + name) | `lib/screens/meal_list_screen.dart` | `filter.php?c=<category>` |
| Meal detail: image, name, category, area, ingredients + measures, instructions | `lib/screens/meal_detail_screen.dart` | `lookup.php?i=<id>`; ingredients are paired with their measures |
| Search screen with a clear "nothing found" message | `lib/screens/search_screen.dart` | Debounced search, `search.php?s=<query>` |
| Favorite heart on the detail screen, saved across restarts | detail screen + `lib/services/favorites_controller.dart` | `shared_preferences`, saved as JSON |
| Favorites screen listing saved meals | `lib/screens/favorites_screen.dart` | Newest favorite first |
| Bottom navigation bar: Home, Search, Favorites | `lib/screens/main_shell.dart` | `NavigationBar` + `IndexedStack` (keeps tab state) |
| Loading indicator, readable error message + Retry, never a red screen | `lib/widgets/state_views.dart` | Every screen handles loading / error / empty |
| Typed models with `fromJson` (no raw maps in widgets) | `lib/models/category.dart`, `lib/models/meal.dart` | `Category`, `Meal`, `Ingredient` |
| All API calls in one service class | `lib/services/meal_api.dart` | `MealApi` |
| Personalization: app name, theme, About with name/ID/photo | `lib/app_config.dart`, `lib/app_theme.dart`, `lib/widgets/about_dialog.dart` | Tap the ⓘ icon in the app bar |
| Works after `flutter pub get` with no changes | `pubspec.yaml` | `http`, `shared_preferences`, `url_launcher` are declared |

### Bonus features (optional extensions) implemented

1. **Random Meal button** — the *Random* button on the Home screen calls
   `random.php` and opens the recipe (`MealApi.fetchRandomMeal`).
2. **Dark mode switch** — moon/sun icon in the app bar (`ThemeMode`, light and
   dark `ThemeData` built from one seed color).
3. **YouTube button** — "Watch on YouTube" on the detail screen opens
   `strYoutube` with `url_launcher` (external app/browser).
4. **Pull-to-refresh** — on the Home screen (grid or area list) and on the meal
   list (`RefreshIndicator`).
5. **Filter meals by area** — the chip row on the Home screen
   (Italian, Japanese, Mexican, Indian, American, French, Thai, Chinese,
   British, Greek) calls `filter.php?a=<area>` through
   `MealApi.fetchMealsByArea`, with its own loading, error + Retry and empty
   states. "All categories" returns to the grid.
6. **Favorites work offline** — the whole meal (ingredients and instructions) is
   stored, not only the id, so saved recipes can still be opened without a
   network connection. Damaged entries are skipped instead of crashing.
7. **Custom launcher icon** — berry “SK” icon generated for all Android
   densities (`mipmap-*/ic_launcher.png`) and every iOS `AppIcon` size; the
   1024 px master is kept in `assets/branding/app_icon.png`.

Not implemented: saving the dark-mode choice between sessions (the app follows
the phone setting until you toggle the moon icon).

---

## 2. How the screens connect

```
MainShell (bottom navigation)
├── HomeScreen ──────► MealListScreen ──────► MealDetailScreen
│   (category grid    │   (meals in category)     (full recipe, heart)
│    or area filter)  └──────────────────────► MealDetailScreen
├── SearchScreen ────────────────────────────► MealDetailScreen
└── FavoritesScreen ─────────────────────────► MealDetailScreen
```

`MealDetailScreen` accepts a short list result (id, name, thumbnail) and loads
`lookup.php` itself when the ingredients are missing. That is why the same
detail screen works from Home, Search, Favorites, and the Random button.

---

## 3. Project structure

```
lib/
  main.dart                     App widget, theme mode, FavoritesScope
  app_config.dart               App name, student name, student ID  ← personalize
  app_theme.dart                Light and dark ThemeData
  models/
    category.dart               Category.fromJson
    meal.dart                   Meal.fromJson / toJson, Ingredient
  services/
    meal_api.dart               All HTTP calls + friendly MealApiException
    favorites_storage.dart      shared_preferences read/write (JSON strings)
    favorites_controller.dart   ChangeNotifier: favorites list + persistence
  screens/
    main_shell.dart             Bottom navigation shell
    home_screen.dart            Category grid, area chips, Random button
    meal_list_screen.dart       Meals in one category
    meal_detail_screen.dart     Recipe, heart, YouTube button
    search_screen.dart          Search + empty/error states
    favorites_screen.dart       Saved meals
  widgets/
    meal_card.dart              Row card: thumbnail + name
    state_views.dart            LoadingView, ErrorView, EmptyView
    favorites_scope.dart        InheritedNotifier for the controller
    about_dialog.dart           Name, student ID, photo, course
assets/images/profile.jpg       Your photo, shown in the About dialog
assets/branding/app_icon.png    1024 px master copy of the launcher icon
docs/screenshots/               Screenshots used in this README
test/                           Unit + widget + full-flow tests
```

---

## 4. API endpoints used

Base URL: `https://www.themealdb.com/api/json/v1/1` (public test key `1`)

| Purpose | Endpoint | Method in `MealApi` |
|---|---|---|
| All categories | `/categories.php` | `fetchCategories()` |
| Meals in a category | `/filter.php?c=Seafood` | `fetchMealsByCategory(category)` |
| Full meal details | `/lookup.php?i=52772` | `fetchMealById(id)` |
| Search by name | `/search.php?s=chicken` | `searchMeals(query)` |
| Random meal | `/random.php` | `fetchRandomMeal()` |
| Meals from one area (bonus) | `/filter.php?a=Italian` | `fetchMealsByArea(area)` |

`filter.php` and `search.php` return only `idMeal`, `strMeal`, and
`strMealThumb`, so the detail screen calls `lookup.php` for the recipe.
`/search.php` returns `{"meals": null}` when nothing matches — `MealApi`
turns that into an empty list, and the Search screen shows
"No meals found …".

### Error handling

`MealApi` converts every failure into one `MealApiException` with a readable
message:

* timeout after 20 s → "The request took too long…"
* non-200 status → "The server returned an error (500)…"
* bad JSON → "The recipe data could not be read."
* socket/offline error → "Could not connect to TheMealDB. Check your internet connection."

Screens catch it, store it in `_error`, and render `ErrorView` with a **Retry**
button. Images use `errorBuilder`/`loadingBuilder`, so a broken image URL never
shows a red box.

---

## 5. How favorites are stored

1. `MealDetailScreen` calls `FavoritesScope.of(context).toggle(meal)`.
2. `FavoritesController` (a `ChangeNotifier`) adds/removes the meal, notifies
   listeners (every screen updates), then writes the list with
   `FavoritesStorage`.
3. `FavoritesStorage` converts each `Meal` to JSON with `toJson()` and stores a
   `List<String>` under the key `favorite_meals_v1` in `shared_preferences`.
4. If saving fails, the controller restores the previous list and the screen
   shows "Could not update favorites."
5. On the next launch, `main.dart` calls `favorites.load()`, so the Favorites
   tab is filled again before the user opens it.

No state-management package is used: `setState` plus one small
`ChangeNotifier`/`InheritedNotifier` pair.

---

## 6. Run the project

```bash
flutter --version          # Flutter 3.47.7 / Dart 3.13.5
flutter pub get
flutter run                # Android or iOS emulator, emulator needs internet
```

Run the tests:

```bash
flutter test               # 19 tests: models, favorites, widgets, full app flow
flutter analyze            # no errors or warnings
```

The tests use a fake `http.Client`, so they work without internet.

---

## 7. Personalize it before submitting

Everything personal is in two places:

1. **`lib/app_config.dart`**

   ```dart
   const String appName = 'Sashank Kitchen';
   const String studentName = 'Kc Sashank';
   const String studentId = '2024591089';   
   const String courseName = 'Mobile App Design · Semester 2026-2';
   ```

   Change `appName` and it updates the app bar, the About dialog, and
   `MaterialApp.title`. The student ID is the only placeholder left.

2. **App name shown under the launcher icon**

   * `android/app/src/main/AndroidManifest.xml` → `android:label="Sashank Kitchen"`
   * `ios/Runner/Info.plist` → `CFBundleDisplayName` and `CFBundleName` =
     `Sashank Kitchen`

3. **Your photo** — replace `assets/images/profile.jpg` with your own photo
   (square crop, e.g. 512×512). Keep the same file name; the asset is already
   declared in `pubspec.yaml`.

4. **The color theme** — in `lib/app_theme.dart`:

   ```dart
   seedColor: const Color(0xFFB3261E),   // berry red
   ```

   Light and dark themes are generated from this single color.

5. **The launcher icon** — already generated from the berry “SK” design. To
   change it, edit `assets/branding/app_icon.png` (1024×1024, no transparency),
   then overwrite `android/app/src/main/res/mipmap-*/ic_launcher.png`
   (48/72/96/144/192 px) and every file in
   `ios/Runner/Assets.xcassets/AppIcon.appiconset/` (sizes are in the file
   names, e.g. `Icon-App-60x60@3x.png` = 180 px).

After changing the app name, you may also update the Android/iOS project name if
you like, but it is not required. Do **not** rename the Dart package or the
project folder unless you also re-run the project setup — the label and title
are enough.

---

## 8. Commit history

The repository is built in small, meaningful commits (one feature each), for
example:

1. Create Flutter project
2. Add Category and Meal models with fromJson
3. Add MealApi service for TheMealDB endpoints
4. Show categories in a grid on the home screen
5. Show meals for a selected category
6. Show the full recipe with ingredients and instructions
7. Add search screen with debounce and empty state
8. Save favorites with shared_preferences
9. Add Favorites tab and bottom navigation
10. Add loading, error and retry states everywhere
11. Add About dialog, theme and app name
12. Add random meal, dark mode, YouTube link and pull-to-refresh
13. Add unit and widget tests
14. Write README and exam guide
15. Use the student photo in the About dialog
16. Rename the app to Sashank Kitchen and switch to the berry theme
17. Add area filtering with chips on the Home screen
18. Add a custom launcher icon
19. Add app screenshots to the README

Keep committing after every change you make on top of this.

---

## 9. Before you submit (checklist)

- [ ] Filled in the student ID (`lib/app_config.dart`)
- [x] Name, photo, app name, theme, launcher icon, area filter — done
- [x] Screenshots in `docs/screenshots/` and referenced above
- [ ] Chose your own app name and color theme
- [ ] `flutter analyze` shows no errors
- [ ] `flutter test` passes
- [ ] Cloned your repo into a fresh folder, ran `flutter pub get` and
      `flutter run` there
- [ ] `build/`, `.dart_tool/`, `.idea/`, `local.properties` are **not** on GitHub
- [ ] At least 10 meaningful commits
- [ ] README lists the bonus features you actually implemented

---

## 10. Credits

* Recipe data and images: [TheMealDB](https://www.themealdb.com/)
* Packages: `http`, `shared_preferences`, `url_launcher`
* Built for educational purposes as a university course project.

`EXAM_GUIDE.md` in this repository explains every file and lists practice
modification tasks for exam day.
