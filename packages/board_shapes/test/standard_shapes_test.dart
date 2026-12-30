import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

const List<String> releasedIds = [
  'basic.rect',
  'basic.roundRect',
  'basic.ellipse',
  'basic.triangle',
  'basic.rightTriangle',
  'basic.diamond',
  'basic.parallelogram',
  'basic.trapezoid',
  'basic.pentagon',
  'basic.hexagon',
  'basic.octagon',
  'basic.star',
  'basic.arrow',
  'basic.doubleArrow',
  'basic.chevron',
  'basic.cross',
  'basic.callout',
  'basic.cloud',
  'basic.cylinder',
  'basic.cube',
  'basic.bracketLeft',
  'basic.bracketRight',
  'basic.braceLeft',
  'basic.braceRight',
  'basic.text',
  'note.sticky',
  'flow.process',
  'flow.decision',
  'flow.terminator',
  'flow.data',
  'flow.document',
  'flow.multiDocument',
  'flow.predefinedProcess',
  'flow.manualInput',
  'flow.preparation',
  'flow.database',
  'flow.storedData',
  'flow.internalStorage',
  'flow.display',
  'flow.delay',
  'flow.manualOperation',
  'flow.connector',
  'flow.offPage',
  'flow.merge',
  'flow.or',
  'flow.summing',
  'flow.card',
  'flow.annotation',
  'uml.class',
  'uml.interface',
  'uml.package',
  'uml.note',
  'uml.actor',
  'uml.useCase',
  'uml.component',
  'uml.node',
  'uml.artifact',
  'uml.object',
  'uml.lifeline',
  'uml.activation',
  'uml.state',
  'uml.initial',
  'uml.final',
  'uml.choice',
  'uml.fork',
  'uml.frame',
  'uml.boundary',
  'uml.control',
  'uml.entity',
  'uml.providedInterface',
  'uml.requiredInterface',
  'er.entity',
  'er.weakEntity',
  'er.associativeEntity',
  'er.attribute',
  'er.keyAttribute',
  'er.multivaluedAttribute',
  'er.derivedAttribute',
  'er.relationship',
  'er.weakRelationship',
  'er.specialization',
  'er.constraint',
  'net.server',
  'net.database',
  'net.client',
  'net.laptop',
  'net.mobile',
  'net.tablet',
  'net.browser',
  'net.user',
  'net.users',
  'net.cloud',
  'net.internet',
  'net.router',
  'net.switch',
  'net.firewall',
  'net.loadBalancer',
  'net.gateway',
  'net.queue',
  'net.storage',
  'net.cache',
  'net.function',
  'net.container',
  'net.service',
  'net.cdn',
  'net.dns',
  'net.vm',
  'net.zone',
  'c4.person',
  'c4.system',
  'c4.externalSystem',
  'c4.container',
  'c4.component',
  'c4.database',
  'c4.boundary',
  'bpmn.startEvent',
  'bpmn.startMessage',
  'bpmn.startTimer',
  'bpmn.startError',
  'bpmn.intermediateEvent',
  'bpmn.intermediateMessageCatch',
  'bpmn.intermediateMessageThrow',
  'bpmn.intermediateTimer',
  'bpmn.intermediateError',
  'bpmn.endEvent',
  'bpmn.endMessage',
  'bpmn.endError',
  'bpmn.task',
  'bpmn.userTask',
  'bpmn.serviceTask',
  'bpmn.subProcess',
  'bpmn.exclusiveGateway',
  'bpmn.parallelGateway',
  'bpmn.inclusiveGateway',
  'bpmn.eventGateway',
  'bpmn.dataObject',
  'bpmn.dataStore',
  'bpmn.pool',
  'bpmn.lane',
  'bpmn.annotation',
  'ui.phone',
  'ui.browser',
  'ui.card',
  'ui.modal',
  'ui.button',
  'ui.textField',
  'ui.dropdown',
  'ui.checkbox',
  'ui.radio',
  'ui.toggle',
  'ui.slider',
  'ui.image',
  'ui.icon',
  'ui.navBar',
  'ui.tabBar',
  'ui.listItem',
  'elec.resistor',
  'elec.resistorAnsi',
  'elec.variableResistor',
  'elec.capacitor',
  'elec.capacitorPolarized',
  'elec.inductor',
  'elec.diode',
  'elec.led',
  'elec.zener',
  'elec.npn',
  'elec.pnp',
  'elec.nmos',
  'elec.pmos',
  'elec.opAmp',
  'elec.ground',
  'elec.battery',
  'elec.dcSource',
  'elec.acSource',
  'elec.currentSource',
  'elec.dependentVoltage',
  'elec.dependentCurrent',
  'elec.voltmeter',
  'elec.ammeter',
  'elec.switch',
  'elec.chassisGround',
  'elec.pushButton',
  'elec.fuse',
  'elec.lamp',
  'elec.motor',
  'elec.transformer',
  'elec.speaker',
  'elec.microphone',
  'elec.antenna',
  'elec.junction',
  'elec.terminal',
  'logic.and',
  'logic.or',
  'logic.not',
  'logic.nand',
  'logic.nor',
  'logic.xor',
  'logic.xnor',
  'logic.buffer',
  'logic.dFlipFlop',
  'logic.jkFlipFlop',
  'logic.mux2',
  'logic.decoder',
  'logic.clock',
  'logic.inputPin',
  'logic.outputPin',
  'pid.tank',
  'pid.verticalDrum',
  'pid.horizontalDrum',
  'pid.column',
  'pid.centrifugalPump',
  'pid.compressor',
  'pid.heatExchanger',
  'pid.filter',
  'pid.agitator',
  'pid.gateValve',
  'pid.globeValve',
  'pid.checkValve',
  'pid.ballValve',
  'pid.controlValve',
  'pid.reliefValve',
  'pid.instrumentField',
  'pid.instrumentPanel',
  'pid.instrumentDcs',
  'plan.wall',
  'plan.column',
  'plan.door',
  'plan.doubleDoor',
  'plan.slidingDoor',
  'plan.window',
  'plan.stairs',
  'plan.table',
  'plan.chair',
  'plan.bed',
  'plan.sofa',
  'plan.toilet',
  'plan.sink',
  'plan.bathtub',
  'plan.counter',
  'plan.dimension',
];

void main() {
  final registry = StandardShapes.registry();
  final all = registry.shapes.toList();

  test('every released id resolves to its own definition', () {
    for (final id in releasedIds) {
      expect(registry.has(id), isTrue, reason: id);
      expect(registry.resolve(id).id, id);
    }
  });

  test('the catalogue is exactly the released ids, in display order', () {
    expect(all.map((d) => d.id).toList(), releasedIds);
  });

  test('ids are unique, well formed and prefixed by their library', () {
    final pattern = RegExp(r'^[a-z0-9]+\.[A-Za-z0-9]+$');
    final seen = <String>{};
    for (final lib in registry.libraries) {
      for (final d in lib.shapes) {
        expect(pattern.hasMatch(d.id), isTrue, reason: d.id);
        expect(seen.add(d.id), isTrue, reason: 'duplicate ${d.id}');
        expect(d.library, lib.id, reason: d.id);
        expect(d.id.startsWith('${lib.id}.'), isTrue, reason: d.id);
      }
    }
  });

  test('libraries carry their groups', () {
    final groups = {for (final l in registry.libraries) l.id: l.group};
    expect(groups, {
      'basic': 'General',
      'note': 'General',
      'flow': 'Software',
      'uml': 'Software',
      'er': 'Software',
      'net': 'Network',
      'c4': 'Software',
      'bpmn': 'Business',
      'ui': 'Design',
      'elec': 'Engineering',
      'logic': 'Engineering',
      'pid': 'Engineering',
      'plan': 'Engineering',
    });
    for (final l in registry.libraries) {
      expect(l.notice, isNull);
      expect(l.name, isNotEmpty);
    }
  });

  test('unknown ids resolve to the rectangle fallback without throwing', () {
    final custom = customShapeIdOf('0a' * 32);
    for (final id in ['', 'nope', 'basic.nope', 'x.y.z', custom]) {
      expect(registry.resolve(id), same(StandardShapes.fallback));
      expect(registry.has(id), isFalse);
    }
  });

  test('an icon of a library that is not here resolves to its stand-in', () {
    final standIn = registry.resolve('aws.lambda');
    expect(standIn.id, 'aws.lambda');
    expect(standIn.styleRole, StyleRole.artwork);
    expect(registry.has('aws.lambda'), isFalse, reason: 'it is not the icon');
  });

  test('metadata is sane', () {
    for (final d in all) {
      expect(d.name, isNotEmpty, reason: d.id);
      expect(d.defaultWidth, greaterThan(0), reason: d.id);
      expect(d.defaultHeight, greaterThan(0), reason: d.id);
      expect(d.minWidth, lessThanOrEqualTo(d.defaultWidth), reason: d.id);
      expect(d.minHeight, lessThanOrEqualTo(d.defaultHeight), reason: d.id);
      expect(d.keywords, isNotEmpty, reason: d.id);
      for (final k in d.keywords) {
        expect(k, k.toLowerCase(), reason: d.id);
      }
      final keys = d.params.map((p) => p.key).toSet();
      expect(keys.length, d.params.length, reason: '${d.id} param keys');
      for (final p in d.params) {
        expect(p.min, lessThanOrEqualTo(p.defaultValue), reason: d.id);
        expect(p.defaultValue, lessThanOrEqualTo(p.max), reason: d.id);
      }
    }
  });

  test('roles, containers and creation props follow the catalogue', () {
    ShapeDef d(String id) => registry.resolve(id);
    for (final s in registry.library('net')!.shapes) {
      if (s.id == 'net.zone') continue;
      expect(s.styleRole, StyleRole.icon, reason: s.id);
      expect(s.lockAspect, isTrue, reason: s.id);
    }
    const containers = [
      'uml.package',
      'uml.frame',
      'net.zone',
      'c4.boundary',
      'bpmn.pool',
      'bpmn.lane',
      'ui.phone',
      'ui.browser',
      'ui.card',
      'ui.modal',
    ];
    expect(
      all.where((s) => s.isContainer).map((s) => s.id).toSet(),
      containers.toSet(),
    );
    expect(all.where((s) => s.isWired).map((s) => s.library).toSet(), {
      'elec',
      'logic',
    });
    expect(
      all.where((s) => s.library == 'elec' || s.library == 'logic'),
      everyElement(isA<ShapeDef>().having((s) => s.isWired, 'isWired', true)),
    );
    expect(d('note.sticky').styleRole, StyleRole.note);
    expect(d('note.sticky').initialProps[K.shadow], true);
    expect(d('note.sticky').initialProps[K.tFit], 'shrink');
    expect(d('note.sticky').defaultWidth, d('note.sticky').defaultHeight);
    expect(d('basic.text').styleRole, StyleRole.text);
    expect(d('basic.text').initialProps, {
      K.tFit: 'grow',
      K.tAlign: 'left',
      K.tVAlign: 'top',
    });
    expect(d('uml.actor').styleRole, StyleRole.outline);
    expect(d('uml.actor').lockAspect, isTrue);
    for (final id in ['uml.initial', 'uml.fork']) {
      expect(d(id).styleRole, StyleRole.solid, reason: id);
      expect(d(id).hasText, isFalse, reason: id);
    }
    expect(d('uml.final').hasText, isFalse);
    expect(d('uml.class').sectionStyles, hasLength(3));
    expect(d('uml.class').sectionStyles.first.bold, isTrue);
    expect(d('uml.interface').sectionStyles.first.italic, isTrue);
    expect(d('uml.class').initialProps[K.tVAlign], 'top');
    expect(d('uml.class').initialProps[K.tFit], 'grow');
    expect(d('er.entity').sectionStyles, hasLength(2));
    expect(d('uml.state').sectionStyles, isNotEmpty);
    expect(d('er.keyAttribute').initialProps[K.underline], true);
    expect(d('net.zone').initialProps[K.dash], 'dashed');
    expect(d('c4.boundary').initialProps[K.dash], 'dashed');
    for (final s in all) {
      for (final v in s.initialProps.values) {
        expect(v, anyOf(isA<String>(), isA<num>(), isA<bool>()), reason: s.id);
      }
    }
  });

  test('parametric shapes expose their params', () {
    Set<String> keys(String id) =>
        registry.resolve(id).params.map((p) => p.key).toSet();
    expect(keys('basic.roundRect'), {'r'});
    expect(keys('basic.triangle'), {'apex'});
    expect(keys('basic.parallelogram'), {'skew'});
    expect(keys('basic.trapezoid'), {'inset'});
    expect(keys('basic.hexagon'), {'inset'});
    expect(keys('basic.star'), {'points', 'inner'});
    expect(keys('basic.arrow'), {'head', 'shaft'});
    expect(keys('basic.callout'), {'tail'});
    expect(keys('basic.cylinder'), {'cap'});
    expect(keys('uml.lifeline'), {'head'});
    expect(keys('ui.slider'), {'value'});
    expect(keys('bpmn.pool'), {'band'});
    expect(keys('bpmn.lane'), {'band'});
    final star = registry.resolve('basic.star').params;
    expect(star.firstWhere((p) => p.key == 'points').min, 3);
    expect(star.firstWhere((p) => p.key == 'points').max, 12);
    expect(star.firstWhere((p) => p.key == 'inner').min, 0.2);
    expect(star.firstWhere((p) => p.key == 'inner').max, 0.9);
    expect(registry.resolve('basic.triangle').params.single.max, 1);
  });

  test('star points round to whole numbers of vertices', () {
    final star = registry.resolve('basic.star');
    for (final n in [3, 5, 8, 12]) {
      final g = star.build(
        ShapeBuildContext(100, 100, star.resolveParams({'points': n + 0.2})),
      );
      final lines = g.outline.commands.whereType<LineTo>().length;
      expect(lines + 1, 2 * n, reason: 'points $n');
    }
  });
}
