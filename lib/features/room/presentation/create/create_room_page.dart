import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/setup_scaffold.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../chores/domain/entities/chore.dart';
import '../../../chores/presentation/form/new_chore_page.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../domain/entities/room.dart';
import 'create_room_cubit.dart';
import 'room_chores_card.dart';
import 'room_template.dart';
import 'template_card.dart';

/// Two steps: Figma `v2-18 Шаблон кімнати`, then `v2-19 Справи кімнати`.
class CreateRoomPage extends StatefulWidget {
  const CreateRoomPage({super.key, required this.me, required this.onBack});

  final Profile me;
  final VoidCallback onBack;

  @override
  State<CreateRoomPage> createState() => _CreateRoomPageState();
}

class _CreateRoomPageState extends State<CreateRoomPage> {
  /// All of them go to the server in one write, which has a limit.
  static const _maxChores = 20;

  final _name = TextEditingController();
  var _template = RoomTemplate.dorm;
  var _named = false;

  /// Empty until the template is chosen.
  var _chores = <TemplateChore>[];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _choose(RoomTemplate template) => setState(() {
    if (template != _template) _chores = [];
    _template = template;
  });

  void _next() => setState(() {
    if (_chores.isEmpty) _chores = _template.chores();
    _named = true;
  });

  void _back() => _named ? setState(() => _named = false) : widget.onBack();

  Future<void> _addOwn() async {
    final draft = await Navigator.of(context).push<ChoreDraft>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => NewChorePage(
          members: const [],
          onClose: () => Navigator.of(context).pop(),
          onSubmit: (draft) => Navigator.of(context).pop(draft),
        ),
      ),
    );
    if (draft != null && mounted) {
      setState(() => _chores = [..._chores, (draft: draft, on: true)]);
    }
  }

  void _create() => unawaited(
    context.read<CreateRoomCubit>().create(
      name: _name.text,
      me: widget.me,
      chores: [
        for (final chore in _chores)
          if (chore.on) chore.draft,
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_named,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) _back();
    },
    child: _named ? _choresStep(context) : _templateStep(context),
  );

  Widget _templateStep(BuildContext context) => SetupScaffold(
    key: const ValueKey('template'),
    onBack: _back,
    step: 2,
    actions: [AppButton(label: LocaleKeys.common_next.tr(), onTap: _next)],
    children: [
      Text(
        LocaleKeys.templates_title.tr(),
        textAlign: TextAlign.center,
        style: AppTextStyles.hero,
      ),
      const SizedBox(height: AppSpacing.s12),
      Text(
        LocaleKeys.templates_details.tr(),
        textAlign: TextAlign.center,
        style: AppTextStyles.body.copyWith(color: context.colors.textSecondary),
      ),
      const SizedBox(height: AppSpacing.s24),
      for (final template in RoomTemplate.values)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s16),
          child: TemplateCard(
            template,
            selected: template == _template,
            onTap: () => _choose(template),
          ),
        ),
    ],
  );

  Widget _choresStep(BuildContext context) {
    final c = context.colors;
    final state = context.watch<CreateRoomCubit>().state;
    return SetupScaffold(
      key: const ValueKey('chores'),
      onBack: _back,
      step: 3,
      failure: state.failure,
      actions: [
        ValueListenableBuilder(
          valueListenable: _name,
          builder: (context, name, _) => AppButton(
            label: LocaleKeys.createRoom_create.tr(),
            kind: AppButtonKind.orange,
            busy: state.busy,
            onTap: name.text.trim().isEmpty ? null : _create,
          ),
        ),
      ],
      children: [
        Text(
          LocaleKeys.createRoom_name.tr(),
          style: AppTextStyles.label
              .weight(FontWeight.w700)
              .copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s4),
        TextField(
          controller: _name,
          autofocus: true,
          autocorrect: false,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            LengthLimitingTextInputFormatter(
              Room.maxName,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
            ),
          ],
          cursorColor: c.accentOrange,
          style: AppTextStyles.title.copyWith(color: c.textPrimary),
          decoration: InputDecoration(
            filled: true,
            fillColor: c.bgMuted,
            contentPadding: const EdgeInsets.all(AppSpacing.s16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            hintText: LocaleKeys.createRoom_nameHint.tr(),
            hintStyle: AppTextStyles.title.copyWith(color: c.textTertiary),
          ),
        ),
        const SizedBox(height: AppSpacing.s20),
        Text(LocaleKeys.createRoom_chores.tr(), style: AppTextStyles.heading),
        const SizedBox(height: AppSpacing.s4),
        Text(
          LocaleKeys.createRoom_choresDetails.tr(),
          style: AppTextStyles.caption.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s12),
        RoomChoresCard(
          chores: _chores,
          onChanged: (index, chore) =>
              setState(() => _chores = [..._chores]..[index] = chore),
        ),
        if (_chores.length < _maxChores)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => unawaited(_addOwn()),
              style: TextButton.styleFrom(
                foregroundColor: c.accentOrange,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
                textStyle: AppTextStyles.label.copyWith(fontSize: 14),
              ),
              child: Text(LocaleKeys.createRoom_addOwn.tr()),
            ),
          ),
      ],
    );
  }
}
