library;

import 'drawio_style.dart';

const String _prefix = 'mxgraph.aws4.';

const String awsLibrary = 'aws';

({String name, bool labelInside})? awsIconOf(String name, DrawioStyle s) {
  if (!name.startsWith(_prefix) || isAwsFrame(name)) return null;
  final own = name.substring(_prefix.length);
  final (key, inside) = switch (own) {
    'resourceIcon' => ('resIcon', false),
    'productIcon' => ('prIcon', true),
    _ => (null, false),
  };
  if (key == null) return (name: own, labelInside: false);
  return (name: _bare(s[key]) ?? own, labelInside: inside);
}

const double awsBandShare = 24 / 88;

bool isAwsFrame(String name) =>
    name == '${_prefix}group' || name == '${_prefix}groupCenter';

const double awsFramePadding = 8;

String? awsFrameIcon(DrawioStyle s) {
  final icon = _bare(s['grIcon']);
  if (icon != 'group_security_group') return icon;
  final stroke = parseDrawioColor(s['strokeColor']).color;
  final public = stroke != null && stroke.green > stroke.blue * 2;
  return public ? 'group_public_subnet' : 'group_private_subnet';
}

String? _bare(String? value) => value != null && value.startsWith(_prefix)
    ? value.substring(_prefix.length)
    : null;

String awsWords(String name) {
  final words = name.replaceAll('_', ' ').trim();
  return words.isEmpty ? words : words[0].toUpperCase() + words.substring(1);
}

final class AwsIconNames {
  AwsIconNames(Iterable<String> ids) {
    for (final id in ids) {
      if (id.startsWith('$awsLibrary.')) {
        final own = id.substring(awsLibrary.length + 1);
        _byName[own.toLowerCase()] = own;
      }
    }
  }

  final Map<String, String> _byName = {};

  final Map<String, String?> _found = {};

  bool has(String? id) =>
      id != null &&
      id.startsWith('$awsLibrary.') &&
      _byName[id.substring(awsLibrary.length + 1).toLowerCase()] ==
          id.substring(awsLibrary.length + 1);

  static final RegExp _version = RegExp(r'\d+$');

  String? find(String name) => _found.putIfAbsent(name, () {
    final own = _find(name.replaceAll('_', '').toLowerCase());
    return own == null ? null : '$awsLibrary.$own';
  });

  String? _find(String name) {
    final plain = name.replaceFirst(_version, '');
    for (final n in {name, plain}) {
      if (n.isEmpty) continue;
      final renamed = _renamed[n];
      if (renamed != null) {
        final own = _byName[renamed.toLowerCase()];
        if (own != null) return own;
      }
      final own = _byName[n] ?? _resource(n);
      if (own != null) return own;
    }
    return null;
  }

  String? _resource(String name) {
    String? found;
    for (final MapEntry(key: lower, value: own) in _byName.entries) {
      final at = own.length - name.length;
      if (at <= 0 || !lower.endsWith(name)) continue;
      if (own[at] == lower[at]) continue;
      if (found != null) return null;
      found = own;
    }
    return found;
  }
}

const Map<String, String> _renamed = {
  's3': 'simpleStorageService',
  'sqs': 'simpleQueueService',
  'sns': 'simpleNotificationService',
  'ses': 'simpleEmailService',
  'ecs': 'elasticContainerService',
  'ecsservice': 'elasticContainerServiceService',
  'ecstask': 'elasticContainerServiceTask',
  'ecr': 'elasticContainerRegistry',
  'eks': 'elasticKubernetesService',
  'iam': 'identityAndAccessManagement',
  'kms': 'keyManagementService',
  'msk': 'managedStreamingForApacheKafka',
  'ebs': 'elasticBlockStore',
  'elasticfilesystem': 'efs',
  'dynamodbdax': 'dynamodbAmazonDynamoDBAccelerator',
  'kinesisdatafirehose': 'dataFirehose',
  'kinesisdataanalytics': 'managedServiceForApacheFlink',
  'managedstreamingforkafka': 'managedStreamingForApacheKafka',
  'elasticsearchservice': 'opensearchService',
  'quicksight': 'quick',
  'singlesignon': 'iamIdentityCenter',
  'documentdbwithmongodbcompatibility': 'documentdb',
  'managedapachecassandraservice': 'keyspaces',
  'memorydbforredis': 'memorydb',
  'personalhealthdashboard': 'healthDashboard',
  'fsxforwindowsfileserver': 'fsxForWFS',
  'transferforsftp': 'transferFamily',
  'servermigrationservice': 'applicationMigrationService',
  'cloudenduremigration': 'applicationMigrationService',
  'augmentedai': 'augmentedAIA2I',
  'gamelift': 'gameliftServers',
  'outposts': 'outpostsFamily',
  'vpcprivatelink': 'privatelink',
  'vpc': 'virtualPrivateCloud',
  'lambdafunction': 'lambdaLambdaFunction',
  'instance': 'ec2Instance',
  'bucket': 'simpleStorageServiceBucket',
  'table': 'dynamodbTable',
  'topic': 'simpleNotificationServiceTopic',
  'endpoint': 'vpcEndpoints',
  'endpoints': 'vpcEndpoints',
  'router': 'vpcRouter',
  'peering': 'vpcPeeringConnection',
  'vpcpeering': 'vpcPeeringConnection',
  'permissions': 'identityAccessManagementPermissions',
  'rule': 'eventbridgeRule',
  'cluster': 'emrCluster',
  'filegateway': 'storageGatewayFileGateway',
  'volume': 'elasticBlockStoreVolume',
  'multiplevolumesresource': 'elasticBlockStoreMultipleVolumes',
  'registry': 'elasticContainerRegistryRegistry',
  'image': 'elasticContainerRegistryImage',
  'archive': 'simpleStorageServiceGlacierArchive',
  'vault': 'simpleStorageServiceGlacierVault',
  'gluecrawlers': 'glueCrawler',
  'sensor': 'iotSensor',
  'thing': 'iotThingGeneric',
  'rdsproxy': 'rdsProxyInstance',
  'rdsinstance': 'auroraAmazonRDSInstance',
  'rdsmysqlinstance': 'auroraMySQLInstance',
  'rdspostgresqlinstance': 'auroraPostgreSQLInstance',
  'rdsmariadbinstance': 'auroraMariaDBInstance',
  'rdsoracleinstance': 'auroraOracleInstance',
  'rdssqlserverinstance': 'auroraSQLServerInstance',
  'eventbridgecustomeventbusresource': 'eventbridgeCustomEventBus',
  'eventbridgedefaulteventbusresource': 'eventbridgeDefaultEventBus',
  'eventbridgesaaspartnereventbusresource': 'eventbridgeSaasPartnerEvent',
  'traditionalserver': 'server',
  'genericdatabase': 'database',
  'genericfirewall': 'firewall',
  'internetalt': 'internetAlt1',
  'internetalt22': 'internetAlt2',
  'groupawscloud': 'cloud',
  'groupawscloudalt': 'cloudLogo',
  'groupaccount': 'account',
  'groupregion': 'region',
  'groupvpc': 'virtualPrivateCloudVPC',
  'grouppublicsubnet': 'publicSubnet',
  'groupprivatesubnet': 'privateSubnet',
  'groupautoscalinggroup': 'autoScalingGroup',
  'groupcorporatedatacenter': 'corporateDataCenter',
  'groupelasticbeanstalk': 'elasticBeanstalk',
  'groupec2instancecontents': 'ec2InstanceContents',
  'grouponpremise': 'serverContents',
  'groupspotfleet': 'spotFleet',
  'groupawsstepfunctionsworkflow': 'stepFunctions',
};

Set<String> get awsRenamedIds => {
  for (final own in _renamed.values) '$awsLibrary.$own',
};
