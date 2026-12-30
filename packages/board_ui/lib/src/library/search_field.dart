library;

import 'package:flutter/widgets.dart';

import '../widgets/board_search_field.dart';

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.clearTooltip,
    this.autofocus = false,
  });

  final TextEditingController controller;

  final String hint;

  final String clearTooltip;

  final bool autofocus;

  @override
  Widget build(BuildContext context) => BoardSearchField(
    controller: controller,
    placeholder: hint,
    autofocus: autofocus,
    showCancel: false,
  );
}
