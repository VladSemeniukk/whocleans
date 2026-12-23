<h1 align="center">Who Cleans? 🐷</h1>

<p align="center">
  <b>The chore app for roommates, run by a very judgmental pig.</b><br>
  Whose turn is it to take out the trash? Now there is an answer.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white" alt="Flutter 3.50">
  <img src="https://img.shields.io/badge/Firebase-backend-FFCA28?logo=firebase&logoColor=black" alt="Firebase">
  <img src="https://img.shields.io/badge/platforms-iOS%20%7C%20Android-2EC4B6" alt="iOS and Android">
  <img src="https://img.shields.io/badge/status-early%20development-FF7A45" alt="Early development">
</p>

<p align="center"><b>English</b> · <a href="README.uk.md">Українська</a></p>

<p align="center">
  <img src="docs/images/home.png" width="200" alt="Home: your turn today">
  <img src="docs/images/chores.png" width="200" alt="Chores of the room">
  <img src="docs/images/wheel.png" width="200" alt="The wheel">
  <img src="docs/images/winner.png" width="200" alt="The wheel has decided">
</p>

<p align="center"><sub>Design from Figma. The app is being built screen by screen.</sub></p>

## The idea

Four people, one kitchen, and nobody remembers who washed the dishes last. Who Cleans? keeps the score:

- 🏠 **One room for everyone.** Create it and invite roommates with a code.
- 🧹 **Clear turns.** Every chore has a schedule, a deadline and a name on it.
- ⭐ **Points.** Harder chores are worth more, so the effort is visible.
- 🎡 **The wheel.** Nobody wants to scrub the pot? Let fate pick.
- 🐽 **Hriazniulka the pig.** The cleaner the room, the happier she is.

In Ukrainian the app is called **«Хто миє?»**, "Who's washing up?".

## Roadmap

- [x] Project, Firebase, architecture
- [x] Style and navigation from the design
- [x] Rooms and joining by code
- [x] Chores, turns and points
- [x] The wheel
- [x] Meeting the pig: the onboarding
- [ ] Fair points: roommates confirm new chores and can object
- [ ] Swaps and notifications
- [ ] Streaks and reactions
- [ ] Google Play, then the App Store

Later: photo proof and a wardrobe for the pig.

## Under the hood

Clean Architecture, split by feature: `presentation → domain ← data`.

| | |
|---|---|
| State | Cubit (`flutter_bloc`), `freezed` |
| Navigation | `go_router` |
| Dependencies | `get_it` |
| Backend | Firebase |
| Languages | Ukrainian, English (`easy_localization`) |

A [custom lint](tools/whocleans_lints) keeps the domain layer pure Dart: import Flutter or Firebase there and the analyzer complains. More in [docs/architecture.md](docs/architecture.md) (in Ukrainian).

## Run it

You need Flutter 3.50 and your own Firebase project: its config files are not in this repository.

```bash
flutter pub get
dart run easy_localization:generate -S assets/translations -s uk.json -f keys -O lib/gen -o locale_keys.gen.dart
dart run build_runner build -d

# Pick your Firebase project; creates the config files
flutterfire configure --platforms=android,ios

flutter run
```
