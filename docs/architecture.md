# Архітектура

Clean Architecture (три шари) + Cubit + код за фічами. Бекенд: Firebase.

## Шари

```
presentation  ──►  domain  ◄──  data
 (Cubit, UI)     (чистий Dart)  (Firebase, DTO)
```

| Шар | Що містить | Що заборонено |
|---|---|---|
| **domain** | entities, інтерфейси репозиторіїв, use cases | Flutter, Firebase, `json_annotation`, `data/`, `presentation/` |
| **data** | DTO, реалізації репозиторіїв | `presentation/` |
| **presentation** | сторінки, віджети, Cubit | `data/` |

Так логіка черги й балів перевіряється без телефона і без Firebase.

## Папки

```
lib/
├── main.dart              ← лише викликає bootstrap()
├── app/                   ← bootstrap, App, DI, роутер
├── core/                  ← технічне, без бізнес-логіки
│   ├── result/            ← Result, Failure
│   ├── firebase/          ← firebaseCall: винятки → Failure
│   ├── l10n/              ← мова телефона
│   └── ui/                ← тема, спільні віджети, тексти помилок
├── features/<feature>/
│   ├── data/              ← dto/, *_repository_impl.dart
│   ├── domain/            ← entities/, *_repository.dart, usecases/
│   ├── presentation/      ← *_page, *_cubit, *_state, widgets/
│   └── <feature>_module.dart
└── gen/                   ← згенероване
```

Папки шарів створюємо, коли в них є що покласти.

**Між фічами:** фіча не імпортує `data/` іншої, лише її `domain/`. Винятки:

- спільні віджети з `presentation/widgets/` (`PigAvatar`, `InviteCard`, `TurnCard`, `PointsText`, `BoardBuilder`, `WheelLockedCard`);
- `RoomCubit`, `ChoresCubit` і `ChoreActionCubit`: кімнату і справи показують головна, рейтинг, вкладка справ і колесо;
- `WheelGame`, `WheelStage`, `WinnerView` і `WheelDisc`: справжнє колесо крутять і в онбордингу, з вигаданими сусідами;
- `NewChorePage`: ту саму форму відкриває створення кімнати;
- `RoomRepositoryImpl` бере `ChoreDto` і `WeekDto` з `chores/data`: кімната створюється і зникає разом зі справами, однією транзакцією.

Переходи йдуть через `app/router/routes.dart`.

**Імена:** entity без суфікса (`Chore`), DTO з суфіксом (`ChoreDto`), use case з суфіксом (`CompleteChoreUseCase`).

## Сесія

`SessionCubit` один на застосунок: стежить за входом і профілем. Екрани входу й кімнати лише змінюють дані, а переходи між ними робить `app/router/session_redirect.dart` за станом сесії:

`SessionSignedOut → SessionNeedsProfile → SessionNeedsRoom → SessionInRoom`

Поки телефон не бачив онбордингу (`Onboarding.seen`), `SessionSignedOut` веде туди, а не на вхід. Без мережі Firestore мовчить про профіль, якого немає на телефоні, тому через 10 секунд `SessionCubit` сам каже `NetworkFailure`.

База даних: [database.md](database.md).

## Помилки

| Код Firebase | Failure |
|---|---|
| `unavailable`, `deadline-exceeded`, `network-request-failed`, таймаут | `NetworkFailure` |
| `unauthenticated` | `UnauthorizedFailure` |
| `permission-denied` | `ForbiddenFailure` |
| `not-found` | `NotFoundFailure` |
| `already-exists`, `aborted` | `ConflictFailure` |
| решта | `UnexpectedFailure`, деталі в лозі |

Якщо екрану нема що показати, на ньому `FailureView` або `FailurePage` («Немає звʼязку» чи «Щось пішло не так»). Помилку дії показує `failure.text` з `core/ui/failure_text.dart`.

```dart
Future<Result<Room>> findByCode(String code) => firebaseCall(() async { ... });
```

## Стан екрана

```dart
enum ChoresStatus { loading, loaded, failure }

@freezed
abstract class ChoresState with _$ChoresState {
  const factory ChoresState({
    @Default(ChoresStatus.loading) ChoresStatus status,
    @Default([]) List<Chore> chores,
    Failure? failure,
  }) = _ChoresState;
}
```

Навігацію і снекбари робить `BlocListener`, а не Cubit. Сторінку понад ~200 рядків ділимо на `widgets/`.

## Теми

Кольори беремо лише через `context.colors` (токени `AppColors`, названі як змінні у Figma), шрифти через `AppTextStyles`. `AppPalette` і `Color(0x...)` в екранах не пишемо. Кольорові іконки малює `ThemedSvg`: він сам підставляє токени.

Зараз тема одна, світла. Щоб додати другу (неон, у Figma це режим `Dark` тих самих змінних):

1. `AppColors.neon` поруч із `AppColors.light`: компілятор не дасть забути жоден токен.
2. `AppTheme.neon = _build(AppColors.neon, Brightness.dark)`.
3. В `app.dart`: `darkTheme: AppTheme.neon` і `themeMode` з налаштувань профілю.

Екрани при цьому не змінюються.

## DI

| Що | Як |
|---|---|
| Репозиторії | `registerLazySingleton` |
| Use cases, Cubit | `registerFactory` |

Кожна фіча має `register<Feature>(GetIt sl)`, усі вони викликаються в `app/di.dart`.
