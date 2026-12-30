library;

abstract final class BoardPackAssets {
  static const String root = 'packages/board_packs/assets';

  static const List<String> bundled = ['k8s'];

  static const List<String> importable = ['aws', 'gcp'];

  static String pack(String id) => '$root/packs/$id.boardpack';

  static String license(String id) => '$root/packs/$id.LICENSE';

  static String notice(String id) => '$root/packs/$id.NOTICE';

  static String recipe(String id) => '$root/recipes/$id.json';
}
