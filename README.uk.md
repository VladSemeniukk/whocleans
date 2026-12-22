<h1 align="center">Хто миє? 🐷</h1>

<p align="center">
  <b>Застосунок для сусідів, за яким наглядає дуже прискіплива свинка.</b><br>
  Чия черга виносити сміття? Тепер на це є відповідь.
</p>

<p align="center"><a href="README.md">English</a> · <b>Українська</b></p>

<p align="center">
  <img src="docs/images/home.png" width="200" alt="Головна: сьогодні твоя черга">
  <img src="docs/images/chores.png" width="200" alt="Справи кімнати">
  <img src="docs/images/wheel.png" width="200" alt="Колесо">
  <img src="docs/images/winner.png" width="200" alt="Колесо вирішило">
</p>

<p align="center"><sub>Це дизайн із Figma. Застосунок збираємо екран за екраном.</sub></p>

## Ідея

Четверо людей, одна кухня, і ніхто не памʼятає, хто мив посуд останнім. «Хто миє?» памʼятає:

- 🏠 **Одна кімната на всіх.** Створи її та запроси сусідів за кодом.
- 🧹 **Зрозуміла черга.** У кожної справи є графік, дедлайн і відповідальний.
- ⭐ **Бали.** Важчі справи коштують більше, тож внесок кожного видно.
- 🎡 **Колесо.** Ніхто не хоче мити казан? Хай вирішить доля.
- 🐽 **Свинка Грязнюлька.** Чим чистіше в кімнаті, тим вона щасливіша.

## План

- [x] Проєкт, Firebase, архітектура
- [x] Стиль і навігація з макета
- [ ] Кімнати і вхід за кодом
- [ ] Справи, черга й бали
- [ ] Колесо
- [ ] App Store і Google Play

Потім: фото-доказ, обміни, серії та гардероб для свинки.

## Запуск

Потрібні Flutter 3.50 і власний проєкт Firebase: його файлів налаштувань у репозиторії немає.

```bash
flutter pub get
dart run easy_localization:generate -S assets/translations -s uk.json -f keys -O lib/gen -o locale_keys.gen.dart
dart run build_runner build -d

# Обери свій проєкт Firebase; команда створить файли налаштувань
flutterfire configure --platforms=android,ios

flutter run
```

Архітектура: [docs/architecture.md](docs/architecture.md). Правила коду: [CLAUDE.md](CLAUDE.md).
