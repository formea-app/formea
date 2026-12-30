library;

import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';

import '../l10n/generated/app_l10n.dart';

class AiActionsLeft extends StatefulWidget {
  const AiActionsLeft({super.key, required this.load});

  final Future<int?> Function()? load;

  @override
  State<AiActionsLeft> createState() => _AiActionsLeftState();
}

class _AiActionsLeftState extends State<AiActionsLeft> {
  late final Future<int?>? _left = widget.load?.call();

  @override
  Widget build(BuildContext context) => FutureBuilder<int?>(
    future: _left,
    builder: (context, answer) {
      final left = answer.data;
      if (left == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: BoardSpace.xs),
        child: Text(
          AppL10n.of(context).aiRemaining(left),
          key: const ValueKey('ai:left'),
          style: BoardType.of(
            context,
          ).footnote.copyWith(color: BoardTheme.of(context).textMuted),
        ),
      );
    },
  );
}
