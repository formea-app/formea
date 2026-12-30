import 'package:flutter/material.dart';

typedef StoreDevice = ({
  String name,
  Size size,
  double ratio,
  TargetPlatform platform,
  double top,
  double bottom,
});

const List<StoreDevice> storeDevices = [
  (
    name: 'iphone',
    size: Size(440, 956),
    ratio: 3,
    platform: TargetPlatform.iOS,
    top: 62,
    bottom: 34,
  ),
  (
    name: 'ipad',
    size: Size(1032, 1376),
    ratio: 2,
    platform: TargetPlatform.iOS,
    top: 24,
    bottom: 20,
  ),
  (
    name: 'mac',
    size: Size(1440, 900),
    ratio: 2,
    platform: TargetPlatform.macOS,
    top: 0,
    bottom: 0,
  ),
  (
    name: 'android-phone',
    size: Size(360, 800),
    ratio: 3,
    platform: TargetPlatform.android,
    top: 28,
    bottom: 24,
  ),
  (
    name: 'android-tablet',
    size: Size(800, 1280),
    ratio: 2,
    platform: TargetPlatform.android,
    top: 28,
    bottom: 24,
  ),
];

enum StoreScreen {
  uml('01_uml_class_diagram'),
  aiPrompt('02_ai_prompt'),
  aiDiagram('03_ai_diagram'),
  notebook('04_handwritten_notebook'),
  pdf('05_pdf_annotations'),
  board('06_whiteboard_brainstorm'),
  cloud('07_cloud_architecture'),
  home('08_home_library');

  const StoreScreen(this.file);

  final String file;
}

const Map<String, List<StoreScreen>> storePlan = {
  'iphone': StoreScreen.values,
  'ipad': StoreScreen.values,
  'mac': [
    StoreScreen.uml,
    StoreScreen.aiDiagram,
    StoreScreen.board,
    StoreScreen.cloud,
    StoreScreen.pdf,
  ],
  'android-phone': StoreScreen.values,
  'android-tablet': [
    StoreScreen.home,
    StoreScreen.notebook,
    StoreScreen.board,
    StoreScreen.uml,
  ],
};
