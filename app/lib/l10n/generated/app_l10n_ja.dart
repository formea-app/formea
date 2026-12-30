// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppL10nJa extends AppL10n {
  AppL10nJa([String locale = 'ja']) : super(locale);

  @override
  String get homeBoardHint => '付箋';

  @override
  String get homeDiagramHint => 'フローチャート、UML';

  @override
  String get homeSketchHint => '自由に描く';

  @override
  String get homeNotebookHint => '手書きノート';

  @override
  String get homeTemplates => 'テンプレートから始める';

  @override
  String get homeRecent => '最近の項目';

  @override
  String get homeFavorites => 'お気に入り';

  @override
  String get homeTrash => 'ゴミ箱';

  @override
  String get homeEmpty => '上のカードを選んで最初の書類を作りましょう。';

  @override
  String get homeSearch => '書類を検索';

  @override
  String homeNoMatch(String query) {
    return '「$query」に一致する書類はありません。';
  }

  @override
  String get homeInside => '書類の中';

  @override
  String get homeInsideReading => '書類の中を検索中…';

  @override
  String get homeInsideHandwriting => '手書きを読み取っています…';

  @override
  String homeInsideMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ほか$countページ',
    );
    return '$_temp0';
  }

  @override
  String homeTrashNote(int days) {
    return 'ゴミ箱の書類は$days日後に削除されます。';
  }

  @override
  String get homeTrashEmpty => 'ゴミ箱は空です。';

  @override
  String get homeBack => '書類に戻る';

  @override
  String get homeQuickPage => 'すぐに書く';

  @override
  String quickPageTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String quickPageTitleNumbered(String title, int number) {
    return '$title($number)';
  }

  @override
  String homeSubjectEmpty(String name) {
    return 'いま作る書類は「$name」に入ります。';
  }

  @override
  String get homeSubjects => '科目';

  @override
  String get homeAllDocuments => 'すべて';

  @override
  String get subjectAdd => '科目を追加';

  @override
  String get subjectNewTitle => '新しい科目';

  @override
  String get subjectEditTitle => '科目を編集';

  @override
  String get subjectNameLabel => '名前';

  @override
  String get subjectNameHint => '数学、歴史、化学…';

  @override
  String get subjectColorLabel => 'カラー';

  @override
  String get subjectIconLabel => 'アイコン';

  @override
  String get subjectCreate => '追加';

  @override
  String get subjectSave => '保存';

  @override
  String get subjectRename => '名前を変更…';

  @override
  String get subjectRecolor => 'カラーを変更…';

  @override
  String get subjectChangeIcon => 'アイコンを変更…';

  @override
  String get subjectDelete => '科目を削除…';

  @override
  String subjectDeleteTitle(String name) {
    return '「$name」を削除しますか?';
  }

  @override
  String get subjectDeleteBody => '中の書類は消えず、「すべて」に残ります。';

  @override
  String get subjectDeleteAction => '削除';

  @override
  String get subjectIconBook => '読書';

  @override
  String get subjectIconCalculator => '数学';

  @override
  String get subjectIconFlask => '化学';

  @override
  String get subjectIconAtom => '物理';

  @override
  String get subjectIconLeaf => '生物';

  @override
  String get subjectIconGlobe => '地理';

  @override
  String get subjectIconLandmark => '歴史';

  @override
  String get subjectIconLanguages => '語学';

  @override
  String get subjectIconPalette => '美術';

  @override
  String get subjectIconMusic => '音楽';

  @override
  String get subjectIconCode => '情報';

  @override
  String get subjectIconDumbbell => '体育';

  @override
  String get entryMoveToSubject => '科目に移動';

  @override
  String get entryNoSubject => '科目なし';

  @override
  String get entryNewSubject => '新しい科目…';

  @override
  String get entryOpen => '開く';

  @override
  String get entryRename => '名前を変更…';

  @override
  String get entryDuplicate => '複製';

  @override
  String get entryFavorite => 'お気に入りに追加';

  @override
  String get entryUnfavorite => 'お気に入りから削除';

  @override
  String get entryTrash => 'ゴミ箱に入れる';

  @override
  String get entryRestore => '復元';

  @override
  String get entryDelete => '完全に削除';

  @override
  String get entryActions => 'その他の操作';

  @override
  String get editedJustNow => 'たった今編集';

  @override
  String editedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分前に編集',
    );
    return '$_temp0';
  }

  @override
  String editedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count時間前に編集',
    );
    return '$_temp0';
  }

  @override
  String get editedYesterday => '昨日編集';

  @override
  String editedOn(String date) {
    return '$dateに編集';
  }

  @override
  String get untitled => '名称未設定';

  @override
  String copyOf(String title) {
    return '$titleのコピー';
  }

  @override
  String get defaultPageName => 'ページ1';

  @override
  String get defaultLayerName => 'レイヤー1';

  @override
  String get cmdNew => '新規';

  @override
  String get cmdOpen => '開く…';

  @override
  String get cmdSave => '保存';

  @override
  String get cmdSaveAs => '別名で保存…';

  @override
  String get cmdClose => '閉じる';

  @override
  String get cmdImportDrawio => 'draw.ioを読み込む…';

  @override
  String get cmdImportPdf => 'PDFを読み込む…';

  @override
  String get cmdVersions => '以前のバージョン';

  @override
  String get versionsEmpty => '作業を進めると、この書類の以前のバージョンがここに表示されます。';

  @override
  String get versionsFooter => 'このデバイスにのみ保存されます。容量が足りなくなると、古いものから消えます。';

  @override
  String versionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countページ',
    );
    return '$_temp0';
  }

  @override
  String get versionRestoreMessage => '戻しても、今の書類はこのリストに残ります。';

  @override
  String get versionRestore => 'このバージョンに戻す';

  @override
  String get versionOpenCopy => 'コピーとして開く';

  @override
  String get versionFailed => 'このバージョンを開けませんでした。書類は変わっていません。';

  @override
  String get cmdFind => '検索…';

  @override
  String get cmdPresent => 'プレゼンテーション';

  @override
  String importedPageName(int number) {
    return 'ページ$number';
  }

  @override
  String get cmdInsertImage => '画像…';

  @override
  String get cmdHome => 'ホーム';

  @override
  String get cmdSettings => '設定…';

  @override
  String cmdAbout(String appName) {
    return '$appNameについて';
  }

  @override
  String get menuFile => 'ファイル';

  @override
  String get menuEdit => '編集';

  @override
  String get menuInsert => '挿入';

  @override
  String get menuArrange => '配置';

  @override
  String get menuView => '表示';

  @override
  String get menuWindow => 'ウインドウ';

  @override
  String get menuHelp => 'ヘルプ';

  @override
  String get menuOpenRecent => '最近使った項目を開く';

  @override
  String get menuNoRecent => '最近の項目なし';

  @override
  String get menuExport => '書き出す';

  @override
  String get exportEditable => 'Formeaで編集可能';

  @override
  String get exportEditableDetail => '画像の中に書類も保存します。隠した部分も含まれます。';

  @override
  String get exportDrawioDetail => '全ページを書き出し、続きを編集できます。手書きは画像になります。';

  @override
  String get menuButton => 'メニュー';

  @override
  String tabClose(String title) {
    return '「$title」を閉じる';
  }

  @override
  String get tabUnsaved => '未保存';

  @override
  String get statusSaving => '保存中…';

  @override
  String bannerSaveFailed(String title) {
    return '「$title」を保存できませんでした。変更内容はここに残っています。';
  }

  @override
  String get bannerRetry => '再試行';

  @override
  String get bannerSaveCopy => 'コピーを保存…';

  @override
  String get renameTitle => '名前を変更';

  @override
  String get renameLabel => 'タイトル';

  @override
  String get renameConfirm => '変更';

  @override
  String get dialogCancel => 'キャンセル';

  @override
  String get deleteForeverTitle => '完全に削除しますか?';

  @override
  String deleteForeverBody(String name) {
    return '「$name」を削除します。元に戻すことはできません。';
  }

  @override
  String get deleteForeverAction => '削除';

  @override
  String get importTitle => 'draw.ioファイルを読み込みますか?';

  @override
  String importBody(String name) {
    return '「$name」はdraw.ioの図です。新しい書類として読み込みますか?';
  }

  @override
  String get importAction => '読み込む';

  @override
  String get importWarningsTitle => '一部を変えて読み込みました';

  @override
  String get importKeptNote => '変更しなかった部分は、ここに表示されないものも含めて、draw.ioに元のまま戻ります。';

  @override
  String get importWarningsIntro => '元のファイルと見た目が違うところがあります:';

  @override
  String get importWarningsOk => 'OK';

  @override
  String importSummaryTitle(int imported, int total) {
    return '$total件中$imported件を読み込みました';
  }

  @override
  String get importSummaryWhere => '読み込んだものはライブラリにあります。';

  @override
  String get warnUnknownShape => '対応する図形がないため長方形で表示';

  @override
  String get warnApproximatedShape => '最も近い図形で表示';

  @override
  String get warnUnsupportedStyle => '簡略化したスタイル設定';

  @override
  String get warnUnsupportedArrow => '最も近い形に置き換えた矢印';

  @override
  String get warnUnresolvedEndpoint => '接続されていないコネクタの端';

  @override
  String get warnDroppedLink => 'Webアドレスではないため、ここでは開けないリンク';

  @override
  String get warnExternalImage => '枠だけを残したWeb上の画像';

  @override
  String get warnUnreadableImage => '読み取れなかった画像';

  @override
  String get warnMisplacedCell => '最初のレイヤーに移した要素';

  @override
  String get warnDroppedContent => 'ここでは表示されない内容';

  @override
  String get warnHiddenContent => '元のファイルで非表示の要素（非表示のままですが、送るコピーには含まれます）';

  @override
  String get warnUnreadablePage => '読み取れず空白で読み込んだページ';

  @override
  String openLinkTitle(String site) {
    return '$siteをブラウザで開きますか？';
  }

  @override
  String get openLinkAction => '開く';

  @override
  String get warnMissingIcons => 'ライブラリを追加するまで枠で表示されるアイコン';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsAppearance => '外観';

  @override
  String get themeSystem => 'システムに合わせる';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get settingsLanguage => '言語';

  @override
  String get languageSystem => 'システムに合わせる';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get settingsNewDocuments => '新規書類の種類';

  @override
  String get settingsPen => 'ペンだけで描く';

  @override
  String get settingsPenHint => 'ペンを使っているときは、指で描かずにボードの移動や選択をします。';

  @override
  String get settingsRest => '手を置いて書く';

  @override
  String get settingsRestHint =>
      '指や電池のないペン向けです。ペンか消しゴムを使っているときは1か所の接触だけを読み取るので、画面に手を置けます。ページを動かすときは、先に「選択」を選びます。';

  @override
  String get settingsHold => '描いて長押し';

  @override
  String get settingsHoldHint => '線の終わりで少し止めると、手描きの線や図形がきれいに整います。';

  @override
  String get settingsScribble => 'ぬりつぶして消去';

  @override
  String get settingsScribbleHint => '書いたものの上でペンを何度も往復させると消えます。鉛筆と蛍光ペンでは消えません。';

  @override
  String get backupSection => 'バックアップ';

  @override
  String get backupAll => 'すべてをバックアップ…';

  @override
  String get backupRestore => 'バックアップから復元…';

  @override
  String get backupHint =>
      'すべての書類を1つのファイルにまとめ、好きな場所に保管できます。無料で、アカウントも不要です。復元は追加だけを行い、ここにある書類が置き換えられたり削除されたりすることはありません。以前のバージョンは含まれません。';

  @override
  String get backupBusy => '処理中…';

  @override
  String get backupDone => 'バックアップを保存しました';

  @override
  String backupCount(int count) {
    return 'バックアップ内の書類：$count';
  }

  @override
  String backupLeftOut(int count) {
    return '読み取れず含まれていない書類：$count';
  }

  @override
  String get restoreDone => '復元しました';

  @override
  String restoreAdded(int count) {
    return '追加した書類：$count';
  }

  @override
  String restoreAlready(int count) {
    return 'すでにある同じ書類：$count';
  }

  @override
  String restoreLeftOut(int count) {
    return '追加できなかった書類：$count';
  }

  @override
  String restoreNotABackup(String name) {
    return '「$name」にFormeaの書類はありません。';
  }

  @override
  String get backupFailed => 'うまくいきませんでした。空き容量を確認して、もう一度お試しください。';

  @override
  String get settingsDone => '完了';

  @override
  String get aboutBody =>
      '端のないキャンバスに描けるボードと図のアプリです。アカウントは不要で、書類はこのデバイスに保存されます。';

  @override
  String noticeSaveFailed(String title) {
    return '「$title」を保存できませんでした。';
  }

  @override
  String noticeNotABoardFile(String name) {
    return '「$name」はこのアプリでは開けません。';
  }

  @override
  String noticeCorruptFile(String name) {
    return '「$name」は壊れているため開けませんでした。';
  }

  @override
  String noticeNeedsNewerApp(String name) {
    return '「$name」は新しいバージョンで作られています。アプリをアップデートすると開けます。';
  }

  @override
  String noticeUnreadableFile(String name) {
    return '「$name」を読み取れませんでした。移動または削除された可能性があります。';
  }

  @override
  String noticeNotDrawio(String name) {
    return '「$name」はdraw.ioの図ではありません。';
  }

  @override
  String noticePictureOnly(String name) {
    return '「$name」はただの画像です。書類を含めずに保存されています。';
  }

  @override
  String noticeMalformedDrawio(String name) {
    return '「$name」は壊れているため読み込めませんでした。';
  }

  @override
  String noticeDrawioTooLarge(String name) {
    return '「$name」は大きすぎて読み込めません。';
  }

  @override
  String noticePdfUnreadable(String name) {
    return 'PDF「$name」を開けませんでした。';
  }

  @override
  String noticePdfPassword(String name) {
    return 'PDF「$name」にはパスワードがかかっています。解除してからもう一度読み込んでください。';
  }

  @override
  String noticePdfTooLarge(String name) {
    return 'PDF「$name」は大きすぎて読み込めません。';
  }

  @override
  String get noticeExported => '書き出しました。';

  @override
  String get noticeExportFailed => '書き出せませんでした。';

  @override
  String get noticeUndoPartial => '一部の変更は取り消せませんでした。';

  @override
  String get noticeRedoPartial => '一部の変更はやり直せませんでした。';

  @override
  String get noticeRestHand => '手を画面に置いたまま書けます。';

  @override
  String get noticeRestHandAction => 'オンにする';

  @override
  String get presentKeepTitle => '書いた内容を残しますか？';

  @override
  String get presentKeepVersions => '破棄しても「以前のバージョン」に残ります。';

  @override
  String get presentKeepUndo => '破棄しても「取り消す」で元に戻せます。';

  @override
  String get presentKeep => '残す';

  @override
  String get presentDiscard => '書いた内容を破棄';

  @override
  String outsideUnsupported(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の項目を取り込めませんでした。',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnreadableImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count枚の画像を読み取れませんでした。',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnconvertedImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count枚の画像は、このデバイスで変換できない形式です。',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideImageTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count枚の画像が大きすぎます。',
    );
    return '$_temp0';
  }

  @override
  String get outsidePasteTooLarge => '一度に取り込むには多すぎたため、一部を省きました。';

  @override
  String outsideTooManyPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '画像が多すぎたため、$count枚を省きました。',
    );
    return '$_temp0';
  }

  @override
  String get outsideTextTruncated => 'テキストが長すぎたため、途中で切りました。';

  @override
  String get outsideNewerClipboard => '新しいバージョンでコピーされたため、ここにはペーストできません。';

  @override
  String outsideFailed(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'アプリの問題で$count件の項目を取り込めませんでした。',
    );
    return '$_temp0 $detail';
  }

  @override
  String get tplClassDiagram => 'クラス図';

  @override
  String get tplSequence => 'シーケンス図';

  @override
  String get tplFlowchart => 'フローチャート';

  @override
  String get tplClientServer => 'クライアントとサーバー';

  @override
  String get tplErModel => 'データモデル';

  @override
  String get tplNetwork => 'ネットワーク';

  @override
  String get tplCircuit => '回路';

  @override
  String get tplBrainstorm => 'ブレスト';

  @override
  String get tplKanban => 'タスクボード';

  @override
  String get tplRetrospective => 'ふりかえり';

  @override
  String get tplClassEntity => 'エンティティ';

  @override
  String get tplClassEntityBody => '+ id: Id\n+ 作成日: 日付';

  @override
  String get tplClassUser => 'ユーザー';

  @override
  String get tplClassUserBody => '+ 名前: 文字列\n+ メール: 文字列\n---\n+ 注文する()';

  @override
  String get tplClassOrder => '注文';

  @override
  String get tplClassOrderBody => '+ 合計: 数値\n+ 状態: 文字列\n---\n+ 支払う()';

  @override
  String get tplClassPlaces => '注文する';

  @override
  String get tplSeqUser => 'ユーザー';

  @override
  String get tplSeqApp => 'アプリ';

  @override
  String get tplSeqServer => 'サーバー';

  @override
  String get tplSeqRequest => '一覧を開く';

  @override
  String get tplSeqQuery => '項目を取得';

  @override
  String get tplSeqResult => '項目';

  @override
  String get tplSeqResponse => '一覧を表示';

  @override
  String get tplFlowStart => '開始';

  @override
  String get tplFlowStep => '作業をする';

  @override
  String get tplFlowCheck => '正しい?';

  @override
  String get tplFlowFix => '直す';

  @override
  String get tplFlowEnd => '終了';

  @override
  String get tplYes => 'はい';

  @override
  String get tplNo => 'いいえ';

  @override
  String get tplCsClient => 'クライアント';

  @override
  String get tplCsBalancer => 'ロードバランサー';

  @override
  String get tplCsServer => 'サーバー';

  @override
  String get tplCsCache => 'キャッシュ';

  @override
  String get tplCsDatabase => 'データベース';

  @override
  String get tplErCustomer => '顧客';

  @override
  String get tplErCustomerBody => 'PK id\n氏名\nメール';

  @override
  String get tplErOrder => '注文';

  @override
  String get tplErOrderBody => 'PK id\nFK 顧客_id\n合計';

  @override
  String get tplErPlaces => '注文する';

  @override
  String get tplNetInternet => 'インターネット';

  @override
  String get tplNetFirewall => 'ファイアウォール';

  @override
  String get tplNetRouter => 'ルーター';

  @override
  String get tplNetSwitch => 'スイッチ';

  @override
  String get tplNetServer => 'サーバー';

  @override
  String get tplNetLaptop => 'ノートPC';

  @override
  String get tplBrainTopic => 'メインテーマ';

  @override
  String tplBrainIdea(int n) {
    return 'アイデア$n';
  }

  @override
  String get tplKanbanTodo => '未着手';

  @override
  String get tplKanbanDoing => '作業中';

  @override
  String get tplKanbanDone => '完了';

  @override
  String tplKanbanTask(int n) {
    return 'タスク$n';
  }

  @override
  String get tplRetroWell => 'よかったこと';

  @override
  String get tplRetroImprove => '改善したいこと';

  @override
  String get tplRetroActions => '次にやること';

  @override
  String get tplRetroNote => 'メモを追加';

  @override
  String get libManagerTitle => '図形ライブラリ';

  @override
  String libManagerShapes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '図形$countString個',
    );
    return '$_temp0';
  }

  @override
  String libManagerIcons(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'アイコン$countString個',
    );
    return '$_temp0';
  }

  @override
  String libManagerRelease(String release) {
    return 'リリース$release';
  }

  @override
  String get libManagerAddHeading => '公式ダウンロードからライブラリを追加';

  @override
  String get libManagerAddIntro => '提供元が公開しているzipから、このデバイス上でアイコン集を作ります。';

  @override
  String get libManagerAdd => '追加…';

  @override
  String get libManagerUpdate => '更新…';

  @override
  String get libManagerRemove => '削除';

  @override
  String libManagerRemoveTitle(String name) {
    return '「$name」を削除しますか?';
  }

  @override
  String get libManagerRemoveBody =>
      'アイコンは図形パネルから消えます。使っている書類には、もう一度追加するまで枠だけが表示されます。';

  @override
  String libManagerRemoveFailed(String name) {
    return '「$name」を削除できませんでした。';
  }

  @override
  String packImportTitle(String name) {
    return '$nameを追加';
  }

  @override
  String packUpdateTitle(String name) {
    return '$nameを更新';
  }

  @override
  String get packImportStepDownload => '提供元のWebサイトからアイコンのパッケージをダウンロードします。';

  @override
  String get packImportOpenPage => 'ダウンロードページを開く';

  @override
  String get packImportCopyAddress => 'アドレスをコピー';

  @override
  String get packImportCopied => 'アドレスをコピーしました';

  @override
  String get packImportOpenFailed => 'ブラウザを開けませんでした。アドレスをコピーして自分で開いてください。';

  @override
  String get packImportStepChoose =>
      'ダウンロードしたzipファイルを選びます。複数に分かれているときは、まとめて選んでください。';

  @override
  String get packImportChoose => 'zipファイルを選択…';

  @override
  String get packImportBuilding => 'ライブラリを作成中…';

  @override
  String packImportAdded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '図形パネルにアイコンを$countString個追加しました。',
    );
    return '$_temp0';
  }

  @override
  String packImportNotThisDownload(String name) {
    return 'このファイルは$nameのアイコン集ではありません。提供元のページのzipを選んでください。';
  }

  @override
  String packImportUnreadable(String file) {
    return '「$file」は読み取れるzipファイルではありません。';
  }

  @override
  String get packImportFailed => 'ライブラリを作成または保存できませんでした。';

  @override
  String get packImportLocal => 'ライブラリはこのデバイス上で作られます。何もアップロードされません。';

  @override
  String get packImportDone => '完了';

  @override
  String get packImportLocalWeb => 'ライブラリはこのブラウザ内で作られ、ここに保存されます。何もアップロードされません。';

  @override
  String get homeTitle => '書類';

  @override
  String get homeMore => 'その他';

  @override
  String get homeNewTooltip => '新規書類';

  @override
  String get homeAllTemplates => 'すべてのテンプレート';

  @override
  String get menuOpenDocuments => '開いている書類';

  @override
  String get menuLibraries => '図形ライブラリ…';

  @override
  String get docActions => '書類の操作';

  @override
  String get dialogOk => 'OK';

  @override
  String get aboutLicenses => 'ライセンス';

  @override
  String get licensesTitle => 'ライセンス';

  @override
  String get settingsPenSection => 'ペン';

  @override
  String plusTitle(String plan) {
    return '$plan';
  }

  @override
  String get plusHeadline => 'すべてを制限なく';

  @override
  String plusReasonPapers(String plan) {
    return 'この用紙は$planに含まれます';
  }

  @override
  String plusReasonCovers(String plan) {
    return 'この表紙は$planに含まれます';
  }

  @override
  String plusReasonTemplates(String plan) {
    return '完成済みテンプレートは$planに含まれます';
  }

  @override
  String plusReasonLibraries(String plan) {
    return 'ライブラリの読み込みは$planに含まれます';
  }

  @override
  String plusReasonShapes(String plan) {
    return '自分だけの図形は$planに含まれます';
  }

  @override
  String get plusBenefitPapers => 'すべての用紙と表紙';

  @override
  String get plusBenefitPapersDetail => 'コーネル式、手帳、楽譜、工学用紙など';

  @override
  String get plusBenefitTemplates => '完成済みテンプレート';

  @override
  String get plusBenefitTemplatesDetail => 'クラス図、フローチャート、ネットワーク図、カンバンなど';

  @override
  String get plusBenefitLibraries => '図形ライブラリの読み込み';

  @override
  String get plusBenefitLibrariesDetail =>
      'ほかの人が作ったライブラリを取り込んだり、自分の図形を作ったりできます';

  @override
  String get plusOfferYearly => '年額';

  @override
  String get plusOfferMonthly => '月額';

  @override
  String get plusOfferLifetime => '買い切り';

  @override
  String plusPriceYearly(String price) {
    return '$price/年';
  }

  @override
  String plusPriceMonthly(String price) {
    return '$price/月';
  }

  @override
  String plusPriceLifetime(String price) {
    return '$price(1回払い)';
  }

  @override
  String plusTrialBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日間無料',
    );
    return '$_temp0';
  }

  @override
  String get plusBuy => '続ける';

  @override
  String get plusRestore => '購入を復元';

  @override
  String get plusTerms => 'サブスクリプションは、解約するまで自動更新されます。';

  @override
  String get plusPreviewNote => 'プレビュー版です。料金はかかりません。';

  @override
  String get plusDodoNote => 'お支払いは、当社の再販業者であり販売事業者であるDodo Paymentsが処理します。';

  @override
  String get plusManageEmailed => 'サブスクリプションを管理するためのリンクをメールでお送りしました。';

  @override
  String get plusManageFromReceipt =>
      'サブスクリプションを管理するには、Dodo Paymentsの領収書メールにあるリンクを開くか、サポートまでご連絡ください。';

  @override
  String get plusUnavailable => '現在ストアに接続できません。しばらくしてからもう一度お試しください。';

  @override
  String get plusOpenCheckout => '支払いページを開く';

  @override
  String get plusRetry => '再試行';

  @override
  String get plusFailed => '購入を完了できませんでした。';

  @override
  String get plusNothingToRestore => 'このアカウントには以前の購入がありません。';

  @override
  String plusActiveTitle(String plan) {
    return '$planを利用中です';
  }

  @override
  String get plusActiveBody => 'ありがとうございます。このデバイスですべての機能を使えます。';

  @override
  String get plusDone => '完了';

  @override
  String get settingsPlanFree => '無料プラン';

  @override
  String settingsPlanSee(String plan) {
    return '$planを見る';
  }

  @override
  String get audioTitle => '録音';

  @override
  String get audioRecord => '録音する';

  @override
  String get audioStop => '録音を停止';

  @override
  String get audioHint => '音声はこのページと一緒に保存されます。';

  @override
  String get audioEmpty => 'このページにはまだ録音がありません。';

  @override
  String get audioPlay => '再生';

  @override
  String get audioPause => '一時停止';

  @override
  String get audioDelete => '録音を削除';

  @override
  String get audioPosition => '録音の再生位置';

  @override
  String get audioDenied => '録音するには、システムの設定でマイクを許可してください。';

  @override
  String get audioUnavailable => 'このデバイスでは録音できません。';

  @override
  String get audioSaved => '録音をこのページに保存しました';

  @override
  String get pageTextTitle => 'このページのテキスト';

  @override
  String get pageTextReading => 'ページを読み取り中…';

  @override
  String get pageTextEmpty => 'このページにテキストは見つかりませんでした。';

  @override
  String get pageTextFailed => 'ページを読み取れませんでした。';

  @override
  String get pageTextRetry => '再試行';

  @override
  String get pageTextHint => 'このデバイス上で読み取りました。使う前に確認してください。';

  @override
  String get pageTextCopy => 'テキストをコピー';

  @override
  String get pageTextCopied => 'テキストをコピーしました';

  @override
  String get cmdAiCreate => 'AIで作成…';

  @override
  String get cmdAiOrganize => 'AIで整理…';

  @override
  String get cmdAiComplete => 'AIで続きを書く…';

  @override
  String plusReasonAi(String plan) {
    return '書類の中のAIは$planに含まれます';
  }

  @override
  String get aiDoneCreate => '追加しました。「取り消す」1回で消せます。';

  @override
  String get aiDoneOrganize => 'ページを整理しました。「取り消す」1回で元に戻せます。';

  @override
  String get aiDoneComplete => '続きを書きました。「取り消す」1回で消せます。';

  @override
  String get aiDoneShape => '「自分の図形」に追加しました。';

  @override
  String get aiShapeTitle => 'AIで図形を作成';

  @override
  String get aiShapeAction => '図形を作成';

  @override
  String get aiShapePromptLabel => '図形の説明';

  @override
  String get aiShapePromptHint => '遠心ポンプ、ボール弁、ラックサーバー、シンプルな稲妻のロゴ…';

  @override
  String get aiShapeNameLabel => '名前';

  @override
  String get aiShapeAdd => '「自分の図形」に追加';

  @override
  String get aiShapeAddInsert => '追加して挿入';

  @override
  String get aiShapeAgain => '別の案を試す';

  @override
  String get aiShapePreviewNote => '書類のカラーに合わせて表示され、ほかの図形と同じようにつなげます。';

  @override
  String shapesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '「自分の図形」に$count個追加しました。',
    );
    return '$_temp0';
  }

  @override
  String get shapesPartsLeftOut => 'ファイル内のテキストと画像は省きました。';

  @override
  String shapeUploadNoDrawing(String name) {
    return '「$name」には使える線や塗りがありません。図形にできるのは線と塗りつぶした領域だけです。';
  }

  @override
  String shapeUploadTooLarge(String name) {
    return '「$name」は細かすぎて図形にできません。';
  }

  @override
  String shapeUploadUnreadable(String name) {
    return '「$name」はSVGの図ではありません。';
  }

  @override
  String get shapeUploadFailed => '「自分の図形」を保存できませんでした。';

  @override
  String get myShapesTitle => '自分の図形';

  @override
  String get myShapesRename => '名前を変更';

  @override
  String get myShapesRemove => '削除';

  @override
  String myShapesRemoveTitle(String name) {
    return '「$name」を削除しますか?';
  }

  @override
  String get myShapesRemoveBody => '「自分の図形」から消えます。使っている書類にはそのまま残ります。';

  @override
  String get myShapesNone => '図形はまだありません。';

  @override
  String aiRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今月はあと$count回AIを使えます。',
      zero: '今月はもうAIを使えません。',
    );
    return '$_temp0';
  }

  @override
  String get aiSignedOut => 'AIを使うには、もう一度サインインしてください。';

  @override
  String aiNeedsPlus(String plan) {
    return 'AIを使うには$planが必要です。';
  }

  @override
  String get aiLimitReached => '今月分のAIをすべて使いました。来月また使えるようになります。';

  @override
  String get aiDeclined => 'AIがこの依頼を受け付けませんでした。言い方を変えてお試しください。';

  @override
  String get aiIncomplete => '回答が途中で切れました。もう少し小さな依頼にしてください。';

  @override
  String get aiTooLarge => '送るテキストが多すぎます。短くしてください。';

  @override
  String get aiSlowDown => '短い時間に依頼が集中しました。少し待ってからお試しください。';

  @override
  String get aiBusy => 'AIが混み合っています。数分後にもう一度お試しください。';

  @override
  String get aiUnavailable => '現在AIを利用できません。後でもう一度お試しください。';

  @override
  String get aiNetwork => 'サーバーに接続できません。インターネット接続を確認してもう一度お試しください。';

  @override
  String get aiBadAnswer => 'AIの回答を使えませんでした。もう一度お試しください。';

  @override
  String aiPlanPending(String plan) {
    return '$planの購入がまだアカウントに届いていません。1分ほど待ってからお試しください。';
  }

  @override
  String get aiNothingToOrganize => 'このページには整理できる文字のメモがありません。';

  @override
  String get aiNothingToComplete => '続きを書くテキストを1つ選んでください。';

  @override
  String get aiCreateTitle => 'AIで作成';

  @override
  String get aiCreateAction => '作成';

  @override
  String get aiOrganizeTitle => 'AIで整理';

  @override
  String get aiOrganizeAction => '整理';

  @override
  String get aiCompleteTitle => 'AIで続きを書く';

  @override
  String get aiCompleteAction => '続きを書く';

  @override
  String get aiCreatePromptLabel => '描きたいものの説明';

  @override
  String get aiCreatePromptHint => 'ハート、木のある家、ログインとデータベースのあるWebアプリなど';

  @override
  String get aiPreparing => 'ページを読み取り中…';

  @override
  String aiOrganizeSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'このページのメモ$count件を、見出しを付けて並べ替えます。何も削除されません。',
    );
    return '$_temp0';
  }

  @override
  String get aiCompleteSummary => '選択したテキストのあとに続きを書きます。';

  @override
  String get aiWorking => 'AIが作業中です…';

  @override
  String aiPrivacyNote(String app) {
    return '送った内容は、回答のために$appのAIサービスに送信されます。AIが書いた内容は確認してください。';
  }

  @override
  String get aiTryAgain => '再試行';

  @override
  String get accountProblemNetwork => 'サーバーに接続できません。インターネット接続を確認してもう一度お試しください。';

  @override
  String get accountProblemCredentials => 'メールアドレスまたはパスワードが違います。';

  @override
  String get accountProblemEmailTaken => 'このメールアドレスのアカウントはすでにあります。サインインしてください。';

  @override
  String get accountProblemEmail => 'メールアドレスの形式が正しくないようです。';

  @override
  String accountPasswordHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count文字以上',
    );
    return '$_temp0';
  }

  @override
  String get accountProblemSlowDown => '試行回数が多すぎます。少し待ってからお試しください。';

  @override
  String get accountProblemSignedOut => 'セッションが終了しました。もう一度サインインしてください。';

  @override
  String get accountProblemUnavailable => '現在サーバーで処理できません。後でもう一度お試しください。';

  @override
  String get accountSignedInNotice => 'サインインしました。';

  @override
  String get accountName => '名前';

  @override
  String get accountEmail => 'メールアドレス';

  @override
  String get accountPassword => 'パスワード';

  @override
  String get accountShowPassword => 'パスワードを表示';

  @override
  String get accountHidePassword => 'パスワードを隠す';

  @override
  String accountIntro(String plan) {
    return 'アカウントがあると$planのAIを使えます。書類はこのデバイスに残ります。';
  }

  @override
  String get accountSignInTab => 'サインイン';

  @override
  String get accountCreateTab => 'アカウント作成';

  @override
  String get accountSignInTitle => 'サインイン';

  @override
  String get accountCreateTitle => 'アカウントを作成';

  @override
  String get accountSignInAction => 'サインイン';

  @override
  String get accountCreateAction => 'アカウントを作成';

  @override
  String get accountDeletedNotice => 'アカウントを削除しました。';

  @override
  String get accountDeleteTitle => 'アカウントを削除';

  @override
  String accountDeleteBody(String email) {
    return 'アカウント$email、クラウド上のプロジェクトとそのファイル、共有プロジェクトへの参加情報を完全に削除します。このデバイス上の書類はそのまま残ります。';
  }

  @override
  String accountDeleteStore(String plan) {
    return 'アカウントを削除しても、App StoreやGoogle Playで購入した$planのサブスクリプションは解約されません。ストアのサブスクリプション設定で解約してください:';
  }

  @override
  String get accountStoreApple => 'App Storeのサブスクリプション';

  @override
  String get accountStoreGoogle => 'Google Playの定期購入';

  @override
  String get accountDeleteAction => 'アカウントを削除する';

  @override
  String get settingsAccountSection => 'アカウント';

  @override
  String settingsAccountFooter(String plan) {
    return '$planのAIを使うにはアカウントが必要です。書類はこのデバイスに残ります。';
  }

  @override
  String get settingsAccountSignIn => 'サインインまたはアカウントを作成';

  @override
  String get settingsAccountSignOut => 'サインアウト';

  @override
  String get settingsAccountDelete => 'アカウントを削除…';

  @override
  String get plusBenefitAi => '描いて整理してくれるAI';

  @override
  String get plusBenefitAiDetail => '説明から絵や図を作成、メモを見出しごとに整理、文章の続きを執筆';

  @override
  String get cloudSection => 'クラウド保存';

  @override
  String get cloudStatusSynced => '最新の状態';

  @override
  String get cloudStatusSyncing => '同期中…';

  @override
  String get cloudStatusOffline => 'オフライン';

  @override
  String cloudStatusNeedsPlus(String plan) {
    return '$planが必要';
  }

  @override
  String cloudStatusTooltip(String state) {
    return 'クラウド保存: $state';
  }

  @override
  String get cloudFooterOn =>
      '書類はクラウドにも保存され、このアカウントでサインインしたほかのデバイスに表示されます。このデバイスにも残るので、オフラインでも作業できます。';

  @override
  String get cloudFooterOffline => '変更はこのデバイスに保存され、オンラインに戻るとクラウドに送られます。';

  @override
  String cloudFooterNeedsPlus(String plan) {
    return '$planなら、書類がクラウドにも保存され、ほかのデバイスに表示されます。ほかの人から共有されたプロジェクトは、$planがなくても同期されます。';
  }

  @override
  String get cloudJoin => '共有プロジェクトに参加…';

  @override
  String cloudNoticeRefused(String title) {
    return '「$title」の変更をクラウドに保存できず、取り消しました。';
  }

  @override
  String cloudNoticeRemoved(String title) {
    return '「$title」の共有は終了しました。このデバイスには残ります。';
  }

  @override
  String cloudNoticeOwnerNeedsPlus(String title, String plan) {
    return '「$title」の変更は、オーナーが$planを再開するまで保留されます。';
  }

  @override
  String get shareMenu => 'リンクを共有…';

  @override
  String get sendPdf => 'PDFで送る…';

  @override
  String get savePdf => 'PDFとして保存…';

  @override
  String get sendCopy => 'コピーを送る…';

  @override
  String get sendCopyDetail =>
      '書類全体を .formea ファイルで送ります。Formea で編集でき、アカウントは不要です。';

  @override
  String get shareIntro => 'リンクを送って、同じ書類で一緒に作業できます。変更は全員に表示されます。';

  @override
  String get shareSendLink => 'リンクを共有';

  @override
  String get shareHaveAccount => 'アカウントを持っています';

  @override
  String get shareMe => '自分';

  @override
  String shareProblemPlanPending(String plan) {
    return 'ストアで$planを確認しています。1分ほど待ってからお試しください。二重に請求されることはありません。';
  }

  @override
  String get joinInvitedIntro => '共有書類に招待されました。参加すると書類を開いて、変更をその場で見られます。';

  @override
  String get shareUnnamed => '名前なし';

  @override
  String get shareTitle => '共有';

  @override
  String shareNeedsPlus(String plan) {
    return '書類を共有するには$planが必要です。ほかの人から共有されたプロジェクトには無料で参加できます。';
  }

  @override
  String get shareRoleEdit => '編集可';

  @override
  String get shareRoleView => '閲覧のみ';

  @override
  String get shareRoleOwner => 'オーナー';

  @override
  String get shareCopyLink => 'リンクをコピー';

  @override
  String get shareLinkCopied => 'リンクをコピーしました。';

  @override
  String get shareLinkFooter => 'リンクを知っている人は誰でも無料で参加できます。有効期間は7日間、最大10人です。';

  @override
  String get shareRevoke => 'リンクを無効にする';

  @override
  String get shareRevoked => 'リンクを無効にしました。参加済みの人はそのままです。';

  @override
  String get sharePeopleSection => 'メンバー';

  @override
  String shareYou(String name) {
    return '$name(自分)';
  }

  @override
  String shareRemoveTitle(String name) {
    return '$nameさんを外しますか?';
  }

  @override
  String get shareRemoveBody => 'デバイス上のコピーは残りますが、今後の変更は表示されなくなります。';

  @override
  String get shareRemoveAction => '外す';

  @override
  String get shareViewOnly => 'このプロジェクトは閲覧のみです。オーナーが編集を許可できます。';

  @override
  String get shareLeave => 'プロジェクトから抜ける';

  @override
  String get shareLeaveTitle => 'このプロジェクトから抜けますか?';

  @override
  String get shareLeaveBody => '書類はこのデバイスに残りますが、今後ほかの人が加えた変更は反映されません。';

  @override
  String get shareDelete => 'クラウドのコピーを削除';

  @override
  String get shareDeleteTitle => 'クラウドのコピーを削除しますか?';

  @override
  String get shareDeleteBody =>
      'プロジェクトとそのファイルは、メンバー全員のクラウドから削除されます。書類はこのデバイスにもメンバーのデバイスにも残ります。';

  @override
  String get shareDeleteAction => '削除';

  @override
  String get shareProblemNetwork => 'クラウドに接続できません。オンラインのときにもう一度お試しください。';

  @override
  String shareProblemOwnerNeedsPlus(String plan) {
    return '参加するには、オーナーに$planが必要です。';
  }

  @override
  String get shareProblemNotOwner => 'この操作はプロジェクトのオーナーだけができます。';

  @override
  String get shareProblemBadLink => '招待リンクではありません。';

  @override
  String get shareProblemExpired => 'このリンクは期限切れか、無効になっています。';

  @override
  String get shareProblemFull => 'このプロジェクトは上限に達しています。';

  @override
  String get joinTitle => 'プロジェクトに参加';

  @override
  String get joinIntro => '受け取った招待リンクをペーストしてください。';

  @override
  String get joinField => '招待リンク';

  @override
  String get joinAction => '参加';

  @override
  String get joinDone => '参加しました。まもなく書類がライブラリに表示されます。';

  @override
  String get plusBenefitCloud => 'すべてのデバイスでクラウド保存';

  @override
  String get plusBenefitCloudDetail => 'PDF、画像、録音も含めて、どのデバイスでも同じ書類';

  @override
  String get plusBenefitShare => 'リンクで共有';

  @override
  String get plusBenefitShareDetail => '閲覧や編集に招待。招待された人は無料で参加';

  @override
  String get aiBarLabel => 'AI';

  @override
  String get aiBarTooltip => 'AIに頼む';

  @override
  String plusGet(String plan) {
    return '$planを入手';
  }

  @override
  String get settingsHelpSection => 'ヘルプ';

  @override
  String get feedbackMenu => 'フィードバックを送る';

  @override
  String get feedbackTitle => 'フィードバックを送る';

  @override
  String get feedbackKindLabel => 'どんな内容ですか?';

  @override
  String get feedbackKindBug => '不具合';

  @override
  String get feedbackKindIdea => '要望';

  @override
  String get feedbackKindOther => 'その他';

  @override
  String get feedbackTextLabel => 'メッセージ';

  @override
  String get feedbackPlaceholderBug => '何が起きましたか?本来どうなるはずでしたか?';

  @override
  String get feedbackPlaceholderIdea => 'どんなことができるとうれしいですか?';

  @override
  String get feedbackPlaceholderOther => '何でもお聞かせください。';

  @override
  String get feedbackSentAlong =>
      'メッセージと一緒に、アプリのバージョン、プラットフォーム、言語が送信されます。それ以外の情報は送られません。';

  @override
  String get feedbackSentAlongSignedIn =>
      'メッセージと一緒に、アプリのバージョン、プラットフォーム、言語と、ご本人とわかるようにアカウントが送信されます。';

  @override
  String get feedbackSend => '送信';

  @override
  String get feedbackRetry => '再試行';

  @override
  String get feedbackThanks => 'ありがとうございます。すべてのメッセージに目を通しています。';

  @override
  String get feedbackErrorSlowDown => '短い時間に何度も送信されました。後でもう一度お試しください。';

  @override
  String get feedbackErrorNetwork => 'サーバーに接続できませんでした。接続を確認して再試行してください。';

  @override
  String get feedbackErrorUnavailable => '現在メッセージを送信できません。しばらくしてから再試行してください。';

  @override
  String get feedbackErrorText => 'メッセージが空か、長すぎます。';

  @override
  String feedbackCount(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return '$countString / $maxString';
  }

  @override
  String plusSaveBadge(int percent) {
    return '$percent%お得';
  }

  @override
  String plusPerMonthEquivalent(String price) {
    return '1か月あたり$price';
  }

  @override
  String plusStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日間の無料トライアルを開始',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenYearly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日間無料、その後は$price/年。いつでも解約できます。',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenMonthly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日間無料、その後は$price/月。いつでも解約できます。',
    );
    return '$_temp0';
  }

  @override
  String get plusLifetimeNote => 'お支払いは1回だけ。ずっと使えます。';

  @override
  String get plusTermsOfUse => '利用規約';

  @override
  String get plusPrivacyPolicy => 'プライバシーポリシー';

  @override
  String plusReasonCloud(String plan) {
    return 'クラウドバックアップは$planに含まれます';
  }

  @override
  String get welcomeSkip => 'スキップ';

  @override
  String get welcomeNext => '次へ';

  @override
  String get welcomeStart => '始める';

  @override
  String welcomePageOf(int page, int count) {
    return '$countページ中$pageページ目';
  }

  @override
  String get welcomeToolsTitle => 'ノートもホワイトボードも図も、ひとつの場所に';

  @override
  String get welcomeToolsBody => '手書きノート、自由に描けるホワイトボード、工学の図を同じアプリで。';

  @override
  String get welcomeYoursTitle => '書類はあなたのもの';

  @override
  String get welcomeYoursUnlimited => 'このデバイスなら無料で無制限';

  @override
  String get welcomeYoursExport => 'PDFもすべての書き出しも無料';

  @override
  String get welcomeYoursNoAccount => 'アカウント不要';

  @override
  String welcomePlusTitleTrial(String plan) {
    return '$planを無料で試す';
  }

  @override
  String welcomePlusTitle(String plan) {
    return '$planならもっとできる';
  }

  @override
  String get welcomePlusTemplates => 'テンプレート、用紙、表紙';

  @override
  String get welcomePlusNote => '必要な人だけのプランです。ほかはずっと無料です。';

  @override
  String get welcomeSeePlan => 'プランを見る';

  @override
  String get welcomeContinueFree => '無料で続ける';

  @override
  String backupNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の書類はこのデバイスにしかありません',
    );
    return '$_temp0';
  }

  @override
  String get backupNudgeBody => 'アカウントなしで、すべてを1つのファイルに無料でバックアップできます。';

  @override
  String backupNudgeCloud(String plan) {
    return '$planでクラウドに保存';
  }

  @override
  String get backupNudgeDismiss => '今後表示しない';

  @override
  String get cmdExportVideo => 'ビデオ…';

  @override
  String get videoTitle => 'ビデオを書き出す';

  @override
  String get videoFormat => '形式';

  @override
  String get videoFormatVertical => '縦長';

  @override
  String get videoFormatHorizontal => '横長';

  @override
  String get videoFormatSquare => '正方形';

  @override
  String get videoLength => '長さ';

  @override
  String videoSeconds(int count) {
    return '$count秒';
  }

  @override
  String videoMinutes(int count) {
    return '$count分';
  }

  @override
  String get videoHand => '手';

  @override
  String get videoHandHand => '手';

  @override
  String get videoHandPen => 'ペンのみ';

  @override
  String get videoHandNone => 'なし';

  @override
  String videoWatermark(String app) {
    return '$appで作成';
  }

  @override
  String videoFreeNote(int seconds, String mark, String plan) {
    return '無料のビデオは720pで最長$seconds秒、ホワイトボードのみ、小さく「$mark」と入ります。プレビューではすべて試せます。$planなら1080p、マークなしで作れます。';
  }

  @override
  String get videoEmpty => 'このページは空なので、まだ描くものがありません。';

  @override
  String get videoMake => 'ビデオを作成';

  @override
  String videoWorking(int percent) {
    return 'ビデオを作成中… $percent%';
  }

  @override
  String get videoDone => 'ビデオができました。';

  @override
  String get videoShare => '共有';

  @override
  String get videoSave => '保存…';

  @override
  String get videoSaveToPhotos => '写真に保存';

  @override
  String get videoSavedToPhotos => '写真に保存しました。';

  @override
  String get videoPhotosFailed =>
      'ビデオを写真に保存できませんでした。設定で、アプリに写真の追加が許可されているか確認してください。';

  @override
  String get videoFailed => 'このデバイスではビデオを作成できませんでした。';

  @override
  String get videoRetry => '再試行';

  @override
  String get videoBoard => 'ボード';

  @override
  String get videoBoardWhite => 'ホワイトボード';

  @override
  String get videoBoardChalk => '黒板';

  @override
  String get videoBoardGlass => 'ガラス';

  @override
  String get videoBoardGreen => 'グリーンバック';

  @override
  String get videoBoardGreenHint => '背景が緑一色になり、編集アプリでほかの映像に絵を重ねられます。';

  @override
  String get videoTool => '道具';

  @override
  String get videoToolPen => 'ペン';

  @override
  String get videoToolMarker => 'マーカー';

  @override
  String get videoToolChalk => 'チョーク';

  @override
  String get videoToolPencil => '鉛筆';

  @override
  String get videoSkin => '肌の色';

  @override
  String videoSkinTone(int number) {
    return '肌の色$number';
  }

  @override
  String get videoSleeve => '袖';

  @override
  String videoSleeveColor(int number) {
    return '袖$number';
  }

  @override
  String get videoSleeveNone => '袖なし';

  @override
  String get videoLeftHanded => '左手';

  @override
  String get videoPages => 'ページ';

  @override
  String get videoPagesCurrent => 'このページ';

  @override
  String get videoPagesAll => 'すべてのページ';

  @override
  String get videoClean => '透かしを消す';

  @override
  String get videoPlanChalk => '黒板のビデオを透かしなしで';

  @override
  String get videoPlanGlass => 'ガラスボードのビデオを透かしなしで';

  @override
  String get videoPlanGreen => 'グリーンバックのビデオを透かしなしで';

  @override
  String get videoPlanHand => '選んだ手のビデオを透かしなしで';

  @override
  String get videoPlanPages => '全ページのビデオを透かしなしで';

  @override
  String videoPlanLength(String length) {
    return '$lengthのビデオを透かしなしで';
  }

  @override
  String get videoPlanClean => '1080pのビデオを透かしなしで';

  @override
  String get videoPlanFree => '無料の設定で作成';

  @override
  String get videoKeepEditing => 'CapCutなどの編集アプリで続きを編集できます';

  @override
  String get videoAgain => '設定を変える';

  @override
  String plusReasonVideo(String plan) {
    return 'すべてのボードと手、長いビデオ、透かしなしは$planに含まれます';
  }

  @override
  String get plusBenefitVideo => '思いどおりのビデオを透かしなしで';

  @override
  String get plusBenefitVideoDetail => '黒板、ガラス、グリーンバック、すべての手、全ページ。1080pで最長3分';

  @override
  String get settingsDeviceAccount => 'このデバイスのアカウント';

  @override
  String settingsDeviceAccountDetail(String plan) {
    return 'メールアドレスを追加すると、ほかのデバイスでも$planを使えます';
  }

  @override
  String get settingsDeviceAccountAddEmail => 'メールアドレスを追加';

  @override
  String settingsDeviceAccountFooter(String plan) {
    return 'すでにお持ちのアカウントにサインインした場合は、そこで「購入を復元」をタップすると$planを引き継げます。';
  }

  @override
  String get accountDeleteBodyDevice =>
      'このデバイスのアカウント、クラウド上のプロジェクトとそのファイル、共有プロジェクトへの参加情報を完全に削除します。このデバイス上の書類はそのまま残ります。';

  @override
  String get settingsPlusDetailAi => '描いてくれるAI、すべての用紙とテンプレートなど';

  @override
  String get settingsPlusDetail => 'すべての用紙、表紙、テンプレートなど';

  @override
  String plusWelcomeTitle(String plan) {
    return '$planへようこそ';
  }

  @override
  String get plusWelcomeBody => 'これからすべて使えます。';

  @override
  String get plusWelcomeStart => '始める';

  @override
  String get plusTryIt => '試す';

  @override
  String plusOwnedTitle(String plan) {
    return 'ご利用中の$plan';
  }

  @override
  String get plusOwnedManage => 'サブスクリプションを管理';

  @override
  String get plusOwnedOpenPage => 'サブスクリプションのページを開く';

  @override
  String get plusOwnedRenews => 'サブスクリプションは自動更新されます。変更や解約はいつでもできます。';

  @override
  String get plusOwnedLifetime => '更新なしでずっと使えます。';

  @override
  String get settingsPlusOwnedDetail => 'すべての機能を使えます';

  @override
  String packDownloadUsageBy(String owner) {
    return 'このアイコンについての$ownerの説明';
  }

  @override
  String packDownloadOwnerPage(String owner) {
    return '$ownerのページを開く';
  }

  @override
  String get packDownloadAdd => 'ダウンロードして追加';

  @override
  String get packDownloadUpdate => 'ダウンロードして更新';

  @override
  String packDownloadFrom(String owner) {
    return 'zipは$ownerからこのデバイスに直接届き、ライブラリの作成後に削除されます。';
  }

  @override
  String packDownloadProgress(double done, double total) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String totalString = totalNumberFormat.format(total);

    return 'ダウンロード中… $doneString/$totalString MB';
  }

  @override
  String packDownloadProgressFiles(
    int file,
    int files,
    double done,
    double total,
  ) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String totalString = totalNumberFormat.format(total);

    return 'zipをダウンロード中($file/$files)… $doneString/$totalString MB';
  }

  @override
  String packDownloadProgressNoSize(double done) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);

    return 'ダウンロード中… $doneString MB';
  }

  @override
  String get packDownloadCancel => 'キャンセル';

  @override
  String get packDownloadCancelled => 'ダウンロードを中止しました。何も追加されていません。';

  @override
  String packDownloadFailed(String owner) {
    return '$ownerからダウンロードできなかったか、途中で切れました。接続を確認してもう一度お試しください。';
  }

  @override
  String packDownloadUnexpected(String owner) {
    return '$ownerから届いたものはアイコン集ではありませんでした。場所が変わった可能性があります。提供元のページでzipをダウンロードして、「zipを持っています」を使ってください。';
  }

  @override
  String get packDownloadHaveZip => 'zipを持っています';

  @override
  String get accountContinueApple => 'Appleで続ける';

  @override
  String get accountContinueGoogle => 'Googleで続ける';

  @override
  String get accountContinueEmail => 'メールアドレスで続ける';

  @override
  String get accountSocialEmailTaken =>
      'このメールアドレスのアカウントはすでにあります。「メールアドレスで続ける」からパスワードでサインインしてください。';

  @override
  String accountSocialFailed(String provider) {
    return '$providerでサインインできませんでした。もう一度お試しください。';
  }

  @override
  String plusWebBody(String plan, String app) {
    return '$planは、スマートフォン、タブレット、パソコン用の$appアプリで購入できます。アプリで使っているアカウントでここにサインインすると、ブラウザでも使えます。';
  }

  @override
  String get plusWebSignIn => '登録済みの方はサインイン';

  @override
  String get plusWebCheck => 'プランをもう一度確認';

  @override
  String plusWebNotYet(String plan) {
    return 'このアカウントにはまだ$planがありません。';
  }

  @override
  String get plusWebPricing => 'プランと料金';

  @override
  String get plusWebDownload => 'アプリを入手';

  @override
  String get accountStaySignedIn => 'このブラウザでサインインしたままにする';

  @override
  String get accountStaySignedInHint => '共用のパソコンではオフにしてください。タブを閉じるとサインアウトします。';

  @override
  String tabElsewhereTitle(String app) {
    return '$appは別のタブで開いています';
  }

  @override
  String get tabElsewhereBody =>
      '書類はこのブラウザに保存されています。上書きを防ぐため、一度に作業できるタブは1つだけです。';

  @override
  String tabElsewhereUseHere(String app) {
    return 'ここで$appを使う';
  }

  @override
  String get cmdInsertMermaid => 'Mermaidから図を作成…';

  @override
  String get mermaidTitle => 'Mermaidから図を作成';

  @override
  String get mermaidFieldLabel => 'Mermaidのテキスト';

  @override
  String get mermaidFieldHint =>
      'flowchart TD\n  A[開始] --> B(確認)\n  B -->|OK| C[完了]';

  @override
  String get mermaidPaste => 'ペースト';

  @override
  String get mermaidInsert => '図を挿入';

  @override
  String mermaidElements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '要素$count個',
    );
    return '$_temp0';
  }

  @override
  String mermaidLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'リンク$count本',
      zero: 'リンクなし',
    );
    return '$_temp0';
  }

  @override
  String mermaidReady(String elements, String links) {
    return '$elements、$links。動かして編集できる図形になります。';
  }

  @override
  String mermaidNotDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '次の$count行は図に含まれません:',
    );
    return '$_temp0';
  }

  @override
  String mermaidNotDrawnLine(int line, String text) {
    return '$line行目: $text';
  }

  @override
  String mermaidNotDrawnMore(int count) {
    return 'ほか$count行';
  }

  @override
  String get mermaidNote =>
      'このデバイス上で読み取ります。アカウントもプランもインターネットも不要です。フローチャート、状態遷移図、シーケンス図、クラス図、ER図に対応しています。';

  @override
  String mermaidTooLong(int max) {
    return 'テキストが長すぎます。上限は$max文字です。';
  }

  @override
  String mermaidUnsupportedKind(String kind) {
    return '「$kind」の図にはまだ対応していません。フローチャート、状態遷移図、シーケンス図、クラス図、ER図に対応しています。';
  }

  @override
  String get mermaidNoHeader =>
      '最初に図の種類を書いてください: 「flowchart TD」「stateDiagram-v2」「sequenceDiagram」「classDiagram」「erDiagram」のいずれか。';

  @override
  String mermaidSyntax(int line, String part) {
    return '$line行目: 「$part」を理解できません。';
  }

  @override
  String mermaidUnsupported(int line) {
    return '$line行目: Mermaidのこの書き方にはまだ対応していません。';
  }

  @override
  String mermaidGroupLink(int line, String name) {
    return '$line行目: 「$name」全体へのリンクには対応していません。中の要素のどれかにつないでください。';
  }

  @override
  String mermaidUnclosed(int line, String name) {
    return '$line行目: 「$name」が閉じられていません。';
  }

  @override
  String mermaidTooMany(int nodes, int links) {
    return '大きすぎます。要素は$nodes個、リンクは$links本までです。';
  }

  @override
  String get mermaidNoNodes => 'まだ描くものがありません。';
}
