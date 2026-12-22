import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/submit_cubit.dart';
import '../../../room/presentation/room_cubit.dart';
import '../chores_cubit.dart';
import '../save_chore_cubit.dart';
import 'new_chore_page.dart';

/// A new chore of the room the user lives in.
class AddChorePage extends StatelessWidget {
  const AddChorePage({super.key, required this.myId, required this.onClose});

  final String myId;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final room = context.watch<RoomCubit>().state.room;
    final chores = context.watch<ChoresCubit>().state.chores;
    return BlocConsumer<SaveChoreCubit, SubmitState>(
      listenWhen: (_, state) => state.status == SubmitStatus.done,
      listener: (_, _) => onClose(),
      builder: (context, state) => NewChorePage(
        members: room?.members ?? const [],
        busy: state.busy || room == null || chores == null,
        failure: state.failure,
        onClose: onClose,
        onSubmit: (draft) => context.read<SaveChoreCubit>().create(
          roomId: room!.id,
          draft: draft,
          offset: chores!.length,
          myId: myId,
        ),
      ),
    );
  }
}
