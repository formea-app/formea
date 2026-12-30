library;

import 'package:board_ui/board_ui.dart' show BoardDensity;
import 'package:flutter/foundation.dart';

bool get touchIsPrimaryInput =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android);

BoardDensity get primaryInputDensity =>
    touchIsPrimaryInput ? BoardDensity.touch : BoardDensity.mouse;
