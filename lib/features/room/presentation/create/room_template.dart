import 'package:easy_localization/easy_localization.dart';

import '../../../../gen/locale_keys.gen.dart';
import '../../../chores/domain/entities/chore.dart';
import '../../../chores/domain/entities/schedule.dart';

/// A chore on the list of a new room, and whether the room takes it.
typedef TemplateChore = ({ChoreDraft draft, bool on});

/// Ready lists of chores for a new room.
enum RoomTemplate {
  dorm,
  flat,
  family;

  /// In the language of the app: from then on the titles are the room's own.
  List<TemplateChore> chores() => switch (this) {
    dorm => [
      _trash,
      _dishes,
      _stove,
      _floor,
      _bathroom,
      _off(_plants),
      _off(
        _chore(
          LocaleKeys.templates_towels,
          ChoreIcon.laundry,
          3,
          EveryDays(7),
          startsIn: 2,
        ),
      ),
      _off(_soap),
    ],
    flat => [
      _trash,
      _dishes,
      _stove,
      _floor,
      _bathroom,
      _chore(
        LocaleKeys.templates_bills,
        ChoreIcon.other,
        1,
        EveryDays(30),
        startsIn: 6,
      ),
      _vacuum,
      _chore(
        LocaleKeys.templates_windows,
        ChoreIcon.windows,
        5,
        EveryDays(30),
        startsIn: 4,
      ),
      _off(_plants),
      _off(_soap),
    ],
    family => [
      _trash,
      _dishes,
      _chore(LocaleKeys.templates_toys, ChoreIcon.other, 1, EveryDays(1)),
      _plants,
      _vacuum,
      _chore(
        LocaleKeys.templates_groceries,
        ChoreIcon.shopping,
        1,
        const AsNeeded(),
      ),
      _off(_chore(LocaleKeys.templates_pet, ChoreIcon.pet, 1, EveryDays(1))),
    ],
  };

  static TemplateChore get _trash =>
      _chore(LocaleKeys.templates_trash, ChoreIcon.trash, 1, EveryDays(2));

  static TemplateChore get _dishes =>
      _chore(LocaleKeys.templates_dishes, ChoreIcon.dishes, 3, EveryDays(1));

  static TemplateChore get _stove => _chore(
    LocaleKeys.templates_stove,
    ChoreIcon.stove,
    3,
    EveryDays(7),
    startsIn: 1,
  );

  static TemplateChore get _floor => _chore(
    LocaleKeys.templates_floor,
    ChoreIcon.floor,
    5,
    EveryDays(7),
    startsIn: 3,
  );

  static TemplateChore get _bathroom => _chore(
    LocaleKeys.templates_bathroom,
    ChoreIcon.bathroom,
    5,
    EveryDays(7),
    startsIn: 5,
  );

  static TemplateChore get _plants => _chore(
    LocaleKeys.templates_plants,
    ChoreIcon.plants,
    1,
    EveryDays(3),
    startsIn: 1,
  );

  static TemplateChore get _vacuum => _chore(
    LocaleKeys.templates_vacuum,
    ChoreIcon.vacuum,
    3,
    EveryDays(7),
    startsIn: 2,
  );

  static TemplateChore get _soap => _chore(
    LocaleKeys.templates_soap,
    ChoreIcon.shopping,
    1,
    const AsNeeded(),
  );

  static TemplateChore _off(TemplateChore chore) =>
      (draft: chore.draft, on: false);

  static TemplateChore _chore(
    String title,
    ChoreIcon icon,
    int points,
    Schedule schedule, {
    int startsIn = 0,
  }) => (
    draft: ChoreDraft(
      title: title.tr(),
      icon: icon,
      points: points,
      schedule: schedule,
      startsIn: startsIn,
    ),
    on: true,
  );
}
