// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'board_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class BoardL10nJa extends BoardL10n {
  BoardL10nJa([String locale = 'ja']) : super(locale);

  @override
  String get toolsLabel => 'ツール';

  @override
  String get allShapes => 'すべての図形…';

  @override
  String get searchShapesHint => '図形を検索';

  @override
  String get clearSearch => '検索を消去';

  @override
  String noShapesFound(String query) {
    return '「$query」に一致する図形はありません';
  }

  @override
  String librarySectionShow(String library) {
    return '$libraryを表示';
  }

  @override
  String librarySectionHide(String library) {
    return '$libraryを隠す';
  }

  @override
  String get brushPen => 'ペン';

  @override
  String get brushMarker => 'マーカー';

  @override
  String get brushHighlighter => '蛍光ペン';

  @override
  String get brushPencil => '鉛筆';

  @override
  String penSizeLabel(String size) {
    return '太さ$size';
  }

  @override
  String colorLabel(String hex) {
    return 'カラー$hex';
  }

  @override
  String get noColorLabel => 'なし';

  @override
  String get mixedValue => '混在';

  @override
  String get fillLabel => '塗り';

  @override
  String get fillTintsLabel => '淡い色';

  @override
  String get strokeLabel => '線';

  @override
  String get strokeStyleLabel => '線の種類';

  @override
  String get strokeNoneLabel => '線なし';

  @override
  String get dashSolid => '実線';

  @override
  String get dashDashed => '破線';

  @override
  String get dashDotted => '点線';

  @override
  String get dashDashDot => '一点鎖線';

  @override
  String get strokeWidthLabel => '太さ';

  @override
  String get strokeColorLabel => '線のカラー';

  @override
  String get textLabel => 'テキスト';

  @override
  String get textColorLabel => '文字のカラー';

  @override
  String get fontSizeLabel => '文字サイズ';

  @override
  String get textAlignLabel => '文字揃え';

  @override
  String get moreLabel => 'その他';

  @override
  String get routeLabel => '経路';

  @override
  String get startMarkerLabel => '始点';

  @override
  String get endMarkerLabel => '終点';

  @override
  String get inkColorLabel => 'インクのカラー';

  @override
  String get inkSizeLabel => '太さ';

  @override
  String get opacityLabel => '不透明度';

  @override
  String get shadowLabel => '影';

  @override
  String get markerNone => 'なし';

  @override
  String get markerArrow => '矢印';

  @override
  String get markerArrowOpen => '開いた矢印';

  @override
  String get markerTriangle => '三角形';

  @override
  String get markerTriangleOpen => '白抜き三角形';

  @override
  String get markerDiamond => 'ひし形';

  @override
  String get markerDiamondOpen => '白抜きひし形';

  @override
  String get markerCircle => '円';

  @override
  String get markerCircleOpen => '白抜き円';

  @override
  String get markerBar => '縦線';

  @override
  String get markerCrowOne => '1のみ';

  @override
  String get markerCrowMany => '多';

  @override
  String get markerCrowOneOrMany => '1以上';

  @override
  String get markerCrowZeroOrOne => '0または1';

  @override
  String get markerCrowZeroOrMany => '0以上';

  @override
  String get markerSlash => 'デフォルトフロー';

  @override
  String get inspectorTitle => 'インスペクタ';

  @override
  String get tabStyle => 'スタイル';

  @override
  String get tabText => 'テキスト';

  @override
  String get tabArrange => '配置';

  @override
  String get pageSettingsTitle => 'ページ';

  @override
  String get pageBackgroundLabel => '背景';

  @override
  String get pageBackgroundPaper => '用紙';

  @override
  String get gridStyleLabel => 'グリッド';

  @override
  String get gridDots => 'ドット';

  @override
  String get gridLines => '線';

  @override
  String get gridNone => 'なし';

  @override
  String get gridSizeLabel => 'グリッドの間隔';

  @override
  String get showGridLabel => 'グリッドを表示';

  @override
  String get snapLabel => 'グリッドに吸着';

  @override
  String get fontLabel => 'フォント';

  @override
  String get textStyleLabel => 'スタイル';

  @override
  String get vAlignLabel => '縦の位置';

  @override
  String get vAlignTop => '上';

  @override
  String get vAlignMiddle => '中央';

  @override
  String get vAlignBottom => '下';

  @override
  String get paddingLabel => '余白';

  @override
  String get textFitLabel => 'サイズ調整';

  @override
  String get fitNone => '固定';

  @override
  String get fitGrow => '広げる';

  @override
  String get fitShrink => '文字を縮小';

  @override
  String get fitFill => '短い文字を付箋いっぱいに';

  @override
  String get positionLabel => '位置';

  @override
  String get sizeLabel => 'サイズ';

  @override
  String get fieldX => 'X';

  @override
  String get fieldY => 'Y';

  @override
  String get fieldWidth => '幅';

  @override
  String get fieldHeight => '高さ';

  @override
  String get rotationLabel => '回転';

  @override
  String get alignLabel => '整列';

  @override
  String get distributeLabel => '均等配置';

  @override
  String get orderLabel => '重ね順';

  @override
  String get transformLabel => '反転と回転';

  @override
  String get groupingLabel => 'グループとロック';

  @override
  String get editSectionLabel => '編集';

  @override
  String get lockedSelectionHint => '選択項目はロックされています。スタイルを変えるにはロックを解除してください。';

  @override
  String get zoomMenuLabel => 'ズーム';

  @override
  String get backToContent => '内容に戻る';

  @override
  String get profileLabel => '作業の種類';

  @override
  String get profileBoard => 'ボード';

  @override
  String get profileDiagram => '図';

  @override
  String get profileSketch => 'スケッチ';

  @override
  String get profileNotebook => 'ノート';

  @override
  String get librariesToggle => '図形ライブラリ';

  @override
  String get inspectorToggle => 'インスペクタ';

  @override
  String get menuLabel => 'メニュー';

  @override
  String get closeLabel => '閉じる';

  @override
  String get keyDelete => 'Delete';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keySpace => 'スペース';

  @override
  String get keyTab => 'Tab';

  @override
  String get modCtrl => 'Ctrl';

  @override
  String get modShift => 'Shift';

  @override
  String get modAlt => 'Alt';

  @override
  String tooltipWithShortcut(String label, String shortcut) {
    return '$label($shortcut)';
  }

  @override
  String get cmd_edit_undo => '取り消す';

  @override
  String get cmd_edit_redo => 'やり直す';

  @override
  String get cmd_edit_cut => 'カット';

  @override
  String get cmd_edit_copy => 'コピー';

  @override
  String get cmd_edit_paste => 'ペースト';

  @override
  String get cmd_edit_duplicate => '複製';

  @override
  String get cmd_edit_delete => '削除';

  @override
  String get cmd_edit_selectAll => 'すべてを選択';

  @override
  String get cmd_edit_deselect => '選択を解除';

  @override
  String get cmd_edit_selectParent => 'グループを選択';

  @override
  String get cmd_edit_editText => 'テキストを編集';

  @override
  String get cmd_insert_shape => '図形';

  @override
  String get cmd_insert_sticky => '付箋';

  @override
  String get cmd_insert_text => 'テキストボックス';

  @override
  String get cmd_insert_line => '線';

  @override
  String get cmd_insert_arrow => '矢印';

  @override
  String get cmd_insert_connector => 'コネクタ';

  @override
  String get cmd_insert_image => '画像';

  @override
  String get cmd_arrange_bringForward => '前面へ';

  @override
  String get cmd_arrange_bringToFront => '最前面へ';

  @override
  String get cmd_arrange_sendBackward => '背面へ';

  @override
  String get cmd_arrange_sendToBack => '最背面へ';

  @override
  String get cmd_arrange_group => 'グループ化';

  @override
  String get cmd_arrange_ungroup => 'グループ解除';

  @override
  String get cmd_arrange_lock => 'ロック';

  @override
  String get cmd_arrange_unlockAll => 'すべてロック解除';

  @override
  String get cmd_arrange_alignLeft => '左揃え';

  @override
  String get cmd_arrange_alignCenter => '左右中央揃え';

  @override
  String get cmd_arrange_alignRight => '右揃え';

  @override
  String get cmd_arrange_alignTop => '上揃え';

  @override
  String get cmd_arrange_alignMiddle => '上下中央揃え';

  @override
  String get cmd_arrange_alignBottom => '下揃え';

  @override
  String get cmd_arrange_distributeH => '左右に均等配置';

  @override
  String get cmd_arrange_distributeV => '上下に均等配置';

  @override
  String get cmd_arrange_flipH => '左右反転';

  @override
  String get cmd_arrange_flipV => '上下反転';

  @override
  String get cmd_arrange_rotateCW => '右に回転';

  @override
  String get cmd_arrange_rotateCCW => '左に回転';

  @override
  String get cmd_format_bold => 'ボールド';

  @override
  String get cmd_format_italic => 'イタリック';

  @override
  String get cmd_format_underline => '下線';

  @override
  String get cmd_format_strike => '取り消し線';

  @override
  String get cmd_format_bigger => '文字を大きく';

  @override
  String get cmd_format_smaller => '文字を小さく';

  @override
  String get cmd_format_alignLeft => '文字を左揃え';

  @override
  String get cmd_format_alignCenter => '文字を中央揃え';

  @override
  String get cmd_format_alignRight => '文字を右揃え';

  @override
  String get cmd_format_copyStyle => 'スタイルをコピー';

  @override
  String get cmd_format_pasteStyle => 'スタイルをペースト';

  @override
  String get cmd_connector_straight => '直線';

  @override
  String get cmd_connector_elbow => 'かぎ線';

  @override
  String get cmd_connector_curve => '曲線';

  @override
  String get cmd_connector_cycleRoute => '経路を変更';

  @override
  String get cmd_connector_reverse => '向きを逆にする';

  @override
  String get cmd_connector_clearWaypoints => '経由点を削除';

  @override
  String get cmd_view_zoomIn => '拡大';

  @override
  String get cmd_view_zoomOut => '縮小';

  @override
  String get cmd_view_actualSize => '実際のサイズ';

  @override
  String get cmd_view_zoomToFit => '全体を表示';

  @override
  String get cmd_view_zoomToSelection => '選択範囲を拡大';

  @override
  String get cmd_view_lockZoom => 'ズームを固定';

  @override
  String get cmd_view_toggleGrid => 'グリッドを表示';

  @override
  String get cmd_view_toggleSnap => 'グリッドに吸着';

  @override
  String get cmd_view_toggleGuides => '配置ガイド';

  @override
  String get cmd_view_toggleConnectorMode => 'すばやく接続';

  @override
  String get cmd_tool_select => '選択';

  @override
  String get cmd_tool_hand => '手のひら';

  @override
  String get cmd_tool_connector => 'コネクタ';

  @override
  String get cmd_tool_text => 'テキスト';

  @override
  String get cmd_tool_pen => 'ペン';

  @override
  String get cmd_tool_eraser => '消しゴム';

  @override
  String get cmd_tool_shape => '図形';

  @override
  String get cmd_page_add => 'ページを追加';

  @override
  String get cmd_page_addFromPdf => 'PDFのページを追加…';

  @override
  String get cmd_page_addFromPictures => '画像をページとして追加…';

  @override
  String get cmd_page_delete => 'ページを削除';

  @override
  String get cmd_page_clear => 'ページを消去';

  @override
  String get clearPageConfirmTitle => 'このページの内容をすべて消去しますか?';

  @override
  String get clearPageConfirmMessage => '「取り消す」でいつでも元に戻せます。';

  @override
  String get pageClearedNotice => 'ページを消去しました';

  @override
  String elementsDeletedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個の要素を削除しました',
    );
    return '$_temp0';
  }

  @override
  String get cmd_page_goToLinked => 'リンク先のページへ移動';

  @override
  String get cmd_page_next => '次のページ';

  @override
  String get cmd_page_previous => '前のページ';

  @override
  String get cmd_layer_add => 'レイヤーを追加';

  @override
  String get cmd_page_setBackground => 'ページの背景';

  @override
  String get cmd_page_setGrid => 'グリッドの種類';

  @override
  String get cmd_page_setGridSize => 'グリッドの間隔';

  @override
  String get cmd_page_duplicate => 'ページを複製';

  @override
  String get cmd_page_move => 'ページを移動';

  @override
  String get cmd_page_rename => 'ページ名を変更';

  @override
  String get cmd_page_setTitle => 'ページのタイトル';

  @override
  String get pageDeletedNotice => 'ページを削除しました';

  @override
  String get findHint => 'この書類内を検索';

  @override
  String get findPrevious => '前の一致';

  @override
  String get findNext => '次の一致';

  @override
  String get findClose => '検索を閉じる';

  @override
  String get findNone => '一致なし';

  @override
  String get findSkipsHandwriting => '手書きは検索の対象外です。';

  @override
  String get findMayMissHandwriting => '手書きの一部は認識できていない可能性があります。';

  @override
  String findInPageTitle(int number) {
    return '$numberページのタイトル内';
  }

  @override
  String get findReading => 'ページを検索中…';

  @override
  String findMatchOf(int current, int count) {
    return '$count件中$current件目';
  }

  @override
  String get cmd_page_setPaper => '用紙を変更';

  @override
  String get cmd_page_goTo => 'ページへ移動';

  @override
  String get cmd_view_fitWidth => '幅に合わせる';

  @override
  String get cmd_view_fitPage => '用紙全体を表示';

  @override
  String get library_basic => '基本図形';

  @override
  String get library_note => '付箋';

  @override
  String get library_flow => 'フローチャート';

  @override
  String get library_uml => 'UML';

  @override
  String get library_er => 'ER図';

  @override
  String get library_net => 'ネットワークとインフラ';

  @override
  String get library_c4 => 'C4モデル';

  @override
  String get shape_basic_rect => '長方形';

  @override
  String get shape_basic_roundRect => '角丸長方形';

  @override
  String get shape_basic_ellipse => '楕円';

  @override
  String get shape_basic_triangle => '三角形';

  @override
  String get shape_basic_rightTriangle => '直角三角形';

  @override
  String get shape_basic_diamond => 'ひし形';

  @override
  String get shape_basic_parallelogram => '平行四辺形';

  @override
  String get shape_basic_trapezoid => '台形';

  @override
  String get shape_basic_pentagon => '五角形';

  @override
  String get shape_basic_hexagon => '六角形';

  @override
  String get shape_basic_octagon => '八角形';

  @override
  String get shape_basic_star => '星';

  @override
  String get shape_basic_arrow => 'ブロック矢印';

  @override
  String get shape_basic_doubleArrow => '両方向矢印';

  @override
  String get shape_basic_chevron => '山形';

  @override
  String get shape_basic_cross => '十字';

  @override
  String get shape_basic_callout => '吹き出し';

  @override
  String get shape_basic_cloud => '雲';

  @override
  String get shape_basic_cylinder => '円柱';

  @override
  String get shape_basic_cube => '立方体';

  @override
  String get shape_basic_bracketLeft => '左大かっこ';

  @override
  String get shape_basic_bracketRight => '右大かっこ';

  @override
  String get shape_basic_braceLeft => '左中かっこ';

  @override
  String get shape_basic_braceRight => '右中かっこ';

  @override
  String get shape_basic_text => 'テキスト';

  @override
  String get shape_note_sticky => '付箋';

  @override
  String get shape_flow_process => '処理';

  @override
  String get shape_flow_decision => '判断';

  @override
  String get shape_flow_terminator => '端子';

  @override
  String get shape_flow_data => 'データ';

  @override
  String get shape_flow_document => '書類';

  @override
  String get shape_flow_multiDocument => '複数書類';

  @override
  String get shape_flow_predefinedProcess => '定義済み処理';

  @override
  String get shape_flow_manualInput => '手操作入力';

  @override
  String get shape_flow_preparation => '準備';

  @override
  String get shape_flow_database => 'データベース';

  @override
  String get shape_flow_storedData => '記憶データ';

  @override
  String get shape_flow_internalStorage => '内部記憶';

  @override
  String get shape_flow_display => '表示';

  @override
  String get shape_flow_delay => '遅延';

  @override
  String get shape_flow_manualOperation => '手作業';

  @override
  String get shape_flow_connector => '結合子';

  @override
  String get shape_flow_offPage => '他ページ結合子';

  @override
  String get shape_flow_merge => '組合せ';

  @override
  String get shape_flow_or => '論理和';

  @override
  String get shape_flow_summing => '和接合';

  @override
  String get shape_flow_card => 'カード';

  @override
  String get shape_flow_annotation => '注釈';

  @override
  String get shape_uml_class => 'クラス';

  @override
  String get shape_uml_interface => 'インターフェース';

  @override
  String get shape_uml_package => 'パッケージ';

  @override
  String get shape_uml_note => 'ノート';

  @override
  String get shape_uml_actor => 'アクター';

  @override
  String get shape_uml_useCase => 'ユースケース';

  @override
  String get shape_uml_component => 'コンポーネント';

  @override
  String get shape_uml_node => 'ノード';

  @override
  String get shape_uml_artifact => '成果物';

  @override
  String get shape_uml_object => 'オブジェクト';

  @override
  String get shape_uml_lifeline => 'ライフライン';

  @override
  String get shape_uml_activation => '活性区間';

  @override
  String get shape_uml_state => '状態';

  @override
  String get shape_uml_initial => '開始状態';

  @override
  String get shape_uml_final => '終了状態';

  @override
  String get shape_uml_choice => '選択';

  @override
  String get shape_uml_fork => 'フォーク/ジョイン';

  @override
  String get shape_uml_frame => 'フレーム';

  @override
  String get shape_uml_boundary => 'バウンダリ';

  @override
  String get shape_uml_control => 'コントロール';

  @override
  String get shape_uml_entity => 'エンティティ';

  @override
  String get shape_uml_providedInterface => '提供インターフェース';

  @override
  String get shape_uml_requiredInterface => '要求インターフェース';

  @override
  String get shape_er_entity => 'エンティティ';

  @override
  String get shape_er_weakEntity => '弱エンティティ';

  @override
  String get shape_er_attribute => '属性';

  @override
  String get shape_er_keyAttribute => 'キー属性';

  @override
  String get shape_er_relationship => 'リレーションシップ';

  @override
  String get shape_er_weakRelationship => '弱リレーションシップ';

  @override
  String get shape_er_associativeEntity => '連関エンティティ';

  @override
  String get shape_er_multivaluedAttribute => '多値属性';

  @override
  String get shape_er_derivedAttribute => '導出属性';

  @override
  String get shape_er_specialization => '特化';

  @override
  String get shape_er_constraint => '排他/重複';

  @override
  String get shape_net_server => 'サーバー';

  @override
  String get shape_net_database => 'データベース';

  @override
  String get shape_net_client => 'デスクトップPC';

  @override
  String get shape_net_laptop => 'ノートPC';

  @override
  String get shape_net_mobile => 'スマートフォン';

  @override
  String get shape_net_tablet => 'タブレット';

  @override
  String get shape_net_browser => 'ブラウザ';

  @override
  String get shape_net_user => 'ユーザー';

  @override
  String get shape_net_users => 'ユーザーグループ';

  @override
  String get shape_net_cloud => 'クラウド';

  @override
  String get shape_net_internet => 'インターネット';

  @override
  String get shape_net_router => 'ルーター';

  @override
  String get shape_net_switch => 'スイッチ';

  @override
  String get shape_net_firewall => 'ファイアウォール';

  @override
  String get shape_net_loadBalancer => 'ロードバランサー';

  @override
  String get shape_net_gateway => 'APIゲートウェイ';

  @override
  String get shape_net_queue => 'キュー';

  @override
  String get shape_net_storage => 'ストレージバケット';

  @override
  String get shape_net_cache => 'キャッシュ';

  @override
  String get shape_net_function => '関数';

  @override
  String get shape_net_container => 'コンテナ';

  @override
  String get shape_net_service => 'サービス';

  @override
  String get shape_net_cdn => 'CDN';

  @override
  String get shape_net_dns => 'DNS';

  @override
  String get shape_net_vm => '仮想マシン';

  @override
  String get shape_net_zone => 'ゾーン';

  @override
  String get shape_c4_person => '人';

  @override
  String get shape_c4_system => 'ソフトウェアシステム';

  @override
  String get shape_c4_externalSystem => '外部システム';

  @override
  String get shape_c4_container => 'コンテナ';

  @override
  String get shape_c4_component => 'コンポーネント';

  @override
  String get shape_c4_database => 'データベース';

  @override
  String get shape_c4_boundary => '境界';

  @override
  String get sheetHandleLabel => 'ドラッグでサイズ変更、下に引くと閉じる';

  @override
  String get insertLabel => '挿入';

  @override
  String get insertShapeLabel => '図形…';

  @override
  String get insertPhotosLabel => '写真';

  @override
  String get insertPictureFileLabel => 'ファイルから画像…';

  @override
  String get insertCameraLabel => '写真を撮る';

  @override
  String get backLabel => '戻る';

  @override
  String get formatTitle => 'フォーマット';

  @override
  String get styleClipboardLabel => 'スタイルのコピーとペースト';

  @override
  String get doneLabel => '完了';

  @override
  String get pagesAndLayersLabel => 'ページとレイヤー';

  @override
  String get drawWithFingerLabel => '指で描く';

  @override
  String get restHandLabel => '手を置いて書く';

  @override
  String get restHandDetail => 'ページを動かすときは、先に「選択」を選びます。';

  @override
  String get cmd_edit_pasteHere => 'ここにペースト';

  @override
  String get cmd_view_zoomTo50 => '50%に縮小';

  @override
  String get cmd_view_zoomTo200 => '200%に拡大';

  @override
  String get cmd_edit_selectSameKind => '同じ種類をすべて選択';

  @override
  String get cmd_edit_addLink => 'リンクを追加…';

  @override
  String get cmd_edit_openLink => 'リンクを開く…';

  @override
  String get cmd_tool_lasso => 'なげなわ';

  @override
  String get moreShapes => 'ほかの図形…';

  @override
  String get moreShapesTooltip => 'アイコン集を追加し、すべてのライブラリを表示';

  @override
  String addIconsOf(String name) {
    return '$nameのアイコンを追加';
  }

  @override
  String get library_custom => '自分の図形';

  @override
  String get myShapesEmpty => 'AIが描いた図形やアップロードした図形がここに表示されます。';

  @override
  String get myShapesCreateWithAi => 'AIで図形を作成';

  @override
  String get myShapesUpload => '図形をアップロード…';

  @override
  String get myShapesManage => '名前の変更と削除…';

  @override
  String get libraryGroupGeneral => '一般';

  @override
  String get libraryGroupSoftware => 'ソフトウェア';

  @override
  String get libraryGroupNetwork => 'ネットワーク';

  @override
  String get libraryGroupCloud => 'クラウド';

  @override
  String get paper_blank => '無地';

  @override
  String get paper_dots => 'ドット方眼';

  @override
  String get paper_grid_small => '方眼(小)';

  @override
  String get paper_grid_large => '方眼(大)';

  @override
  String get paper_ruled_narrow => '横罫(狭い)';

  @override
  String get paper_ruled_wide => '横罫(広い)';

  @override
  String get paper_cornell => 'コーネル式ノート';

  @override
  String get paper_legal => 'リーガルパッド';

  @override
  String get paper_column_one => '余白付き横罫';

  @override
  String get paper_column_two => '2段組';

  @override
  String get paper_todo => 'ToDoリスト';

  @override
  String get paper_day => '1日';

  @override
  String get paper_week => '1週間';

  @override
  String get paper_month => '1か月';

  @override
  String get paper_engineering => '1mm方眼';

  @override
  String get paper_isometric => 'アイソメ';

  @override
  String get paper_hex => '六角形';

  @override
  String get paper_music_staff => '五線譜';

  @override
  String get paper_music_tab => 'タブ譜';

  @override
  String get paper_music_staffTab => '五線譜とタブ譜';

  @override
  String get paperGroup_basic => '基本';

  @override
  String get paperGroup_writing => '筆記';

  @override
  String get paperGroup_planner => '手帳';

  @override
  String get paperGroup_technical => '製図';

  @override
  String get paperGroup_music => '音楽';

  @override
  String get paperColor_white => 'ホワイト';

  @override
  String get paperColor_cream => 'クリーム';

  @override
  String get paperColor_yellow => 'イエロー';

  @override
  String get paperColor_dark => 'ダーク';

  @override
  String get paperSize_a4 => 'A4';

  @override
  String get paperSize_letter => 'レター';

  @override
  String get paperSize_a5 => 'A5';

  @override
  String get paperSize_pocket => 'スマホ';

  @override
  String get cover_plain => '無地';

  @override
  String get cover_linen => 'リネン';

  @override
  String get cover_ribbon => 'リボン';

  @override
  String get cover_marble => 'マーブル';

  @override
  String get cover_bands => 'ストライプ';

  @override
  String get cover_circles => '円';

  @override
  String get cover_sunrise => '日の出';

  @override
  String get cover_mountains => '山並み';

  @override
  String get cover_tiles => 'タイル';

  @override
  String get cover_terrazzo => 'テラゾー';

  @override
  String get cover_waves => '波';

  @override
  String get cover_constellation => '星座';

  @override
  String get cover_halftone => 'ドット';

  @override
  String get cover_chevron => 'ジグザグ';

  @override
  String get coverGroup_plain => '無地';

  @override
  String get coverGroup_geometric => '幾何学';

  @override
  String get coverGroup_pattern => '柄';

  @override
  String get notebookNewTitle => '新しいノート';

  @override
  String get notebookNameLabel => '名前';

  @override
  String get notebookCoverTab => '表紙';

  @override
  String get notebookPaperTab => '用紙';

  @override
  String get notebookCreate => '作成';

  @override
  String get notebookNoCover => '表紙なし';

  @override
  String get notebookColorLabel => 'カラー';

  @override
  String get notebookSizeLabel => 'サイズ';

  @override
  String get notebookOrientationLabel => '向き';

  @override
  String get notebookPortrait => '縦';

  @override
  String get notebookLandscape => '横';

  @override
  String get notebookPaperColorLabel => '用紙のカラー';

  @override
  String get notebookPreviewLabel => '表紙と最初のページのプレビュー';

  @override
  String get notebookLikeThisPage => 'このページと同じ';

  @override
  String get addPageFromPdf => 'PDFから';

  @override
  String get addPageFromPhotos => '写真から';

  @override
  String get notebookPagesTitle => 'ページ';

  @override
  String get notebookContentsTab => '目次';

  @override
  String notebookPageCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String notebookPageOf(int index, int count) {
    return '$countページ中$indexページ目';
  }

  @override
  String notebookPageNumber(int number) {
    return 'ページ$number';
  }

  @override
  String get notebookCurrentPage => '現在のページ';

  @override
  String get notebookPageMenuLabel => 'ページの操作';

  @override
  String get notebookPageTitleHint => 'ページ一覧に表示され、検索で見つかります。空にすると削除されます。';

  @override
  String get notebookMoveEarlier => '前に移動';

  @override
  String get notebookMoveLater => '後ろに移動';

  @override
  String get notebookReorderHint => 'ドラッグで並べ替え';

  @override
  String get cancelLabel => 'キャンセル';

  @override
  String get okLabel => 'OK';

  @override
  String get searchHint => '検索';

  @override
  String get clearTextLabel => 'テキストを消去';

  @override
  String get dismissNoticeLabel => '閉じる';

  @override
  String get libraryFilterAll => 'すべて';

  @override
  String get libraryGroupBusiness => 'ビジネス';

  @override
  String get libraryGroupEngineering => '工学';

  @override
  String get libraryGroupDesign => 'デザイン';

  @override
  String get library_bpmn => 'BPMN';

  @override
  String get library_ui => 'ワイヤーフレーム';

  @override
  String get library_elec => '電気回路';

  @override
  String get library_logic => '論理ゲート';

  @override
  String get library_pid => 'プロセス(P&ID)';

  @override
  String get library_plan => '間取り図';

  @override
  String get shape_bpmn_startEvent => '開始イベント';

  @override
  String get shape_bpmn_startMessage => 'メッセージ開始イベント';

  @override
  String get shape_bpmn_startTimer => 'タイマー開始イベント';

  @override
  String get shape_bpmn_startError => 'エラー開始イベント';

  @override
  String get shape_bpmn_intermediateEvent => '中間イベント';

  @override
  String get shape_bpmn_intermediateMessageCatch => 'メッセージ受信イベント';

  @override
  String get shape_bpmn_intermediateMessageThrow => 'メッセージ送信イベント';

  @override
  String get shape_bpmn_intermediateTimer => 'タイマーイベント';

  @override
  String get shape_bpmn_intermediateError => 'エラー境界イベント';

  @override
  String get shape_bpmn_endEvent => '終了イベント';

  @override
  String get shape_bpmn_endMessage => 'メッセージ終了イベント';

  @override
  String get shape_bpmn_endError => 'エラー終了イベント';

  @override
  String get shape_bpmn_task => 'タスク';

  @override
  String get shape_bpmn_userTask => 'ユーザータスク';

  @override
  String get shape_bpmn_serviceTask => 'サービスタスク';

  @override
  String get shape_bpmn_subProcess => 'サブプロセス';

  @override
  String get shape_bpmn_exclusiveGateway => '排他ゲートウェイ';

  @override
  String get shape_bpmn_parallelGateway => '並列ゲートウェイ';

  @override
  String get shape_bpmn_inclusiveGateway => '包含ゲートウェイ';

  @override
  String get shape_bpmn_eventGateway => 'イベントゲートウェイ';

  @override
  String get shape_bpmn_dataObject => 'データオブジェクト';

  @override
  String get shape_bpmn_dataStore => 'データストア';

  @override
  String get shape_bpmn_pool => 'プール';

  @override
  String get shape_bpmn_lane => 'レーン';

  @override
  String get shape_bpmn_annotation => 'テキスト注釈';

  @override
  String get shape_ui_phone => 'スマートフォン';

  @override
  String get shape_ui_browser => 'ブラウザウインドウ';

  @override
  String get shape_ui_card => 'カード';

  @override
  String get shape_ui_modal => 'モーダルダイアログ';

  @override
  String get shape_ui_button => 'ボタン';

  @override
  String get shape_ui_textField => 'テキストフィールド';

  @override
  String get shape_ui_dropdown => 'ドロップダウン';

  @override
  String get shape_ui_checkbox => 'チェックボックス';

  @override
  String get shape_ui_radio => 'ラジオボタン';

  @override
  String get shape_ui_toggle => 'スイッチ';

  @override
  String get shape_ui_slider => 'スライダー';

  @override
  String get shape_ui_image => '画像';

  @override
  String get shape_ui_icon => 'アイコン';

  @override
  String get shape_ui_navBar => 'ナビゲーションバー';

  @override
  String get shape_ui_tabBar => 'タブバー';

  @override
  String get shape_ui_listItem => 'リスト項目';

  @override
  String get shape_elec_resistor => '抵抗器';

  @override
  String get shape_elec_resistorAnsi => '抵抗器(ANSI)';

  @override
  String get shape_elec_variableResistor => '可変抵抗器';

  @override
  String get shape_elec_capacitor => 'コンデンサ';

  @override
  String get shape_elec_capacitorPolarized => '有極性コンデンサ';

  @override
  String get shape_elec_inductor => 'インダクタ';

  @override
  String get shape_elec_diode => 'ダイオード';

  @override
  String get shape_elec_led => 'LED';

  @override
  String get shape_elec_zener => 'ツェナーダイオード';

  @override
  String get shape_elec_npn => 'NPNトランジスタ';

  @override
  String get shape_elec_pnp => 'PNPトランジスタ';

  @override
  String get shape_elec_nmos => 'Nチャネル MOSFET';

  @override
  String get shape_elec_pmos => 'Pチャネル MOSFET';

  @override
  String get shape_elec_opAmp => 'オペアンプ';

  @override
  String get shape_elec_ground => '接地';

  @override
  String get shape_elec_chassisGround => 'フレーム接地';

  @override
  String get shape_elec_battery => '電池';

  @override
  String get shape_elec_dcSource => '直流電圧源';

  @override
  String get shape_elec_acSource => '交流電源';

  @override
  String get shape_elec_currentSource => '電流源';

  @override
  String get shape_elec_dependentVoltage => '従属電圧源';

  @override
  String get shape_elec_dependentCurrent => '従属電流源';

  @override
  String get shape_elec_voltmeter => '電圧計';

  @override
  String get shape_elec_ammeter => '電流計';

  @override
  String get shape_elec_switch => 'スイッチ(SPST)';

  @override
  String get shape_elec_pushButton => '押しボタンスイッチ';

  @override
  String get shape_elec_fuse => 'ヒューズ';

  @override
  String get shape_elec_lamp => 'ランプ';

  @override
  String get shape_elec_motor => '電動機';

  @override
  String get shape_elec_transformer => '変圧器';

  @override
  String get shape_elec_speaker => 'スピーカー';

  @override
  String get shape_elec_microphone => 'マイク';

  @override
  String get shape_elec_antenna => 'アンテナ';

  @override
  String get shape_elec_junction => '接続点';

  @override
  String get shape_elec_terminal => '端子';

  @override
  String get shape_logic_and => 'ANDゲート';

  @override
  String get shape_logic_or => 'ORゲート';

  @override
  String get shape_logic_not => 'NOTゲート';

  @override
  String get shape_logic_nand => 'NANDゲート';

  @override
  String get shape_logic_nor => 'NORゲート';

  @override
  String get shape_logic_xor => 'XORゲート';

  @override
  String get shape_logic_xnor => 'XNORゲート';

  @override
  String get shape_logic_buffer => 'バッファ';

  @override
  String get shape_logic_dFlipFlop => 'Dフリップフロップ';

  @override
  String get shape_logic_jkFlipFlop => 'JKフリップフロップ';

  @override
  String get shape_logic_mux2 => 'マルチプレクサ 2:1';

  @override
  String get shape_logic_decoder => 'デコーダ';

  @override
  String get shape_logic_clock => 'クロック源';

  @override
  String get shape_logic_inputPin => '入力ピン';

  @override
  String get shape_logic_outputPin => '出力ピン';

  @override
  String get shape_pid_tank => 'タンク';

  @override
  String get shape_pid_verticalDrum => '縦型ドラム';

  @override
  String get shape_pid_horizontalDrum => '横型ドラム';

  @override
  String get shape_pid_column => '塔';

  @override
  String get shape_pid_centrifugalPump => '遠心ポンプ';

  @override
  String get shape_pid_compressor => '圧縮機';

  @override
  String get shape_pid_heatExchanger => '多管円筒形熱交換器';

  @override
  String get shape_pid_filter => 'ろ過器';

  @override
  String get shape_pid_agitator => '攪拌機';

  @override
  String get shape_pid_gateValve => '仕切弁';

  @override
  String get shape_pid_globeValve => '玉形弁';

  @override
  String get shape_pid_checkValve => '逆止弁';

  @override
  String get shape_pid_ballValve => 'ボール弁';

  @override
  String get shape_pid_controlValve => '調節弁';

  @override
  String get shape_pid_reliefValve => '安全弁';

  @override
  String get shape_pid_instrumentField => '現場計器';

  @override
  String get shape_pid_instrumentPanel => '盤面計器';

  @override
  String get shape_pid_instrumentDcs => 'DCS機能';

  @override
  String get shape_plan_wall => '壁';

  @override
  String get shape_plan_column => '柱';

  @override
  String get shape_plan_door => '片開きドア';

  @override
  String get shape_plan_doubleDoor => '両開きドア';

  @override
  String get shape_plan_slidingDoor => '引き戸';

  @override
  String get shape_plan_window => '窓';

  @override
  String get shape_plan_stairs => '階段';

  @override
  String get shape_plan_table => 'テーブル';

  @override
  String get shape_plan_chair => '椅子';

  @override
  String get shape_plan_bed => 'ベッド';

  @override
  String get shape_plan_sofa => 'ソファ';

  @override
  String get shape_plan_toilet => 'トイレ';

  @override
  String get shape_plan_sink => '洗面台';

  @override
  String get shape_plan_bathtub => '浴槽';

  @override
  String get shape_plan_counter => 'キッチンカウンター';

  @override
  String get shape_plan_dimension => '寸法線';

  @override
  String notebookPageAdded(int number) {
    return 'ページ$numberを追加しました';
  }

  @override
  String get allInkColorsLabel => 'すべての色';

  @override
  String get presentLeaveLabel => '終了';

  @override
  String get presentLeaveTooltip => 'プレゼンテーションを終了';

  @override
  String get presentShowAll => '全体を表示';

  @override
  String get presentPointerLabel => 'ポインター';

  @override
  String get savedPensLabel => '保存したペン';

  @override
  String get savePenLabel => 'このペンを保存';

  @override
  String get savedPensFullLabel => '別のペンを保存するには、1本削除してください。';

  @override
  String savedPenName(String brush, String size) {
    return '$brush $size';
  }

  @override
  String removeSavedPenLabel(String pen) {
    return '$penを削除';
  }

  @override
  String get customColorLabel => 'カスタムカラー';

  @override
  String get colorHueLabel => '色相';

  @override
  String get colorShadeLabel => '彩度と明るさ';

  @override
  String get colorCodeLabel => 'カラーコード';

  @override
  String get useColorLabel => '使う';

  @override
  String get eraserSmallLabel => '消しゴム（小）';

  @override
  String get eraserMediumLabel => '消しゴム（中）';

  @override
  String get eraserLargeLabel => '消しゴム（大）';

  @override
  String get eraserModeLabel => '消す対象';

  @override
  String get eraserPartLabel => '触れた部分だけ';

  @override
  String get eraserWholeLabel => '線を丸ごと';

  @override
  String get eraserHighlighterLabel => '蛍光ペンだけ';

  @override
  String get cmd_tool_wire => '配線';

  @override
  String get writingBoxLabel => '拡大手書き';

  @override
  String get writingBoxDetail => '大きく書いて小さく残す';

  @override
  String get writingBoxCloseLabel => '拡大手書きを閉じる';

  @override
  String get writingBackLabel => '左へ移動';

  @override
  String get writingForwardLabel => '右へ移動';

  @override
  String get writingPreviousLineLabel => '前の行';

  @override
  String get writingNextLineLabel => '次の行';

  @override
  String get writingMoveLabel => '拡大手書きの枠を移動';
}
