# «Хто миє?» / Who Cleans?: правила для Claude Code

Flutter-застосунок (iOS і Android) для сусідів, які ділять хатні справи. Бекенд: Firebase, проєкт `whocleans-dd306`. Дизайн: [Figma, сторінка «v2 · BitePal-вайб»](https://www.figma.com/design/0SrZy7ufNIvFiMmi2jLkoC?node-id=22-44).

Архітектура: [docs/architecture.md](docs/architecture.md).

## Команди

```bash
flutter pub get
dart run build_runner build -d          # freezed
# LocaleKeys from uk.json; after changing assets/translations/
dart run easy_localization:generate -S assets/translations -s uk.json -f keys -O lib/gen -o locale_keys.gen.dart
dart format lib test
flutter analyze
flutter test
flutter run

# After cloning, and after adding a Firebase plugin
flutterfire configure --project=whocleans-dd306 --platforms=android,ios --android-package-name=dev.vladsemeniuk.whocleans --ios-bundle-id=dev.vladsemeniuk.whocleans --yes

# Our lint plugin, checked separately from the app
cd tools/whocleans_lints && dart analyze && dart test
```

Згенеровані файли (`*.g.dart`, `*.freezed.dart`, `*.gen.dart`) не йдуть у git.

## Правила коду

- Clean Architecture + Cubit + Feature-First: `presentation → domain ← data`.
- domain це чистий Dart: без Flutter, Firebase, `json_annotation`. Перевіряє лінт `domain_layer_imports`.
- Репозиторії повертають `Result<T>` (`Ok` / `Err(Failure)`), без винятків. Винятки Firebase ловить лише `firebaseCall` у `core/firebase`.
- Типи Firebase (`DocumentSnapshot`, `Timestamp`, `User`) і DTO не виходять за межі `data/`.
- Use case лише там, де кілька кроків або логіка клієнта. Один рядок до репозиторію викликає сам Cubit.
- Cubit за замовчуванням. Стан у `freezed` з полем `status`. У Cubit немає `BuildContext` і полів, що дублюють `state`.
- DI: `get_it`, модуль на фічу, Cubit як `registerFactory`. `sl` лише в модулях і `BlocProvider`.
- Час зберігаємо в UTC, у локальний перетворює екран.
- Тексти для користувача лише через `LocaleKeys`, у `uk.json` і `en.json`.
- Код і коментарі англійською, документація українською.

## Тести

**TDD не вимагаємо**: головне швидко зробити MVP. Тестуємо лише критичну логіку: чия черга, бали, графік, вибір колеса, правила доступу Firestore, перетворення помилок. Верстку й прості Cubit тестами не покриваємо.

## Не змінювати

- Bundle ID / applicationId `dev.vladsemeniuk.whocleans`.
- Секрети не комітимо. Репозиторій публічний: `firebase_options.dart`, `google-services.json` і `GoogleService-Info.plist` теж не в git, їх створює `flutterfire configure`.

## Обсяг MVP

Стадії: 1) стиль і навігація, 2) кімната і вхід за кодом, 3) справи, 4) колесо, 5) підготовка до сторів.

Поки не робимо: фото-доказ, заперечення, обміни, штрафи, титули, жолуді, гардероб, «Мене не буде», неон-тему, QR, пуші від сусідів.
