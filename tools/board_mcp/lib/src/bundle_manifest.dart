library;

import 'brand.dart';
import 'tools/tool.dart';

const String bundleManifestVersion = '0.3';

const List<String> bundlePlatforms = ['darwin', 'win32', 'linux'];

const String bundleFolderKey = 'documents_folder';

String bundleProgram(String platform) =>
    platform == 'win32' ? '${McpBrand.executable}.exe' : McpBrand.executable;

String _summary(String description) {
  final end = description.indexOf('. ');
  final first = end < 0 ? description : description.substring(0, end + 1);
  return first.length <= 160 ? first : '${first.substring(0, 157)}...';
}

Map<String, Object?> bundleManifest(
  List<ToolSpec> tools, {
  required String platform,
}) {
  if (!bundlePlatforms.contains(platform)) {
    throw ArgumentError.value(platform, 'platform');
  }
  final program = 'server/${bundleProgram(platform)}';
  return {
    'manifest_version': bundleManifestVersion,
    'name': McpBrand.executable,
    'display_name': McpBrand.product,
    'version': McpBrand.version,
    'description':
        'Read, create and edit ${McpBrand.product} documents (diagrams, '
        'whiteboards and notebooks) in one folder of this computer.',
    'long_description':
        'A local server: no account, no internet and no cost. The '
        'assistant reads and edits the .formea files of the one folder '
        'you choose, and nothing else. It can look at a page as a picture '
        '(to read handwriting and see photos), draw diagrams from a '
        'description or from Mermaid, add tables and sticky notes, check '
        'its own layout and export to PDF or SVG. Handwriting and '
        'pictures are protected, and every change keeps the previous '
        'version as a normal file.',
    'author': {'name': McpBrand.product, 'url': McpBrand.site},
    'homepage': McpBrand.site,
    'server': {
      'type': 'binary',
      'entry_point': program,
      'mcp_config': {
        'command': '\${__dirname}/$program',
        'args': ['--dir', '\${user_config.$bundleFolderKey}'],
        'env': <String, Object?>{},
      },
    },
    'user_config': {
      bundleFolderKey: {
        'type': 'directory',
        'title': 'Documents folder',
        'description':
            'The only folder the assistant can read and change. It is '
            'created when missing.',
        'required': true,
        'default': '\${DOCUMENTS}/${McpBrand.product}',
      },
    },
    'tools': [
      for (final t in tools)
        {'name': t.name, 'description': _summary(t.description)},
    ],
    'compatibility': {
      'platforms': [platform],
    },
    'keywords': ['diagrams', 'whiteboard', 'notebook', 'mermaid', 'local'],
  };
}
