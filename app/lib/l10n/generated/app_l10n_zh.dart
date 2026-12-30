// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppL10nZh extends AppL10n {
  AppL10nZh([String locale = 'zh']) : super(locale);

  @override
  String get homeBoardHint => '便利贴';

  @override
  String get homeDiagramHint => '流程图、UML';

  @override
  String get homeSketchHint => '随手画';

  @override
  String get homeNotebookHint => '手写笔记';

  @override
  String get homeTemplates => '从模板开始';

  @override
  String get homeRecent => '最近';

  @override
  String get homeFavorites => '收藏';

  @override
  String get homeTrash => '回收站';

  @override
  String get homeEmpty => '点按上方的卡片，创建你的第一个文档。';

  @override
  String get homeSearch => '搜索文档';

  @override
  String homeNoMatch(String query) {
    return '没有与“$query”匹配的内容。';
  }

  @override
  String get homeInside => '文档内容';

  @override
  String get homeInsideReading => '正在搜索文档内容…';

  @override
  String get homeInsideHandwriting => '仍在读取手写内容…';

  @override
  String homeInsideMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '另有 $count 页',
    );
    return '$_temp0';
  }

  @override
  String homeTrashNote(int days) {
    return '回收站中的文档会在 $days 天后删除。';
  }

  @override
  String get homeTrashEmpty => '回收站是空的。';

  @override
  String get homeBack => '返回文档';

  @override
  String get homeQuickPage => '快速新页';

  @override
  String quickPageTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String quickPageTitleNumbered(String title, int number) {
    return '$title ($number)';
  }

  @override
  String homeSubjectEmpty(String name) {
    return '现在新建的内容会放入“$name”。';
  }

  @override
  String get homeSubjects => '科目';

  @override
  String get homeAllDocuments => '全部';

  @override
  String get subjectAdd => '添加科目';

  @override
  String get subjectNewTitle => '新建科目';

  @override
  String get subjectEditTitle => '编辑科目';

  @override
  String get subjectNameLabel => '名称';

  @override
  String get subjectNameHint => '数学、历史、化学…';

  @override
  String get subjectColorLabel => '颜色';

  @override
  String get subjectIconLabel => '图标';

  @override
  String get subjectCreate => '添加';

  @override
  String get subjectSave => '保存';

  @override
  String get subjectRename => '重命名…';

  @override
  String get subjectRecolor => '更改颜色…';

  @override
  String get subjectChangeIcon => '更改图标…';

  @override
  String get subjectDelete => '删除科目…';

  @override
  String subjectDeleteTitle(String name) {
    return '删除“$name”？';
  }

  @override
  String get subjectDeleteBody => '其中的文档会保留，仍可在“全部”中找到。';

  @override
  String get subjectDeleteAction => '删除';

  @override
  String get subjectIconBook => '阅读';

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
  String get subjectIconLandmark => '历史';

  @override
  String get subjectIconLanguages => '语言';

  @override
  String get subjectIconPalette => '美术';

  @override
  String get subjectIconMusic => '音乐';

  @override
  String get subjectIconCode => '计算机';

  @override
  String get subjectIconDumbbell => '体育';

  @override
  String get entryMoveToSubject => '移到科目';

  @override
  String get entryNoSubject => '无科目';

  @override
  String get entryNewSubject => '新建科目…';

  @override
  String get entryOpen => '打开';

  @override
  String get entryRename => '重命名…';

  @override
  String get entryDuplicate => '创建副本';

  @override
  String get entryFavorite => '加入收藏';

  @override
  String get entryUnfavorite => '取消收藏';

  @override
  String get entryTrash => '移到回收站';

  @override
  String get entryRestore => '恢复';

  @override
  String get entryDelete => '永久删除';

  @override
  String get entryActions => '更多操作';

  @override
  String get editedJustNow => '刚刚编辑';

  @override
  String editedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟前编辑',
    );
    return '$_temp0';
  }

  @override
  String editedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时前编辑',
    );
    return '$_temp0';
  }

  @override
  String get editedYesterday => '昨天编辑';

  @override
  String editedOn(String date) {
    return '编辑于 $date';
  }

  @override
  String get untitled => '未命名';

  @override
  String copyOf(String title) {
    return '$title 副本';
  }

  @override
  String get defaultPageName => '第 1 页';

  @override
  String get defaultLayerName => '图层 1';

  @override
  String get cmdNew => '新建';

  @override
  String get cmdOpen => '打开…';

  @override
  String get cmdSave => '保存';

  @override
  String get cmdSaveAs => '另存为…';

  @override
  String get cmdClose => '关闭';

  @override
  String get cmdImportDrawio => '导入 draw.io…';

  @override
  String get cmdImportPdf => '导入 PDF…';

  @override
  String get cmdVersions => '早期版本';

  @override
  String get versionsEmpty => '在你工作时，此文档的早期版本会出现在这里。';

  @override
  String get versionsFooter => '仅保存在此设备上。空间不足时，最早的版本会先被移除。';

  @override
  String versionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 页',
    );
    return '$_temp0';
  }

  @override
  String get versionRestoreMessage => '返回后，文档现在的样子仍会留在此列表中。';

  @override
  String get versionRestore => '返回此版本';

  @override
  String get versionOpenCopy => '作为副本打开';

  @override
  String get versionFailed => '无法打开该版本。文档没有改变。';

  @override
  String get cmdFind => '查找…';

  @override
  String get cmdPresent => '演示';

  @override
  String importedPageName(int number) {
    return '第 $number 页';
  }

  @override
  String get cmdInsertImage => '图片…';

  @override
  String get cmdHome => '主页';

  @override
  String get cmdSettings => '设置…';

  @override
  String cmdAbout(String appName) {
    return '关于 $appName';
  }

  @override
  String get menuFile => '文件';

  @override
  String get menuEdit => '编辑';

  @override
  String get menuInsert => '插入';

  @override
  String get menuArrange => '排列';

  @override
  String get menuView => '显示';

  @override
  String get menuWindow => '窗口';

  @override
  String get menuHelp => '帮助';

  @override
  String get menuOpenRecent => '打开最近使用';

  @override
  String get menuNoRecent => '没有最近使用的文件';

  @override
  String get menuExport => '导出';

  @override
  String get exportEditable => '可在 Formea 中编辑';

  @override
  String get exportEditableDetail => '同时在图片中保存文档，包括被遮住的内容。';

  @override
  String get exportDrawioDetail => '导出所有页面，可在那里继续编辑。手写内容以图片形式导出。';

  @override
  String get menuButton => '菜单';

  @override
  String tabClose(String title) {
    return '关闭“$title”';
  }

  @override
  String get tabUnsaved => '尚未保存';

  @override
  String get statusSaving => '正在保存…';

  @override
  String bannerSaveFailed(String title) {
    return '无法保存“$title”。你的更改仍在这里。';
  }

  @override
  String get bannerRetry => '重试';

  @override
  String get bannerSaveCopy => '保存副本…';

  @override
  String get renameTitle => '重命名';

  @override
  String get renameLabel => '标题';

  @override
  String get renameConfirm => '重命名';

  @override
  String get dialogCancel => '取消';

  @override
  String get deleteForeverTitle => '永久删除？';

  @override
  String deleteForeverBody(String name) {
    return '“$name”将被删除，且无法恢复。';
  }

  @override
  String get deleteForeverAction => '删除';

  @override
  String get importTitle => '导入 draw.io 文件？';

  @override
  String importBody(String name) {
    return '“$name”是 draw.io 图表。要将其导入为新文档吗？';
  }

  @override
  String get importAction => '导入';

  @override
  String get importWarningsTitle => '已导入，但有差异';

  @override
  String get importKeptNote => '未改动的内容会原样返回 draw.io，包括此处不显示的内容。';

  @override
  String get importWarningsIntro => '部分内容与原图不同：';

  @override
  String get importWarningsOk => '好';

  @override
  String importSummaryTitle(int imported, int total) {
    return '已导入 $imported/$total 个文件';
  }

  @override
  String get importSummaryWhere => '导入的文件在你的文档库中。';

  @override
  String get warnUnknownShape => '没有对应形状，已画成矩形';

  @override
  String get warnApproximatedShape => '已用最接近的形状代替';

  @override
  String get warnUnsupportedStyle => '已简化的样式设置';

  @override
  String get warnUnsupportedArrow => '已换成最接近的箭头';

  @override
  String get warnUnresolvedEndpoint => '未连接的连接线端点';

  @override
  String get warnDroppedLink => '不是网址、无法在此打开的链接';

  @override
  String get warnExternalImage => '网络图片，已保留为占位图';

  @override
  String get warnUnreadableImage => '无法读取的图片';

  @override
  String get warnMisplacedCell => '已移到第一个图层的元素';

  @override
  String get warnDroppedContent => '此处不显示的内容';

  @override
  String get warnHiddenContent => '原文件中隐藏的内容：仍然隐藏，但会包含在你发送的副本中';

  @override
  String get warnUnreadablePage => '无法读取的页面，已导入为空白页';

  @override
  String openLinkTitle(String site) {
    return '在浏览器中打开 $site？';
  }

  @override
  String get openLinkAction => '打开';

  @override
  String get warnMissingIcons => '添加图标库之前显示为方框的图标';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsAppearance => '外观';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get settingsLanguage => '语言';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get settingsNewDocuments => '新文档默认类型';

  @override
  String get settingsPen => '仅用画笔绘制';

  @override
  String get settingsPenHint => '使用画笔时，手指只用来移动画布和选择，不会画线。';

  @override
  String get settingsRest => '书写时手可放在屏幕上';

  @override
  String get settingsRestHint =>
      '适用于手指或无电池的画笔。使用画笔或橡皮擦时只识别一处触摸，手可以放在屏幕上。要移动页面，请先选“选择”工具。';

  @override
  String get settingsHold => '画完停住';

  @override
  String get settingsHoldHint => '在笔画末尾停一下，手绘的线条或图形就会变得工整。';

  @override
  String get settingsScribble => '涂抹擦除';

  @override
  String get settingsScribbleHint => '用画笔在写过的内容上来回涂抹即可擦除。铅笔和荧光笔不会擦除。';

  @override
  String get backupSection => '备份';

  @override
  String get backupAll => '备份全部文档…';

  @override
  String get backupRestore => '恢复备份…';

  @override
  String get backupHint =>
      '把所有文档保存为一个文件，放在你喜欢的任何地方。免费，无需账户。恢复只会添加文档：这里已有的内容不会被替换或删除。不包含早期版本。';

  @override
  String get backupBusy => '处理中…';

  @override
  String get backupDone => '备份已保存';

  @override
  String backupCount(int count) {
    return '备份中的文档：$count';
  }

  @override
  String backupLeftOut(int count) {
    return '无法读取而未包含的文档：$count';
  }

  @override
  String get restoreDone => '备份已恢复';

  @override
  String restoreAdded(int count) {
    return '已添加的文档：$count';
  }

  @override
  String restoreAlready(int count) {
    return '已有且相同的文档：$count';
  }

  @override
  String restoreLeftOut(int count) {
    return '无法添加的文档：$count';
  }

  @override
  String restoreNotABackup(String name) {
    return '“$name”中没有 Formea 文档。';
  }

  @override
  String get backupFailed => '操作未成功。请检查可用空间后重试。';

  @override
  String get settingsDone => '完成';

  @override
  String get aboutBody => '在无边画布上画白板和图表。无需账号，文档保存在本设备上。';

  @override
  String noticeSaveFailed(String title) {
    return '无法保存“$title”。';
  }

  @override
  String noticeNotABoardFile(String name) {
    return '本 App 无法打开“$name”。';
  }

  @override
  String noticeCorruptFile(String name) {
    return '“$name”已损坏，无法打开。';
  }

  @override
  String noticeNeedsNewerApp(String name) {
    return '“$name”由较新版本创建。请更新 App 后再打开。';
  }

  @override
  String noticeUnreadableFile(String name) {
    return '无法读取“$name”。它可能已被移动或删除。';
  }

  @override
  String noticeNotDrawio(String name) {
    return '“$name”不是 draw.io 图表。';
  }

  @override
  String noticePictureOnly(String name) {
    return '“$name”只是一张图片：保存时没有包含文档。';
  }

  @override
  String noticeMalformedDrawio(String name) {
    return '“$name”已损坏，无法导入。';
  }

  @override
  String noticeDrawioTooLarge(String name) {
    return '“$name”太大，无法导入。';
  }

  @override
  String noticePdfUnreadable(String name) {
    return '无法打开 PDF“$name”。';
  }

  @override
  String noticePdfPassword(String name) {
    return 'PDF“$name”设有密码。请移除密码后重新导入。';
  }

  @override
  String noticePdfTooLarge(String name) {
    return 'PDF“$name”太大，无法导入。';
  }

  @override
  String get noticeExported => '已导出。';

  @override
  String get noticeExportFailed => '导出失败。';

  @override
  String get noticeUndoPartial => '部分更改无法撤销。';

  @override
  String get noticeRedoPartial => '部分更改无法重做。';

  @override
  String get noticeRestHand => '书写时可以把手放在屏幕上。';

  @override
  String get noticeRestHandAction => '打开';

  @override
  String get presentKeepTitle => '要保留您写的内容吗？';

  @override
  String get presentKeepVersions => '如果放弃，它仍保留在“早期版本”中。';

  @override
  String get presentKeepUndo => '如果放弃，可用“撤销”恢复。';

  @override
  String get presentKeep => '保留';

  @override
  String get presentDiscard => '放弃我写的内容';

  @override
  String outsideUnsupported(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个项目无法加入。',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnreadableImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 张图片无法读取。',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnconvertedImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 张图片的格式无法在本设备上转换。',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideImageTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 张图片太大。',
    );
    return '$_temp0';
  }

  @override
  String get outsidePasteTooLarge => '一次加入的内容太多，部分内容未加入。';

  @override
  String outsideTooManyPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '图片一次加入太多，有 $count 张未加入。',
    );
    return '$_temp0';
  }

  @override
  String get outsideTextTruncated => '文字太长，已被截断。';

  @override
  String get outsideNewerClipboard => '这是从较新版本复制的内容，无法粘贴到这里。';

  @override
  String outsideFailed(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '因 App 出现问题，$count 个项目无法加入。',
    );
    return '$_temp0 $detail';
  }

  @override
  String get tplClassDiagram => '类图';

  @override
  String get tplSequence => '时序图';

  @override
  String get tplFlowchart => '流程图';

  @override
  String get tplClientServer => '客户端与服务器';

  @override
  String get tplErModel => '数据模型';

  @override
  String get tplNetwork => '网络';

  @override
  String get tplCircuit => '电路';

  @override
  String get tplBrainstorm => '头脑风暴';

  @override
  String get tplKanban => '任务看板';

  @override
  String get tplRetrospective => '回顾';

  @override
  String get tplClassEntity => '实体';

  @override
  String get tplClassEntityBody => '+ id: Id\n+ 创建时间: Date';

  @override
  String get tplClassUser => '用户';

  @override
  String get tplClassUserBody => '+ 姓名: Text\n+ 邮箱: Text\n---\n+ 下单()';

  @override
  String get tplClassOrder => '订单';

  @override
  String get tplClassOrderBody => '+ 总额: Number\n+ 状态: Text\n---\n+ 付款()';

  @override
  String get tplClassPlaces => '下单';

  @override
  String get tplSeqUser => '用户';

  @override
  String get tplSeqApp => 'App';

  @override
  String get tplSeqServer => '服务器';

  @override
  String get tplSeqRequest => '打开列表';

  @override
  String get tplSeqQuery => '获取项目';

  @override
  String get tplSeqResult => '项目';

  @override
  String get tplSeqResponse => '显示列表';

  @override
  String get tplFlowStart => '开始';

  @override
  String get tplFlowStep => '执行工作';

  @override
  String get tplFlowCheck => '正确吗？';

  @override
  String get tplFlowFix => '修正';

  @override
  String get tplFlowEnd => '完成';

  @override
  String get tplYes => '是';

  @override
  String get tplNo => '否';

  @override
  String get tplCsClient => '客户端';

  @override
  String get tplCsBalancer => '负载均衡器';

  @override
  String get tplCsServer => '服务器';

  @override
  String get tplCsCache => '缓存';

  @override
  String get tplCsDatabase => '数据库';

  @override
  String get tplErCustomer => '客户';

  @override
  String get tplErCustomerBody => 'PK id\n姓名\n邮箱';

  @override
  String get tplErOrder => '订单';

  @override
  String get tplErOrderBody => 'PK id\nFK 客户_id\n总额';

  @override
  String get tplErPlaces => '下单';

  @override
  String get tplNetInternet => '互联网';

  @override
  String get tplNetFirewall => '防火墙';

  @override
  String get tplNetRouter => '路由器';

  @override
  String get tplNetSwitch => '交换机';

  @override
  String get tplNetServer => '服务器';

  @override
  String get tplNetLaptop => '笔记本电脑';

  @override
  String get tplBrainTopic => '中心主题';

  @override
  String tplBrainIdea(int n) {
    return '想法 $n';
  }

  @override
  String get tplKanbanTodo => '待办';

  @override
  String get tplKanbanDoing => '进行中';

  @override
  String get tplKanbanDone => '已完成';

  @override
  String tplKanbanTask(int n) {
    return '任务 $n';
  }

  @override
  String get tplRetroWell => '做得好的';

  @override
  String get tplRetroImprove => '待改进';

  @override
  String get tplRetroActions => '行动项';

  @override
  String get tplRetroNote => '添加便签';

  @override
  String get libManagerTitle => '形状库';

  @override
  String libManagerShapes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 个形状',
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
      other: '$countString 个图标',
    );
    return '$_temp0';
  }

  @override
  String libManagerRelease(String release) {
    return '版本 $release';
  }

  @override
  String get libManagerAddHeading => '从官方下载添加图标库';

  @override
  String get libManagerAddIntro => '这些图标集由本设备根据所有者发布的 zip 文件生成。';

  @override
  String get libManagerAdd => '添加…';

  @override
  String get libManagerUpdate => '更新…';

  @override
  String get libManagerRemove => '移除';

  @override
  String libManagerRemoveTitle(String name) {
    return '移除“$name”？';
  }

  @override
  String get libManagerRemoveBody => '其中的图标会从形状面板中移除，使用它们的文档会显示占位图，直到你重新添加。';

  @override
  String libManagerRemoveFailed(String name) {
    return '无法移除“$name”。';
  }

  @override
  String packImportTitle(String name) {
    return '添加 $name';
  }

  @override
  String packUpdateTitle(String name) {
    return '更新 $name';
  }

  @override
  String get packImportStepDownload => '从所有者的网站下载图标包。';

  @override
  String get packImportOpenPage => '打开下载页面';

  @override
  String get packImportCopyAddress => '复制网址';

  @override
  String get packImportCopied => '网址已复制';

  @override
  String get packImportOpenFailed => '无法打开浏览器。请复制网址后自行打开。';

  @override
  String get packImportStepChoose => '选择你下载的 zip 文件。如果图标分成多个 zip 文件，请一次全部选中。';

  @override
  String get packImportChoose => '选择 zip 文件…';

  @override
  String get packImportBuilding => '正在生成图标库…';

  @override
  String packImportAdded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $countString 个图标添加到形状面板。',
    );
    return '$_temp0';
  }

  @override
  String packImportNotThisDownload(String name) {
    return '这些文件不是 $name 的图标下载包。请选择从所有者页面下载的 zip 文件。';
  }

  @override
  String packImportUnreadable(String file) {
    return '“$file”不是可读取的 zip 文件。';
  }

  @override
  String get packImportFailed => '无法生成或保存图标库。';

  @override
  String get packImportLocal => '图标库在本设备上生成，不会上传任何内容。';

  @override
  String get packImportDone => '完成';

  @override
  String get packImportLocalWeb => '图标库在此浏览器中生成并保留，不会上传任何内容。';

  @override
  String get homeTitle => '文档';

  @override
  String get homeMore => '更多';

  @override
  String get homeNewTooltip => '新建文档';

  @override
  String get homeAllTemplates => '所有模板';

  @override
  String get menuOpenDocuments => '已打开的文档';

  @override
  String get menuLibraries => '形状库…';

  @override
  String get docActions => '文档操作';

  @override
  String get dialogOk => '好';

  @override
  String get aboutLicenses => '许可证';

  @override
  String get licensesTitle => '许可证';

  @override
  String get settingsPenSection => '画笔';

  @override
  String plusTitle(String plan) {
    return '$plan';
  }

  @override
  String get plusHeadline => '全部功能，没有限制';

  @override
  String plusReasonPapers(String plan) {
    return '此纸张包含在 $plan 中';
  }

  @override
  String plusReasonCovers(String plan) {
    return '此封面包含在 $plan 中';
  }

  @override
  String plusReasonTemplates(String plan) {
    return '现成模板包含在 $plan 中';
  }

  @override
  String plusReasonLibraries(String plan) {
    return '导入形状库包含在 $plan 中';
  }

  @override
  String plusReasonShapes(String plan) {
    return '自定义形状包含在 $plan 中';
  }

  @override
  String get plusBenefitPapers => '全部纸张和封面';

  @override
  String get plusBenefitPapersDetail => '康奈尔、计划本、乐谱、工程纸等';

  @override
  String get plusBenefitTemplates => '现成模板';

  @override
  String get plusBenefitTemplatesDetail => '类图、流程图、网络图、看板等';

  @override
  String get plusBenefitLibraries => '导入形状库';

  @override
  String get plusBenefitLibrariesDetail => '使用他人制作的形状库，或制作自己的形状';

  @override
  String get plusOfferYearly => '年度';

  @override
  String get plusOfferMonthly => '月度';

  @override
  String get plusOfferLifetime => '永久';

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
    return '$price，一次付清';
  }

  @override
  String plusTrialBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '免费 $days 天',
    );
    return '$_temp0';
  }

  @override
  String get plusBuy => '继续';

  @override
  String get plusRestore => '恢复购买';

  @override
  String get plusTerms => '订阅会自动续期，直到你取消。';

  @override
  String get plusPreviewNote => '预览：不会收取任何费用。';

  @override
  String get plusDodoNote => '付款由我们的经销商和登记商户 Dodo Payments 处理。';

  @override
  String get plusManageEmailed => '我们已向您发送电子邮件，其中包含管理订阅的链接。';

  @override
  String get plusManageFromReceipt =>
      '请打开 Dodo Payments 收据邮件中的链接来管理订阅，或联系支持团队。';

  @override
  String get plusUnavailable => '目前无法连接商店。请稍后再试。';

  @override
  String get plusOpenCheckout => '打开付款页面';

  @override
  String get plusRetry => '重试';

  @override
  String get plusFailed => '无法完成购买。';

  @override
  String get plusNothingToRestore => '此账号没有以前的购买记录。';

  @override
  String plusActiveTitle(String plan) {
    return '$plan 已启用';
  }

  @override
  String get plusActiveBody => '谢谢你。本设备上的全部功能均已解锁。';

  @override
  String get plusDone => '完成';

  @override
  String get settingsPlanFree => '免费方案';

  @override
  String settingsPlanSee(String plan) {
    return '查看 $plan';
  }

  @override
  String get audioTitle => '录音';

  @override
  String get audioRecord => '录音';

  @override
  String get audioStop => '停止录音';

  @override
  String get audioHint => '声音会随此页一起保存。';

  @override
  String get audioEmpty => '此页还没有录音。';

  @override
  String get audioPlay => '播放';

  @override
  String get audioPause => '暂停';

  @override
  String get audioDelete => '删除录音';

  @override
  String get audioPosition => '录音播放位置';

  @override
  String get audioDenied => '要录音，请在系统设置中允许使用麦克风。';

  @override
  String get audioUnavailable => '本设备无法录音。';

  @override
  String get audioSaved => '录音已保存到此页';

  @override
  String get pageTextTitle => '此页的文字';

  @override
  String get pageTextReading => '正在读取页面…';

  @override
  String get pageTextEmpty => '此页没有找到文字。';

  @override
  String get pageTextFailed => '无法读取此页。';

  @override
  String get pageTextRetry => '重试';

  @override
  String get pageTextHint => '在本设备上识别。使用前请先核对。';

  @override
  String get pageTextCopy => '复制文字';

  @override
  String get pageTextCopied => '文字已复制';

  @override
  String get cmdAiCreate => '用 AI 创建…';

  @override
  String get cmdAiOrganize => '用 AI 整理…';

  @override
  String get cmdAiComplete => '用 AI 续写…';

  @override
  String plusReasonAi(String plan) {
    return '文档中的 AI 包含在 $plan 中';
  }

  @override
  String get aiDoneCreate => '已添加。撤销一次即可移除。';

  @override
  String get aiDoneOrganize => '页面已整理。撤销一次即可恢复原样。';

  @override
  String get aiDoneComplete => '文字已续写。撤销一次即可移除。';

  @override
  String get aiDoneShape => '已添加到“我的形状”。';

  @override
  String get aiShapeTitle => '用 AI 创建形状';

  @override
  String get aiShapeAction => '创建形状';

  @override
  String get aiShapePromptLabel => '描述形状';

  @override
  String get aiShapePromptHint => '离心泵、球阀、机架式服务器、简单的闪电标志…';

  @override
  String get aiShapeNameLabel => '名称';

  @override
  String get aiShapeAdd => '添加到“我的形状”';

  @override
  String get aiShapeAddInsert => '添加并插入';

  @override
  String get aiShapeAgain => '换一个';

  @override
  String get aiShapePreviewNote => '它会沿用文档的配色，并像其他形状一样可以连接。';

  @override
  String shapesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 个形状添加到“我的形状”。',
    );
    return '$_temp0';
  }

  @override
  String get shapesPartsLeftOut => '文件中的文字和图片未包含在内。';

  @override
  String shapeUploadNoDrawing(String name) {
    return '“$name”中没有可用的图形：只有线条和填充区域才能成为形状。';
  }

  @override
  String shapeUploadTooLarge(String name) {
    return '“$name”过于复杂，无法作为形状。';
  }

  @override
  String shapeUploadUnreadable(String name) {
    return '“$name”不是 SVG 图形。';
  }

  @override
  String get shapeUploadFailed => '无法保存“我的形状”。';

  @override
  String get myShapesTitle => '我的形状';

  @override
  String get myShapesRename => '重命名';

  @override
  String get myShapesRemove => '移除';

  @override
  String myShapesRemoveTitle(String name) {
    return '移除“$name”？';
  }

  @override
  String get myShapesRemoveBody => '它会从“我的形状”中移除，已使用它的文档会保留。';

  @override
  String get myShapesNone => '还没有形状。';

  @override
  String aiRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '本月还可使用 $count 次 AI。',
      zero: '本月的 AI 次数已用完。',
    );
    return '$_temp0';
  }

  @override
  String get aiSignedOut => '请重新登录以使用 AI。';

  @override
  String aiNeedsPlus(String plan) {
    return '使用 AI 需要 $plan。';
  }

  @override
  String get aiLimitReached => '本月的 AI 次数已全部用完，下个月会重新计算。';

  @override
  String get aiDeclined => 'AI 拒绝了此请求。请换一种说法再试。';

  @override
  String get aiIncomplete => '返回的内容不完整。请缩小请求范围再试。';

  @override
  String get aiTooLarge => '要发送的文字太多。请缩短后再试。';

  @override
  String get aiSlowDown => '一分钟内请求过多。请稍等片刻再试。';

  @override
  String get aiBusy => 'AI 现在很忙。请过几分钟再试。';

  @override
  String get aiUnavailable => 'AI 目前不可用。请稍后再试。';

  @override
  String get aiNetwork => '无法连接服务器。请检查网络后重试。';

  @override
  String get aiBadAnswer => 'AI 的回答无法使用。请重试。';

  @override
  String aiPlanPending(String plan) {
    return '你购买的 $plan 正在同步到你的账号。请一分钟后再试。';
  }

  @override
  String get aiNothingToOrganize => '此页没有可整理的文字笔记。';

  @override
  String get aiNothingToComplete => '请选择一段要续写的文字。';

  @override
  String get aiCreateTitle => '用 AI 创建';

  @override
  String get aiCreateAction => '创建';

  @override
  String get aiOrganizeTitle => '用 AI 整理';

  @override
  String get aiOrganizeAction => '整理';

  @override
  String get aiCompleteTitle => '用 AI 续写';

  @override
  String get aiCompleteAction => '继续写';

  @override
  String get aiCreatePromptLabel => '描述要画的内容';

  @override
  String get aiCreatePromptHint => '一颗爱心、一座有树的房子，或带登录和数据库的网页应用';

  @override
  String get aiPreparing => '正在读取页面…';

  @override
  String aiOrganizeSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '将整理此页的 $count 条笔记，并加上小节标题。不会删除任何内容。',
    );
    return '$_temp0';
  }

  @override
  String get aiCompleteSummary => '会接着所选文字的内容继续写。';

  @override
  String get aiWorking => 'AI 正在处理…';

  @override
  String aiPrivacyNote(String app) {
    return '你发送的内容会传到 $app 的 AI 服务来生成回答。请核对它写的内容。';
  }

  @override
  String get aiTryAgain => '重试';

  @override
  String get accountProblemNetwork => '无法连接服务器。请检查网络后重试。';

  @override
  String get accountProblemCredentials => '电子邮件或密码不正确。';

  @override
  String get accountProblemEmailTaken => '此电子邮件已有账号。请直接登录。';

  @override
  String get accountProblemEmail => '此电子邮件地址似乎不正确。';

  @override
  String accountPasswordHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '至少 $count 个字符。',
    );
    return '$_temp0';
  }

  @override
  String get accountProblemSlowDown => '尝试次数过多。请稍等片刻再试。';

  @override
  String get accountProblemSignedOut => '登录已过期。请重新登录。';

  @override
  String get accountProblemUnavailable => '服务器暂时无法处理。请稍后再试。';

  @override
  String get accountSignedInNotice => '你已登录。';

  @override
  String get accountName => '姓名';

  @override
  String get accountEmail => '电子邮件';

  @override
  String get accountPassword => '密码';

  @override
  String get accountShowPassword => '显示密码';

  @override
  String get accountHidePassword => '隐藏密码';

  @override
  String accountIntro(String plan) {
    return '有了账号就可以使用 $plan 的 AI。你的文档会留在本设备上。';
  }

  @override
  String get accountSignInTab => '登录';

  @override
  String get accountCreateTab => '创建账号';

  @override
  String get accountSignInTitle => '登录';

  @override
  String get accountCreateTitle => '创建账号';

  @override
  String get accountSignInAction => '登录';

  @override
  String get accountCreateAction => '创建账号';

  @override
  String get accountDeletedNotice => '你的账号已删除。';

  @override
  String get accountDeleteTitle => '删除账号';

  @override
  String accountDeleteBody(String email) {
    return '账号 $email、你在云端的项目及其文件，以及你在他人共享项目中的成员身份，都会被永久删除。本设备上的文档不受影响。';
  }

  @override
  String accountDeleteStore(String plan) {
    return '删除账号不会取消在 App Store 或 Google Play 购买的 $plan 订阅。请在商店的订阅设置中取消：';
  }

  @override
  String get accountStoreApple => 'App Store 订阅';

  @override
  String get accountStoreGoogle => 'Google Play 订阅';

  @override
  String get accountDeleteAction => '删除我的账号';

  @override
  String get settingsAccountSection => '账号';

  @override
  String settingsAccountFooter(String plan) {
    return '使用 $plan 的 AI 需要账号。你的文档会留在本设备上。';
  }

  @override
  String get settingsAccountSignIn => '登录或创建账号';

  @override
  String get settingsAccountSignOut => '退出登录';

  @override
  String get settingsAccountDelete => '删除账号…';

  @override
  String get plusBenefitAi => '帮你画图和整理的 AI';

  @override
  String get plusBenefitAiDetail => '根据描述画图和图表、把笔记分成小节、续写文字';

  @override
  String get cloudSection => '云端副本';

  @override
  String get cloudStatusSynced => '已是最新';

  @override
  String get cloudStatusSyncing => '正在同步…';

  @override
  String get cloudStatusOffline => '离线';

  @override
  String cloudStatusNeedsPlus(String plan) {
    return '需要 $plan';
  }

  @override
  String cloudStatusTooltip(String state) {
    return '云端副本：$state';
  }

  @override
  String get cloudFooterOn =>
      '你的文档会复制到云端，并显示在登录此账号的其他设备上。它们也会留在本设备上，离线时仍可继续使用。';

  @override
  String get cloudFooterOffline => '更改会保留在本设备上，恢复联网后再传到云端。';

  @override
  String cloudFooterNeedsPlus(String plan) {
    return '有了 $plan，你的文档会复制到云端，并显示在你的其他设备上。他人与你共享的项目无需 $plan 也会保持同步。';
  }

  @override
  String get cloudJoin => '加入共享项目…';

  @override
  String cloudNoticeRefused(String title) {
    return '对“$title”的一项更改无法保存到云端，已撤销。';
  }

  @override
  String cloudNoticeRemoved(String title) {
    return '“$title”已不再与你共享。它仍保留在本设备上。';
  }

  @override
  String cloudNoticeOwnerNeedsPlus(String title, String plan) {
    return '“$title”的更改会等到所有者重新拥有 $plan 后再同步。';
  }

  @override
  String get shareMenu => '共享链接…';

  @override
  String get sendPdf => '以 PDF 发送…';

  @override
  String get savePdf => '存储为 PDF…';

  @override
  String get sendCopy => '发送副本…';

  @override
  String get sendCopyDetail => '将整个文档保存为 .formea 文件，可在 Formea 中编辑，无需账户。';

  @override
  String get shareIntro => '发送一个链接，一起编辑同一份文档。所有人都能看到更改。';

  @override
  String get shareSendLink => '共享链接';

  @override
  String get shareHaveAccount => '我已有账号';

  @override
  String get shareMe => '你';

  @override
  String shareProblemPlanPending(String plan) {
    return '我们正在向商店确认你的 $plan。请一分钟后再试，不会重复收费。';
  }

  @override
  String get joinInvitedIntro => '你受邀加入一份共享文档。加入后即可打开它，并实时看到更改。';

  @override
  String get shareUnnamed => '某人';

  @override
  String get shareTitle => '共享';

  @override
  String shareNeedsPlus(String plan) {
    return '共享你的文档需要 $plan。加入他人与你共享的项目是免费的。';
  }

  @override
  String get shareRoleEdit => '可编辑';

  @override
  String get shareRoleView => '可查看';

  @override
  String get shareRoleOwner => '所有者';

  @override
  String get shareCopyLink => '复制链接';

  @override
  String get shareLinkCopied => '链接已复制。';

  @override
  String get shareLinkFooter => '任何拥有链接的人都可以免费加入。链接有效期为 7 天，最多 10 人。';

  @override
  String get shareRevoke => '停用链接';

  @override
  String get shareRevoked => '链接已停用。已加入的人不受影响。';

  @override
  String get sharePeopleSection => '成员';

  @override
  String shareYou(String name) {
    return '$name（你）';
  }

  @override
  String shareRemoveTitle(String name) {
    return '移除 $name？';
  }

  @override
  String get shareRemoveBody => '对方会保留自己设备上的副本，但不再看到更改。';

  @override
  String get shareRemoveAction => '移除';

  @override
  String get shareViewOnly => '你可以查看此项目。所有者可以允许你编辑。';

  @override
  String get shareLeave => '退出项目';

  @override
  String get shareLeaveTitle => '退出此项目？';

  @override
  String get shareLeaveBody => '文档会留在本设备上，但不再包含他人今后的更改。';

  @override
  String get shareDelete => '删除云端副本';

  @override
  String get shareDeleteTitle => '删除云端副本？';

  @override
  String get shareDeleteBody => '项目及其文件会从云端移除，所有成员都不再能从云端访问。文档会保留在本设备和他们的设备上。';

  @override
  String get shareDeleteAction => '删除';

  @override
  String get shareProblemNetwork => '无法连接云端。请联网后再试。';

  @override
  String shareProblemOwnerNeedsPlus(String plan) {
    return '所有者需要有 $plan，其他人才能加入。';
  }

  @override
  String get shareProblemNotOwner => '只有项目所有者才能执行此操作。';

  @override
  String get shareProblemBadLink => '这不是邀请链接。';

  @override
  String get shareProblemExpired => '此链接已过期或已停用。';

  @override
  String get shareProblemFull => '此项目已达上限。';

  @override
  String get joinTitle => '加入项目';

  @override
  String get joinIntro => '粘贴别人发给你的邀请链接。';

  @override
  String get joinField => '邀请链接';

  @override
  String get joinAction => '加入';

  @override
  String get joinDone => '你已加入。文档稍后会出现在你的文档库中。';

  @override
  String get plusBenefitCloud => '所有设备上的云端副本';

  @override
  String get plusBenefitCloudDetail => '文档连同其中的 PDF、图片和录音，处处同步';

  @override
  String get plusBenefitShare => '通过链接共享';

  @override
  String get plusBenefitShareDetail => '邀请他人查看或编辑，对方免费加入';

  @override
  String get aiBarLabel => 'AI';

  @override
  String get aiBarTooltip => '向 AI 提问';

  @override
  String plusGet(String plan) {
    return '获取 $plan';
  }

  @override
  String get settingsHelpSection => '帮助';

  @override
  String get feedbackMenu => '发送反馈';

  @override
  String get feedbackTitle => '发送反馈';

  @override
  String get feedbackKindLabel => '反馈类型';

  @override
  String get feedbackKindBug => '问题';

  @override
  String get feedbackKindIdea => '想法';

  @override
  String get feedbackKindOther => '其他';

  @override
  String get feedbackTextLabel => '你的留言';

  @override
  String get feedbackPlaceholderBug => '发生了什么？你原本期望的是什么？';

  @override
  String get feedbackPlaceholderIdea => '你希望能做什么？';

  @override
  String get feedbackPlaceholderOther => '有什么都可以告诉我们。';

  @override
  String get feedbackSentAlong => '会随留言一起发送：App 版本、平台和语言。不包含你的其他信息。';

  @override
  String get feedbackSentAlongSignedIn =>
      '会随留言一起发送：App 版本、平台、语言和你的账号，以便我们知道是你发的。';

  @override
  String get feedbackSend => '发送';

  @override
  String get feedbackRetry => '重试';

  @override
  String get feedbackThanks => '谢谢！每条留言我们都会看。';

  @override
  String get feedbackErrorSlowDown => '你在短时间内发送了多条留言。请稍后再试。';

  @override
  String get feedbackErrorNetwork => '无法连接服务器。请检查网络后重试。';

  @override
  String get feedbackErrorUnavailable => '暂时无法发送留言。请稍后重试。';

  @override
  String get feedbackErrorText => '留言为空或太长。';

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
    return '节省 $percent%';
  }

  @override
  String plusPerMonthEquivalent(String price) {
    return '相当于每月 $price';
  }

  @override
  String plusStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '开始 $days 天免费试用',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenYearly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '免费使用 $days 天，之后每年 $price。可随时取消。',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenMonthly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '免费使用 $days 天，之后每月 $price。可随时取消。',
    );
    return '$_temp0';
  }

  @override
  String get plusLifetimeNote => '一次付费，永久使用。';

  @override
  String get plusTermsOfUse => '使用条款';

  @override
  String get plusPrivacyPolicy => '隐私政策';

  @override
  String plusReasonCloud(String plan) {
    return '云端备份包含在 $plan 中';
  }

  @override
  String get welcomeSkip => '跳过';

  @override
  String get welcomeNext => '下一步';

  @override
  String get welcomeStart => '开始';

  @override
  String welcomePageOf(int page, int count) {
    return '第 $page 页，共 $count 页';
  }

  @override
  String get welcomeToolsTitle => '笔记、白板和图表，一处搞定';

  @override
  String get welcomeToolsBody => '手写笔记本、自由书写的白板和工程图，都在同一个 App 里。';

  @override
  String get welcomeYoursTitle => '你的文档属于你';

  @override
  String get welcomeYoursUnlimited => '在本设备上免费使用，数量不限';

  @override
  String get welcomeYoursExport => '包含 PDF 和全部导出格式';

  @override
  String get welcomeYoursNoAccount => '无需账号';

  @override
  String welcomePlusTitleTrial(String plan) {
    return '免费试用 $plan';
  }

  @override
  String welcomePlusTitle(String plan) {
    return '$plan 还有更多功能';
  }

  @override
  String get welcomePlusTemplates => '模板、纸张和封面';

  @override
  String get welcomePlusNote => '可自由选择。其他功能始终免费。';

  @override
  String get welcomeSeePlan => '查看方案';

  @override
  String get welcomeContinueFree => '继续免费使用';

  @override
  String backupNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你有 $count 个文档只保存在本设备上',
    );
    return '$_temp0';
  }

  @override
  String get backupNudgeBody => '无需账户，即可免费将所有文档备份到一个文件中。';

  @override
  String backupNudgeCloud(String plan) {
    return '使用 $plan 保存到云端';
  }

  @override
  String get backupNudgeDismiss => '不再显示';

  @override
  String get cmdExportVideo => '视频…';

  @override
  String get videoTitle => '导出视频';

  @override
  String get videoFormat => '格式';

  @override
  String get videoFormatVertical => '竖屏';

  @override
  String get videoFormatHorizontal => '横屏';

  @override
  String get videoFormatSquare => '方形';

  @override
  String get videoLength => '时长';

  @override
  String videoSeconds(int count) {
    return '$count 秒';
  }

  @override
  String videoMinutes(int count) {
    return '$count 分钟';
  }

  @override
  String get videoHand => '手';

  @override
  String get videoHandHand => '手';

  @override
  String get videoHandPen => '仅笔';

  @override
  String get videoHandNone => '无';

  @override
  String videoWatermark(String app) {
    return '由 $app 制作';
  }

  @override
  String videoFreeNote(int seconds, String mark, String plan) {
    return '免费视频：最长 $seconds 秒，720p，白板背景，带有小字“$mark”。所有选项都可以在预览中试用；$plan 可制作 1080p 且无标记的视频。';
  }

  @override
  String get videoEmpty => '此页是空的，还没有可画的内容。';

  @override
  String get videoMake => '制作视频';

  @override
  String videoWorking(int percent) {
    return '正在制作视频… $percent%';
  }

  @override
  String get videoDone => '视频已完成。';

  @override
  String get videoShare => '分享';

  @override
  String get videoSave => '保存…';

  @override
  String get videoSaveToPhotos => '保存到照片';

  @override
  String get videoSavedToPhotos => '已保存到照片。';

  @override
  String get videoPhotosFailed => '无法将视频保存到照片。请在“设置”中检查 App 是否可以添加照片。';

  @override
  String get videoFailed => '无法在本设备上制作视频。';

  @override
  String get videoRetry => '重试';

  @override
  String get videoBoard => '画板';

  @override
  String get videoBoardWhite => '白板';

  @override
  String get videoBoardChalk => '黑板';

  @override
  String get videoBoardGlass => '玻璃';

  @override
  String get videoBoardGreen => '绿幕';

  @override
  String get videoBoardGreenHint => '纯绿色背景，方便你在视频编辑软件中把绘图叠加到其他画面上。';

  @override
  String get videoTool => '工具';

  @override
  String get videoToolPen => '钢笔';

  @override
  String get videoToolMarker => '马克笔';

  @override
  String get videoToolChalk => '粉笔';

  @override
  String get videoToolPencil => '铅笔';

  @override
  String get videoSkin => '肤色';

  @override
  String videoSkinTone(int number) {
    return '肤色 $number';
  }

  @override
  String get videoSleeve => '袖子';

  @override
  String videoSleeveColor(int number) {
    return '袖子 $number';
  }

  @override
  String get videoSleeveNone => '无袖';

  @override
  String get videoLeftHanded => '左手';

  @override
  String get videoPages => '页面';

  @override
  String get videoPagesCurrent => '此页';

  @override
  String get videoPagesAll => '所有页面';

  @override
  String get videoClean => '移除水印';

  @override
  String get videoPlanChalk => '你的视频，黑板背景，没有水印';

  @override
  String get videoPlanGlass => '你的视频，玻璃背景，没有水印';

  @override
  String get videoPlanGreen => '你的视频，绿幕背景，没有水印';

  @override
  String get videoPlanHand => '你的视频，用你选择的手，没有水印';

  @override
  String get videoPlanPages => '你的视频，包含所有页面，没有水印';

  @override
  String videoPlanLength(String length) {
    return '你的 $length视频，没有水印';
  }

  @override
  String get videoPlanClean => '你的 1080p 视频，没有水印';

  @override
  String get videoPlanFree => '用免费选项制作';

  @override
  String get videoKeepEditing => '可在 CapCut 或任意编辑软件中继续编辑';

  @override
  String get videoAgain => '更改选项';

  @override
  String plusReasonVideo(String plan) {
    return '全部画板和手、更长的视频和无水印都包含在 $plan 中';
  }

  @override
  String get plusBenefitVideo => '随心制作视频，没有水印';

  @override
  String get plusBenefitVideoDetail => '黑板、玻璃和绿幕，全部手型，所有页面，1080p 最长 3 分钟';

  @override
  String get settingsDeviceAccount => '本设备上的账号';

  @override
  String settingsDeviceAccountDetail(String plan) {
    return '添加电子邮件，即可在其他设备上使用 $plan';
  }

  @override
  String get settingsDeviceAccountAddEmail => '添加电子邮件';

  @override
  String settingsDeviceAccountFooter(String plan) {
    return '如果你登录已有的账号，请在那里点按“恢复购买”，把 $plan 一起带过去。';
  }

  @override
  String get accountDeleteBodyDevice =>
      '本设备上的账号、你在云端的项目及其文件，以及你在他人共享项目中的成员身份，都会被永久删除。本设备上的文档不受影响。';

  @override
  String get settingsPlusDetailAi => '会画图的 AI、全部纸张和模板，还有更多';

  @override
  String get settingsPlusDetail => '全部纸张、封面和模板，还有更多';

  @override
  String plusWelcomeTitle(String plan) {
    return '欢迎使用 $plan';
  }

  @override
  String get plusWelcomeBody => '以下功能现在都为你开放。';

  @override
  String get plusWelcomeStart => '开始';

  @override
  String get plusTryIt => '试一试';

  @override
  String plusOwnedTitle(String plan) {
    return '你的 $plan';
  }

  @override
  String get plusOwnedManage => '管理订阅';

  @override
  String get plusOwnedOpenPage => '打开订阅页面';

  @override
  String get plusOwnedRenews => '订阅会自动续期。你可以随时更改或取消。';

  @override
  String get plusOwnedLifetime => '终身使用，无需续期。';

  @override
  String get settingsPlusOwnedDetail => '全部功能已解锁';

  @override
  String packDownloadUsageBy(String owner) {
    return '$owner 对这些图标的说明';
  }

  @override
  String packDownloadOwnerPage(String owner) {
    return '打开 $owner 页面';
  }

  @override
  String get packDownloadAdd => '下载并添加';

  @override
  String get packDownloadUpdate => '下载并更新';

  @override
  String packDownloadFrom(String owner) {
    return 'zip 文件从 $owner 直接下载到本设备，图标库生成后即删除。';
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

    return '正在下载… $doneString/$totalString MB';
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

    return '正在下载第 $file 个 zip 文件，共 $files 个… $doneString/$totalString MB';
  }

  @override
  String packDownloadProgressNoSize(double done) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);

    return '正在下载… $doneString MB';
  }

  @override
  String get packDownloadCancel => '取消';

  @override
  String get packDownloadCancelled => '下载已停止。未添加任何内容。';

  @override
  String packDownloadFailed(String owner) {
    return '无法从 $owner 下载，或下载中断。请检查网络后重试。';
  }

  @override
  String packDownloadUnexpected(String owner) {
    return '从 $owner 收到的内容不是图标下载包，可能已换了位置。请打开对方页面下载 zip 文件，然后使用“我已有 zip 文件”。';
  }

  @override
  String get packDownloadHaveZip => '我已有 zip 文件';

  @override
  String get accountContinueApple => '通过 Apple 继续';

  @override
  String get accountContinueGoogle => '使用 Google 账号继续';

  @override
  String get accountContinueEmail => '使用电子邮件继续';

  @override
  String get accountSocialEmailTaken => '此电子邮件已有账号。请使用电子邮件继续，并用密码登录。';

  @override
  String accountSocialFailed(String provider) {
    return '无法通过 $provider 登录。请重试。';
  }

  @override
  String plusWebBody(String plan, String app) {
    return '$plan 需在手机、平板或电脑版 $app App 中购买。在此登录同一账号后，浏览器中也能使用。';
  }

  @override
  String get plusWebSignIn => '已订阅？登录';

  @override
  String get plusWebCheck => '重新检查我的方案';

  @override
  String plusWebNotYet(String plan) {
    return '此账号还没有 $plan。';
  }

  @override
  String get plusWebPricing => '方案与价格';

  @override
  String get plusWebDownload => '获取 App';

  @override
  String get accountStaySignedIn => '在此浏览器中保持登录';

  @override
  String get accountStaySignedInHint => '使用公共电脑时请关闭：关闭标签页后会自动退出登录。';

  @override
  String tabElsewhereTitle(String app) {
    return '$app 已在另一个标签页中打开';
  }

  @override
  String get tabElsewhereBody => '你的文档保存在此浏览器中，同一时间只有一个标签页可以编辑，以免内容被覆盖。';

  @override
  String tabElsewhereUseHere(String app) {
    return '在此使用 $app';
  }

  @override
  String get cmdInsertMermaid => '从 Mermaid 生成图表…';

  @override
  String get mermaidTitle => '从 Mermaid 生成图表';

  @override
  String get mermaidFieldLabel => 'Mermaid 文本';

  @override
  String get mermaidFieldHint =>
      'flowchart TD\n  A[开始] --> B(检查)\n  B -->|OK| C[完成]';

  @override
  String get mermaidPaste => '粘贴';

  @override
  String get mermaidInsert => '插入图表';

  @override
  String mermaidElements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个元素',
    );
    return '$_temp0';
  }

  @override
  String mermaidLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条连接线',
      zero: '没有连接线',
    );
    return '$_temp0';
  }

  @override
  String mermaidReady(String elements, String links) {
    return '$elements，$links。它们会变成可以移动和编辑的形状。';
  }

  @override
  String mermaidNotDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '以下 $count 行不会出现在图中：',
    );
    return '$_temp0';
  }

  @override
  String mermaidNotDrawnLine(int line, String text) {
    return '第 $line 行：$text';
  }

  @override
  String mermaidNotDrawnMore(int count) {
    return '另外 $count 行';
  }

  @override
  String get mermaidNote => '在本设备上读取：无需账号、付费方案或网络。支持流程图、状态图、时序图、类图和实体关系图。';

  @override
  String mermaidTooLong(int max) {
    return '文本太长：上限为 $max 个字符。';
  }

  @override
  String mermaidUnsupportedKind(String kind) {
    return '暂不支持“$kind”图表。目前支持流程图、状态图、时序图、类图和实体关系图。';
  }

  @override
  String get mermaidNoHeader =>
      '请先写明图表类型：“flowchart TD”、“stateDiagram-v2”、“sequenceDiagram”、“classDiagram”或“erDiagram”。';

  @override
  String mermaidSyntax(int line, String part) {
    return '第 $line 行：无法理解“$part”。';
  }

  @override
  String mermaidUnsupported(int line) {
    return '第 $line 行：暂不支持 Mermaid 的这一部分。';
  }

  @override
  String mermaidGroupLink(int line, String name) {
    return '第 $line 行：不支持连接到整个“$name”。请连接到其中的某个元素。';
  }

  @override
  String mermaidUnclosed(int line, String name) {
    return '第 $line 行：“$name”没有结束。';
  }

  @override
  String mermaidTooMany(int nodes, int links) {
    return '太大：最多 $nodes 个元素和 $links 条连接线。';
  }

  @override
  String get mermaidNoNodes => '还没有可画的内容。';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppL10nZhHant extends AppL10nZh {
  AppL10nZhHant() : super('zh_Hant');

  @override
  String get homeBoardHint => '便利貼';

  @override
  String get homeDiagramHint => '流程圖、UML';

  @override
  String get homeSketchHint => '隨手畫';

  @override
  String get homeNotebookHint => '手寫筆記';

  @override
  String get homeTemplates => '從範本開始';

  @override
  String get homeRecent => '最近項目';

  @override
  String get homeFavorites => '我的最愛';

  @override
  String get homeTrash => '垃圾桶';

  @override
  String get homeEmpty => '點一下上方的卡片，建立你的第一份文件。';

  @override
  String get homeSearch => '搜尋文件';

  @override
  String homeNoMatch(String query) {
    return '找不到符合「$query」的內容。';
  }

  @override
  String get homeInside => '文件內容';

  @override
  String get homeInsideReading => '正在搜尋文件內容…';

  @override
  String get homeInsideHandwriting => '仍在讀取手寫內容…';

  @override
  String homeInsideMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '還有 $count 頁',
    );
    return '$_temp0';
  }

  @override
  String homeTrashNote(int days) {
    return '垃圾桶裡的文件會在 $days 天後刪除。';
  }

  @override
  String get homeTrashEmpty => '垃圾桶是空的。';

  @override
  String get homeBack => '返回文件';

  @override
  String get homeQuickPage => '快速新頁';

  @override
  String quickPageTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String quickPageTitleNumbered(String title, int number) {
    return '$title ($number)';
  }

  @override
  String homeSubjectEmpty(String name) {
    return '現在新增的內容會放進「$name」。';
  }

  @override
  String get homeSubjects => '科目';

  @override
  String get homeAllDocuments => '全部';

  @override
  String get subjectAdd => '加入科目';

  @override
  String get subjectNewTitle => '新增科目';

  @override
  String get subjectEditTitle => '編輯科目';

  @override
  String get subjectNameLabel => '名稱';

  @override
  String get subjectNameHint => '數學、歷史、化學…';

  @override
  String get subjectColorLabel => '顏色';

  @override
  String get subjectIconLabel => '圖示';

  @override
  String get subjectCreate => '加入';

  @override
  String get subjectSave => '儲存';

  @override
  String get subjectRename => '重新命名…';

  @override
  String get subjectRecolor => '更改顏色…';

  @override
  String get subjectChangeIcon => '更改圖示…';

  @override
  String get subjectDelete => '刪除科目…';

  @override
  String subjectDeleteTitle(String name) {
    return '要刪除「$name」嗎？';
  }

  @override
  String get subjectDeleteBody => '裡面的文件會保留，仍可在「全部」中找到。';

  @override
  String get subjectDeleteAction => '刪除';

  @override
  String get subjectIconBook => '閱讀';

  @override
  String get subjectIconCalculator => '數學';

  @override
  String get subjectIconFlask => '化學';

  @override
  String get subjectIconAtom => '物理';

  @override
  String get subjectIconLeaf => '生物';

  @override
  String get subjectIconGlobe => '地理';

  @override
  String get subjectIconLandmark => '歷史';

  @override
  String get subjectIconLanguages => '語言';

  @override
  String get subjectIconPalette => '美術';

  @override
  String get subjectIconMusic => '音樂';

  @override
  String get subjectIconCode => '資訊';

  @override
  String get subjectIconDumbbell => '體育';

  @override
  String get entryMoveToSubject => '移到科目';

  @override
  String get entryNoSubject => '無科目';

  @override
  String get entryNewSubject => '新增科目…';

  @override
  String get entryOpen => '打開';

  @override
  String get entryRename => '重新命名…';

  @override
  String get entryDuplicate => '建立副本';

  @override
  String get entryFavorite => '加入我的最愛';

  @override
  String get entryUnfavorite => '從我的最愛移除';

  @override
  String get entryTrash => '移到垃圾桶';

  @override
  String get entryRestore => '復原';

  @override
  String get entryDelete => '永久刪除';

  @override
  String get entryActions => '更多動作';

  @override
  String get editedJustNow => '剛剛編輯';

  @override
  String editedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分鐘前編輯',
    );
    return '$_temp0';
  }

  @override
  String editedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小時前編輯',
    );
    return '$_temp0';
  }

  @override
  String get editedYesterday => '昨天編輯';

  @override
  String editedOn(String date) {
    return '$date 編輯';
  }

  @override
  String get untitled => '未命名';

  @override
  String copyOf(String title) {
    return '$title 副本';
  }

  @override
  String get defaultPageName => '第 1 頁';

  @override
  String get defaultLayerName => '圖層 1';

  @override
  String get cmdNew => '新增';

  @override
  String get cmdOpen => '打開…';

  @override
  String get cmdSave => '儲存';

  @override
  String get cmdSaveAs => '另存新檔…';

  @override
  String get cmdClose => '關閉';

  @override
  String get cmdImportDrawio => '匯入 draw.io…';

  @override
  String get cmdImportPdf => '匯入 PDF…';

  @override
  String get cmdVersions => '較早版本';

  @override
  String get versionsEmpty => '在你工作時，此文件的較早版本會出現在這裡。';

  @override
  String get versionsFooter => '僅儲存在此裝置上。空間不足時，最早的版本會先被移除。';

  @override
  String versionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 頁',
    );
    return '$_temp0';
  }

  @override
  String get versionRestoreMessage => '返回後，文件現在的樣子仍會留在此列表中。';

  @override
  String get versionRestore => '返回此版本';

  @override
  String get versionOpenCopy => '以副本開啟';

  @override
  String get versionFailed => '無法開啟該版本。文件沒有改變。';

  @override
  String get cmdFind => '尋找…';

  @override
  String get cmdPresent => '簡報';

  @override
  String importedPageName(int number) {
    return '第 $number 頁';
  }

  @override
  String get cmdInsertImage => '圖片…';

  @override
  String get cmdHome => '首頁';

  @override
  String get cmdSettings => '設定…';

  @override
  String cmdAbout(String appName) {
    return '關於 $appName';
  }

  @override
  String get menuFile => '檔案';

  @override
  String get menuEdit => '編輯';

  @override
  String get menuInsert => '插入';

  @override
  String get menuArrange => '排列';

  @override
  String get menuView => '顯示方式';

  @override
  String get menuWindow => '視窗';

  @override
  String get menuHelp => '說明';

  @override
  String get menuOpenRecent => '打開最近項目';

  @override
  String get menuNoRecent => '沒有最近使用的檔案';

  @override
  String get menuExport => '匯出';

  @override
  String get exportEditable => '可在 Formea 中編輯';

  @override
  String get exportEditableDetail => '同時在圖片中保存文件，包括被遮住的內容。';

  @override
  String get exportDrawioDetail => '匯出所有頁面，可在那裡繼續編輯。手寫內容以圖片形式匯出。';

  @override
  String get menuButton => '選單';

  @override
  String tabClose(String title) {
    return '關閉「$title」';
  }

  @override
  String get tabUnsaved => '尚未儲存';

  @override
  String get statusSaving => '正在儲存…';

  @override
  String bannerSaveFailed(String title) {
    return '無法儲存「$title」。你的更動仍在這裡。';
  }

  @override
  String get bannerRetry => '再試一次';

  @override
  String get bannerSaveCopy => '儲存副本…';

  @override
  String get renameTitle => '重新命名';

  @override
  String get renameLabel => '標題';

  @override
  String get renameConfirm => '重新命名';

  @override
  String get dialogCancel => '取消';

  @override
  String get deleteForeverTitle => '要永久刪除嗎？';

  @override
  String deleteForeverBody(String name) {
    return '「$name」將被刪除，且無法復原。';
  }

  @override
  String get deleteForeverAction => '刪除';

  @override
  String get importTitle => '要匯入 draw.io 檔案嗎？';

  @override
  String importBody(String name) {
    return '「$name」是 draw.io 圖表。要匯入成新文件嗎？';
  }

  @override
  String get importAction => '匯入';

  @override
  String get importWarningsTitle => '已匯入，但有些差異';

  @override
  String get importKeptNote => '沒有更動的內容會原樣回到 draw.io，包括這裡不顯示的內容。';

  @override
  String get importWarningsIntro => '有些內容和原圖不同：';

  @override
  String get importWarningsOk => '好';

  @override
  String importSummaryTitle(int imported, int total) {
    return '已匯入 $imported/$total 個檔案';
  }

  @override
  String get importSummaryWhere => '匯入的檔案在你的文件庫中。';

  @override
  String get warnUnknownShape => '沒有對應的形狀，已畫成矩形';

  @override
  String get warnApproximatedShape => '已用最接近的形狀代替';

  @override
  String get warnUnsupportedStyle => '已簡化的樣式設定';

  @override
  String get warnUnsupportedArrow => '已換成最接近的箭頭';

  @override
  String get warnUnresolvedEndpoint => '未連接的連接線端點';

  @override
  String get warnDroppedLink => '不是網址、無法在這裡開啟的連結';

  @override
  String get warnExternalImage => '網路圖片，已保留為佔位圖';

  @override
  String get warnUnreadableImage => '無法讀取的圖片';

  @override
  String get warnMisplacedCell => '已移到第一個圖層的元素';

  @override
  String get warnDroppedContent => '這裡不會顯示的內容';

  @override
  String get warnHiddenContent => '原檔中隱藏的內容：仍然隱藏，但會包含在你傳送的副本中';

  @override
  String get warnUnreadablePage => '無法讀取的頁面，已匯入為空白頁';

  @override
  String openLinkTitle(String site) {
    return '在瀏覽器中打開 $site？';
  }

  @override
  String get openLinkAction => '打開';

  @override
  String get warnMissingIcons => '加入圖示庫之前顯示為方框的圖示';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsAppearance => '外觀';

  @override
  String get themeSystem => '跟隨系統';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get settingsLanguage => '語言';

  @override
  String get languageSystem => '跟隨系統';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get settingsNewDocuments => '新文件的預設類型';

  @override
  String get settingsPen => '只用畫筆繪圖';

  @override
  String get settingsPenHint => '使用畫筆時，手指只用來移動畫布和選取，不會畫線。';

  @override
  String get settingsRest => '書寫時手可放在螢幕上';

  @override
  String get settingsRestHint =>
      '適用於手指或無電池的畫筆。使用畫筆或橡皮擦時只辨識一處觸控，手可以放在螢幕上。要移動頁面，請先選「選取」工具。';

  @override
  String get settingsHold => '畫完停住';

  @override
  String get settingsHoldHint => '在筆畫末端停一下，手繪的線條或圖形就會變得工整。';

  @override
  String get settingsScribble => '塗抹擦除';

  @override
  String get settingsScribbleHint => '用畫筆在寫過的內容上來回塗抹即可擦除。鉛筆和螢光筆不會擦除。';

  @override
  String get backupSection => '備份';

  @override
  String get backupAll => '備份全部文件…';

  @override
  String get backupRestore => '還原備份…';

  @override
  String get backupHint =>
      '把所有文件儲存成一個檔案，放在你喜歡的任何地方。免費，無需帳號。還原只會新增文件：這裡已有的內容不會被取代或刪除。不包含較早版本。';

  @override
  String get backupBusy => '處理中…';

  @override
  String get backupDone => '備份已儲存';

  @override
  String backupCount(int count) {
    return '備份中的文件：$count';
  }

  @override
  String backupLeftOut(int count) {
    return '無法讀取而未包含的文件：$count';
  }

  @override
  String get restoreDone => '備份已還原';

  @override
  String restoreAdded(int count) {
    return '已新增的文件：$count';
  }

  @override
  String restoreAlready(int count) {
    return '已有且相同的文件：$count';
  }

  @override
  String restoreLeftOut(int count) {
    return '無法新增的文件：$count';
  }

  @override
  String restoreNotABackup(String name) {
    return '「$name」中沒有 Formea 文件。';
  }

  @override
  String get backupFailed => '操作未成功。請檢查可用空間後再試一次。';

  @override
  String get settingsDone => '完成';

  @override
  String get aboutBody => '在無邊畫布上畫白板和圖表。不需要帳號，文件會留在這部裝置上。';

  @override
  String noticeSaveFailed(String title) {
    return '無法儲存「$title」。';
  }

  @override
  String noticeNotABoardFile(String name) {
    return '這個 App 無法打開「$name」。';
  }

  @override
  String noticeCorruptFile(String name) {
    return '「$name」已損毀，無法打開。';
  }

  @override
  String noticeNeedsNewerApp(String name) {
    return '「$name」是用較新的版本製作的。請更新 App 後再打開。';
  }

  @override
  String noticeUnreadableFile(String name) {
    return '無法讀取「$name」。它可能已被移動或刪除。';
  }

  @override
  String noticeNotDrawio(String name) {
    return '「$name」不是 draw.io 圖表。';
  }

  @override
  String noticePictureOnly(String name) {
    return '「$name」只是一張圖片：儲存時沒有包含文件。';
  }

  @override
  String noticeMalformedDrawio(String name) {
    return '「$name」已損毀，無法匯入。';
  }

  @override
  String noticeDrawioTooLarge(String name) {
    return '「$name」太大，無法匯入。';
  }

  @override
  String noticePdfUnreadable(String name) {
    return '無法打開 PDF「$name」。';
  }

  @override
  String noticePdfPassword(String name) {
    return 'PDF「$name」設有密碼。請移除密碼後再匯入一次。';
  }

  @override
  String noticePdfTooLarge(String name) {
    return 'PDF「$name」太大，無法匯入。';
  }

  @override
  String get noticeExported => '已匯出。';

  @override
  String get noticeExportFailed => '匯出失敗。';

  @override
  String get noticeUndoPartial => '部分更動無法還原。';

  @override
  String get noticeRedoPartial => '部分更動無法重做。';

  @override
  String get noticeRestHand => '書寫時可以把手放在螢幕上。';

  @override
  String get noticeRestHandAction => '開啟';

  @override
  String get presentKeepTitle => '要保留您寫的內容嗎？';

  @override
  String get presentKeepVersions => '如果捨棄，仍會保留在「較早版本」中。';

  @override
  String get presentKeepUndo => '如果捨棄，可用「還原」取回。';

  @override
  String get presentKeep => '保留';

  @override
  String get presentDiscard => '捨棄我寫的內容';

  @override
  String outsideUnsupported(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個項目無法加入。',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnreadableImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張圖片無法讀取。',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnconvertedImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張圖片的格式無法在這部裝置上轉換。',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideImageTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張圖片太大。',
    );
    return '$_temp0';
  }

  @override
  String get outsidePasteTooLarge => '一次加入的內容太多，部分內容未加入。';

  @override
  String outsideTooManyPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '一次加入太多圖片，有 $count 張未加入。',
    );
    return '$_temp0';
  }

  @override
  String get outsideTextTruncated => '文字太長，已截短。';

  @override
  String get outsideNewerClipboard => '這是從較新版本複製的內容，無法貼到這裡。';

  @override
  String outsideFailed(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '因 App 發生問題，$count 個項目無法加入。',
    );
    return '$_temp0 $detail';
  }

  @override
  String get tplClassDiagram => '類別圖';

  @override
  String get tplSequence => '循序圖';

  @override
  String get tplFlowchart => '流程圖';

  @override
  String get tplClientServer => '用戶端與伺服器';

  @override
  String get tplErModel => '資料模型';

  @override
  String get tplNetwork => '網路';

  @override
  String get tplCircuit => '電路';

  @override
  String get tplBrainstorm => '腦力激盪';

  @override
  String get tplKanban => '任務看板';

  @override
  String get tplRetrospective => '回顧';

  @override
  String get tplClassEntity => '實體';

  @override
  String get tplClassEntityBody => '+ id: Id\n+ 建立時間: Date';

  @override
  String get tplClassUser => '使用者';

  @override
  String get tplClassUserBody => '+ 姓名: Text\n+ 電子郵件: Text\n---\n+ 下單()';

  @override
  String get tplClassOrder => '訂單';

  @override
  String get tplClassOrderBody => '+ 總額: Number\n+ 狀態: Text\n---\n+ 付款()';

  @override
  String get tplClassPlaces => '下單';

  @override
  String get tplSeqUser => '使用者';

  @override
  String get tplSeqApp => 'App';

  @override
  String get tplSeqServer => '伺服器';

  @override
  String get tplSeqRequest => '打開清單';

  @override
  String get tplSeqQuery => '取得項目';

  @override
  String get tplSeqResult => '項目';

  @override
  String get tplSeqResponse => '顯示清單';

  @override
  String get tplFlowStart => '開始';

  @override
  String get tplFlowStep => '執行工作';

  @override
  String get tplFlowCheck => '正確嗎？';

  @override
  String get tplFlowFix => '修正';

  @override
  String get tplFlowEnd => '完成';

  @override
  String get tplYes => '是';

  @override
  String get tplNo => '否';

  @override
  String get tplCsClient => '用戶端';

  @override
  String get tplCsBalancer => '負載平衡器';

  @override
  String get tplCsServer => '伺服器';

  @override
  String get tplCsCache => '快取';

  @override
  String get tplCsDatabase => '資料庫';

  @override
  String get tplErCustomer => '客戶';

  @override
  String get tplErCustomerBody => 'PK id\n姓名\n電子郵件';

  @override
  String get tplErOrder => '訂單';

  @override
  String get tplErOrderBody => 'PK id\nFK 客戶_id\n總額';

  @override
  String get tplErPlaces => '下單';

  @override
  String get tplNetInternet => '網際網路';

  @override
  String get tplNetFirewall => '防火牆';

  @override
  String get tplNetRouter => '路由器';

  @override
  String get tplNetSwitch => '交換器';

  @override
  String get tplNetServer => '伺服器';

  @override
  String get tplNetLaptop => '筆電';

  @override
  String get tplBrainTopic => '中心主題';

  @override
  String tplBrainIdea(int n) {
    return '點子 $n';
  }

  @override
  String get tplKanbanTodo => '待辦';

  @override
  String get tplKanbanDoing => '進行中';

  @override
  String get tplKanbanDone => '已完成';

  @override
  String tplKanbanTask(int n) {
    return '任務 $n';
  }

  @override
  String get tplRetroWell => '做得好的';

  @override
  String get tplRetroImprove => '待改進';

  @override
  String get tplRetroActions => '行動項目';

  @override
  String get tplRetroNote => '加入便利貼';

  @override
  String get libManagerTitle => '形狀庫';

  @override
  String libManagerShapes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 個形狀',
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
      other: '$countString 個圖示',
    );
    return '$_temp0';
  }

  @override
  String libManagerRelease(String release) {
    return '版本 $release';
  }

  @override
  String get libManagerAddHeading => '從官方下載加入圖示庫';

  @override
  String get libManagerAddIntro => '這些圖示集是由這部裝置用擁有者發布的 zip 檔建立的。';

  @override
  String get libManagerAdd => '加入…';

  @override
  String get libManagerUpdate => '更新…';

  @override
  String get libManagerRemove => '移除';

  @override
  String libManagerRemoveTitle(String name) {
    return '要移除「$name」嗎？';
  }

  @override
  String get libManagerRemoveBody => '裡面的圖示會從形狀面板移除，用到它們的文件會顯示佔位圖，直到你再次加入。';

  @override
  String libManagerRemoveFailed(String name) {
    return '無法移除「$name」。';
  }

  @override
  String packImportTitle(String name) {
    return '加入 $name';
  }

  @override
  String packUpdateTitle(String name) {
    return '更新 $name';
  }

  @override
  String get packImportStepDownload => '從擁有者的網站下載圖示套件。';

  @override
  String get packImportOpenPage => '打開下載頁面';

  @override
  String get packImportCopyAddress => '複製網址';

  @override
  String get packImportCopied => '已複製網址';

  @override
  String get packImportOpenFailed => '無法打開瀏覽器。請複製網址後自行打開。';

  @override
  String get packImportStepChoose => '選擇你下載的 zip 檔。如果圖示分成好幾個 zip 檔，請一次全部選取。';

  @override
  String get packImportChoose => '選擇 zip 檔…';

  @override
  String get packImportBuilding => '正在建立圖示庫…';

  @override
  String packImportAdded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $countString 個圖示加入形狀面板。',
    );
    return '$_temp0';
  }

  @override
  String packImportNotThisDownload(String name) {
    return '這些檔案不是 $name 的圖示下載檔。請選擇從擁有者頁面下載的 zip 檔。';
  }

  @override
  String packImportUnreadable(String file) {
    return '「$file」不是可讀取的 zip 檔。';
  }

  @override
  String get packImportFailed => '無法建立或儲存圖示庫。';

  @override
  String get packImportLocal => '圖示庫是在這部裝置上建立的，不會上傳任何內容。';

  @override
  String get packImportDone => '完成';

  @override
  String get packImportLocalWeb => '圖示庫是在這個瀏覽器裡建立並保留的，不會上傳任何內容。';

  @override
  String get homeTitle => '文件';

  @override
  String get homeMore => '更多';

  @override
  String get homeNewTooltip => '新增文件';

  @override
  String get homeAllTemplates => '所有範本';

  @override
  String get menuOpenDocuments => '已打開的文件';

  @override
  String get menuLibraries => '形狀庫…';

  @override
  String get docActions => '文件動作';

  @override
  String get dialogOk => '好';

  @override
  String get aboutLicenses => '授權資訊';

  @override
  String get licensesTitle => '授權資訊';

  @override
  String get settingsPenSection => '畫筆';

  @override
  String plusTitle(String plan) {
    return '$plan';
  }

  @override
  String get plusHeadline => '所有功能，沒有限制';

  @override
  String plusReasonPapers(String plan) {
    return '這款紙張包含在 $plan 中';
  }

  @override
  String plusReasonCovers(String plan) {
    return '這款封面包含在 $plan 中';
  }

  @override
  String plusReasonTemplates(String plan) {
    return '現成範本包含在 $plan 中';
  }

  @override
  String plusReasonLibraries(String plan) {
    return '匯入形狀庫包含在 $plan 中';
  }

  @override
  String plusReasonShapes(String plan) {
    return '自訂形狀包含在 $plan 中';
  }

  @override
  String get plusBenefitPapers => '所有紙張和封面';

  @override
  String get plusBenefitPapersDetail => '康乃爾、計畫本、樂譜、工程紙等';

  @override
  String get plusBenefitTemplates => '現成範本';

  @override
  String get plusBenefitTemplatesDetail => '類別圖、流程圖、網路圖、看板等';

  @override
  String get plusBenefitLibraries => '匯入形狀庫';

  @override
  String get plusBenefitLibrariesDetail => '使用別人製作的形狀庫，或製作自己的形狀';

  @override
  String get plusOfferYearly => '每年';

  @override
  String get plusOfferMonthly => '每月';

  @override
  String get plusOfferLifetime => '永久';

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
    return '$price，一次付清';
  }

  @override
  String plusTrialBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '免費 $days 天',
    );
    return '$_temp0';
  }

  @override
  String get plusBuy => '繼續';

  @override
  String get plusRestore => '回復購買項目';

  @override
  String get plusTerms => '訂閱會自動續訂，直到你取消。';

  @override
  String get plusPreviewNote => '預覽：不會收取任何費用。';

  @override
  String get plusDodoNote => '付款由我們的經銷商暨登記商家 Dodo Payments 處理。';

  @override
  String get plusManageEmailed => '我們已寄出電子郵件，內含管理訂閱的連結。';

  @override
  String get plusManageFromReceipt =>
      '請開啟 Dodo Payments 收據郵件中的連結來管理訂閱，或聯絡支援團隊。';

  @override
  String get plusUnavailable => '目前無法連上商店。請稍後再試。';

  @override
  String get plusOpenCheckout => '開啟付款頁面';

  @override
  String get plusRetry => '再試一次';

  @override
  String get plusFailed => '無法完成購買。';

  @override
  String get plusNothingToRestore => '這個帳號沒有先前的購買項目。';

  @override
  String plusActiveTitle(String plan) {
    return '$plan 已啟用';
  }

  @override
  String get plusActiveBody => '謝謝你。這部裝置上的所有功能都已解鎖。';

  @override
  String get plusDone => '完成';

  @override
  String get settingsPlanFree => '免費方案';

  @override
  String settingsPlanSee(String plan) {
    return '查看 $plan';
  }

  @override
  String get audioTitle => '錄音';

  @override
  String get audioRecord => '錄音';

  @override
  String get audioStop => '停止錄音';

  @override
  String get audioHint => '聲音會和這一頁一起儲存。';

  @override
  String get audioEmpty => '這一頁還沒有錄音。';

  @override
  String get audioPlay => '播放';

  @override
  String get audioPause => '暫停';

  @override
  String get audioDelete => '刪除錄音';

  @override
  String get audioPosition => '錄音播放位置';

  @override
  String get audioDenied => '要錄音，請在系統設定中允許使用麥克風。';

  @override
  String get audioUnavailable => '這部裝置無法錄音。';

  @override
  String get audioSaved => '錄音已儲存到這一頁';

  @override
  String get pageTextTitle => '這一頁的文字';

  @override
  String get pageTextReading => '正在讀取頁面…';

  @override
  String get pageTextEmpty => '這一頁找不到文字。';

  @override
  String get pageTextFailed => '無法讀取這一頁。';

  @override
  String get pageTextRetry => '再試一次';

  @override
  String get pageTextHint => '在這部裝置上辨識。使用前請先核對。';

  @override
  String get pageTextCopy => '複製文字';

  @override
  String get pageTextCopied => '已複製文字';

  @override
  String get cmdAiCreate => '用 AI 建立…';

  @override
  String get cmdAiOrganize => '用 AI 整理…';

  @override
  String get cmdAiComplete => '用 AI 續寫…';

  @override
  String plusReasonAi(String plan) {
    return '文件中的 AI 包含在 $plan 中';
  }

  @override
  String get aiDoneCreate => '已加入。還原一次即可移除。';

  @override
  String get aiDoneOrganize => '頁面已整理。還原一次即可恢復原狀。';

  @override
  String get aiDoneComplete => '文字已續寫。還原一次即可移除。';

  @override
  String get aiDoneShape => '已加入「我的形狀」。';

  @override
  String get aiShapeTitle => '用 AI 建立形狀';

  @override
  String get aiShapeAction => '建立形狀';

  @override
  String get aiShapePromptLabel => '描述形狀';

  @override
  String get aiShapePromptHint => '離心泵、球閥、機架式伺服器、簡單的閃電標誌…';

  @override
  String get aiShapeNameLabel => '名稱';

  @override
  String get aiShapeAdd => '加入「我的形狀」';

  @override
  String get aiShapeAddInsert => '加入並插入';

  @override
  String get aiShapeAgain => '換一個';

  @override
  String get aiShapePreviewNote => '它會沿用文件的配色，也能像其他形狀一樣連接。';

  @override
  String shapesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 個形狀加入「我的形狀」。',
    );
    return '$_temp0';
  }

  @override
  String get shapesPartsLeftOut => '檔案中的文字和圖片未包含在內。';

  @override
  String shapeUploadNoDrawing(String name) {
    return '「$name」中沒有可用的圖形：只有線條和填滿區域才能成為形狀。';
  }

  @override
  String shapeUploadTooLarge(String name) {
    return '「$name」太複雜，無法當作形狀。';
  }

  @override
  String shapeUploadUnreadable(String name) {
    return '「$name」不是 SVG 圖形。';
  }

  @override
  String get shapeUploadFailed => '無法儲存「我的形狀」。';

  @override
  String get myShapesTitle => '我的形狀';

  @override
  String get myShapesRename => '重新命名';

  @override
  String get myShapesRemove => '移除';

  @override
  String myShapesRemoveTitle(String name) {
    return '要移除「$name」嗎？';
  }

  @override
  String get myShapesRemoveBody => '它會從「我的形狀」中移除，已使用它的文件會保留。';

  @override
  String get myShapesNone => '還沒有形狀。';

  @override
  String aiRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '本月還可使用 $count 次 AI。',
      zero: '本月的 AI 次數已用完。',
    );
    return '$_temp0';
  }

  @override
  String get aiSignedOut => '請重新登入以使用 AI。';

  @override
  String aiNeedsPlus(String plan) {
    return '使用 AI 需要 $plan。';
  }

  @override
  String get aiLimitReached => '本月的 AI 次數已全部用完，下個月會重新計算。';

  @override
  String get aiDeclined => 'AI 拒絕了這個要求。請換個說法再試。';

  @override
  String get aiIncomplete => '傳回的內容不完整。請縮小要求範圍再試。';

  @override
  String get aiTooLarge => '要傳送的文字太多。請縮短後再試。';

  @override
  String get aiSlowDown => '一分鐘內的要求太多。請稍候再試。';

  @override
  String get aiBusy => 'AI 目前很忙。請過幾分鐘再試。';

  @override
  String get aiUnavailable => 'AI 目前無法使用。請稍後再試。';

  @override
  String get aiNetwork => '無法連上伺服器。請檢查網路後再試。';

  @override
  String get aiBadAnswer => 'AI 的回答無法使用。請再試一次。';

  @override
  String aiPlanPending(String plan) {
    return '你購買的 $plan 正在同步到你的帳號。請一分鐘後再試。';
  }

  @override
  String get aiNothingToOrganize => '這一頁沒有可整理的文字筆記。';

  @override
  String get aiNothingToComplete => '請選取一段要續寫的文字。';

  @override
  String get aiCreateTitle => '用 AI 建立';

  @override
  String get aiCreateAction => '建立';

  @override
  String get aiOrganizeTitle => '用 AI 整理';

  @override
  String get aiOrganizeAction => '整理';

  @override
  String get aiCompleteTitle => '用 AI 續寫';

  @override
  String get aiCompleteAction => '繼續寫';

  @override
  String get aiCreatePromptLabel => '描述要畫的內容';

  @override
  String get aiCreatePromptHint => '一顆愛心、一間有樹的房子，或有登入和資料庫的網頁應用程式';

  @override
  String get aiPreparing => '正在讀取頁面…';

  @override
  String aiOrganizeSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '將整理這一頁的 $count 則筆記，並加上小節標題。不會刪除任何內容。',
    );
    return '$_temp0';
  }

  @override
  String get aiCompleteSummary => '會接著所選文字的內容繼續寫。';

  @override
  String get aiWorking => 'AI 正在處理…';

  @override
  String aiPrivacyNote(String app) {
    return '你傳送的內容會送到 $app 的 AI 服務來產生回答。請核對它寫的內容。';
  }

  @override
  String get aiTryAgain => '再試一次';

  @override
  String get accountProblemNetwork => '無法連上伺服器。請檢查網路後再試。';

  @override
  String get accountProblemCredentials => '電子郵件或密碼不正確。';

  @override
  String get accountProblemEmailTaken => '這個電子郵件已有帳號。請直接登入。';

  @override
  String get accountProblemEmail => '這個電子郵件地址似乎不正確。';

  @override
  String accountPasswordHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '至少 $count 個字元。',
    );
    return '$_temp0';
  }

  @override
  String get accountProblemSlowDown => '嘗試次數過多。請稍候再試。';

  @override
  String get accountProblemSignedOut => '登入已過期。請重新登入。';

  @override
  String get accountProblemUnavailable => '伺服器暫時無法處理。請稍後再試。';

  @override
  String get accountSignedInNotice => '你已登入。';

  @override
  String get accountName => '姓名';

  @override
  String get accountEmail => '電子郵件';

  @override
  String get accountPassword => '密碼';

  @override
  String get accountShowPassword => '顯示密碼';

  @override
  String get accountHidePassword => '隱藏密碼';

  @override
  String accountIntro(String plan) {
    return '有了帳號就能使用 $plan 的 AI。你的文件會留在這部裝置上。';
  }

  @override
  String get accountSignInTab => '登入';

  @override
  String get accountCreateTab => '建立帳號';

  @override
  String get accountSignInTitle => '登入';

  @override
  String get accountCreateTitle => '建立帳號';

  @override
  String get accountSignInAction => '登入';

  @override
  String get accountCreateAction => '建立帳號';

  @override
  String get accountDeletedNotice => '你的帳號已刪除。';

  @override
  String get accountDeleteTitle => '刪除帳號';

  @override
  String accountDeleteBody(String email) {
    return '帳號 $email、你在雲端的專案和其中的檔案，以及你在他人共享專案中的成員身分，都會被永久刪除。這部裝置上的文件不受影響。';
  }

  @override
  String accountDeleteStore(String plan) {
    return '刪除帳號不會取消在 App Store 或 Google Play 購買的 $plan 訂閱。請在商店的訂閱設定中取消：';
  }

  @override
  String get accountStoreApple => 'App Store 訂閱項目';

  @override
  String get accountStoreGoogle => 'Google Play 訂閱項目';

  @override
  String get accountDeleteAction => '刪除我的帳號';

  @override
  String get settingsAccountSection => '帳號';

  @override
  String settingsAccountFooter(String plan) {
    return '使用 $plan 的 AI 需要帳號。你的文件會留在這部裝置上。';
  }

  @override
  String get settingsAccountSignIn => '登入或建立帳號';

  @override
  String get settingsAccountSignOut => '登出';

  @override
  String get settingsAccountDelete => '刪除帳號…';

  @override
  String get plusBenefitAi => '幫你畫圖和整理的 AI';

  @override
  String get plusBenefitAiDetail => '依描述畫圖和圖表、把筆記分成小節、續寫文字';

  @override
  String get cloudSection => '雲端副本';

  @override
  String get cloudStatusSynced => '已是最新';

  @override
  String get cloudStatusSyncing => '正在同步…';

  @override
  String get cloudStatusOffline => '離線';

  @override
  String cloudStatusNeedsPlus(String plan) {
    return '需要 $plan';
  }

  @override
  String cloudStatusTooltip(String state) {
    return '雲端副本：$state';
  }

  @override
  String get cloudFooterOn =>
      '你的文件會複製到雲端，並出現在登入這個帳號的其他裝置上。它們也會留在這部裝置上，離線時仍可繼續使用。';

  @override
  String get cloudFooterOffline => '更動會保留在這部裝置上，恢復連線後再傳到雲端。';

  @override
  String cloudFooterNeedsPlus(String plan) {
    return '有了 $plan，你的文件會複製到雲端，並出現在你的其他裝置上。別人和你共享的專案不需要 $plan 也會保持同步。';
  }

  @override
  String get cloudJoin => '加入共享專案…';

  @override
  String cloudNoticeRefused(String title) {
    return '「$title」有一項更動無法儲存到雲端，已還原。';
  }

  @override
  String cloudNoticeRemoved(String title) {
    return '「$title」已不再和你共享。它仍留在這部裝置上。';
  }

  @override
  String cloudNoticeOwnerNeedsPlus(String title, String plan) {
    return '「$title」的更動會等到擁有者重新取得 $plan 後再同步。';
  }

  @override
  String get shareMenu => '分享連結…';

  @override
  String get sendPdf => '以 PDF 傳送…';

  @override
  String get savePdf => '儲存為 PDF…';

  @override
  String get sendCopy => '傳送副本…';

  @override
  String get sendCopyDetail => '將整份文件存成 .formea 檔案，可在 Formea 中編輯，不需要帳號。';

  @override
  String get shareIntro => '傳送一個連結，一起編輯同一份文件。所有人都看得到更動。';

  @override
  String get shareSendLink => '分享連結';

  @override
  String get shareHaveAccount => '我已有帳號';

  @override
  String get shareMe => '你';

  @override
  String shareProblemPlanPending(String plan) {
    return '我們正在向商店確認你的 $plan。請一分鐘後再試，不會重複收費。';
  }

  @override
  String get joinInvitedIntro => '你受邀加入一份共享文件。加入後就能打開它，並即時看到更動。';

  @override
  String get shareUnnamed => '某人';

  @override
  String get shareTitle => '分享';

  @override
  String shareNeedsPlus(String plan) {
    return '分享你的文件需要 $plan。加入別人和你共享的專案是免費的。';
  }

  @override
  String get shareRoleEdit => '可編輯';

  @override
  String get shareRoleView => '可檢視';

  @override
  String get shareRoleOwner => '擁有者';

  @override
  String get shareCopyLink => '複製連結';

  @override
  String get shareLinkCopied => '已複製連結。';

  @override
  String get shareLinkFooter => '任何拿到連結的人都能免費加入。連結有效期為 7 天，最多 10 人。';

  @override
  String get shareRevoke => '停用連結';

  @override
  String get shareRevoked => '連結已停用。已加入的人不受影響。';

  @override
  String get sharePeopleSection => '成員';

  @override
  String shareYou(String name) {
    return '$name（你）';
  }

  @override
  String shareRemoveTitle(String name) {
    return '要移除 $name 嗎？';
  }

  @override
  String get shareRemoveBody => '對方會保留自己裝置上的副本，但不會再看到更動。';

  @override
  String get shareRemoveAction => '移除';

  @override
  String get shareViewOnly => '你可以檢視這個專案。擁有者可以允許你編輯。';

  @override
  String get shareLeave => '離開專案';

  @override
  String get shareLeaveTitle => '要離開這個專案嗎？';

  @override
  String get shareLeaveBody => '文件會留在這部裝置上，但不會再包含別人之後的更動。';

  @override
  String get shareDelete => '刪除雲端副本';

  @override
  String get shareDeleteTitle => '要刪除雲端副本嗎？';

  @override
  String get shareDeleteBody =>
      '專案和其中的檔案會從雲端移除，所有成員都無法再從雲端存取。文件會留在這部裝置和他們的裝置上。';

  @override
  String get shareDeleteAction => '刪除';

  @override
  String get shareProblemNetwork => '無法連上雲端。請連上網路後再試。';

  @override
  String shareProblemOwnerNeedsPlus(String plan) {
    return '擁有者需要有 $plan，其他人才能加入。';
  }

  @override
  String get shareProblemNotOwner => '只有專案擁有者才能執行這個動作。';

  @override
  String get shareProblemBadLink => '這不是邀請連結。';

  @override
  String get shareProblemExpired => '這個連結已過期或已停用。';

  @override
  String get shareProblemFull => '這個專案已達上限。';

  @override
  String get joinTitle => '加入專案';

  @override
  String get joinIntro => '貼上別人傳給你的邀請連結。';

  @override
  String get joinField => '邀請連結';

  @override
  String get joinAction => '加入';

  @override
  String get joinDone => '你已加入。文件稍後會出現在你的文件庫中。';

  @override
  String get plusBenefitCloud => '所有裝置都有雲端副本';

  @override
  String get plusBenefitCloudDetail => '文件連同其中的 PDF、圖片和錄音，處處同步';

  @override
  String get plusBenefitShare => '用連結分享';

  @override
  String get plusBenefitShareDetail => '邀請別人檢視或編輯，對方免費加入';

  @override
  String get aiBarLabel => 'AI';

  @override
  String get aiBarTooltip => '詢問 AI';

  @override
  String plusGet(String plan) {
    return '取得 $plan';
  }

  @override
  String get settingsHelpSection => '說明';

  @override
  String get feedbackMenu => '傳送意見';

  @override
  String get feedbackTitle => '傳送意見';

  @override
  String get feedbackKindLabel => '意見類型';

  @override
  String get feedbackKindBug => '問題';

  @override
  String get feedbackKindIdea => '想法';

  @override
  String get feedbackKindOther => '其他';

  @override
  String get feedbackTextLabel => '你的留言';

  @override
  String get feedbackPlaceholderBug => '發生了什麼事？你原本預期的是什麼？';

  @override
  String get feedbackPlaceholderIdea => '你希望能做什麼？';

  @override
  String get feedbackPlaceholderOther => '什麼都可以告訴我們。';

  @override
  String get feedbackSentAlong => '會和留言一起傳送：App 版本、平台和語言。不包含你的其他資訊。';

  @override
  String get feedbackSentAlongSignedIn =>
      '會和留言一起傳送：App 版本、平台、語言和你的帳號，讓我們知道是你傳的。';

  @override
  String get feedbackSend => '傳送';

  @override
  String get feedbackRetry => '重試';

  @override
  String get feedbackThanks => '謝謝！每則留言我們都會看。';

  @override
  String get feedbackErrorSlowDown => '你在短時間內傳送了多則留言。請稍後再試。';

  @override
  String get feedbackErrorNetwork => '無法連上伺服器。請檢查網路後重試。';

  @override
  String get feedbackErrorUnavailable => '暫時無法傳送留言。請稍後重試。';

  @override
  String get feedbackErrorText => '留言是空的或太長。';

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
    return '省 $percent%';
  }

  @override
  String plusPerMonthEquivalent(String price) {
    return '相當於每月 $price';
  }

  @override
  String plusStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '開始 $days 天免費試用',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenYearly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '免費使用 $days 天，之後每年 $price。可隨時取消。',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenMonthly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '免費使用 $days 天，之後每月 $price。可隨時取消。',
    );
    return '$_temp0';
  }

  @override
  String get plusLifetimeNote => '一次付費，永久使用。';

  @override
  String get plusTermsOfUse => '使用條款';

  @override
  String get plusPrivacyPolicy => '隱私權政策';

  @override
  String plusReasonCloud(String plan) {
    return '雲端備份包含在 $plan 中';
  }

  @override
  String get welcomeSkip => '略過';

  @override
  String get welcomeNext => '下一步';

  @override
  String get welcomeStart => '開始';

  @override
  String welcomePageOf(int page, int count) {
    return '第 $page 頁，共 $count 頁';
  }

  @override
  String get welcomeToolsTitle => '筆記、白板和圖表，一次搞定';

  @override
  String get welcomeToolsBody => '手寫筆記本、自由揮灑的白板和工程圖，都在同一個 App 裡。';

  @override
  String get welcomeYoursTitle => '你的文件屬於你';

  @override
  String get welcomeYoursUnlimited => '在這部裝置上免費使用，數量不限';

  @override
  String get welcomeYoursExport => '包含 PDF 和所有匯出格式';

  @override
  String get welcomeYoursNoAccount => '不需要帳號';

  @override
  String welcomePlusTitleTrial(String plan) {
    return '免費試用 $plan';
  }

  @override
  String welcomePlusTitle(String plan) {
    return '$plan 還有更多功能';
  }

  @override
  String get welcomePlusTemplates => '範本、紙張和封面';

  @override
  String get welcomePlusNote => '可自由選擇。其他功能一直免費。';

  @override
  String get welcomeSeePlan => '查看方案';

  @override
  String get welcomeContinueFree => '繼續免費使用';

  @override
  String backupNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你有 $count 份文件只存在這部裝置上',
    );
    return '$_temp0';
  }

  @override
  String get backupNudgeBody => '不需帳號，即可免費將所有文件備份成一個檔案。';

  @override
  String backupNudgeCloud(String plan) {
    return '使用 $plan 儲存到雲端';
  }

  @override
  String get backupNudgeDismiss => '不再顯示';

  @override
  String get cmdExportVideo => '影片…';

  @override
  String get videoTitle => '匯出影片';

  @override
  String get videoFormat => '格式';

  @override
  String get videoFormatVertical => '直式';

  @override
  String get videoFormatHorizontal => '橫式';

  @override
  String get videoFormatSquare => '方形';

  @override
  String get videoLength => '長度';

  @override
  String videoSeconds(int count) {
    return '$count 秒';
  }

  @override
  String videoMinutes(int count) {
    return '$count 分鐘';
  }

  @override
  String get videoHand => '手';

  @override
  String get videoHandHand => '手';

  @override
  String get videoHandPen => '只有筆';

  @override
  String get videoHandNone => '無';

  @override
  String videoWatermark(String app) {
    return '使用 $app 製作';
  }

  @override
  String videoFreeNote(int seconds, String mark, String plan) {
    return '免費影片：最長 $seconds 秒、720p、白板背景，附有小字「$mark」。所有選項都能在預覽中試用；$plan 可製作 1080p 且沒有標記的影片。';
  }

  @override
  String get videoEmpty => '這一頁是空的，還沒有可畫的內容。';

  @override
  String get videoMake => '製作影片';

  @override
  String videoWorking(int percent) {
    return '正在製作影片… $percent%';
  }

  @override
  String get videoDone => '影片已完成。';

  @override
  String get videoShare => '分享';

  @override
  String get videoSave => '儲存…';

  @override
  String get videoSaveToPhotos => '儲存到照片';

  @override
  String get videoSavedToPhotos => '已儲存到照片。';

  @override
  String get videoPhotosFailed => '無法將影片儲存到照片。請在「設定」中檢查 App 是否可以加入照片。';

  @override
  String get videoFailed => '無法在這部裝置上製作影片。';

  @override
  String get videoRetry => '再試一次';

  @override
  String get videoBoard => '畫板';

  @override
  String get videoBoardWhite => '白板';

  @override
  String get videoBoardChalk => '黑板';

  @override
  String get videoBoardGlass => '玻璃';

  @override
  String get videoBoardGreen => '綠幕';

  @override
  String get videoBoardGreenHint => '純綠色背景，方便你在影片剪輯軟體中把繪圖疊到其他畫面上。';

  @override
  String get videoTool => '工具';

  @override
  String get videoToolPen => '鋼筆';

  @override
  String get videoToolMarker => '麥克筆';

  @override
  String get videoToolChalk => '粉筆';

  @override
  String get videoToolPencil => '鉛筆';

  @override
  String get videoSkin => '膚色';

  @override
  String videoSkinTone(int number) {
    return '膚色 $number';
  }

  @override
  String get videoSleeve => '袖子';

  @override
  String videoSleeveColor(int number) {
    return '袖子 $number';
  }

  @override
  String get videoSleeveNone => '無袖';

  @override
  String get videoLeftHanded => '左手';

  @override
  String get videoPages => '頁面';

  @override
  String get videoPagesCurrent => '這一頁';

  @override
  String get videoPagesAll => '所有頁面';

  @override
  String get videoClean => '移除浮水印';

  @override
  String get videoPlanChalk => '你的影片，黑板背景，沒有浮水印';

  @override
  String get videoPlanGlass => '你的影片，玻璃背景，沒有浮水印';

  @override
  String get videoPlanGreen => '你的影片，綠幕背景，沒有浮水印';

  @override
  String get videoPlanHand => '你的影片，用你選的手，沒有浮水印';

  @override
  String get videoPlanPages => '你的影片，包含所有頁面，沒有浮水印';

  @override
  String videoPlanLength(String length) {
    return '你的 $length影片，沒有浮水印';
  }

  @override
  String get videoPlanClean => '你的 1080p 影片，沒有浮水印';

  @override
  String get videoPlanFree => '用免費選項製作';

  @override
  String get videoKeepEditing => '可在 CapCut 或任何剪輯軟體中繼續編輯';

  @override
  String get videoAgain => '更改選項';

  @override
  String plusReasonVideo(String plan) {
    return '所有畫板和手、更長的影片和無浮水印都包含在 $plan 中';
  }

  @override
  String get plusBenefitVideo => '隨心製作影片，沒有浮水印';

  @override
  String get plusBenefitVideoDetail => '黑板、玻璃和綠幕，所有手型，所有頁面，1080p 最長 3 分鐘';

  @override
  String get settingsDeviceAccount => '這部裝置上的帳號';

  @override
  String settingsDeviceAccountDetail(String plan) {
    return '加入電子郵件，就能在其他裝置上使用 $plan';
  }

  @override
  String get settingsDeviceAccountAddEmail => '加入電子郵件';

  @override
  String settingsDeviceAccountFooter(String plan) {
    return '如果你登入已有的帳號，請在那裡點一下「回復購買項目」，把 $plan 一起帶過去。';
  }

  @override
  String get accountDeleteBodyDevice =>
      '這部裝置上的帳號、你在雲端的專案和其中的檔案，以及你在他人共享專案中的成員身分，都會被永久刪除。這部裝置上的文件不受影響。';

  @override
  String get settingsPlusDetailAi => '會畫圖的 AI、所有紙張和範本，還有更多';

  @override
  String get settingsPlusDetail => '所有紙張、封面和範本，還有更多';

  @override
  String plusWelcomeTitle(String plan) {
    return '歡迎使用 $plan';
  }

  @override
  String get plusWelcomeBody => '以下功能現在都為你開放。';

  @override
  String get plusWelcomeStart => '開始';

  @override
  String get plusTryIt => '試試看';

  @override
  String plusOwnedTitle(String plan) {
    return '你的 $plan';
  }

  @override
  String get plusOwnedManage => '管理訂閱';

  @override
  String get plusOwnedOpenPage => '開啟訂閱頁面';

  @override
  String get plusOwnedRenews => '訂閱會自動續訂。你可以隨時更改或取消。';

  @override
  String get plusOwnedLifetime => '終身使用，不需續訂。';

  @override
  String get settingsPlusOwnedDetail => '所有功能已解鎖';

  @override
  String packDownloadUsageBy(String owner) {
    return '$owner 對這些圖示的說明';
  }

  @override
  String packDownloadOwnerPage(String owner) {
    return '打開 $owner 頁面';
  }

  @override
  String get packDownloadAdd => '下載並加入';

  @override
  String get packDownloadUpdate => '下載並更新';

  @override
  String packDownloadFrom(String owner) {
    return 'zip 檔從 $owner 直接下載到這部裝置，圖示庫建立後就會刪除。';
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

    return '正在下載… $doneString/$totalString MB';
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

    return '正在下載第 $file 個 zip 檔，共 $files 個… $doneString/$totalString MB';
  }

  @override
  String packDownloadProgressNoSize(double done) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);

    return '正在下載… $doneString MB';
  }

  @override
  String get packDownloadCancel => '取消';

  @override
  String get packDownloadCancelled => '已停止下載。沒有加入任何內容。';

  @override
  String packDownloadFailed(String owner) {
    return '無法從 $owner 下載，或下載中斷。請檢查網路後再試。';
  }

  @override
  String packDownloadUnexpected(String owner) {
    return '從 $owner 收到的內容不是圖示下載檔，位置可能已經改變。請打開對方頁面下載 zip 檔，然後使用「我已有 zip 檔」。';
  }

  @override
  String get packDownloadHaveZip => '我已有 zip 檔';

  @override
  String get accountContinueApple => '使用 Apple 繼續';

  @override
  String get accountContinueGoogle => '使用 Google 帳戶繼續';

  @override
  String get accountContinueEmail => '使用電子郵件繼續';

  @override
  String get accountSocialEmailTaken => '這個電子郵件已有帳號。請使用電子郵件繼續，並用密碼登入。';

  @override
  String accountSocialFailed(String provider) {
    return '無法使用 $provider 登入。請再試一次。';
  }

  @override
  String plusWebBody(String plan, String app) {
    return '$plan 需在手機、平板或電腦版 $app App 中購買。在這裡登入同一個帳號後，瀏覽器中也能使用。';
  }

  @override
  String get plusWebSignIn => '已經訂閱？登入';

  @override
  String get plusWebCheck => '重新檢查我的方案';

  @override
  String plusWebNotYet(String plan) {
    return '這個帳號還沒有 $plan。';
  }

  @override
  String get plusWebPricing => '方案與價格';

  @override
  String get plusWebDownload => '取得 App';

  @override
  String get accountStaySignedIn => '在這個瀏覽器中保持登入';

  @override
  String get accountStaySignedInHint => '使用共用電腦時請關閉：關閉分頁後會自動登出。';

  @override
  String tabElsewhereTitle(String app) {
    return '$app 已在另一個分頁中打開';
  }

  @override
  String get tabElsewhereBody => '你的文件存在這個瀏覽器裡，同一時間只有一個分頁可以編輯，以免內容被覆寫。';

  @override
  String tabElsewhereUseHere(String app) {
    return '在這裡使用 $app';
  }

  @override
  String get cmdInsertMermaid => '從 Mermaid 產生圖表…';

  @override
  String get mermaidTitle => '從 Mermaid 產生圖表';

  @override
  String get mermaidFieldLabel => 'Mermaid 文字';

  @override
  String get mermaidFieldHint =>
      'flowchart TD\n  A[開始] --> B(檢查)\n  B -->|OK| C[完成]';

  @override
  String get mermaidPaste => '貼上';

  @override
  String get mermaidInsert => '插入圖表';

  @override
  String mermaidElements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個元素',
    );
    return '$_temp0';
  }

  @override
  String mermaidLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 條連接線',
      zero: '沒有連接線',
    );
    return '$_temp0';
  }

  @override
  String mermaidReady(String elements, String links) {
    return '$elements，$links。它們會變成可以移動和編輯的形狀。';
  }

  @override
  String mermaidNotDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '以下 $count 行不會出現在圖中：',
    );
    return '$_temp0';
  }

  @override
  String mermaidNotDrawnLine(int line, String text) {
    return '第 $line 行：$text';
  }

  @override
  String mermaidNotDrawnMore(int count) {
    return '另外 $count 行';
  }

  @override
  String get mermaidNote => '在這部裝置上讀取：不需要帳號、付費方案或網路。支援流程圖、狀態圖、循序圖、類別圖和實體關係圖。';

  @override
  String mermaidTooLong(int max) {
    return '文字太長：上限為 $max 個字元。';
  }

  @override
  String mermaidUnsupportedKind(String kind) {
    return '尚未支援「$kind」圖表。目前支援流程圖、狀態圖、循序圖、類別圖和實體關係圖。';
  }

  @override
  String get mermaidNoHeader =>
      '請先寫明圖表類型：「flowchart TD」、「stateDiagram-v2」、「sequenceDiagram」、「classDiagram」或「erDiagram」。';

  @override
  String mermaidSyntax(int line, String part) {
    return '第 $line 行：無法理解「$part」。';
  }

  @override
  String mermaidUnsupported(int line) {
    return '第 $line 行：尚未支援 Mermaid 的這個部分。';
  }

  @override
  String mermaidGroupLink(int line, String name) {
    return '第 $line 行：不支援連接到整個「$name」。請連接到其中的某個元素。';
  }

  @override
  String mermaidUnclosed(int line, String name) {
    return '第 $line 行：「$name」沒有結束。';
  }

  @override
  String mermaidTooMany(int nodes, int links) {
    return '太大：最多 $nodes 個元素和 $links 條連接線。';
  }

  @override
  String get mermaidNoNodes => '還沒有可畫的內容。';
}
