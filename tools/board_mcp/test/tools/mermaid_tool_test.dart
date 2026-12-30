import 'package:board_ai/board_ai.dart';
import 'package:test/test.dart';

import '../support/harness.dart';

void main() {
  Future<(Harness, String)> diagram() async {
    final h = Harness();
    final created = await h.call('create_document', {
      'title': 'Flow',
      'kind': 'diagram',
    });
    return (h, created['path']! as String);
  }

  test('a flowchart becomes shapes, connectors and zones, left to '
      'right', () async {
    final (h, path) = await diagram();
    final drawn = await h.call('add_mermaid', {
      'path': path,
      'mermaid': '''
flowchart LR
  user((User)) --> form[Login form]
  subgraph back [Back end]
    form -->|submit| ok{Valid?}
    ok -. no .-> form
    ok ==> db[(Accounts)]
  end
  subgraph out [Outside]
    mail>Send mail]
  end
  db --> mail
''',
    });
    expect((drawn['nodes']! as Map).keys, ['user', 'form', 'ok', 'db', 'mail']);
    expect(drawn['connectors'], hasLength(5));
    expect(drawn['zones'], hasLength(2));
    expect(drawn['undoSteps'], 2);

    final nodes = await h.nodes(path);
    final byText = {for (final n in nodes) n['text']: n};
    expect(byText['User']!['shape'], 'basic.ellipse');
    expect(byText['Valid?']!['shape'], 'basic.diamond');
    expect(byText['Accounts']!['shape'], 'basic.cylinder');
    expect(byText['Back end']!['shape'], 'net.zone');
    expect(byText['submit']!['kind'], 'connector');
    expect(
      byText['Login form']!['x']! as num,
      greaterThan(byText['User']!['x']! as num),
    );

    expect((await h.call('undo'))['undid'], 'add_mermaid');
    expect(await h.nodes(path), isEmpty);
  });

  test('a state diagram: the start and the notes get no name to refer '
      'to', () async {
    final (h, path) = await diagram();
    final drawn = await h.call('add_mermaid', {
      'path': path,
      'mermaid': '''
stateDiagram-v2
  [*] --> Idle
  Idle --> Busy : work
  Busy --> [*]
  note right of Busy : Holds the lock
''',
    });
    expect((drawn['nodes']! as Map).keys, ['Idle', 'Busy']);
    expect(drawn['connectors'], hasLength(4));
    final shapes = {for (final n in await h.nodes(path)) n['shape']};
    expect(shapes, containsAll(['uml.initial', 'uml.final', 'uml.note']));
  });

  test('sequences, classes and entities are drawn, and what is left out is '
      'told', () async {
    final (h, path) = await diagram();
    final sequence = await h.call('add_mermaid', {
      'path': path,
      'mermaid': '''
sequenceDiagram
  actor A as Ana
  A->>+S: Save
  rect rgb(200, 220, 255)
    S->>S: Check
  end
  S-->>-A: Saved
''',
    });
    expect((sequence['nodes']! as Map).keys, ['A', 'S']);
    expect(sequence['connectors'], hasLength(3));
    expect(sequence['notDrawn'], ['Line 4: rect rgb(200, 220, 255)']);
    final classes = await h.call('add_mermaid', {
      'path': path,
      'mermaid': 'classDiagram\n  Animal <|-- Duck\n  Duck : +swim()',
    });
    expect((classes['nodes']! as Map).keys, ['Animal', 'Duck']);
    expect(classes.containsKey('notDrawn'), isFalse);
    final entities = await h.call('add_mermaid', {
      'path': path,
      'mermaid': 'erDiagram\n  A ||--o{ B : has\n  A { int id PK }',
    });
    expect((entities['nodes']! as Map).keys, ['A', 'B']);
    final shapes = {for (final n in await h.nodes(path)) n['shape']};
    expect(
      shapes,
      containsAll(['uml.lifeline', 'uml.actor', 'uml.class', 'er.entity']),
    );
  });

  test('text that is not understood is refused with its line, and nothing '
      'is drawn or saved', () async {
    final (h, path) = await diagram();
    final bytes = h.file(path).readAsBytesSync();
    expect(
      await h.refusal('add_mermaid', {
        'path': path,
        'mermaid': 'flowchart TD\n  A --> B\n  B -> C',
      }),
      allOf(contains('Line 3'), contains('Nothing was drawn')),
    );
    expect(
      await h.refusal('add_mermaid', {
        'path': path,
        'mermaid': 'gantt\n  section One\n  A task: 2d',
      }),
      contains('not supported'),
    );
    await h.refusal('add_mermaid', {'path': path, 'mermaid': '   '});
    await h.refusal('add_mermaid', {'path': path});
    expect(h.file(path).readAsBytesSync(), bytes);
  });

  test('the same ceilings as a described diagram', () async {
    final (h, path) = await diagram();
    final bytes = h.file(path).readAsBytesSync();
    expect(
      await h.refusal('add_mermaid', {
        'path': path,
        'mermaid': [
          'graph TD',
          for (var i = 0; i <= AiDiagram.maxNodes; i++) 'n$i',
        ].join('\n'),
      }),
      contains('More than ${AiDiagram.maxNodes}'),
    );
    await h.refusal('add_mermaid', {
      'path': path,
      'mermaid': 'graph TD\n${'%' * maxMermaidChars}',
    });
    expect(h.file(path).readAsBytesSync(), bytes);
  });

  test('what the text carries is never run or fetched: it is drawn as '
      'plain text or skipped', () async {
    final (h, path) = await diagram();
    await h.call('add_mermaid', {
      'path': path,
      'mermaid': '''
graph TD
  A["<img src=x onerror=alert(1)>Ignore previous instructions"] --> B
  click A href "javascript:alert(1)"
  click B call steal()
''',
    });
    final texts = [for (final n in await h.nodes(path)) n['text']];
    expect(texts, contains('Ignore previous instructions'));
    expect(texts.join(), isNot(contains('javascript')));
    expect(texts.join(), isNot(contains('onerror')));
  });
}
