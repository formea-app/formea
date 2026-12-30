import 'dart:io';
import 'dart:typed_data';

import 'package:board_app/platform/file_dialogs.dart';

import 'test_zip.dart';

PickedFile drawioFile(String name, {String? as}) => PickedFile(
  name: as ?? name,
  bytes: File('../packages/board_io/test/fixtures/$name').readAsBytesSync(),
);

final Uint8List awsDownload = testZip({
  for (final (path, colour) in [
    ('Architecture-Group-Icons/AWS-Cloud-logo_32', '#232F3E'),
    ('Architecture-Group-Icons/Private-subnet_32', '#00A4A6'),
    ('Architecture-Group-Icons/Public-subnet_32', '#7AA116'),
    ('Architecture-Group-Icons/Virtual-private-cloud-VPC_32', '#8C4FFF'),
    (
      'Architecture-Service-Icons/Arch_Compute/64/Arch_AWS-Lambda_64',
      '#ED7100',
    ),
    (
      'Architecture-Service-Icons/Arch_Containers/64/'
          'Arch_Amazon-Elastic-Container-Service_64',
      '#ED7100',
    ),
    (
      'Architecture-Service-Icons/Arch_Databases/64/Arch_Amazon-RDS_64',
      '#C925D1',
    ),
    (
      'Architecture-Service-Icons/Arch_Storage/64/'
          'Arch_Amazon-Simple-Storage-Service_64',
      '#7AA116',
    ),
    (
      'Resource-Icons/Res_General-Icons/Res_48_Light/Res_Users_48_Light',
      '#232F3E',
    ),
    (
      'Resource-Icons/Res_Networking-Content-Delivery/'
          'Res_Amazon-VPC_NAT-Gateway_48',
      '#8C4FFF',
    ),
    (
      'Resource-Icons/Res_Networking-Content-Delivery/'
          'Res_Elastic-Load-Balancing_Application-Load-Balancer_48',
      '#8C4FFF',
    ),
  ])
    'Icon-package_07312026/'
        '${path.replaceFirst('-Icons/', '-Icons_07312026/')}.svg': testSvg(
      colour,
    ),
});
