library;

abstract final class K {
  static const String id = 'id';

  static const String kind = 'kind';

  static const String parent = 'parent';

  static const String order = 'order';

  static const String name = 'name';

  static const String locked = 'locked';

  static const String hidden = 'hidden';

  static const String link = 'link';

  static const String data = 'data';

  static const String x = 'x';

  static const String y = 'y';

  static const String w = 'w';

  static const String h = 'h';

  static const String rot = 'rot';

  static const String flipH = 'flipH';

  static const String flipV = 'flipV';

  static const String opacity = 'opacity';

  static const String drawn = 'drawn';

  static const String title = 'title';

  static const String profile = 'profile';

  static const String cover = 'cover';

  static const String coverColor = 'coverColor';

  static const String bg = 'bg';

  static const String grid = 'grid';

  static const String gridSize = 'gridSize';

  static const String snap = 'snap';

  static const String paperW = 'paperW';

  static const String paperH = 'paperH';

  static const String paper = 'paper';

  static const String paperAsset = 'paperAsset';

  static const String paperAssetPage = 'paperAssetPage';

  static const String recordings = 'recordings';

  static const String pageTitle = title;

  static const String shape = 'shape';

  static const String params = 'params';

  static const String fill = 'fill';

  static const String stroke = 'stroke';

  static const String strokeW = 'strokeW';

  static const String dash = 'dash';

  static const String shadow = 'shadow';

  static const String text = 'text';

  static const String font = 'font';

  static const String fontSize = 'fontSize';

  static const String tColor = 'tColor';

  static const String bold = 'bold';

  static const String italic = 'italic';

  static const String underline = 'underline';

  static const String strike = 'strike';

  static const String tAlign = 'tAlign';

  static const String tVAlign = 'tVAlign';

  static const String tPad = 'tPad';

  static const String tFit = 'tFit';

  static const String tFitMax = 'tFitMax';

  static const String from = 'from';

  static const String to = 'to';

  static const String route = 'route';

  static const String points = 'points';

  static const String startMarker = 'startMarker';

  static const String endMarker = 'endMarker';

  static const String textStart = 'textStart';

  static const String textEnd = 'textEnd';

  static const String brush = 'brush';

  static const String color = 'color';

  static const String size = 'size';

  static const String bw = 'bw';

  static const String bh = 'bh';

  static const String pts = 'pts';

  static const String prs = 'prs';

  static const String tlt = 'tlt';

  static const String tms = 'tms';

  static const String asset = 'asset';

  static const String crop = 'crop';

  static const String alt = 'alt';

  static const String corner = 'corner';
}

abstract final class NodeKind {
  static const String doc = 'doc';

  static const String page = 'page';

  static const String layer = 'layer';

  static const String group = 'group';

  static const String shape = 'shape';

  static const String connector = 'connector';

  static const String ink = 'ink';

  static const String image = 'image';

  static const String scene = 'scene';

  static const Set<String> all = {
    doc,
    page,
    layer,
    group,
    shape,
    connector,
    ink,
    image,
    scene,
  };
}
