library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';

import 'url_opener.dart';

class UrlOpenerScope extends InheritedWidget {
  const UrlOpenerScope({super.key, required this.opener, required super.child});

  final UrlOpener opener;

  static UrlOpener of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<UrlOpenerScope>()?.opener ??
      const NoUrlOpener();

  @override
  bool updateShouldNotify(UrlOpenerScope old) => !identical(old.opener, opener);
}

Future<void> openWebPage(
  BuildContext context,
  String address, {
  UrlOpener? links,
}) async {
  final opener = links ?? UrlOpenerScope.of(context);
  final notices = BoardNoticeHost.of(context);
  final url = Uri.parse(address);
  if (opener.canOpen && await opener.open(url)) return;
  unawaited(notices.show(message: address));
}
