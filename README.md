# Лабораториска вежба 3 – Рецепти со омилени, Firebase и нотификации

Надградба на апликацијата од лабораториска вежба 2 ([TheMealDB API](https://www.themealdb.com/api.php)), изработена за предметот **Мобилни информациски системи**.

## Што е ново во лаб 3

### 1. Омилени рецепти
- На секоја картичка со рецепт има копче со срце за означување на омилен рецепт. Истото копче постои и на деталниот приказ на рецептот.
- Нов екран **„Омилени рецепти“**, отворен преку иконата со срце во AppBar, ги прикажува сите омилени рецепти во grid.
- Омилените се зачувуваат локално со `shared_preferences`, па остануваат и по затворање на апликацијата.

### 2. Firebase
- Проектот е регистриран во Firebase конзолата и поврзан со FlutterFire CLI (`flutterfire configure`), што го генерира `lib/firebase_options.dart`.
- `Firebase.initializeApp(...)` се повикува при стартување на апликацијата.

### 3. Нотификации
- **Push нотификации** со Firebase Cloud Messaging (`firebase_messaging`): апликацијата бара дозвола, го зема FCM токенот и прима пораки од Firebase конзолата во преден план, во позадина и кога е исклучена.
- **Дневен потсетник** (`flutter_local_notifications`): секој ден во избрано време (default 10:00) доаѓа нотификација „Рецепт на денот“. Времето се менува на екранот **„Потсетник“** (иконата со ѕвонче во AppBar).
- Со клик на која било нотификација се отвора **рандом рецепт на денот**.
- На екранот „Потсетник“ има копче за тест нотификација и го прикажува FCM токенот за тестирање push пораки.

### Од лаб 2
- Категории со пребарување, јадења по категорија во grid со пребарување, детален рецепт (слика, состојки, инструкции, YouTube) и рандом рецепт.

## Структура на кодот

```
lib/
├── main.dart                      # Firebase init, named routes, navigatorKey
├── firebase_options.dart          # генерирано од flutterfire configure
├── models/
│   ├── category.dart
│   ├── meal.dart                  # + toJson за зачувување на омилените
│   ├── meal_detail.dart
│   └── ingredient.dart
├── services/
│   ├── api_service.dart           # TheMealDB API
│   ├── favorites_service.dart     # омилени рецепти (ChangeNotifier + shared_preferences)
│   └── notification_service.dart  # FCM + дневен локален потсетник
├── screens/
│   ├── home.dart                  # категории
│   ├── meals.dart                 # јадења по категорија
│   ├── details.dart               # детален / рандом рецепт
│   ├── favorites.dart             # омилени рецепти
│   └── reminder.dart              # поставување на потсетникот
└── widgets/
    ├── favorite_button.dart       # копче за омилен рецепт
    ├── meal_card.dart
    ├── meal_grid.dart
    ├── category_card.dart
    ├── search_field.dart
    ├── random_recipe_button.dart
    ├── recipe_header.dart
    ├── ingredients_card.dart
    ├── instructions_card.dart
    ├── youtube_button.dart
    └── error_view.dart
```

## Стартување

```bash
flutter pub get
flutter run
```

## Screenshots

<p align="center">
  <img src="screenshots/home.png" width="19%">
  <img src="screenshots/meals_favorites.png" width="19%">
  <img src="screenshots/favorites.png" width="19%">
  <img src="screenshots/reminder.png" width="19%">
  <img src="screenshots/notification.png" width="19%">
</p>

Од лево кон десно: **Почетен екран** · **Рецепти со копче за омилени** · **Омилени рецепти** · **Потсетник** · **Нотификација**
