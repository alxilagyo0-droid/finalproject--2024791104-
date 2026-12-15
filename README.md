# Nischal Kitchen — Recipe Explorer 🍳

A Flutter-based recipe exploration application developed for the **Mobile App Design (Semester 2026-2)** final project.

Nischal Kitchen allows users to discover recipes, browse meals by category, search for dishes, view complete cooking instructions, and save their favorite recipes directly on their device.

Recipe information and food images are powered by [TheMealDB API](https://www.themealdb.com/).

| | |
|---|---|
| **Developer** | Nischal Poudel |
| **Student ID** | 2024791104 |
| **Application Name** | Nischal Kitchen |
| **Platform** | Flutter / Android / iOS |
| **Course** | Mobile App Design · Semester 2026-2 |
| **Technology** | Dart, Flutter, REST API |
| **Recipe API** | TheMealDB |

---

## 1. Project Overview

Nischal Kitchen is a modern recipe discovery application designed to make cooking easier and more accessible. Users can explore different food categories, search for specific recipes, view ingredients and cooking instructions, and save their favorite meals for future reference.

The application uses Flutter for its user interface and TheMealDB API to retrieve real-time recipe information.

### Main Features

- **Recipe Categories:** Browse different food categories with images and names.
- **Recipe Details:** View complete recipes, including ingredients, measurements, and cooking instructions.
- **Search Functionality:** Search for meals by their names.
- **Favorites:** Save favorite recipes locally on the device.
- **Bottom Navigation:** Easily switch between Home, Search, and Favorites.
- **Random Recipe:** Discover a random meal.
- **Dark Mode:** Switch between light and dark themes.
- **Area Filtering:** Explore recipes from different countries.
- **YouTube Integration:** Open recipe videos using YouTube links.
- **Pull to Refresh:** Refresh recipe information easily.
- **Offline Favorites:** Access previously saved recipes without an internet connection.

## 2. Application Screens

The application contains the following main screens:

### Home Screen
Displays food categories in a grid layout and provides options to explore recipes by country or discover a random meal.

### Meal List Screen
Displays recipes belonging to the selected food category, including meal images and names.

### Recipe Detail Screen
Shows complete recipe information, including:
- Recipe image and name
- Food category and country
- Ingredients and measurements
- Cooking instructions
- Favorite option
- YouTube video link

### Search Screen
Allows users to search for recipes by entering meal names. Displays an appropriate message when no matching recipes are found.

### Favorites Screen
Displays recipes saved by the user and allows them to access their favorite meals again.

## 3. Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development |
| Dart | Programming language |
| TheMealDB API | Recipe data and food images |
| HTTP | API communication |
| Shared Preferences | Local favorite storage |
| URL Launcher | Opening YouTube links |
| Material Design | Application user interface |
| Git & GitHub | Version control and project hosting |

## 4. API Integration

The application uses TheMealDB public API.

**Base URL:**

`https://www.themealdb.com/api/json/v1/1`

The following endpoints provide recipe information:

| Function | API Endpoint |
|---|---|
| Get all categories | `/categories.php` |
| Get meals by category | `/filter.php?c=Seafood` |
| Get complete recipe | `/lookup.php?i=52772` |
| Search recipes | `/search.php?s=chicken` |
| Get random meal | `/random.php` |
| Filter by country | `/filter.php?a=Italian` |

The application processes API responses using Dart models to organize recipe information and display it in the user interface.

## 5. Project Structure

The project follows a structured Flutter architecture to keep the application organized and maintainable.

```text
lib/
│
├── main.dart
├── app_config.dart
├── app_theme.dart
│
├── models/
│   ├── category.dart
│   └── meal.dart
│
├── services/
│   ├── meal_api.dart
│   ├── favorites_storage.dart
│   └── favorites_controller.dart
│
├── screens/
│   ├── main_shell.dart
│   ├── home_screen.dart
│   ├── meal_list_screen.dart
│   ├── meal_detail_screen.dart
│   ├── search_screen.dart
│   └── favorites_screen.dart
│
└── widgets/
    ├── meal_card.dart
    ├── state_views.dart
    ├── favorites_scope.dart
    └── about_dialog.dart

assets/
├── images/
└── branding/

test/
```

## 6. Favorite Recipe Storage

Nischal Kitchen uses Shared Preferences to save favorite recipes locally.

When a user selects the favorite heart icon, the application saves the selected recipe information on the device.

The application uses JSON serialization to store recipe data, including ingredients and instructions.

Saved recipes remain available after closing and reopening the application.

## 7. Error Handling

The application includes error-handling features to improve reliability and user experience.

- Loading indicators while fetching recipe information.
- Error messages when API requests fail.
- Retry buttons when network requests encounter errors.
- Empty-state messages when no recipes are available.
- Image loading and error handling.
- Local favorite storage for offline access.

## 8. How to Run the Application

Make sure Flutter and Dart are installed on your computer.

Clone the repository:

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

Open the project folder:

```bash
cd YOUR_PROJECT_FOLDER
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

Check the Flutter environment:

```bash
flutter doctor
```

Run tests:

```bash
flutter test
```

Analyze the project:

```bash
flutter analyze
```

## 9. Development and Version Control

Git and GitHub are used to manage the development process and maintain project history.

The project is developed through multiple stages, with meaningful commits documenting important changes.

Examples of development commits:

1. Initialize Flutter project.
2. Create application structure.
3. Add category and meal models.
4. Integrate TheMealDB API.
5. Implement home screen.
6. Add recipe category navigation.
7. Implement recipe detail screen.
8. Add recipe search functionality.
9. Implement favorite recipe storage.
10. Add bottom navigation.
11. Implement loading and error handling.
12. Add dark mode functionality.
13. Add random recipe functionality.
14. Implement country-based filtering.
15. Improve application UI and user experience.
16. Update project documentation.

## 10. Future Improvements

Possible future improvements include:

- User registration and login.
- Cloud synchronization of favorite recipes.
- Personal recipe creation.
- Meal planning and weekly schedules.
- Shopping lists based on recipe ingredients.
- Nutritional information and calorie tracking.
- More advanced recipe filtering.

## 11. Credits and References

- **Recipe Data:** [TheMealDB](https://www.themealdb.com/)
- **Framework:** [Flutter](https://flutter.dev/)
- **Programming Language:** [Dart](https://dart.dev/)
- **Package Repository:** [pub.dev](https://pub.dev/)
- **Version Control:** [GitHub](https://github.com/)

---

## 12. Developer Information

**Developed by: Nischal Poudel**

**Student ID:** 2024791104

**Course:** Mobile App Design

**Semester:** 2026-2

**Project:** Nischal Kitchen — Recipe Explorer

This application was developed as an academic final project to demonstrate mobile application development skills using Flutter, Dart, REST API integration, local data storage, and modern user interface design.

**Thank you for exploring Nischal Kitchen!** 🍽️