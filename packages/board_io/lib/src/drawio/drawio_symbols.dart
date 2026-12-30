library;

import 'package:board_core/board_core.dart';

import 'drawio_shapes.dart';
import 'drawio_style.dart';

final class SymbolArt {
  const SymbolArt(
    this.nodeW,
    this.nodeH,
    this.x,
    this.y,
    this.w,
    this.h, [
    this.terminals = const [],
  ]);

  final double nodeW, nodeH;

  final double x, y, w, h;

  final List<Vec2> terminals;
}

ShapeMapping? mapSymbol(String name, DrawioStyle s) {
  if (name.startsWith('mxgraph.bpmn.')) return _bpmn(name.substring(13), s);
  if (name == 'mxgraph.electrical.logic_gates.logic_gate') return _gate(s);
  return _symbols[name];
}

ShapeMapping _gate(DrawioStyle s) {
  final not = s.flag('negating');
  return ShapeMapping(switch (s['operation']) {
    'or' => not ? 'logic.nor' : 'logic.or',
    'xor' => not ? 'logic.xnor' : 'logic.xor',
    _ => not ? 'logic.nand' : 'logic.and',
  });
}

ShapeMapping? _bpmn(String name, DrawioStyle s) {
  switch (name) {
    case 'task' || 'user_task' || 'service_task':
      final marker = name == 'task' ? s['taskMarker'] : name.split('_').first;
      if (s.flag('isLoopSub')) return const ShapeMapping('bpmn.subProcess');
      return switch (marker) {
        'user' => const ShapeMapping('bpmn.userTask'),
        'service' => const ShapeMapping('bpmn.serviceTask'),
        null || 'abstract' => const ShapeMapping('bpmn.task'),
        _ => const ShapeMapping('bpmn.task', approximate: true),
      };
    case 'data':
      return const ShapeMapping('bpmn.dataObject');
    case 'general_start':
      return const ShapeMapping('bpmn.startEvent');
    case 'timer_start':
      return const ShapeMapping('bpmn.startTimer');
    case 'general_end' || 'terminate':
      return ShapeMapping('bpmn.endEvent', approximate: name == 'terminate');
    case 'gateway':
      return const ShapeMapping('bpmn.exclusiveGateway');
    case 'gateway2':
      return switch (s['gwType']) {
        'exclusive' => const ShapeMapping('bpmn.exclusiveGateway'),
        'parallel' => const ShapeMapping('bpmn.parallelGateway'),
        'complex' => const ShapeMapping(
          'bpmn.exclusiveGateway',
          approximate: true,
        ),
        _ => _gateway(s['symbol']),
      };
    case 'shape' when s['background'] == 'gateway':
      return _gateway(s['symbol']);
    case 'shape' || 'event':
      return _event(s['outline'], s['symbol']);
  }
  return null;
}

ShapeMapping _gateway(String? symbol) => switch (symbol) {
  'exclusiveGw' => const ShapeMapping('bpmn.exclusiveGateway'),
  'parallelGw' => const ShapeMapping('bpmn.parallelGateway'),
  'general' => const ShapeMapping('bpmn.inclusiveGateway'),
  'multiple' => const ShapeMapping('bpmn.eventGateway'),
  null || 'none' => const ShapeMapping('basic.diamond'),
  _ => const ShapeMapping('basic.diamond', approximate: true),
};

ShapeMapping _event(String? outline, String? symbol) {
  final end = outline == 'end';
  final throwing = outline == 'throwing';
  final start = !end && !throwing && !_intermediate.contains(outline);
  final ring = end
      ? 'end'
      : start
      ? 'start'
      : 'intermediate';
  return switch (symbol) {
    null || 'general' || 'none' => ShapeMapping('bpmn.${ring}Event'),
    'message' => ShapeMapping(
      ring != 'intermediate'
          ? 'bpmn.${ring}Message'
          : throwing
          ? 'bpmn.intermediateMessageThrow'
          : 'bpmn.intermediateMessageCatch',
    ),
    'timer' when !end => ShapeMapping('bpmn.${ring}Timer'),
    'error' => ShapeMapping('bpmn.${ring}Error'),
    _ => ShapeMapping('bpmn.${ring}Event', approximate: true),
  };
}

const Set<String> _intermediate = {
  'catching',
  'boundInt',
  'boundNonint',
  'eventInt',
  'eventNonint',
};

const String _elec = 'mxgraph.electrical.';
const String _plan = 'mxgraph.floorplan.';

const Map<String, ShapeMapping> _symbols = {
  '${_elec}resistors.resistor_1': ShapeMapping('elec.resistor'),
  '${_elec}resistors.resistor_2': ShapeMapping('elec.resistorAnsi'),
  '${_elec}resistors.potentiometer_1': ShapeMapping('elec.variableResistor'),
  '${_elec}resistors.potentiometer_2': ShapeMapping('elec.variableResistor'),
  '${_elec}resistors.variable_resistor_1': ShapeMapping(
    'elec.variableResistor',
  ),
  '${_elec}resistors.variable_resistor_2': ShapeMapping(
    'elec.variableResistor',
  ),
  '${_elec}capacitors.capacitor_1': ShapeMapping('elec.capacitor'),
  '${_elec}capacitors.capacitor_2': ShapeMapping('elec.capacitor'),
  '${_elec}capacitors.capacitor_3': ShapeMapping('elec.capacitorPolarized'),
  '${_elec}capacitors.capacitor_4': ShapeMapping('elec.capacitorPolarized'),
  '${_elec}inductors.inductor_1': ShapeMapping('elec.inductor'),
  '${_elec}inductors.inductor_2': ShapeMapping('elec.inductor'),
  '${_elec}inductors.inductor_3': ShapeMapping('elec.inductor'),
  '${_elec}inductors.transformer_1': ShapeMapping('elec.transformer'),
  '${_elec}inductors.transformer_2': ShapeMapping('elec.transformer'),
  '${_elec}diodes.diode': ShapeMapping('elec.diode'),
  '${_elec}diodes.zener_diode_1': ShapeMapping('elec.zener'),
  '${_elec}diodes.zener_diode_2': ShapeMapping('elec.zener'),
  '${_elec}opto_electronics.led_1': ShapeMapping('elec.led'),
  '${_elec}opto_electronics.led_2': ShapeMapping('elec.led'),
  '${_elec}transistors.npn_transistor_1': ShapeMapping('elec.npn'),
  '${_elec}transistors.npn_transistor_2': ShapeMapping('elec.npn'),
  '${_elec}transistors.pnp_transistor_1': ShapeMapping(
    'elec.pnp',
    upsideDown: true,
  ),
  '${_elec}transistors.pnp_transistor_2': ShapeMapping(
    'elec.pnp',
    upsideDown: true,
  ),
  '${_elec}mosfets1.n-channel_mosfet_1': ShapeMapping('elec.nmos'),
  '${_elec}mosfets1.p-channel_mosfet_1': ShapeMapping('elec.pmos'),
  '${_elec}abstract.operational_amp_1': ShapeMapping('elec.opAmp'),
  '${_elec}signal_sources.ac_source': ShapeMapping('elec.acSource'),
  '${_elec}signal_sources.dc_source_1': ShapeMapping('elec.dcSource'),
  '${_elec}signal_sources.dc_source_2': ShapeMapping('elec.currentSource'),
  '${_elec}signal_sources.dc_source_3': ShapeMapping('elec.dcSource', turn: 90),
  '${_elec}signal_sources.source': ShapeMapping('elec.acSource'),
  '${_elec}signal_sources.current_source': ShapeMapping('elec.currentSource'),
  '${_elec}signal_sources.signal_ground': ShapeMapping('elec.ground'),
  '${_elec}signal_sources.protective_earth': ShapeMapping('elec.ground'),
  '${_elec}signal_sources.ground': ShapeMapping('elec.ground'),
  '${_elec}signal_sources.chassis_ground': ShapeMapping('elec.chassisGround'),
  '${_elec}miscellaneous.monocell_battery': ShapeMapping('elec.battery'),
  '${_elec}miscellaneous.multicell_battery': ShapeMapping('elec.battery'),
  '${_elec}miscellaneous.fuse_1': ShapeMapping('elec.fuse'),
  '${_elec}miscellaneous.fuse_2': ShapeMapping('elec.fuse'),
  '${_elec}miscellaneous.light_bulb': ShapeMapping('elec.lamp'),
  '${_elec}electro-mechanical.simple_switch': ShapeMapping('elec.switch'),
  '${_elec}electro-mechanical.push_switch_no': ShapeMapping('elec.pushButton'),
  '${_elec}electro-mechanical.push_switch_nc': ShapeMapping(
    'elec.pushButton',
    approximate: true,
  ),
  '${_elec}electro-mechanical.loudspeaker': ShapeMapping('elec.speaker'),
  '${_elec}rot_mech.motor_1': ShapeMapping('elec.motor'),
  '${_elec}radio.aerial_-_antenna_1': ShapeMapping('elec.antenna'),
  '${_elec}instruments.ampermeter': ShapeMapping('elec.ammeter'),
  '${_elec}instruments.voltmeter': ShapeMapping('elec.voltmeter'),
  '${_elec}logic_gates.and': ShapeMapping('logic.and'),
  '${_elec}logic_gates.or': ShapeMapping('logic.or'),
  '${_elec}logic_gates.xor': ShapeMapping('logic.xor'),
  '${_elec}logic_gates.nand': ShapeMapping('logic.nand'),
  '${_elec}logic_gates.nor': ShapeMapping('logic.nor'),
  '${_elec}logic_gates.xnor': ShapeMapping('logic.xnor'),
  '${_elec}logic_gates.inverter': ShapeMapping('logic.not'),
  '${_elec}logic_gates.inverter_2': ShapeMapping('logic.not'),
  '${_elec}logic_gates.buffer': ShapeMapping('logic.buffer'),
  '${_elec}logic_gates.buffer2': ShapeMapping('logic.buffer'),
  'mxgraph.networks.pc': ShapeMapping('net.client'),
  'mxgraph.networks.monitor': ShapeMapping('net.client'),
  'mxgraph.networks.laptop': ShapeMapping('net.laptop'),
  'mxgraph.networks.mobile': ShapeMapping('net.mobile'),
  'mxgraph.networks.tablet': ShapeMapping('net.tablet'),
  'mxgraph.networks.server': ShapeMapping('net.server'),
  'mxgraph.networks.web_server': ShapeMapping('net.server'),
  'mxgraph.networks.mail_server': ShapeMapping('net.server'),
  'mxgraph.networks.proxy_server': ShapeMapping('net.server'),
  'mxgraph.networks.server_storage': ShapeMapping('net.database'),
  'mxgraph.networks.storage': ShapeMapping('net.database'),
  'mxgraph.networks.nas_filer': ShapeMapping('net.database'),
  'mxgraph.networks.router': ShapeMapping('net.router'),
  'mxgraph.networks.switch': ShapeMapping('net.switch'),
  'mxgraph.networks.hub': ShapeMapping('net.switch'),
  'mxgraph.networks.firewall': ShapeMapping('net.firewall'),
  'mxgraph.networks.load_balancer': ShapeMapping('net.loadBalancer'),
  'mxgraph.networks.cloud': ShapeMapping('net.cloud'),
  'mxgraph.networks.user_male': ShapeMapping('net.user'),
  'mxgraph.networks.user_female': ShapeMapping('net.user'),
  'mxgraph.networks.users': ShapeMapping('net.users'),
  'mxgraph.networks.virtual_server': ShapeMapping('net.vm'),
  'mxgraph.cisco.routers.router': ShapeMapping('net.router'),
  'mxgraph.cisco.computers_and_peripherals.pc': ShapeMapping('net.client'),
  'mxgraph.cisco.computers_and_peripherals.laptop': ShapeMapping('net.laptop'),
  'mxgraph.cisco.servers.standard_host': ShapeMapping('net.server'),
  'mxgraph.cisco.switches.workgroup_switch': ShapeMapping('net.switch'),
  'mxgraph.cisco.switches.layer_3_switch': ShapeMapping('net.switch'),
  'mxgraph.cisco.security.firewall': ShapeMapping('net.firewall'),
  'mxgraph.gcp2.phone': ShapeMapping('net.mobile'),
  'mxgraph.gcp2.laptop': ShapeMapping('net.laptop'),
  'mxgraph.gcp2.users': ShapeMapping('net.users'),
  'mxgraph.gcp2.database': ShapeMapping('net.database'),
  'mxgraph.pid.vessels.tank': ShapeMapping('pid.tank'),
  'mxgraph.pid.pumps.centrifugal_pump_1': ShapeMapping('pid.centrifugalPump'),
  'mxgraph.pid.pumps.centrifugal_pump_2': ShapeMapping('pid.centrifugalPump'),
  'mxgraph.pid.compressors.centrifugal_compressor': ShapeMapping(
    'pid.compressor',
    approximate: true,
  ),
  'mxgraph.pid.heat_exchangers.shell_and_tube_heat_exchanger_1': ShapeMapping(
    'pid.heatExchanger',
    approximate: true,
  ),
  'mxgraph.pid.filters.filter': ShapeMapping('pid.filter'),
  'mxgraph.pid.filters.liquid_filter': ShapeMapping(
    'pid.filter',
    approximate: true,
  ),
  'mxgraph.pid.agitators.agitator_(propeller)': ShapeMapping(
    'pid.agitator',
    approximate: true,
  ),
  'mxgraph.pid.valves.gate_valve': ShapeMapping('pid.gateValve'),
  'mxgraph.pid.valves.globe_valve': ShapeMapping('pid.globeValve'),
  'mxgraph.pid.valves.ball_valve': ShapeMapping('pid.ballValve'),
  'mxgraph.pid.valves.check_valve': ShapeMapping('pid.checkValve'),
  'mxgraph.pid.valves.motor_operated_valve': ShapeMapping(
    'pid.controlValve',
    approximate: true,
  ),
  '${_plan}wall': ShapeMapping('plan.wall'),
  '${_plan}window': ShapeMapping('plan.window'),
  '${_plan}doorLeft': ShapeMapping('plan.door', upsideDown: true),
  '${_plan}doorRight': ShapeMapping('plan.door', turn: 180),
  '${_plan}doorDouble': ShapeMapping('plan.doubleDoor', upsideDown: true),
  '${_plan}doorSlidingGlass': ShapeMapping('plan.slidingDoor'),
  '${_plan}stairs': ShapeMapping('plan.stairs'),
  '${_plan}chair': ShapeMapping('plan.chair'),
  '${_plan}office_chair': ShapeMapping('plan.chair', approximate: true),
  '${_plan}sofa': ShapeMapping('plan.sofa'),
  '${_plan}couch': ShapeMapping('plan.sofa'),
  '${_plan}toilet': ShapeMapping('plan.toilet'),
  '${_plan}sink_1': ShapeMapping('plan.sink'),
  '${_plan}sink_2': ShapeMapping('plan.sink'),
  '${_plan}sink_double': ShapeMapping('plan.sink', approximate: true),
  '${_plan}bathtub': ShapeMapping('plan.bathtub'),
  '${_plan}bed_double': ShapeMapping('plan.bed'),
  '${_plan}bed_single': ShapeMapping('plan.bed', approximate: true),
  '${_plan}table': ShapeMapping('plan.table'),
  '${_plan}bookcase': ShapeMapping('plan.counter', approximate: true),
  '${_plan}dresser': ShapeMapping('plan.counter', approximate: true),
  'dimension': ShapeMapping('plan.dimension'),
  'mxgraph.mockup.containers.browserWindow': ShapeMapping('ui.browser'),
  'mxgraph.mockup.forms.searchBox': ShapeMapping(
    'ui.textField',
    approximate: true,
  ),
  'mxgraph.mockup.forms.comboBox': ShapeMapping('ui.dropdown'),
  'mxgraph.mockup.graphics.simpleIcon': ShapeMapping('ui.image'),
  'mxgraph.mockup.graphics.iconGrid': ShapeMapping('ui.image'),
};

const Map<String, SymbolArt> symbolArt = {
  'elec.resistor': SymbolArt(60, 32, 0, 0, 60, 12, [Vec2(0, 6), Vec2(60, 6)]),
  'elec.resistorAnsi': SymbolArt(60, 32, 0, 0, 60, 12, [
    Vec2(0, 6),
    Vec2(60, 6),
  ]),
  'elec.variableResistor': SymbolArt(60, 46, 0, 0, 60, 26, [
    Vec2(0, 13),
    Vec2(60, 13),
  ]),
  'elec.capacitor': SymbolArt(60, 42, 0, 0, 60, 22, [
    Vec2(0, 11),
    Vec2(60, 11),
  ]),
  'elec.capacitorPolarized': SymbolArt(60, 42, 0, 0, 60, 22, [
    Vec2(0, 11),
    Vec2(60, 11),
  ]),
  'elec.inductor': SymbolArt(60, 25, 0, 0, 60, 5, [Vec2(0, 5), Vec2(60, 5)]),
  'elec.diode': SymbolArt(60, 40, 0, 0, 60, 20, [Vec2(0, 10), Vec2(60, 10)]),
  'elec.led': SymbolArt(60, 49, 0, 0, 60, 29, [Vec2(0, 19), Vec2(60, 19)]),
  'elec.zener': SymbolArt(60, 44, 0, 0, 60, 24, [Vec2(0, 12), Vec2(60, 12)]),
  'elec.npn': SymbolArt(44, 72, 0, 0, 44, 52, [
    Vec2(0, 26),
    Vec2(34, 0),
    Vec2(34, 52),
  ]),
  'elec.pnp': SymbolArt(44, 72, 0, 0, 44, 52, [
    Vec2(0, 26),
    Vec2(34, 0),
    Vec2(34, 52),
  ]),
  'elec.nmos': SymbolArt(44, 72, 0, 0, 44, 52, [
    Vec2(0, 26),
    Vec2(34, 0),
    Vec2(34, 52),
  ]),
  'elec.pmos': SymbolArt(44, 72, 0, 0, 44, 52, [
    Vec2(0, 26),
    Vec2(34, 0),
    Vec2(34, 52),
  ]),
  'elec.opAmp': SymbolArt(68, 68, 0, 0, 68, 48, [
    Vec2(0, 12),
    Vec2(0, 36),
    Vec2(68, 24),
  ]),
  'elec.ground': SymbolArt(40, 40, 8, 0, 24, 20),
  'elec.battery': SymbolArt(60, 42, 0, 0, 60, 22, [Vec2(0, 11), Vec2(60, 11)]),
  'elec.dcSource': SymbolArt(60, 48, 0, 0, 60, 28, [Vec2(0, 14), Vec2(60, 14)]),
  'elec.acSource': SymbolArt(60, 48, 0, 0, 60, 28, [Vec2(0, 14), Vec2(60, 14)]),
  'elec.currentSource': SymbolArt(60, 48, 0, 0, 60, 28, [
    Vec2(0, 14),
    Vec2(60, 14),
  ]),
  'elec.voltmeter': SymbolArt(60, 48, 0, 0, 60, 28, [
    Vec2(0, 14),
    Vec2(60, 14),
  ]),
  'elec.ammeter': SymbolArt(60, 48, 0, 0, 60, 28, [Vec2(0, 14), Vec2(60, 14)]),
  'elec.switch': SymbolArt(60, 34, 0, 0, 60, 14, [Vec2(0, 12), Vec2(60, 12)]),
  'elec.chassisGround': SymbolArt(40, 37, 8, 0, 24, 17),
  'elec.pushButton': SymbolArt(60, 38, 0, 0, 60, 18, [
    Vec2(0, 16),
    Vec2(60, 16),
  ]),
  'elec.fuse': SymbolArt(60, 30, 0, 0, 60, 10, [Vec2(0, 5), Vec2(60, 5)]),
  'elec.lamp': SymbolArt(60, 44, 0, 0, 60, 24, [Vec2(0, 12), Vec2(60, 12)]),
  'elec.motor': SymbolArt(60, 48, 0, 0, 60, 28, [Vec2(0, 14), Vec2(60, 14)]),
  'elec.transformer': SymbolArt(48, 60, 0, 0, 48, 40, [
    Vec2(0, 0),
    Vec2(0, 40),
    Vec2(48, 0),
    Vec2(48, 40),
  ]),
  'elec.speaker': SymbolArt(40, 56, 4, 0, 32, 36, [Vec2(4, 14), Vec2(4, 22)]),
  'elec.antenna': SymbolArt(40, 50, 10, 0, 20, 30, [Vec2(20, 30)]),
  'elec.terminal': SymbolArt(40, 28, 10, 0, 20, 8),
  'logic.and': SymbolArt(60, 60, 0, 0, 60, 40, [
    Vec2(0, 10),
    Vec2(0, 30),
    Vec2(60, 20),
  ]),
  'logic.or': SymbolArt(60, 60, 0, 0, 60, 40, [
    Vec2(0, 10),
    Vec2(0, 30),
    Vec2(60, 20),
  ]),
  'logic.not': SymbolArt(58, 50, 0, 0, 58, 30, [Vec2(0, 15), Vec2(58, 15)]),
  'logic.nand': SymbolArt(66, 60, 0, 0, 66, 40, [
    Vec2(0, 10),
    Vec2(0, 30),
    Vec2(66, 20),
  ]),
  'logic.nor': SymbolArt(66, 60, 0, 0, 66, 40, [
    Vec2(0, 10),
    Vec2(0, 30),
    Vec2(66, 20),
  ]),
  'logic.xor': SymbolArt(60, 60, 0, 0, 60, 40, [
    Vec2(0, 10),
    Vec2(0, 30),
    Vec2(60, 20),
  ]),
  'logic.xnor': SymbolArt(66, 60, 0, 0, 66, 40, [
    Vec2(0, 10),
    Vec2(0, 30),
    Vec2(66, 20),
  ]),
  'logic.buffer': SymbolArt(50, 50, 0, 0, 50, 30, [Vec2(0, 15), Vec2(50, 15)]),
  'bpmn.startEvent': SymbolArt(90, 66, 27, 0, 36, 36),
  'bpmn.startMessage': SymbolArt(90, 66, 27, 0, 36, 36),
  'bpmn.startTimer': SymbolArt(90, 66, 27, 0, 36, 36),
  'bpmn.startError': SymbolArt(90, 66, 27, 0, 36, 36),
  'bpmn.intermediateEvent': SymbolArt(90, 66, 27, 0, 36, 36),
  'bpmn.intermediateMessageCatch': SymbolArt(90, 66, 27, 0, 36, 36),
  'bpmn.intermediateMessageThrow': SymbolArt(90, 66, 27, 0, 36, 36),
  'bpmn.intermediateTimer': SymbolArt(90, 66, 27, 0, 36, 36),
  'bpmn.intermediateError': SymbolArt(90, 66, 27, 0, 36, 36),
  'bpmn.endEvent': SymbolArt(90, 66, 27, 0, 36, 36),
  'bpmn.endMessage': SymbolArt(90, 66, 27, 0, 36, 36),
  'bpmn.endError': SymbolArt(90, 66, 27, 0, 36, 36),
  'bpmn.exclusiveGateway': SymbolArt(90, 80, 20, 0, 50, 50),
  'bpmn.parallelGateway': SymbolArt(90, 80, 20, 0, 50, 50),
  'bpmn.inclusiveGateway': SymbolArt(90, 80, 20, 0, 50, 50),
  'bpmn.eventGateway': SymbolArt(90, 80, 20, 0, 50, 50),
  'bpmn.dataObject': SymbolArt(80, 78, 22, 0, 36, 48),
  'net.server': SymbolArt(80, 92, 18.24, 6.4, 43.52, 51.2),
  'net.database': SymbolArt(80, 92, 18.24, 6.4, 43.52, 51.2),
  'net.client': SymbolArt(80, 92, 13.12, 8.96, 53.76, 47.36),
  'net.laptop': SymbolArt(80, 92, 11.84, 10.24, 56.32, 40.96),
  'net.mobile': SymbolArt(80, 92, 27.2, 5.12, 25.6, 53.76),
  'net.tablet': SymbolArt(80, 92, 18.24, 6.4, 43.52, 51.2),
  'net.browser': SymbolArt(80, 92, 13.12, 8.96, 53.76, 46.08),
  'net.user': SymbolArt(80, 92, 19.52, 9.6, 40.96, 48),
  'net.users': SymbolArt(80, 92, 15.68, 8.32, 51.2, 49.28),
  'net.cloud': SymbolArt(80, 92, 11.23, 12.49, 57.58, 40.62),
  'net.internet': SymbolArt(80, 92, 14.4, 6.4, 51.2, 51.2),
  'net.router': SymbolArt(80, 92, 14.4, 6.4, 51.2, 51.2),
  'net.switch': SymbolArt(80, 92, 13.12, 17.92, 53.76, 28.16),
  'net.firewall': SymbolArt(80, 92, 14.4, 10.24, 51.2, 43.52),
  'net.loadBalancer': SymbolArt(80, 92, 13.12, 10.24, 53.76, 43.52),
  'net.storage': SymbolArt(80, 92, 16.96, 10.24, 46.08, 47.36),
  'net.vm': SymbolArt(80, 92, 14.4, 7.68, 51.2, 48.64),
  'pid.centrifugalPump': SymbolArt(64, 58, 11, 0, 42, 38),
  'pid.compressor': SymbolArt(64, 60, 10, 0, 44, 40),
  'pid.heatExchanger': SymbolArt(100, 72, 0, 0, 100, 52),
  'pid.filter': SymbolArt(64, 52, 16, 0, 32, 32),
  'pid.agitator': SymbolArt(64, 82, 16, 0, 32, 62),
  'pid.gateValve': SymbolArt(64, 36, 16, 0, 32, 16),
  'pid.globeValve': SymbolArt(64, 36, 16, 0, 32, 16),
  'pid.checkValve': SymbolArt(64, 36, 16, 0, 32, 16),
  'pid.ballValve': SymbolArt(64, 36, 16, 0, 32, 16),
  'pid.controlValve': SymbolArt(64, 58, 16, 0, 32, 38),
  'pid.reliefValve': SymbolArt(64, 60, 20, 0, 24, 40),
};
