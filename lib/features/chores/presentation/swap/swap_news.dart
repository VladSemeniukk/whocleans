import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../gen/locale_keys.gen.dart';
import '../../../room/presentation/room_cubit.dart';
import '../../domain/entities/chore.dart';
import '../chores_cubit.dart';

/// Figma `v2-46`: tells the user what the neighbour they have asked says,
/// while the app is open.
class SwapNews extends StatefulWidget {
  const SwapNews({super.key, required this.myId, required this.child});

  final String myId;
  final Widget child;

  @override
  State<SwapNews> createState() => _SwapNewsState();
}

class _SwapNewsState extends State<SwapNews> {
  late List<Chore>? _before = context.read<ChoresCubit>().state.chores;

  /// The chores of [now] that got an answer since [before].
  List<Chore> _answered(List<Chore>? before, List<Chore>? now) {
    final asked = {
      for (final chore in before ?? const <Chore>[])
        if (chore.swap case Swap(:final from, status: SwapStatus.asked)
            when from == widget.myId)
          chore.id: chore.swap!,
    };
    return [
      for (final chore in now ?? const <Chore>[])
        if ((asked[chore.id], chore.swap) case (final was?, final swap?)
            when swap.status != SwapStatus.asked &&
                swap.from == widget.myId &&
                swap.to == was.to &&
                swap.dueAt == was.dueAt)
          chore,
    ];
  }

  @override
  Widget build(BuildContext context) => BlocListener<ChoresCubit, ChoresState>(
    listener: (context, state) {
      final answered = _answered(_before, state.chores);
      _before = state.chores ?? _before;
      for (final chore in answered) {
        final Swap(:to, :status) = chore.swap!;
        final name = context
            .read<RoomCubit>()
            .state
            .room
            ?.members
            .where((member) => member.id == to)
            .firstOrNull
            ?.name;
        if (name == null) continue;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                (status == SwapStatus.agreed
                        ? LocaleKeys.swap_agreedNews
                        : LocaleKeys.swap_refusedNews)
                    .tr(args: [name, chore.title]),
              ),
            ),
          );
      }
    },
    child: widget.child,
  );
}
