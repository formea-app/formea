import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  test('create, add a diagram, read, export and undo', () async {
    final h = Harness();
    final created = await h.call('create_document', {
      'title': 'Login flow',
      'kind': 'diagram',
    });
    final path = created['path']! as String;
    expect(path, 'Login flow.formea');
    expect(created['kind'], 'diagram');

    final drawn = await h.call('add_diagram', {
      'path': path,
      'title': 'Login',
      'nodes': [
        {'id': 'user', 'label': 'User', 'shape': 'actor'},
        {'id': 'form', 'label': 'Login form'},
        {'id': 'ok', 'label': 'Valid?', 'shape': 'diamond'},
        {'id': 'db', 'label': 'Accounts', 'shape': 'cylinder'},
        {'id': 'odd', 'label': 'Mystery', 'shape': 'hexagon-of-doom'},
      ],
      'edges': [
        {'from': 'user', 'to': 'form'},
        {'from': 'form', 'to': 'ok', 'label': 'submit'},
        {'from': 'ok', 'to': 'db', 'label': 'yes'},
        {'from': 'ok', 'to': 'nowhere'},
      ],
    });
    expect((drawn['nodes']! as Map).keys, ['user', 'form', 'ok', 'db', 'odd']);
    expect(drawn['connectors'], hasLength(3));
    expect(drawn['ignoredEdges'], 1);
    expect(drawn['changed'], isTrue);
    expect(drawn['undoSteps'], 2);

    final nodes = await h.nodes(path);
    expect(nodes, hasLength(8));
    final byText = {for (final n in nodes) n['text']: n};
    expect(byText['User']!['shape'], 'uml.actor');
    expect(byText['Valid?']!['shape'], 'basic.diamond');
    expect(byText['Mystery']!['shape'], 'basic.rect');
    final submit = byText['submit']!;
    expect(submit['kind'], 'connector');
    expect(submit['from'], {'node': (drawn['nodes']! as Map)['form']});
    expect(
      byText['Login form']!['y']! as num,
      greaterThan(byText['User']!['y']! as num),
    );

    final svg = await h.call('export_document', {
      'path': path,
      'format': 'svg',
    });
    expect(svg['svg'], startsWith('<svg'));
    expect(svg['svg'], contains('Login form'));
    expect(svg.containsKey('saved'), isFalse);

    final pdf = await h.call('export_document', {
      'path': path,
      'format': 'pdf',
    });
    expect(pdf['saved'], 'Login flow.pdf');
    expect(
      h.file('Login flow.pdf').readAsBytesSync().take(5),
      '%PDF-'.codeUnits,
    );

    final undone = await h.call('undo', {'path': path});
    expect(undone['undid'], 'add_diagram');
    expect(undone['undoSteps'], 1);
    expect(await h.nodes(path), isEmpty);

    final gone = await h.call('undo');
    expect(gone['undid'], 'create_document');
    expect(h.file(path).existsSync(), isFalse);
    expect(await h.refusal('undo'), contains('nothing to undo'));
  });

  test('the diagram is one transaction in the saved document', () async {
    final h = Harness();
    final path = await h.create('One step', kind: 'diagram');
    final before = BoardCodec.decode(h.file(path).readAsBytesSync()).document;
    await h.call('add_diagram', {
      'path': path,
      'nodes': [
        {'id': 'a', 'label': 'A', 'group': 'Left'},
        {'id': 'b', 'label': 'B', 'group': 'Right'},
      ],
      'edges': [
        {'from': 'a', 'to': 'b'},
      ],
    });
    final after = BoardCodec.decode(h.file(path).readAsBytesSync());
    expect(after.document.allNodes.length - before.allNodes.length, 5);
    expect(after.skippedNodes, 0);
    expect(after.manifest.generator, startsWith('formea-mcp/'));
    expect(after.manifest.title, 'One step');
    expect(
      after.document.allNodes.whereType<ShapeNode>().where(
        (n) => n.shape == 'net.zone',
      ),
      hasLength(2),
    );
  });

  test('a notebook takes pages and typed text down the page', () async {
    final h = Harness();
    final created = await h.call('create_document', {
      'title': 'Biology',
      'kind': 'notebook',
      'paper': 'ruled.wide',
    });
    final path = created['path']! as String;
    final pages = created['pages']! as List<Object?>;
    expect(((pages.single! as Map)['paper']! as Map)['template'], 'ruled.wide');

    final title = await h.call('add_text', {
      'path': path,
      'text': 'Cells',
      'style': 'title',
    });
    final body = await h.call('add_text', {
      'path': path,
      'text': 'The cell is the basic unit of life. ' * 6,
    });
    expect(title['fitsPage'], isTrue);
    expect(body['y']! as num, greaterThan(title['y']! as num));
    expect(body['x'], title['x']);

    final added = await h.call('add_page', {
      'path': path,
      'paper': 'grid.small',
    });
    expect(added['page'], 2);
    final second = await h.call('add_text', {
      'path': path,
      'page': 2,
      'text': 'Second page',
    });
    expect(second['page'], 2);
    expect(await h.nodes(path, page: 2), hasLength(1));
    expect(await h.nodes(path), hasLength(2));

    final read = await h.call('read_document', {'path': path, 'page': 2});
    final listed = (read['pages']! as List<Object?>)
        .cast<Map<String, Object?>>();
    expect(listed[1]['paper'], containsPair('template', 'grid.small'));
    expect(read['kind'], 'notebook');
  });
}
