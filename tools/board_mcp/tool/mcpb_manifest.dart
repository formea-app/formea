import 'dart:convert';
import 'dart:io';

import 'package:board_mcp/board_mcp.dart';

void main() {
  final platform = switch (Platform.operatingSystem) {
    'macos' => 'darwin',
    'windows' => 'win32',
    'linux' => 'linux',
    final other => throw UnsupportedError('No bundle for $other.'),
  };
  final tools = allTools(
    ToolContext(Workspace.open(Directory.systemTemp.path)),
  );
  stdout.writeln(
    const JsonEncoder.withIndent(
      '  ',
    ).convert(bundleManifest(tools, platform: platform)),
  );
}
