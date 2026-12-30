import 'dart:io';

import 'package:board_mcp/board_mcp.dart';
import 'package:test/test.dart';

void main() {
  final tools = allTools(
    ToolContext(Workspace.open(Directory.systemTemp.path)),
  );

  test('has what manifest version 0.3 requires', () {
    final m = bundleManifest(tools, platform: 'darwin');
    expect(m['manifest_version'], '0.3');
    expect(m['name'], 'formea-mcp');
    expect(m['version'], matches(RegExp(r'^\d+\.\d+\.\d+$')));
    expect(m['version'], McpBrand.version);
    expect(m['description'], isA<String>());
    expect((m['author']! as Map)['name'], isNotEmpty);
    final server = m['server']! as Map;
    expect(server['type'], 'binary');
    expect(server['entry_point'], 'server/formea-mcp');
  });

  test('the program gets the chosen folder as --dir and nothing '
      'else', () {
    final m = bundleManifest(tools, platform: 'darwin');
    final config = (m['server']! as Map)['mcp_config']! as Map;
    expect(config['command'], r'${__dirname}/server/formea-mcp');
    expect(config['args'], ['--dir', r'${user_config.documents_folder}']);
    expect(config['env'], isEmpty);
    final asked = m['user_config']! as Map;
    expect(asked.keys, ['documents_folder']);
    final folder = asked['documents_folder']! as Map;
    expect(folder['type'], 'directory');
    expect(folder['required'], isTrue);
    expect(folder['default'], r'${DOCUMENTS}/Formea');
    expect(folder.containsKey('sensitive'), isFalse);
  });

  test('lists exactly the tools the server has, each with a short '
      'description', () {
    final m = bundleManifest(tools, platform: 'linux');
    final listed = (m['tools']! as List).cast<Map<String, Object?>>();
    expect(
      [for (final t in listed) t['name']],
      [for (final t in tools) t.name],
    );
    for (final t in listed) {
      final text = t['description']! as String;
      expect(text.length, inInclusiveRange(10, 160), reason: '${t['name']}');
    }
  });

  test('a bundle is for one platform, and Windows runs the .exe', () {
    for (final p in bundlePlatforms) {
      final m = bundleManifest(tools, platform: p);
      expect((m['compatibility']! as Map)['platforms'], [p]);
    }
    final win = bundleManifest(tools, platform: 'win32');
    expect((win['server']! as Map)['entry_point'], 'server/formea-mcp.exe');
    expect(() => bundleManifest(tools, platform: 'beos'), throwsArgumentError);
  });

  test('the version is the one of the package', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: ${McpBrand.version}\n'));
  });
}
