library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../cloud/cloud_account.dart';
import '../l10n/generated/app_l10n.dart';
import 'feedback_client.dart';
import 'feedback_sheet.dart';

class FeedbackButton extends StatelessWidget {
  const FeedbackButton({super.key, required this.cloud, required this.id});

  final CloudAccount cloud;

  final String id;

  static double extent(BuildContext context) => BoardMetrics.of(context).bar;

  @override
  Widget build(BuildContext context) => ChromeButton(
    key: ValueKey(id),
    tooltip: AppL10n.of(context).feedbackMenu,
    icon: LucideIcons.messageSquareText,
    onPressed: () =>
        unawaited(showFeedbackSheet(context, FeedbackClient(cloud))),
  );
}
