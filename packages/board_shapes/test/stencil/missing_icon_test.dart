import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

void main() {
  test('it is the size and the build of the icon it stands for', () {
    final def = missingIcon('aws.lambda')!;
    expect((def.defaultWidth, def.defaultHeight), (64, 88));
    expect(def.styleRole, StyleRole.artwork);
    expect(def.library, 'aws');
    final g = def.build(const ShapeBuildContext(64, 88));
    expect(g.outline.bounds, const Rect2.fromLTRB(0, 0, 64, 64));
    expect(g.textBox, const Rect2.fromLTRB(0, 64, 64, 88));
    expect(g.outlinePaint, OutlinePaint.none);
    expect(g.details, isEmpty);
  });

  test('in a wide box the square stays square, over the whole label', () {
    final g = missingIcon(
      'aws.lambda',
    )!.build(const ShapeBuildContext(160, 88));
    expect(g.outline.bounds, const Rect2.fromLTRB(48, 0, 112, 64));
    expect(g.textBox, const Rect2.fromLTRB(0, 64, 160, 88));
  });

  test('its name is read from the id', () {
    String name(String id) => missingIcon(id)!.name;
    expect(name('aws.elasticLoadBalancing'), 'Elastic Load Balancing');
    expect(name('aws.ec2InstanceContents'), 'EC2 Instance Contents');
    expect(name('aws.route53'), 'Route53');
    expect(name('aws.rds'), 'RDS');
    expect(name('aws.vpcNATGateway'), 'VPC NAT Gateway');
    expect(name('aws.appRunner'), 'App Runner');
    expect(name('k8s.pod'), 'Pod');
  });

  test('null for what no pack could have named', () {
    final custom = customShapeIdOf('0a' * 32);
    for (final id in [
      '',
      'aws',
      'aws.',
      'aws.a b',
      'my.a.b',
      'AWS.x',
      custom,
    ]) {
      expect(missingIcon(id), isNull, reason: '"$id"');
    }
  });
}
