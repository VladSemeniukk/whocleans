import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/widgets/failure_view.dart';
import 'session_cubit.dart';
import 'session_state.dart';
import 'widgets/intro.dart';

/// While the app finds out who is using it.
class StartPage extends StatelessWidget {
  const StartPage({super.key});

  @override
  Widget build(BuildContext context) =>
      switch (context.watch<SessionCubit>().state) {
        SessionFailed(:final failure) => FailurePage(
          failure,
          onRetry: context.read<SessionCubit>().retry,
        ),
        _ => const Intro(),
      };
}
