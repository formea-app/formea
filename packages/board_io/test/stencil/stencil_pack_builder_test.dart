library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_io/src/stencil/ids_lock.dart';
import 'package:board_io/src/stencil/pack_document.dart';
import 'package:board_io/src/stencil/recipe_bundle.dart';
import 'package:board_io/src/stencil/recipe_names.dart';
import 'package:board_io/src/stencil/stencil_pack_builder.dart';
import 'package:board_io/src/stencil/stencil_recipe.dart';
import 'package:board_io/src/stencil/stencil_source.dart';
import 'package:board_io/src/stencil/svg_issue.dart';
// ignore: implementation_imports
import 'package:board_shapes/src/stencil/stencil_pack.dart';
import 'package:test/test.dart';

StencilRecipe _recipe({Map<String, String> renames = const {}}) =>
    StencilRecipe.fromJson({
      'id': 'aws',
      'name': 'AWS',
      'notice': 'Trademarks of their owner.',
      'source': {
        'name': 'Icons',
        'url': 'https://example.com',
        'release': {'from': r'_(\d{2})(\d{2})(\d{4})/', 'format': r'$3-$1-$2'},
      },
      'keys': [
        [r'_\d{8}/', '/'],
      ],
      'categories': {
        'groups': 'Groups',
        'Compute': 'Compute',
        'IoT': 'Internet of Things',
        'Internet-of-Things': 'Internet of Things',
      },
      'files': [
        {
          'match': r'^Icons_\d+/Arch_([^/]+)/64/Arch_(.+)_64\.svg$',
          'category': r'$1',
          'name': r'$2',
          'keywords': ['aws', r'$1'],
        },
        {'match': r'^Icons_\d+/', 'skip': true},
        {
          'match': r'^legacy/([a-z_]+)\.svg$',
          'category': 'groups',
          'name': r'$1',
          'case': 'title',
        },
      ],
      'names': [
        ['[-_]+', ' '],
        [r'\bsql\b', 'SQL'],
      ],
      'ids': [
        ['^(AWS|Amazon) ', ''],
      ],
      'renames': renames,
    });

Uint8List _svg(String shade, {int size = 10}) => Uint8List.fromList(
  utf8.encode(
    '<svg viewBox="0 0 64 64"><rect width="$size" height="$size" '
    'fill="#$shade"/></svg>',
  ),
);

StencilSourceFile _f(String path, String shade, {int size = 10}) =>
    StencilSourceFile(path, _svg(shade, size: size));

List<StencilSourceFile> _release1() => [
  _f('Icons_07312026/Arch_Compute/64/Arch_AWS-Lambda_64.svg', 'ff9900'),
  _f('Icons_07312026/Arch_Compute/64/Arch_Amazon-EC2_64.svg', 'ff9901'),
  _f('Icons_07312026/Arch_Compute/32/Arch_Amazon-EC2_32.svg', 'ff9901'),
  _f('Icons_07312026/Arch_IoT/64/Arch_AWS-IoT-Core_64.svg', '00aa00'),
  _f(
    'Icons_07312026/Arch_Internet-of-Things/64/Arch_AWS-IoT-Events_64.svg',
    '00aa01',
  ),
  _f('Icons_07312026/Arch_Compute/64/Arch_Amazon-Elasticsearch_64.svg', 'abc'),
  _f('legacy/cloud_sql.svg', '123456'),
  _f('legacy/region_and_zone.svg', '123457'),
  _f('README.svg.txt', '000000'),
  StencilSourceFile(
    'Icons_07312026/Arch_Compute/64/Arch_Broken_64.svg',
    Uint8List.fromList(utf8.encode('<svg')),
  ),
  StencilSourceFile(
    'Icons_07312026/Arch_Compute/64/Arch_With-Text_64.svg',
    Uint8List.fromList(
      utf8.encode(
        '<svg viewBox="0 0 64 64"><rect width="5" height="5"/>'
        '<text>Hi</text></svg>',
      ),
    ),
  ),
  _f('other/unrelated.svg', 'ffffff'),
];

StencilBuild _build(
  List<StencilSourceFile> files, {
  IdsLock? lock,
  PackDocument? previous,
  StencilRecipe? recipe,
}) => const StencilPackBuilder().build(
  recipe: recipe ?? _recipe(),
  files: files,
  lock: lock,
  previous: previous,
);

Map<String, String> _idsByName(PackDocument p) => {
  for (final s in p.stencils) s.name: s.id,
};

void main() {
  group('a first build', () {
    test('derives ids, names, categories and keywords from the recipe', () {
      final b = _build(_release1());
      final p = b.pack;
      expect(p.id, 'aws');
      expect(p.sourceRelease, '2026-07-31');
      expect(p.notice, 'Trademarks of their owner.');
      expect(p.categories, ['Groups', 'Compute', 'Internet of Things']);
      expect(_idsByName(p), {
        'Cloud SQL': 'aws.cloudSQL',
        'Region and Zone': 'aws.regionAndZone',
        'Amazon EC2': 'aws.ec2',
        'Amazon Elasticsearch': 'aws.elasticsearch',
        'AWS Lambda': 'aws.lambda',
        'With Text': 'aws.withText',
        'AWS IoT Core': 'aws.iotCore',
        'AWS IoT Events': 'aws.iotEvents',
      });
      final iot = p.stencils.where((s) => s.name.contains('IoT'));
      expect(iot.map((s) => s.category).toSet(), {2}, reason: 'merged');
      final lambda = p.stencils.firstWhere((s) => s.id == 'aws.lambda');
      expect(lambda.keywords, ['aws', 'compute']);
      expect(lambda.width, 64);
      expect(lambda.art, hasLength(1));
    });

    test('reports skipped, unmatched, failed and findings', () {
      final r = _build(_release1()).report;
      expect(r.svgFiles, 11, reason: 'the .txt file is not an SVG');
      expect(r.skippedByRecipe, 1);
      expect(r.unmatched, ['other/unrelated.svg']);
      expect(r.failed.single.path, endsWith('Arch_Broken_64.svg'));
      expect(r.icons, 8);
      expect(r.iconsWithUnsupported, 1);
      expect(r.issueCounts[SvgIssueKind.text], 1);
      expect(r.newIds, hasLength(8));
      expect(r.toText(), contains('Icons: 8'));
    });

    test('the lock records every icon by stable key, without artwork', () {
      final lock = _build(_release1()).lock;
      expect(lock.pack, 'aws');
      expect(
        lock.entries.map((e) => e.key),
        contains('Icons/Arch_Compute/64/Arch_AWS-Lambda_64.svg'),
        reason: 'the release date is not part of the key',
      );
      final text = lock.encode();
      expect(text, isNot(contains('<svg')));
      expect(text, isNot(contains('rect')));
      expect(IdsLock.decode(text).encode(), text);
    });

    test('the same drawing filed twice under one name is kept once', () {
      final b = _build([
        ..._release1(),
        _f('Icons_07312026/Arch_IoT/64/Arch_AWS-Lambda_64.svg', 'ff9900'),
      ]);
      expect(b.report.duplicateIcons, hasLength(1));
      expect(b.pack.stencils.where((s) => s.name == 'AWS Lambda').length, 1);
    });

    test('a name that gives a taken id gets a number, reported', () {
      final b = _build([
        ..._release1(),
        _f('Icons_07312026/Arch_IoT/64/Arch_AWS-Lambda_64.svg', 'ff0000'),
      ]);
      expect(b.report.collisions.single, startsWith('aws.lambda2'));
    });
  });

  group('ids.lock across releases', () {
    test('a rebuild with nothing changed gives the same ids and lock', () {
      final first = _build(_release1());
      final second = _build(_release1(), lock: first.lock);
      expect(second.lock.encode(), first.lock.encode());
      expect(_idsByName(second.pack), _idsByName(first.pack));
      expect(second.report.newIds, isEmpty);
    });

    test('moved, renamed, redrawn, removed and returning files', () {
      final first = _build(_release1());
      final release2 = [
        _f('Icons_11302026/Arch_IoT/64/Arch_AWS-Lambda_64.svg', 'ff9900'),
        _f(
          'Icons_11302026/Arch_Compute/64/Arch_Amazon-OpenSearch_64.svg',
          'abc',
        ),
        _f(
          'Icons_11302026/Arch_Compute/64/Arch_Amazon-EC2-New_64.svg',
          '0000ff',
        ),
        _f('Icons_11302026/Arch_IoT/64/Arch_AWS-IoT-Core_64.svg', '00aa00'),
        _f('legacy/cloud_sql.svg', '123456'),
        _f('legacy/region_and_zone.svg', '123457'),
        _f('Icons_11302026/Arch_Compute/64/Arch_With-Text_64.svg', '999999'),
      ];
      final recipe = _recipe(
        renames: {
          'Icons/Arch_Compute/64/Arch_Amazon-EC2_64.svg':
              'Icons/Arch_Compute/64/Arch_Amazon-EC2-New_64.svg',
        },
      );
      final second = _build(
        release2,
        lock: first.lock,
        previous: first.pack,
        recipe: recipe,
      );
      final ids = _idsByName(second.pack);
      expect(ids['AWS Lambda'], 'aws.lambda');
      expect(ids['Amazon OpenSearch'], 'aws.opensearch');
      expect(ids['Amazon EC2 New'], 'aws.ec2New');
      expect(second.lock.aliases, {
        'aws.elasticsearch': 'aws.opensearch',
        'aws.ec2': 'aws.ec2New',
      });
      expect(second.report.newlyLegacy, ['aws.iotEvents']);
      final retired = second.pack.stencils.singleWhere(
        (s) => s.id == 'aws.iotEvents',
      );
      expect(retired.legacy, isTrue);
      expect(retired.art, isNotEmpty, reason: 'artwork from the previous');
      expect(second.report.legacyDrawn, 1);

      final runtime = StencilPack.decode(second.pack.encode());
      expect(runtime.resolve('aws.elasticsearch')?.id, 'aws.opensearch');
      expect(runtime.resolve('aws.ec2')?.id, 'aws.ec2New');
      expect(runtime.resolve('aws.iotEvents')?.legacy, isTrue);
      expect(
        runtime.library.shapes.map((s) => s.id),
        isNot(contains('aws.iotEvents')),
      );

      final third = _build(
        [
          ...release2.where((f) => !f.path.contains('OpenSearch')),
          _f('Icons_01012027/Arch_IoT/64/Arch_AWS-IoT-Events_64.svg', '00aa01'),
          _f(
            'Icons_01012027/Arch_Compute/64/Arch_Amazon-OpenSearch-Service_64.svg',
            'abc',
          ),
        ],
        lock: second.lock,
        previous: second.pack,
        recipe: recipe,
      );
      expect(_idsByName(third.pack)['AWS IoT Events'], 'aws.iotEvents');
      expect(third.lock.legacy, isEmpty);
      expect(third.lock.aliases, {
        'aws.elasticsearch': 'aws.opensearchService',
        'aws.ec2': 'aws.ec2New',
        'aws.opensearch': 'aws.opensearchService',
      }, reason: 'alias chains resolve in one step');
    });

    test('without the previous pack, retired ids are listed without art', () {
      final first = _build(_release1());
      final second = _build(
        _release1().where((f) => !f.path.contains('IoT-Events')).toList(),
        lock: first.lock,
      );
      expect(second.report.legacyWithoutArt, ['aws.iotEvents']);
      expect(second.lock.legacy.single.id, 'aws.iotEvents');
      expect(second.pack.stencils.any((s) => s.id == 'aws.iotEvents'), isFalse);
    });
  });

  group('recipes', () {
    test('JSON round trip and the bundle the app ships', () {
      final recipe = _recipe();
      final again = StencilRecipe.fromJson(recipe.toJson());
      expect(again.toJson(), recipe.toJson());
      final lock = _build(_release1()).lock;
      final bundle = StencilRecipeBundle.decode(
        StencilRecipeBundle(recipe, lock).encode(),
      );
      expect(bundle.recipe.toJson(), recipe.toJson());
      expect(bundle.lock.encode(), lock.encode());
      expect(
        StencilRecipeBundle.decode(
          jsonEncode({'recipe': recipe.toJson()}),
        ).lock.entries,
        isEmpty,
      );
      expect(
        () => StencilRecipeBundle(recipe, const IdsLock.empty('gcp')),
        throwsFormatException,
      );
    });

    test('the direct download: absent means none, only https entries', () {
      expect(_recipe().directDownloads, isEmpty);
      expect(_recipe().usage, isNull);
      Map<String, Object?> withSource(Map<String, Object?> source) => {
        ..._recipe().toJson(),
        'source': source,
      };
      final direct = StencilRecipe.fromJson(
        withSource({
          'url': 'https://example.com/icons',
          'directDownload': [
            'https://example.com/a.zip',
            'https://example.com/b.zip',
          ],
          'usage': 'Use these icons in architecture diagrams.',
        }),
      );
      expect(direct.directDownloads, [
        'https://example.com/a.zip',
        'https://example.com/b.zip',
      ]);
      expect(direct.usage, 'Use these icons in architecture diagrams.');
      expect(StencilRecipe.fromJson(direct.toJson()).toJson(), direct.toJson());
      for (final bad in <Object?>[
        'https://example.com/a.zip',
        ['http://example.com/a.zip'],
        ['/a.zip'],
        ['https://'],
        [42],
      ]) {
        expect(
          () => StencilRecipe.fromJson(withSource({'directDownload': bad})),
          throwsFormatException,
          reason: '$bad',
        );
      }
    });

    test('invalid recipes are rejected with a reason', () {
      for (final bad in <Object?>[
        null,
        <String, Object?>{'name': 'x', 'files': []},
        {
          'id': 'Bad',
          'name': 'x',
          'files': [
            {'match': 'a'},
          ],
        },
        {'id': 'x', 'name': 'x', 'files': <Object?>[]},
        {
          'id': 'x',
          'name': 'x',
          'files': [
            {'match': '('},
          ],
        },
        {
          'id': 'x',
          'name': 'x',
          'names': [
            ['only one'],
          ],
          'files': [
            {'match': 'a'},
          ],
        },
      ]) {
        expect(
          () => StencilRecipe.fromJson(bad),
          throwsFormatException,
          reason: '$bad',
        );
      }
    });

    test('names, keywords and ids', () {
      final r = _recipe();
      expect(deriveStencilId(r, 'AWS Lambda'), 'aws.lambda');
      expect(
        deriveStencilId(r, 'Amazon Simple Storage Service (S3)'),
        'aws.simpleStorageServiceS3',
      );
      expect(deriveStencilId(r, '¿?'), 'aws.icon');
      expect(
        recipeKeyword(' Networking-Content_Delivery '),
        'networking content delivery',
      );
      expect(
        recipeCategoryName('Front-End-Web-Mobile'),
        'Front End Web Mobile',
      );
      expect(
        recipeDisplayName(
          r,
          'region_and_zone_of_the_api',
          'x/y.svg',
          titleCase: true,
        ),
        'Region and Zone of the Api',
      );
      expect(recipeDisplayName(r, '___', 'dir/file-name.svg'), 'file-name');
      expect(
        expandTemplate(r'$1-$2-$$-$9', RegExp('(a)(b)').firstMatch('ab')!),
        r'a-b-$-',
      );
    });
  });
}
