library;

import 'package:board_core/board_core.dart';

import '../basic/basic_marks.dart' show cloudSvg;
import '../dsl.dart';

ShapeDef _icon(
  String id,
  String name,
  List<String> keywords,
  List<UnitDetail> art,
) => IconShapeDef(id: id, name: name, keywords: keywords, art: art);

final ShapeDef netServer = _icon(
  'net.server',
  'Server',
  const ['server', 'host', 'rack', 'machine', 'backend'],
  [
    UnitDetail.body(roundRectSvg(16, 10, 84, 34, 5)),
    UnitDetail.body(roundRectSvg(16, 38, 84, 62, 5)),
    UnitDetail.body(roundRectSvg(16, 66, 84, 90, 5)),
    UnitDetail.solid(circleSvg(27, 22, 3.5)),
    UnitDetail.solid(circleSvg(27, 50, 3.5)),
    UnitDetail.solid(circleSvg(27, 78, 3.5)),
    UnitDetail.stroke('M40 22 H73 M40 50 H73 M40 78 H73'),
  ],
);

final ShapeDef netDatabase = _icon(
  'net.database',
  'Database',
  const ['database', 'db', 'sql', 'storage', 'data'],
  [
    UnitDetail.body('M16 22 A34 12 0 0 1 84 22 V78 A34 12 0 0 1 16 78 Z'),
    UnitDetail.stroke(
      'M16 22 A34 12 0 0 0 84 22 M16 41 A34 12 0 0 0 84 41 '
      'M16 60 A34 12 0 0 0 84 60',
    ),
  ],
);

final ShapeDef netClient = _icon(
  'net.client',
  'Desktop',
  const ['client', 'desktop', 'computer', 'pc', 'workstation', 'monitor'],
  [
    UnitDetail.body(roundRectSvg(8, 14, 92, 70, 6)),
    UnitDetail.stroke('M8 60 H92'),
    UnitDetail.body(polygonSvg([44, 70, 56, 70, 59, 82, 41, 82])),
    UnitDetail.body(roundRectSvg(28, 82, 72, 88, 3)),
  ],
);

final ShapeDef netLaptop = _icon(
  'net.laptop',
  'Laptop',
  const ['laptop', 'notebook', 'computer', 'client', 'portátil'],
  [
    UnitDetail.body(roundRectSvg(18, 16, 82, 64, 5)),
    UnitDetail.stroke(roundRectSvg(24, 22, 76, 58, 2)),
    UnitDetail.body('M6 68 H94 L90 78 Q89 80 86 80 H14 Q11 80 10 78 Z'),
    UnitDetail.stroke('M42 68 V69 Q42 72 45 72 H55 Q58 72 58 69 V68'),
  ],
);

final ShapeDef netMobile = _icon(
  'net.mobile',
  'Mobile phone',
  const ['mobile', 'phone', 'smartphone', 'cell', 'ios', 'android', 'móvil'],
  [
    UnitDetail.body(roundRectSvg(30, 8, 70, 92, 8)),
    UnitDetail.stroke('M45 16 H55 M44 84 H56'),
  ],
);

final ShapeDef netTablet = _icon(
  'net.tablet',
  'Tablet',
  const ['tablet', 'ipad', 'device', 'mobile'],
  [
    UnitDetail.body(roundRectSvg(16, 10, 84, 90, 7)),
    UnitDetail.solid(circleSvg(50, 17, 2.5)),
    UnitDetail.stroke('M42 83 H58'),
  ],
);

final ShapeDef netBrowser = _icon(
  'net.browser',
  'Browser',
  const ['browser', 'web', 'website', 'page', 'frontend', 'window'],
  [
    UnitDetail.body(roundRectSvg(8, 14, 92, 86, 6)),
    UnitDetail.stroke('M8 32 H92'),
    UnitDetail.solid(circleSvg(18, 23, 3)),
    UnitDetail.solid(circleSvg(27, 23, 3)),
    UnitDetail.solid(circleSvg(36, 23, 3)),
    UnitDetail.stroke(roundRectSvg(44, 19, 84, 27, 4)),
    UnitDetail.stroke('M20 46 H80 M20 58 H66 M20 70 H72'),
  ],
);

final ShapeDef netUser = _icon(
  'net.user',
  'User',
  const ['user', 'person', 'customer', 'account', 'people'],
  [
    UnitDetail.body('M18 90 C18 68 32 58 50 58 C68 58 82 68 82 90 Z'),
    UnitDetail.body(circleSvg(50, 32, 17)),
  ],
);

final ShapeDef netUsers = _icon(
  'net.users',
  'Users',
  const ['users', 'group', 'team', 'people', 'customers'],
  [
    UnitDetail.body(
      'M45.36 60.4 C49.55 52.32 57.48 48 68 48 C82 48 92 58 92 76 '
      'H65.54 C61.92 67.02 54.58 61.82 45.36 60.4 Z',
    ),
    UnitDetail.body(circleSvg(68, 26, 13)),
    UnitDetail.body('M12 90 C12 70 24 60 40 60 C56 60 68 70 68 90 Z'),
    UnitDetail.body(circleSvg(40, 38, 15)),
  ],
);

final ShapeDef netCloud = _icon(
  'net.cloud',
  'Cloud',
  const ['cloud', 'saas', 'hosting', 'provider', 'external'],
  [
    UnitDetail.path(
      parseUnitSvg(cloudSvg).transformed(const Affine2(0.9, 0, 0, 0.66, 5, 17)),
      DetailPaint.fillAndStroke,
    ),
  ],
);

final ShapeDef netInternet = _icon(
  'net.internet',
  'Internet',
  const ['internet', 'globe', 'web', 'world', 'www', 'public'],
  [
    UnitDetail.body(circleSvg(50, 50, 40)),
    UnitDetail.stroke(ellipseSvg(50, 50, 17, 40)),
    UnitDetail.stroke(
      'M10 50 H90 M15.36 30 H84.64 M15.36 70 H84.64 M50 10 V90',
    ),
  ],
);

final ShapeDef netRouter = _icon(
  'net.router',
  'Router',
  const ['router', 'routing', 'network', 'gateway'],
  [
    UnitDetail.body(circleSvg(50, 50, 40)),
    UnitDetail.stroke(
      'M50 16 V40 M43 33 L50 40 L57 33 M50 84 V60 M43 67 L50 60 L57 67 '
      'M40 50 H18 M25 43 L18 50 L25 57 M60 50 H82 M75 43 L82 50 L75 57',
    ),
  ],
);

final ShapeDef netSwitch = _icon(
  'net.switch',
  'Switch',
  const ['switch', 'hub', 'network', 'lan', 'ethernet', 'conmutador'],
  [
    UnitDetail.body(roundRectSvg(8, 28, 92, 72, 8)),
    UnitDetail.stroke(
      'M22 42 H76 M69 35 L76 42 L69 49 M78 58 H24 M31 51 L24 58 L31 65',
    ),
  ],
);

final ShapeDef netFirewall = _icon(
  'net.firewall',
  'Firewall',
  const ['firewall', 'security', 'waf', 'protection', 'wall', 'cortafuegos'],
  [
    UnitDetail.body(roundRectSvg(10, 16, 90, 84, 6)),
    UnitDetail.stroke(
      'M10 39 H90 M10 61 H90 M37 16 V39 M63 16 V39 '
      'M23 39 V61 M50 39 V61 M77 39 V61 M37 61 V84 M63 61 V84',
    ),
  ],
);

final ShapeDef netLoadBalancer = _icon(
  'net.loadBalancer',
  'Load balancer',
  const ['load balancer', 'lb', 'balancer', 'proxy', 'distribution'],
  [
    UnitDetail.body(roundRectSvg(8, 16, 92, 84, 10)),
    UnitDetail.stroke('M24 50 H42 L72 30 M42 50 H74 M42 50 L72 70'),
    UnitDetail.solid(circleSvg(24, 50, 5)),
    UnitDetail.solid(circleSvg(72, 30, 5)),
    UnitDetail.solid(circleSvg(74, 50, 5)),
    UnitDetail.solid(circleSvg(72, 70, 5)),
  ],
);

final ShapeDef netGateway = _icon(
  'net.gateway',
  'API gateway',
  const ['gateway', 'api', 'endpoint', 'rest', 'proxy'],
  [
    UnitDetail.body(roundRectSvg(8, 16, 92, 84, 10)),
    UnitDetail.stroke('M34 36 L20 50 L34 64 M66 36 L80 50 L66 64'),
    UnitDetail.solid(circleSvg(38, 50, 3.5)),
    UnitDetail.solid(circleSvg(50, 50, 3.5)),
    UnitDetail.solid(circleSvg(62, 50, 3.5)),
  ],
);

final ShapeDef netQueue = _icon(
  'net.queue',
  'Queue',
  const ['queue', 'message', 'broker', 'topic', 'stream', 'fifo'],
  [
    UnitDetail.body(roundRectSvg(6, 30, 94, 70, 8)),
    UnitDetail.stroke(roundRectSvg(16, 39, 32, 61, 3)),
    UnitDetail.stroke(roundRectSvg(42, 39, 58, 61, 3)),
    UnitDetail.solid(roundRectSvg(68, 39, 84, 61, 3)),
  ],
);

final ShapeDef netStorage = _icon(
  'net.storage',
  'Storage bucket',
  const ['storage', 'bucket', 'object', 'blob', 'files', 's3'],
  [
    UnitDetail.body(
      'M14 26 L22 82 A28 8 0 0 0 78 82 L86 26 A36 10 0 0 0 14 26 Z',
    ),
    UnitDetail.stroke('M14 26 A36 10 0 0 0 86 26'),
  ],
);

final ShapeDef netCache = _icon(
  'net.cache',
  'Cache',
  const ['cache', 'memory', 'redis', 'fast', 'ram'],
  [
    UnitDetail.stroke(
      'M36 12 V22 M50 12 V22 M64 12 V22 M36 78 V88 M50 78 V88 M64 78 V88 '
      'M12 36 H22 M12 50 H22 M12 64 H22 M78 36 H88 M78 50 H88 M78 64 H88',
    ),
    UnitDetail.body(roundRectSvg(22, 22, 78, 78, 6)),
    UnitDetail.solid('M55 30 L38 53 H49 L45 70 L62 46 H51 Z'),
  ],
);

final ShapeDef netFunction = _icon(
  'net.function',
  'Function',
  const ['function', 'serverless', 'lambda', 'faas', 'code'],
  [
    UnitDetail.body(roundRectSvg(14, 14, 86, 86, 12)),
    UnitDetail.stroke('M33 27 Q41 26 44 33 L64 73 M51 47 L36 73'),
  ],
);

final ShapeDef netContainer = _icon(
  'net.container',
  'Container',
  const ['container', 'docker', 'pod', 'image', 'oci'],
  [
    UnitDetail.body(roundRectSvg(8, 26, 92, 74, 4)),
    UnitDetail.stroke('M22 32 V68 M36 32 V68 M50 32 V68 M64 32 V68 M78 32 V68'),
  ],
);

final ShapeDef netService = _icon(
  'net.service',
  'Service',
  const ['service', 'microservice', 'api', 'hexagon', 'app'],
  [
    UnitDetail.body(
      polygonSvg([50, 8, 86, 29, 86, 71, 50, 92, 14, 71, 14, 29]),
    ),
    UnitDetail.stroke('M50 36 L37 59 H63 Z'),
    UnitDetail.solid(circleSvg(50, 36, 5)),
    UnitDetail.solid(circleSvg(37, 59, 5)),
    UnitDetail.solid(circleSvg(63, 59, 5)),
  ],
);

final ShapeDef netCdn = _icon(
  'net.cdn',
  'CDN',
  const ['cdn', 'edge', 'content delivery', 'distribution', 'cache'],
  [
    UnitDetail.stroke(
      'M57 50 H76 M53.5 56.06 L63 72.52 M46.5 56.06 L37 72.52 '
      'M43 50 H24 M46.5 43.94 L37 27.48 M53.5 43.94 L63 27.48',
    ),
    UnitDetail.solid(circleSvg(50, 50, 7)),
    UnitDetail.body(circleSvg(84, 50, 8)),
    UnitDetail.body(circleSvg(67, 79.44, 8)),
    UnitDetail.body(circleSvg(33, 79.44, 8)),
    UnitDetail.body(circleSvg(16, 50, 8)),
    UnitDetail.body(circleSvg(33, 20.56, 8)),
    UnitDetail.body(circleSvg(67, 20.56, 8)),
  ],
);

final ShapeDef netDns = _icon(
  'net.dns',
  'DNS',
  const ['dns', 'domain', 'name', 'resolver', 'lookup'],
  [
    UnitDetail.stroke('M50 10 V20 M50 38 V46 M50 64 V88 M36 88 H64'),
    UnitDetail.body('M50 20 H80 L88 29 L80 38 H50 Z'),
    UnitDetail.body('M50 46 H20 L12 55 L20 64 H50 Z'),
  ],
);

final ShapeDef netVm = _icon(
  'net.vm',
  'Virtual machine',
  const ['vm', 'virtual machine', 'instance', 'compute', 'host'],
  [
    UnitDetail.body(
      'M26 28 V18 A6 6 0 0 1 32 12 H84 A6 6 0 0 1 90 18 V64 '
      'A6 6 0 0 1 84 70 H74 V34 A6 6 0 0 0 68 28 Z',
    ),
    UnitDetail.stroke('M26 24 H90'),
    UnitDetail.body(roundRectSvg(10, 28, 74, 88, 6)),
    UnitDetail.stroke('M10 42 H74'),
    UnitDetail.solid(circleSvg(18, 35, 2.5)),
    UnitDetail.solid(circleSvg(26, 35, 2.5)),
  ],
);

final ShapeParam _zoneCorner = absoluteXParam(
  key: 'r',
  defaultValue: 10,
  max: 60,
);

final ShapeDef netZone = CustomShapeDef(
  id: 'net.zone',
  name: 'Zone',
  keywords: const ['zone', 'network', 'subnet', 'vpc', 'region', 'boundary'],
  defaultWidth: 320,
  defaultHeight: 220,
  isContainer: true,
  styleRole: StyleRole.container,
  initialProps: Map.unmodifiable({
    K.dash: Dash.dashed.id,
    K.tAlign: HAlign.left.id,
    K.tVAlign: VAlign.top.id,
  }),
  params: [_zoneCorner],
  builder: (c) => roundRectGeometry(
    c.w,
    c.h,
    minOf(paramOf(c, _zoneCorner), c.minSide / 2),
  ),
);

final List<ShapeDef> netShapes = List.unmodifiable([
  netServer,
  netDatabase,
  netClient,
  netLaptop,
  netMobile,
  netTablet,
  netBrowser,
  netUser,
  netUsers,
  netCloud,
  netInternet,
  netRouter,
  netSwitch,
  netFirewall,
  netLoadBalancer,
  netGateway,
  netQueue,
  netStorage,
  netCache,
  netFunction,
  netContainer,
  netService,
  netCdn,
  netDns,
  netVm,
  netZone,
]);
