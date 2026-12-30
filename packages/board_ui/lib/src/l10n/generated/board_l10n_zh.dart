// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'board_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class BoardL10nZh extends BoardL10n {
  BoardL10nZh([String locale = 'zh']) : super(locale);

  @override
  String get toolsLabel => '工具';

  @override
  String get allShapes => '所有形状…';

  @override
  String get searchShapesHint => '搜索形状';

  @override
  String get clearSearch => '清除搜索';

  @override
  String noShapesFound(String query) {
    return '没有与“$query”匹配的形状';
  }

  @override
  String librarySectionShow(String library) {
    return '显示 $library';
  }

  @override
  String librarySectionHide(String library) {
    return '隐藏 $library';
  }

  @override
  String get brushPen => '钢笔';

  @override
  String get brushMarker => '马克笔';

  @override
  String get brushHighlighter => '荧光笔';

  @override
  String get brushPencil => '铅笔';

  @override
  String penSizeLabel(String size) {
    return '粗细 $size';
  }

  @override
  String colorLabel(String hex) {
    return '颜色 $hex';
  }

  @override
  String get noColorLabel => '无';

  @override
  String get mixedValue => '混合';

  @override
  String get fillLabel => '填充';

  @override
  String get fillTintsLabel => '浅色';

  @override
  String get strokeLabel => '线条';

  @override
  String get strokeStyleLabel => '线条样式';

  @override
  String get strokeNoneLabel => '无线条';

  @override
  String get dashSolid => '实线';

  @override
  String get dashDashed => '虚线';

  @override
  String get dashDotted => '点线';

  @override
  String get dashDashDot => '点划线';

  @override
  String get strokeWidthLabel => '宽度';

  @override
  String get strokeColorLabel => '线条颜色';

  @override
  String get textLabel => '文字';

  @override
  String get textColorLabel => '文字颜色';

  @override
  String get fontSizeLabel => '字号';

  @override
  String get textAlignLabel => '对齐方式';

  @override
  String get moreLabel => '更多';

  @override
  String get routeLabel => '路径';

  @override
  String get startMarkerLabel => '起点';

  @override
  String get endMarkerLabel => '终点';

  @override
  String get inkColorLabel => '墨水颜色';

  @override
  String get inkSizeLabel => '粗细';

  @override
  String get opacityLabel => '不透明度';

  @override
  String get shadowLabel => '阴影';

  @override
  String get markerNone => '无';

  @override
  String get markerArrow => '箭头';

  @override
  String get markerArrowOpen => '开放箭头';

  @override
  String get markerTriangle => '三角形';

  @override
  String get markerTriangleOpen => '空心三角形';

  @override
  String get markerDiamond => '菱形';

  @override
  String get markerDiamondOpen => '空心菱形';

  @override
  String get markerCircle => '圆形';

  @override
  String get markerCircleOpen => '空心圆形';

  @override
  String get markerBar => '短横线';

  @override
  String get markerCrowOne => '恰好一个';

  @override
  String get markerCrowMany => '多个';

  @override
  String get markerCrowOneOrMany => '一个或多个';

  @override
  String get markerCrowZeroOrOne => '零个或一个';

  @override
  String get markerCrowZeroOrMany => '零个或多个';

  @override
  String get markerSlash => '默认流';

  @override
  String get inspectorTitle => '检查器';

  @override
  String get tabStyle => '样式';

  @override
  String get tabText => '文字';

  @override
  String get tabArrange => '排列';

  @override
  String get pageSettingsTitle => '页面';

  @override
  String get pageBackgroundLabel => '背景';

  @override
  String get pageBackgroundPaper => '纸张';

  @override
  String get gridStyleLabel => '网格';

  @override
  String get gridDots => '点';

  @override
  String get gridLines => '线';

  @override
  String get gridNone => '无';

  @override
  String get gridSizeLabel => '网格大小';

  @override
  String get showGridLabel => '显示网格';

  @override
  String get snapLabel => '对齐网格';

  @override
  String get fontLabel => '字体';

  @override
  String get textStyleLabel => '样式';

  @override
  String get vAlignLabel => '垂直位置';

  @override
  String get vAlignTop => '顶部';

  @override
  String get vAlignMiddle => '居中';

  @override
  String get vAlignBottom => '底部';

  @override
  String get paddingLabel => '内边距';

  @override
  String get textFitLabel => '适应方式';

  @override
  String get fitNone => '固定';

  @override
  String get fitGrow => '自动扩大';

  @override
  String get fitShrink => '缩小文字';

  @override
  String get fitFill => '短文字填满便签';

  @override
  String get positionLabel => '位置';

  @override
  String get sizeLabel => '大小';

  @override
  String get fieldX => 'X';

  @override
  String get fieldY => 'Y';

  @override
  String get fieldWidth => '宽';

  @override
  String get fieldHeight => '高';

  @override
  String get rotationLabel => '旋转';

  @override
  String get alignLabel => '对齐';

  @override
  String get distributeLabel => '分布';

  @override
  String get orderLabel => '顺序';

  @override
  String get transformLabel => '翻转和旋转';

  @override
  String get groupingLabel => '编组和锁定';

  @override
  String get editSectionLabel => '编辑';

  @override
  String get lockedSelectionHint => '所选内容已锁定。解锁后才能更改样式。';

  @override
  String get zoomMenuLabel => '缩放';

  @override
  String get backToContent => '回到内容';

  @override
  String get profileLabel => '工作模式';

  @override
  String get profileBoard => '白板';

  @override
  String get profileDiagram => '图表';

  @override
  String get profileSketch => '草图';

  @override
  String get profileNotebook => '笔记本';

  @override
  String get librariesToggle => '形状库';

  @override
  String get inspectorToggle => '检查器';

  @override
  String get menuLabel => '菜单';

  @override
  String get closeLabel => '关闭';

  @override
  String get keyDelete => 'Delete';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keySpace => '空格';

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
    return '$label ($shortcut)';
  }

  @override
  String get cmd_edit_undo => '撤销';

  @override
  String get cmd_edit_redo => '重做';

  @override
  String get cmd_edit_cut => '剪切';

  @override
  String get cmd_edit_copy => '复制';

  @override
  String get cmd_edit_paste => '粘贴';

  @override
  String get cmd_edit_duplicate => '创建副本';

  @override
  String get cmd_edit_delete => '删除';

  @override
  String get cmd_edit_selectAll => '全选';

  @override
  String get cmd_edit_deselect => '取消选择';

  @override
  String get cmd_edit_selectParent => '选择编组';

  @override
  String get cmd_edit_editText => '编辑文字';

  @override
  String get cmd_insert_shape => '形状';

  @override
  String get cmd_insert_sticky => '便利贴';

  @override
  String get cmd_insert_text => '文本框';

  @override
  String get cmd_insert_line => '线条';

  @override
  String get cmd_insert_arrow => '箭头';

  @override
  String get cmd_insert_connector => '连接线';

  @override
  String get cmd_insert_image => '图片';

  @override
  String get cmd_arrange_bringForward => '上移一层';

  @override
  String get cmd_arrange_bringToFront => '置于顶层';

  @override
  String get cmd_arrange_sendBackward => '下移一层';

  @override
  String get cmd_arrange_sendToBack => '置于底层';

  @override
  String get cmd_arrange_group => '编组';

  @override
  String get cmd_arrange_ungroup => '取消编组';

  @override
  String get cmd_arrange_lock => '锁定';

  @override
  String get cmd_arrange_unlockAll => '全部解锁';

  @override
  String get cmd_arrange_alignLeft => '左对齐';

  @override
  String get cmd_arrange_alignCenter => '水平居中对齐';

  @override
  String get cmd_arrange_alignRight => '右对齐';

  @override
  String get cmd_arrange_alignTop => '顶部对齐';

  @override
  String get cmd_arrange_alignMiddle => '垂直居中对齐';

  @override
  String get cmd_arrange_alignBottom => '底部对齐';

  @override
  String get cmd_arrange_distributeH => '水平分布';

  @override
  String get cmd_arrange_distributeV => '垂直分布';

  @override
  String get cmd_arrange_flipH => '水平翻转';

  @override
  String get cmd_arrange_flipV => '垂直翻转';

  @override
  String get cmd_arrange_rotateCW => '向右旋转';

  @override
  String get cmd_arrange_rotateCCW => '向左旋转';

  @override
  String get cmd_format_bold => '粗体';

  @override
  String get cmd_format_italic => '斜体';

  @override
  String get cmd_format_underline => '下划线';

  @override
  String get cmd_format_strike => '删除线';

  @override
  String get cmd_format_bigger => '放大文字';

  @override
  String get cmd_format_smaller => '缩小文字';

  @override
  String get cmd_format_alignLeft => '文字左对齐';

  @override
  String get cmd_format_alignCenter => '文字居中';

  @override
  String get cmd_format_alignRight => '文字右对齐';

  @override
  String get cmd_format_copyStyle => '复制样式';

  @override
  String get cmd_format_pasteStyle => '粘贴样式';

  @override
  String get cmd_connector_straight => '直线';

  @override
  String get cmd_connector_elbow => '直角';

  @override
  String get cmd_connector_curve => '曲线';

  @override
  String get cmd_connector_cycleRoute => '更改路径';

  @override
  String get cmd_connector_reverse => '反转方向';

  @override
  String get cmd_connector_clearWaypoints => '移除转折点';

  @override
  String get cmd_view_zoomIn => '放大';

  @override
  String get cmd_view_zoomOut => '缩小';

  @override
  String get cmd_view_actualSize => '实际大小';

  @override
  String get cmd_view_zoomToFit => '缩放以适合窗口';

  @override
  String get cmd_view_zoomToSelection => '缩放到所选内容';

  @override
  String get cmd_view_lockZoom => '锁定缩放';

  @override
  String get cmd_view_toggleGrid => '显示网格';

  @override
  String get cmd_view_toggleSnap => '对齐网格';

  @override
  String get cmd_view_toggleGuides => '对齐参考线';

  @override
  String get cmd_view_toggleConnectorMode => '快速连接';

  @override
  String get cmd_tool_select => '选择';

  @override
  String get cmd_tool_hand => '抓手';

  @override
  String get cmd_tool_connector => '连接线';

  @override
  String get cmd_tool_text => '文字';

  @override
  String get cmd_tool_pen => '画笔';

  @override
  String get cmd_tool_eraser => '橡皮擦';

  @override
  String get cmd_tool_shape => '形状';

  @override
  String get cmd_page_add => '添加页面';

  @override
  String get cmd_page_addFromPdf => '添加 PDF 中的页面…';

  @override
  String get cmd_page_addFromPictures => '将图片添加为页面…';

  @override
  String get cmd_page_delete => '删除页面';

  @override
  String get cmd_page_clear => '清空页面';

  @override
  String get clearPageConfirmTitle => '清空此页的所有内容？';

  @override
  String get clearPageConfirmMessage => '你可以用“撤销”全部恢复。';

  @override
  String get pageClearedNotice => '页面已清空';

  @override
  String elementsDeletedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已删除 $count 个元素',
    );
    return '$_temp0';
  }

  @override
  String get cmd_page_goToLinked => '前往链接的页面';

  @override
  String get cmd_page_next => '下一页';

  @override
  String get cmd_page_previous => '上一页';

  @override
  String get cmd_layer_add => '添加图层';

  @override
  String get cmd_page_setBackground => '页面背景';

  @override
  String get cmd_page_setGrid => '网格样式';

  @override
  String get cmd_page_setGridSize => '网格大小';

  @override
  String get cmd_page_duplicate => '创建页面副本';

  @override
  String get cmd_page_move => '移动页面';

  @override
  String get cmd_page_rename => '重命名页面';

  @override
  String get cmd_page_setTitle => '页面标题';

  @override
  String get pageDeletedNotice => '页面已删除';

  @override
  String get findHint => '在此文档中查找';

  @override
  String get findPrevious => '上一个结果';

  @override
  String get findNext => '下一个结果';

  @override
  String get findClose => '关闭查找';

  @override
  String get findNone => '无结果';

  @override
  String get findSkipsHandwriting => '搜索不包含手写内容。';

  @override
  String get findMayMissHandwriting => '部分手写内容可能未被识别。';

  @override
  String findInPageTitle(int number) {
    return '在第 $number 页的标题中';
  }

  @override
  String get findReading => '正在搜索各页…';

  @override
  String findMatchOf(int current, int count) {
    return '第 $current 个，共 $count 个';
  }

  @override
  String get cmd_page_setPaper => '更换纸张';

  @override
  String get cmd_page_goTo => '前往页面';

  @override
  String get cmd_view_fitWidth => '适合宽度';

  @override
  String get cmd_view_fitPage => '显示整页';

  @override
  String get library_basic => '基本形状';

  @override
  String get library_note => '便利贴';

  @override
  String get library_flow => '流程图';

  @override
  String get library_uml => 'UML';

  @override
  String get library_er => '实体关系';

  @override
  String get library_net => '网络和基础设施';

  @override
  String get library_c4 => 'C4 模型';

  @override
  String get shape_basic_rect => '矩形';

  @override
  String get shape_basic_roundRect => '圆角矩形';

  @override
  String get shape_basic_ellipse => '椭圆';

  @override
  String get shape_basic_triangle => '三角形';

  @override
  String get shape_basic_rightTriangle => '直角三角形';

  @override
  String get shape_basic_diamond => '菱形';

  @override
  String get shape_basic_parallelogram => '平行四边形';

  @override
  String get shape_basic_trapezoid => '梯形';

  @override
  String get shape_basic_pentagon => '五边形';

  @override
  String get shape_basic_hexagon => '六边形';

  @override
  String get shape_basic_octagon => '八边形';

  @override
  String get shape_basic_star => '星形';

  @override
  String get shape_basic_arrow => '块状箭头';

  @override
  String get shape_basic_doubleArrow => '双向箭头';

  @override
  String get shape_basic_chevron => 'V 形箭头';

  @override
  String get shape_basic_cross => '十字形';

  @override
  String get shape_basic_callout => '对话气泡';

  @override
  String get shape_basic_cloud => '云形';

  @override
  String get shape_basic_cylinder => '圆柱体';

  @override
  String get shape_basic_cube => '立方体';

  @override
  String get shape_basic_bracketLeft => '左方括号';

  @override
  String get shape_basic_bracketRight => '右方括号';

  @override
  String get shape_basic_braceLeft => '左大括号';

  @override
  String get shape_basic_braceRight => '右大括号';

  @override
  String get shape_basic_text => '文字';

  @override
  String get shape_note_sticky => '便利贴';

  @override
  String get shape_flow_process => '处理';

  @override
  String get shape_flow_decision => '判断';

  @override
  String get shape_flow_terminator => '开始/结束';

  @override
  String get shape_flow_data => '数据';

  @override
  String get shape_flow_document => '文档';

  @override
  String get shape_flow_multiDocument => '多文档';

  @override
  String get shape_flow_predefinedProcess => '预定义流程';

  @override
  String get shape_flow_manualInput => '手动输入';

  @override
  String get shape_flow_preparation => '准备';

  @override
  String get shape_flow_database => '数据库';

  @override
  String get shape_flow_storedData => '存储数据';

  @override
  String get shape_flow_internalStorage => '内部存储';

  @override
  String get shape_flow_display => '显示';

  @override
  String get shape_flow_delay => '延迟';

  @override
  String get shape_flow_manualOperation => '手动操作';

  @override
  String get shape_flow_connector => '连接符';

  @override
  String get shape_flow_offPage => '跨页引用';

  @override
  String get shape_flow_merge => '合并';

  @override
  String get shape_flow_or => '或';

  @override
  String get shape_flow_summing => '汇总连接';

  @override
  String get shape_flow_card => '卡片';

  @override
  String get shape_flow_annotation => '注释';

  @override
  String get shape_uml_class => '类';

  @override
  String get shape_uml_interface => '接口';

  @override
  String get shape_uml_package => '包';

  @override
  String get shape_uml_note => '注释';

  @override
  String get shape_uml_actor => '参与者';

  @override
  String get shape_uml_useCase => '用例';

  @override
  String get shape_uml_component => '组件';

  @override
  String get shape_uml_node => '节点';

  @override
  String get shape_uml_artifact => '制品';

  @override
  String get shape_uml_object => '对象';

  @override
  String get shape_uml_lifeline => '生命线';

  @override
  String get shape_uml_activation => '激活';

  @override
  String get shape_uml_state => '状态';

  @override
  String get shape_uml_initial => '初始状态';

  @override
  String get shape_uml_final => '终止状态';

  @override
  String get shape_uml_choice => '选择';

  @override
  String get shape_uml_fork => '分叉/汇合';

  @override
  String get shape_uml_frame => '框架';

  @override
  String get shape_uml_boundary => '边界';

  @override
  String get shape_uml_control => '控制';

  @override
  String get shape_uml_entity => '实体';

  @override
  String get shape_uml_providedInterface => '提供接口';

  @override
  String get shape_uml_requiredInterface => '需求接口';

  @override
  String get shape_er_entity => '实体';

  @override
  String get shape_er_weakEntity => '弱实体';

  @override
  String get shape_er_attribute => '属性';

  @override
  String get shape_er_keyAttribute => '键属性';

  @override
  String get shape_er_relationship => '关系';

  @override
  String get shape_er_weakRelationship => '弱关系';

  @override
  String get shape_er_associativeEntity => '关联实体';

  @override
  String get shape_er_multivaluedAttribute => '多值属性';

  @override
  String get shape_er_derivedAttribute => '派生属性';

  @override
  String get shape_er_specialization => '特化';

  @override
  String get shape_er_constraint => '不相交或重叠';

  @override
  String get shape_net_server => '服务器';

  @override
  String get shape_net_database => '数据库';

  @override
  String get shape_net_client => '台式电脑';

  @override
  String get shape_net_laptop => '笔记本电脑';

  @override
  String get shape_net_mobile => '手机';

  @override
  String get shape_net_tablet => '平板电脑';

  @override
  String get shape_net_browser => '浏览器';

  @override
  String get shape_net_user => '用户';

  @override
  String get shape_net_users => '多个用户';

  @override
  String get shape_net_cloud => '云';

  @override
  String get shape_net_internet => '互联网';

  @override
  String get shape_net_router => '路由器';

  @override
  String get shape_net_switch => '交换机';

  @override
  String get shape_net_firewall => '防火墙';

  @override
  String get shape_net_loadBalancer => '负载均衡器';

  @override
  String get shape_net_gateway => 'API 网关';

  @override
  String get shape_net_queue => '队列';

  @override
  String get shape_net_storage => '存储桶';

  @override
  String get shape_net_cache => '缓存';

  @override
  String get shape_net_function => '函数';

  @override
  String get shape_net_container => '容器';

  @override
  String get shape_net_service => '服务';

  @override
  String get shape_net_cdn => 'CDN';

  @override
  String get shape_net_dns => 'DNS';

  @override
  String get shape_net_vm => '虚拟机';

  @override
  String get shape_net_zone => '区域';

  @override
  String get shape_c4_person => '人员';

  @override
  String get shape_c4_system => '软件系统';

  @override
  String get shape_c4_externalSystem => '外部系统';

  @override
  String get shape_c4_container => '容器';

  @override
  String get shape_c4_component => '组件';

  @override
  String get shape_c4_database => '数据库';

  @override
  String get shape_c4_boundary => '边界';

  @override
  String get sheetHandleLabel => '拖动可调整大小，向下拖可关闭';

  @override
  String get insertLabel => '插入';

  @override
  String get insertShapeLabel => '形状…';

  @override
  String get insertPhotosLabel => '照片';

  @override
  String get insertPictureFileLabel => '从文件插入图片…';

  @override
  String get insertCameraLabel => '拍照';

  @override
  String get backLabel => '返回';

  @override
  String get formatTitle => '格式';

  @override
  String get styleClipboardLabel => '复制和粘贴样式';

  @override
  String get doneLabel => '完成';

  @override
  String get pagesAndLayersLabel => '页面和图层';

  @override
  String get drawWithFingerLabel => '用手指绘制';

  @override
  String get restHandLabel => '手可放在屏幕上';

  @override
  String get restHandDetail => '要移动页面，请先选“选择”工具。';

  @override
  String get cmd_edit_pasteHere => '粘贴到此处';

  @override
  String get cmd_view_zoomTo50 => '缩放到 50%';

  @override
  String get cmd_view_zoomTo200 => '缩放到 200%';

  @override
  String get cmd_edit_selectSameKind => '选择所有同类项目';

  @override
  String get cmd_edit_addLink => '添加链接…';

  @override
  String get cmd_edit_openLink => '打开链接…';

  @override
  String get cmd_tool_lasso => '套索';

  @override
  String get moreShapes => '更多形状…';

  @override
  String get moreShapesTooltip => '添加图标库并查看所有形状库';

  @override
  String addIconsOf(String name) {
    return '添加 $name 图标';
  }

  @override
  String get library_custom => '我的形状';

  @override
  String get myShapesEmpty => '由 AI 绘制或你上传的形状会显示在这里。';

  @override
  String get myShapesCreateWithAi => '用 AI 创建形状';

  @override
  String get myShapesUpload => '上传形状…';

  @override
  String get myShapesManage => '重命名或移除…';

  @override
  String get libraryGroupGeneral => '通用';

  @override
  String get libraryGroupSoftware => '软件';

  @override
  String get libraryGroupNetwork => '网络';

  @override
  String get libraryGroupCloud => '云';

  @override
  String get paper_blank => '空白';

  @override
  String get paper_dots => '点阵';

  @override
  String get paper_grid_small => '小方格';

  @override
  String get paper_grid_large => '大方格';

  @override
  String get paper_ruled_narrow => '窄横线';

  @override
  String get paper_ruled_wide => '宽横线';

  @override
  String get paper_cornell => '康奈尔笔记';

  @override
  String get paper_legal => 'Legal 便笺';

  @override
  String get paper_column_one => '横线带边线';

  @override
  String get paper_column_two => '双栏';

  @override
  String get paper_todo => '待办清单';

  @override
  String get paper_day => '日计划';

  @override
  String get paper_week => '周计划';

  @override
  String get paper_month => '月计划';

  @override
  String get paper_engineering => '工程纸';

  @override
  String get paper_isometric => '等轴测';

  @override
  String get paper_hex => '六边形';

  @override
  String get paper_music_staff => '五线谱';

  @override
  String get paper_music_tab => '六线谱';

  @override
  String get paper_music_staffTab => '五线谱和六线谱';

  @override
  String get paperGroup_basic => '基本';

  @override
  String get paperGroup_writing => '书写';

  @override
  String get paperGroup_planner => '计划本';

  @override
  String get paperGroup_technical => '工程制图';

  @override
  String get paperGroup_music => '音乐';

  @override
  String get paperColor_white => '白色';

  @override
  String get paperColor_cream => '米白色';

  @override
  String get paperColor_yellow => '黄色';

  @override
  String get paperColor_dark => '深色';

  @override
  String get paperSize_a4 => 'A4';

  @override
  String get paperSize_letter => 'Letter';

  @override
  String get paperSize_a5 => 'A5';

  @override
  String get paperSize_pocket => '手机';

  @override
  String get cover_plain => '素色';

  @override
  String get cover_linen => '亚麻';

  @override
  String get cover_ribbon => '丝带';

  @override
  String get cover_marble => '大理石';

  @override
  String get cover_bands => '条纹';

  @override
  String get cover_circles => '圆形';

  @override
  String get cover_sunrise => '日出';

  @override
  String get cover_mountains => '山峦';

  @override
  String get cover_tiles => '方块';

  @override
  String get cover_terrazzo => '水磨石';

  @override
  String get cover_waves => '波浪';

  @override
  String get cover_constellation => '星座';

  @override
  String get cover_halftone => '圆点';

  @override
  String get cover_chevron => '锯齿';

  @override
  String get coverGroup_plain => '素色';

  @override
  String get coverGroup_geometric => '几何';

  @override
  String get coverGroup_pattern => '图案';

  @override
  String get notebookNewTitle => '新建笔记本';

  @override
  String get notebookNameLabel => '名称';

  @override
  String get notebookCoverTab => '封面';

  @override
  String get notebookPaperTab => '纸张';

  @override
  String get notebookCreate => '创建';

  @override
  String get notebookNoCover => '无封面';

  @override
  String get notebookColorLabel => '颜色';

  @override
  String get notebookSizeLabel => '大小';

  @override
  String get notebookOrientationLabel => '方向';

  @override
  String get notebookPortrait => '纵向';

  @override
  String get notebookLandscape => '横向';

  @override
  String get notebookPaperColorLabel => '纸张颜色';

  @override
  String get notebookPreviewLabel => '封面和第一页的预览';

  @override
  String get notebookLikeThisPage => '与此页相同';

  @override
  String get addPageFromPdf => '来自 PDF';

  @override
  String get addPageFromPhotos => '来自照片';

  @override
  String get notebookPagesTitle => '页面';

  @override
  String get notebookContentsTab => '目录';

  @override
  String notebookPageCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String notebookPageOf(int index, int count) {
    return '第 $index 页，共 $count 页';
  }

  @override
  String notebookPageNumber(int number) {
    return '第 $number 页';
  }

  @override
  String get notebookCurrentPage => '当前页面';

  @override
  String get notebookPageMenuLabel => '页面选项';

  @override
  String get notebookPageTitleHint => '显示在页面列表中，搜索也能找到。留空即可移除。';

  @override
  String get notebookMoveEarlier => '前移一页';

  @override
  String get notebookMoveLater => '后移一页';

  @override
  String get notebookReorderHint => '拖动以重新排序';

  @override
  String get cancelLabel => '取消';

  @override
  String get okLabel => '好';

  @override
  String get searchHint => '搜索';

  @override
  String get clearTextLabel => '清除文字';

  @override
  String get dismissNoticeLabel => '关闭';

  @override
  String get libraryFilterAll => '全部';

  @override
  String get libraryGroupBusiness => '商务';

  @override
  String get libraryGroupEngineering => '工程';

  @override
  String get libraryGroupDesign => '设计';

  @override
  String get library_bpmn => 'BPMN';

  @override
  String get library_ui => '线框图';

  @override
  String get library_elec => '电气';

  @override
  String get library_logic => '逻辑门';

  @override
  String get library_pid => '工艺流程 (P&ID)';

  @override
  String get library_plan => '平面图';

  @override
  String get shape_bpmn_startEvent => '开始事件';

  @override
  String get shape_bpmn_startMessage => '消息开始事件';

  @override
  String get shape_bpmn_startTimer => '定时器开始事件';

  @override
  String get shape_bpmn_startError => '错误开始事件';

  @override
  String get shape_bpmn_intermediateEvent => '中间事件';

  @override
  String get shape_bpmn_intermediateMessageCatch => '消息捕获事件';

  @override
  String get shape_bpmn_intermediateMessageThrow => '消息抛出事件';

  @override
  String get shape_bpmn_intermediateTimer => '定时器事件';

  @override
  String get shape_bpmn_intermediateError => '错误边界事件';

  @override
  String get shape_bpmn_endEvent => '结束事件';

  @override
  String get shape_bpmn_endMessage => '消息结束事件';

  @override
  String get shape_bpmn_endError => '错误结束事件';

  @override
  String get shape_bpmn_task => '任务';

  @override
  String get shape_bpmn_userTask => '用户任务';

  @override
  String get shape_bpmn_serviceTask => '服务任务';

  @override
  String get shape_bpmn_subProcess => '子流程';

  @override
  String get shape_bpmn_exclusiveGateway => '排他网关';

  @override
  String get shape_bpmn_parallelGateway => '并行网关';

  @override
  String get shape_bpmn_inclusiveGateway => '包容网关';

  @override
  String get shape_bpmn_eventGateway => '事件网关';

  @override
  String get shape_bpmn_dataObject => '数据对象';

  @override
  String get shape_bpmn_dataStore => '数据存储';

  @override
  String get shape_bpmn_pool => '池';

  @override
  String get shape_bpmn_lane => '泳道';

  @override
  String get shape_bpmn_annotation => '文本注释';

  @override
  String get shape_ui_phone => '手机';

  @override
  String get shape_ui_browser => '浏览器窗口';

  @override
  String get shape_ui_card => '卡片';

  @override
  String get shape_ui_modal => '模态对话框';

  @override
  String get shape_ui_button => '按钮';

  @override
  String get shape_ui_textField => '文本字段';

  @override
  String get shape_ui_dropdown => '下拉菜单';

  @override
  String get shape_ui_checkbox => '复选框';

  @override
  String get shape_ui_radio => '单选按钮';

  @override
  String get shape_ui_toggle => '开关';

  @override
  String get shape_ui_slider => '滑块';

  @override
  String get shape_ui_image => '图片';

  @override
  String get shape_ui_icon => '图标';

  @override
  String get shape_ui_navBar => '导航栏';

  @override
  String get shape_ui_tabBar => '标签栏';

  @override
  String get shape_ui_listItem => '列表项';

  @override
  String get shape_elec_resistor => '电阻器';

  @override
  String get shape_elec_resistorAnsi => '电阻器 (ANSI)';

  @override
  String get shape_elec_variableResistor => '可变电阻器';

  @override
  String get shape_elec_capacitor => '电容器';

  @override
  String get shape_elec_capacitorPolarized => '极性电容器';

  @override
  String get shape_elec_inductor => '电感器';

  @override
  String get shape_elec_diode => '二极管';

  @override
  String get shape_elec_led => 'LED';

  @override
  String get shape_elec_zener => '齐纳二极管';

  @override
  String get shape_elec_npn => 'NPN 晶体管';

  @override
  String get shape_elec_pnp => 'PNP 晶体管';

  @override
  String get shape_elec_nmos => 'N 沟道 MOSFET';

  @override
  String get shape_elec_pmos => 'P 沟道 MOSFET';

  @override
  String get shape_elec_opAmp => '运算放大器';

  @override
  String get shape_elec_ground => '接地';

  @override
  String get shape_elec_chassisGround => '机壳接地';

  @override
  String get shape_elec_battery => '电池';

  @override
  String get shape_elec_dcSource => '直流电压源';

  @override
  String get shape_elec_acSource => '交流电源';

  @override
  String get shape_elec_currentSource => '电流源';

  @override
  String get shape_elec_dependentVoltage => '受控电压源';

  @override
  String get shape_elec_dependentCurrent => '受控电流源';

  @override
  String get shape_elec_voltmeter => '电压表';

  @override
  String get shape_elec_ammeter => '电流表';

  @override
  String get shape_elec_switch => '开关 (SPST)';

  @override
  String get shape_elec_pushButton => '按钮开关';

  @override
  String get shape_elec_fuse => '熔断器';

  @override
  String get shape_elec_lamp => '灯';

  @override
  String get shape_elec_motor => '电动机';

  @override
  String get shape_elec_transformer => '变压器';

  @override
  String get shape_elec_speaker => '扬声器';

  @override
  String get shape_elec_microphone => '麦克风';

  @override
  String get shape_elec_antenna => '天线';

  @override
  String get shape_elec_junction => '连接点';

  @override
  String get shape_elec_terminal => '端子';

  @override
  String get shape_logic_and => '与门 (AND)';

  @override
  String get shape_logic_or => '或门 (OR)';

  @override
  String get shape_logic_not => '非门 (NOT)';

  @override
  String get shape_logic_nand => '与非门 (NAND)';

  @override
  String get shape_logic_nor => '或非门 (NOR)';

  @override
  String get shape_logic_xor => '异或门 (XOR)';

  @override
  String get shape_logic_xnor => '同或门 (XNOR)';

  @override
  String get shape_logic_buffer => '缓冲器';

  @override
  String get shape_logic_dFlipFlop => 'D 触发器';

  @override
  String get shape_logic_jkFlipFlop => 'JK 触发器';

  @override
  String get shape_logic_mux2 => '2:1 多路复用器';

  @override
  String get shape_logic_decoder => '译码器';

  @override
  String get shape_logic_clock => '时钟源';

  @override
  String get shape_logic_inputPin => '输入引脚';

  @override
  String get shape_logic_outputPin => '输出引脚';

  @override
  String get shape_pid_tank => '储罐';

  @override
  String get shape_pid_verticalDrum => '立式容器';

  @override
  String get shape_pid_horizontalDrum => '卧式容器';

  @override
  String get shape_pid_column => '塔器';

  @override
  String get shape_pid_centrifugalPump => '离心泵';

  @override
  String get shape_pid_compressor => '压缩机';

  @override
  String get shape_pid_heatExchanger => '管壳式换热器';

  @override
  String get shape_pid_filter => '过滤器';

  @override
  String get shape_pid_agitator => '搅拌器';

  @override
  String get shape_pid_gateValve => '闸阀';

  @override
  String get shape_pid_globeValve => '截止阀';

  @override
  String get shape_pid_checkValve => '止回阀';

  @override
  String get shape_pid_ballValve => '球阀';

  @override
  String get shape_pid_controlValve => '控制阀';

  @override
  String get shape_pid_reliefValve => '泄压阀';

  @override
  String get shape_pid_instrumentField => '现场仪表';

  @override
  String get shape_pid_instrumentPanel => '盘装仪表';

  @override
  String get shape_pid_instrumentDcs => 'DCS 功能';

  @override
  String get shape_plan_wall => '墙';

  @override
  String get shape_plan_column => '柱';

  @override
  String get shape_plan_door => '门';

  @override
  String get shape_plan_doubleDoor => '双开门';

  @override
  String get shape_plan_slidingDoor => '推拉门';

  @override
  String get shape_plan_window => '窗';

  @override
  String get shape_plan_stairs => '楼梯';

  @override
  String get shape_plan_table => '桌子';

  @override
  String get shape_plan_chair => '椅子';

  @override
  String get shape_plan_bed => '床';

  @override
  String get shape_plan_sofa => '沙发';

  @override
  String get shape_plan_toilet => '马桶';

  @override
  String get shape_plan_sink => '洗手盆';

  @override
  String get shape_plan_bathtub => '浴缸';

  @override
  String get shape_plan_counter => '厨房台面';

  @override
  String get shape_plan_dimension => '尺寸线';

  @override
  String notebookPageAdded(int number) {
    return '已添加第 $number 页';
  }

  @override
  String get allInkColorsLabel => '所有颜色';

  @override
  String get presentLeaveLabel => '退出';

  @override
  String get presentLeaveTooltip => '停止演示';

  @override
  String get presentShowAll => '显示全部';

  @override
  String get presentPointerLabel => '指示笔';

  @override
  String get savedPensLabel => '已保存的笔';

  @override
  String get savePenLabel => '保存这支笔';

  @override
  String get savedPensFullLabel => '删除一支后才能保存另一支。';

  @override
  String savedPenName(String brush, String size) {
    return '$brush $size';
  }

  @override
  String removeSavedPenLabel(String pen) {
    return '删除$pen';
  }

  @override
  String get customColorLabel => '自定义颜色';

  @override
  String get colorHueLabel => '色相';

  @override
  String get colorShadeLabel => '饱和度和亮度';

  @override
  String get colorCodeLabel => '颜色代码';

  @override
  String get useColorLabel => '使用';

  @override
  String get eraserSmallLabel => '小号橡皮擦';

  @override
  String get eraserMediumLabel => '中号橡皮擦';

  @override
  String get eraserLargeLabel => '大号橡皮擦';

  @override
  String get eraserModeLabel => '擦除内容';

  @override
  String get eraserPartLabel => '仅擦过的部分';

  @override
  String get eraserWholeLabel => '整条笔画';

  @override
  String get eraserHighlighterLabel => '仅荧光笔';

  @override
  String get cmd_tool_wire => '导线';

  @override
  String get writingBoxLabel => '放大书写框';

  @override
  String get writingBoxDetail => '大字书写，小字呈现';

  @override
  String get writingBoxCloseLabel => '关闭放大书写框';

  @override
  String get writingBackLabel => '向左移动';

  @override
  String get writingForwardLabel => '向右移动';

  @override
  String get writingPreviousLineLabel => '上一行';

  @override
  String get writingNextLineLabel => '下一行';

  @override
  String get writingMoveLabel => '移动放大书写框';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class BoardL10nZhHant extends BoardL10nZh {
  BoardL10nZhHant() : super('zh_Hant');

  @override
  String get toolsLabel => '工具';

  @override
  String get allShapes => '所有形狀…';

  @override
  String get searchShapesHint => '搜尋形狀';

  @override
  String get clearSearch => '清除搜尋';

  @override
  String noShapesFound(String query) {
    return '找不到符合「$query」的形狀';
  }

  @override
  String librarySectionShow(String library) {
    return '顯示 $library';
  }

  @override
  String librarySectionHide(String library) {
    return '隱藏 $library';
  }

  @override
  String get brushPen => '鋼筆';

  @override
  String get brushMarker => '麥克筆';

  @override
  String get brushHighlighter => '螢光筆';

  @override
  String get brushPencil => '鉛筆';

  @override
  String penSizeLabel(String size) {
    return '粗細 $size';
  }

  @override
  String colorLabel(String hex) {
    return '顏色 $hex';
  }

  @override
  String get noColorLabel => '無';

  @override
  String get mixedValue => '混合';

  @override
  String get fillLabel => '填滿';

  @override
  String get fillTintsLabel => '淺色';

  @override
  String get strokeLabel => '線條';

  @override
  String get strokeStyleLabel => '線條樣式';

  @override
  String get strokeNoneLabel => '無線條';

  @override
  String get dashSolid => '實線';

  @override
  String get dashDashed => '虛線';

  @override
  String get dashDotted => '點線';

  @override
  String get dashDashDot => '點虛線';

  @override
  String get strokeWidthLabel => '寬度';

  @override
  String get strokeColorLabel => '線條顏色';

  @override
  String get textLabel => '文字';

  @override
  String get textColorLabel => '文字顏色';

  @override
  String get fontSizeLabel => '字級';

  @override
  String get textAlignLabel => '對齊方式';

  @override
  String get moreLabel => '更多';

  @override
  String get routeLabel => '路徑';

  @override
  String get startMarkerLabel => '起點';

  @override
  String get endMarkerLabel => '終點';

  @override
  String get inkColorLabel => '墨水顏色';

  @override
  String get inkSizeLabel => '粗細';

  @override
  String get opacityLabel => '不透明度';

  @override
  String get shadowLabel => '陰影';

  @override
  String get markerNone => '無';

  @override
  String get markerArrow => '箭頭';

  @override
  String get markerArrowOpen => '開放箭頭';

  @override
  String get markerTriangle => '三角形';

  @override
  String get markerTriangleOpen => '空心三角形';

  @override
  String get markerDiamond => '菱形';

  @override
  String get markerDiamondOpen => '空心菱形';

  @override
  String get markerCircle => '圓形';

  @override
  String get markerCircleOpen => '空心圓形';

  @override
  String get markerBar => '短橫線';

  @override
  String get markerCrowOne => '恰好一個';

  @override
  String get markerCrowMany => '多個';

  @override
  String get markerCrowOneOrMany => '一個或多個';

  @override
  String get markerCrowZeroOrOne => '零個或一個';

  @override
  String get markerCrowZeroOrMany => '零個或多個';

  @override
  String get markerSlash => '預設流程';

  @override
  String get inspectorTitle => '檢閱器';

  @override
  String get tabStyle => '樣式';

  @override
  String get tabText => '文字';

  @override
  String get tabArrange => '排列';

  @override
  String get pageSettingsTitle => '頁面';

  @override
  String get pageBackgroundLabel => '背景';

  @override
  String get pageBackgroundPaper => '紙張';

  @override
  String get gridStyleLabel => '格線';

  @override
  String get gridDots => '點';

  @override
  String get gridLines => '線';

  @override
  String get gridNone => '無';

  @override
  String get gridSizeLabel => '格線大小';

  @override
  String get showGridLabel => '顯示格線';

  @override
  String get snapLabel => '貼齊格線';

  @override
  String get fontLabel => '字體';

  @override
  String get textStyleLabel => '樣式';

  @override
  String get vAlignLabel => '垂直位置';

  @override
  String get vAlignTop => '頂部';

  @override
  String get vAlignMiddle => '置中';

  @override
  String get vAlignBottom => '底部';

  @override
  String get paddingLabel => '內距';

  @override
  String get textFitLabel => '調整方式';

  @override
  String get fitNone => '固定';

  @override
  String get fitGrow => '自動放大';

  @override
  String get fitShrink => '縮小文字';

  @override
  String get fitFill => '短文字填滿便利貼';

  @override
  String get positionLabel => '位置';

  @override
  String get sizeLabel => '大小';

  @override
  String get fieldX => 'X';

  @override
  String get fieldY => 'Y';

  @override
  String get fieldWidth => '寬';

  @override
  String get fieldHeight => '高';

  @override
  String get rotationLabel => '旋轉';

  @override
  String get alignLabel => '對齊';

  @override
  String get distributeLabel => '均分';

  @override
  String get orderLabel => '順序';

  @override
  String get transformLabel => '翻轉和旋轉';

  @override
  String get groupingLabel => '群組和鎖定';

  @override
  String get editSectionLabel => '編輯';

  @override
  String get lockedSelectionHint => '選取的內容已鎖定。解除鎖定後才能更改樣式。';

  @override
  String get zoomMenuLabel => '縮放';

  @override
  String get backToContent => '回到內容';

  @override
  String get profileLabel => '工作模式';

  @override
  String get profileBoard => '白板';

  @override
  String get profileDiagram => '圖表';

  @override
  String get profileSketch => '草圖';

  @override
  String get profileNotebook => '筆記本';

  @override
  String get librariesToggle => '形狀庫';

  @override
  String get inspectorToggle => '檢閱器';

  @override
  String get menuLabel => '選單';

  @override
  String get closeLabel => '關閉';

  @override
  String get keyDelete => 'Delete';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keySpace => '空白鍵';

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
    return '$label ($shortcut)';
  }

  @override
  String get cmd_edit_undo => '還原';

  @override
  String get cmd_edit_redo => '重做';

  @override
  String get cmd_edit_cut => '剪下';

  @override
  String get cmd_edit_copy => '複製';

  @override
  String get cmd_edit_paste => '貼上';

  @override
  String get cmd_edit_duplicate => '建立副本';

  @override
  String get cmd_edit_delete => '刪除';

  @override
  String get cmd_edit_selectAll => '全選';

  @override
  String get cmd_edit_deselect => '取消選取';

  @override
  String get cmd_edit_selectParent => '選取群組';

  @override
  String get cmd_edit_editText => '編輯文字';

  @override
  String get cmd_insert_shape => '形狀';

  @override
  String get cmd_insert_sticky => '便利貼';

  @override
  String get cmd_insert_text => '文字框';

  @override
  String get cmd_insert_line => '線條';

  @override
  String get cmd_insert_arrow => '箭頭';

  @override
  String get cmd_insert_connector => '連接線';

  @override
  String get cmd_insert_image => '圖片';

  @override
  String get cmd_arrange_bringForward => '上移一層';

  @override
  String get cmd_arrange_bringToFront => '移到最上層';

  @override
  String get cmd_arrange_sendBackward => '下移一層';

  @override
  String get cmd_arrange_sendToBack => '移到最下層';

  @override
  String get cmd_arrange_group => '群組';

  @override
  String get cmd_arrange_ungroup => '取消群組';

  @override
  String get cmd_arrange_lock => '鎖定';

  @override
  String get cmd_arrange_unlockAll => '全部解除鎖定';

  @override
  String get cmd_arrange_alignLeft => '靠左對齊';

  @override
  String get cmd_arrange_alignCenter => '水平置中對齊';

  @override
  String get cmd_arrange_alignRight => '靠右對齊';

  @override
  String get cmd_arrange_alignTop => '靠上對齊';

  @override
  String get cmd_arrange_alignMiddle => '垂直置中對齊';

  @override
  String get cmd_arrange_alignBottom => '靠下對齊';

  @override
  String get cmd_arrange_distributeH => '水平均分';

  @override
  String get cmd_arrange_distributeV => '垂直均分';

  @override
  String get cmd_arrange_flipH => '水平翻轉';

  @override
  String get cmd_arrange_flipV => '垂直翻轉';

  @override
  String get cmd_arrange_rotateCW => '向右旋轉';

  @override
  String get cmd_arrange_rotateCCW => '向左旋轉';

  @override
  String get cmd_format_bold => '粗體';

  @override
  String get cmd_format_italic => '斜體';

  @override
  String get cmd_format_underline => '底線';

  @override
  String get cmd_format_strike => '刪除線';

  @override
  String get cmd_format_bigger => '放大文字';

  @override
  String get cmd_format_smaller => '縮小文字';

  @override
  String get cmd_format_alignLeft => '文字靠左';

  @override
  String get cmd_format_alignCenter => '文字置中';

  @override
  String get cmd_format_alignRight => '文字靠右';

  @override
  String get cmd_format_copyStyle => '複製樣式';

  @override
  String get cmd_format_pasteStyle => '貼上樣式';

  @override
  String get cmd_connector_straight => '直線';

  @override
  String get cmd_connector_elbow => '直角';

  @override
  String get cmd_connector_curve => '曲線';

  @override
  String get cmd_connector_cycleRoute => '更改路徑';

  @override
  String get cmd_connector_reverse => '反轉方向';

  @override
  String get cmd_connector_clearWaypoints => '移除轉折點';

  @override
  String get cmd_view_zoomIn => '放大';

  @override
  String get cmd_view_zoomOut => '縮小';

  @override
  String get cmd_view_actualSize => '實際大小';

  @override
  String get cmd_view_zoomToFit => '縮放至符合視窗';

  @override
  String get cmd_view_zoomToSelection => '縮放至選取範圍';

  @override
  String get cmd_view_lockZoom => '鎖定縮放';

  @override
  String get cmd_view_toggleGrid => '顯示格線';

  @override
  String get cmd_view_toggleSnap => '貼齊格線';

  @override
  String get cmd_view_toggleGuides => '對齊參考線';

  @override
  String get cmd_view_toggleConnectorMode => '快速連接';

  @override
  String get cmd_tool_select => '選取';

  @override
  String get cmd_tool_hand => '手形';

  @override
  String get cmd_tool_connector => '連接線';

  @override
  String get cmd_tool_text => '文字';

  @override
  String get cmd_tool_pen => '畫筆';

  @override
  String get cmd_tool_eraser => '橡皮擦';

  @override
  String get cmd_tool_shape => '形狀';

  @override
  String get cmd_page_add => '加入頁面';

  @override
  String get cmd_page_addFromPdf => '加入 PDF 中的頁面…';

  @override
  String get cmd_page_addFromPictures => '將圖片加入為頁面…';

  @override
  String get cmd_page_delete => '刪除頁面';

  @override
  String get cmd_page_clear => '清空頁面';

  @override
  String get clearPageConfirmTitle => '要清空這一頁的所有內容嗎？';

  @override
  String get clearPageConfirmMessage => '你可以用「還原」全部恢復。';

  @override
  String get pageClearedNotice => '頁面已清空';

  @override
  String elementsDeletedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已刪除 $count 個元素',
    );
    return '$_temp0';
  }

  @override
  String get cmd_page_goToLinked => '前往連結的頁面';

  @override
  String get cmd_page_next => '下一頁';

  @override
  String get cmd_page_previous => '上一頁';

  @override
  String get cmd_layer_add => '加入圖層';

  @override
  String get cmd_page_setBackground => '頁面背景';

  @override
  String get cmd_page_setGrid => '格線樣式';

  @override
  String get cmd_page_setGridSize => '格線大小';

  @override
  String get cmd_page_duplicate => '建立頁面副本';

  @override
  String get cmd_page_move => '移動頁面';

  @override
  String get cmd_page_rename => '重新命名頁面';

  @override
  String get cmd_page_setTitle => '頁面標題';

  @override
  String get pageDeletedNotice => '頁面已刪除';

  @override
  String get findHint => '在此文件中尋找';

  @override
  String get findPrevious => '上一個結果';

  @override
  String get findNext => '下一個結果';

  @override
  String get findClose => '關閉尋找';

  @override
  String get findNone => '無結果';

  @override
  String get findSkipsHandwriting => '搜尋不包含手寫內容。';

  @override
  String get findMayMissHandwriting => '部分手寫內容可能未被辨識。';

  @override
  String findInPageTitle(int number) {
    return '在第 $number 頁的標題中';
  }

  @override
  String get findReading => '正在搜尋各頁…';

  @override
  String findMatchOf(int current, int count) {
    return '第 $current 個，共 $count 個';
  }

  @override
  String get cmd_page_setPaper => '更換紙張';

  @override
  String get cmd_page_goTo => '前往頁面';

  @override
  String get cmd_view_fitWidth => '符合寬度';

  @override
  String get cmd_view_fitPage => '顯示整頁';

  @override
  String get library_basic => '基本形狀';

  @override
  String get library_note => '便利貼';

  @override
  String get library_flow => '流程圖';

  @override
  String get library_uml => 'UML';

  @override
  String get library_er => '實體關係';

  @override
  String get library_net => '網路與基礎架構';

  @override
  String get library_c4 => 'C4 模型';

  @override
  String get shape_basic_rect => '矩形';

  @override
  String get shape_basic_roundRect => '圓角矩形';

  @override
  String get shape_basic_ellipse => '橢圓';

  @override
  String get shape_basic_triangle => '三角形';

  @override
  String get shape_basic_rightTriangle => '直角三角形';

  @override
  String get shape_basic_diamond => '菱形';

  @override
  String get shape_basic_parallelogram => '平行四邊形';

  @override
  String get shape_basic_trapezoid => '梯形';

  @override
  String get shape_basic_pentagon => '五邊形';

  @override
  String get shape_basic_hexagon => '六邊形';

  @override
  String get shape_basic_octagon => '八邊形';

  @override
  String get shape_basic_star => '星形';

  @override
  String get shape_basic_arrow => '區塊箭號';

  @override
  String get shape_basic_doubleArrow => '雙向箭頭';

  @override
  String get shape_basic_chevron => 'V 形箭號';

  @override
  String get shape_basic_cross => '十字形';

  @override
  String get shape_basic_callout => '對話框';

  @override
  String get shape_basic_cloud => '雲朵';

  @override
  String get shape_basic_cylinder => '圓柱體';

  @override
  String get shape_basic_cube => '立方體';

  @override
  String get shape_basic_bracketLeft => '左方括號';

  @override
  String get shape_basic_bracketRight => '右方括號';

  @override
  String get shape_basic_braceLeft => '左大括號';

  @override
  String get shape_basic_braceRight => '右大括號';

  @override
  String get shape_basic_text => '文字';

  @override
  String get shape_note_sticky => '便利貼';

  @override
  String get shape_flow_process => '程序';

  @override
  String get shape_flow_decision => '決策';

  @override
  String get shape_flow_terminator => '開始/結束';

  @override
  String get shape_flow_data => '資料';

  @override
  String get shape_flow_document => '文件';

  @override
  String get shape_flow_multiDocument => '多重文件';

  @override
  String get shape_flow_predefinedProcess => '預設處理作業';

  @override
  String get shape_flow_manualInput => '人工輸入';

  @override
  String get shape_flow_preparation => '準備作業';

  @override
  String get shape_flow_database => '資料庫';

  @override
  String get shape_flow_storedData => '儲存資料';

  @override
  String get shape_flow_internalStorage => '內部儲存';

  @override
  String get shape_flow_display => '顯示';

  @override
  String get shape_flow_delay => '延遲';

  @override
  String get shape_flow_manualOperation => '人工作業';

  @override
  String get shape_flow_connector => '接點';

  @override
  String get shape_flow_offPage => '離頁接點';

  @override
  String get shape_flow_merge => '合併';

  @override
  String get shape_flow_or => '或';

  @override
  String get shape_flow_summing => '匯合連接點';

  @override
  String get shape_flow_card => '卡片';

  @override
  String get shape_flow_annotation => '註解';

  @override
  String get shape_uml_class => '類別';

  @override
  String get shape_uml_interface => '介面';

  @override
  String get shape_uml_package => '套件';

  @override
  String get shape_uml_note => '註解';

  @override
  String get shape_uml_actor => '參與者';

  @override
  String get shape_uml_useCase => '使用案例';

  @override
  String get shape_uml_component => '元件';

  @override
  String get shape_uml_node => '節點';

  @override
  String get shape_uml_artifact => '成品';

  @override
  String get shape_uml_object => '物件';

  @override
  String get shape_uml_lifeline => '生命線';

  @override
  String get shape_uml_activation => '啟動';

  @override
  String get shape_uml_state => '狀態';

  @override
  String get shape_uml_initial => '初始狀態';

  @override
  String get shape_uml_final => '最終狀態';

  @override
  String get shape_uml_choice => '選擇';

  @override
  String get shape_uml_fork => '分岔/會合';

  @override
  String get shape_uml_frame => '框架';

  @override
  String get shape_uml_boundary => '邊界';

  @override
  String get shape_uml_control => '控制';

  @override
  String get shape_uml_entity => '實體';

  @override
  String get shape_uml_providedInterface => '提供的介面';

  @override
  String get shape_uml_requiredInterface => '所需的介面';

  @override
  String get shape_er_entity => '實體';

  @override
  String get shape_er_weakEntity => '弱實體';

  @override
  String get shape_er_attribute => '屬性';

  @override
  String get shape_er_keyAttribute => '鍵屬性';

  @override
  String get shape_er_relationship => '關係';

  @override
  String get shape_er_weakRelationship => '弱關係';

  @override
  String get shape_er_associativeEntity => '關聯實體';

  @override
  String get shape_er_multivaluedAttribute => '多值屬性';

  @override
  String get shape_er_derivedAttribute => '衍生屬性';

  @override
  String get shape_er_specialization => '特殊化';

  @override
  String get shape_er_constraint => '互斥或重疊';

  @override
  String get shape_net_server => '伺服器';

  @override
  String get shape_net_database => '資料庫';

  @override
  String get shape_net_client => '桌上型電腦';

  @override
  String get shape_net_laptop => '筆記型電腦';

  @override
  String get shape_net_mobile => '手機';

  @override
  String get shape_net_tablet => '平板電腦';

  @override
  String get shape_net_browser => '瀏覽器';

  @override
  String get shape_net_user => '使用者';

  @override
  String get shape_net_users => '多位使用者';

  @override
  String get shape_net_cloud => '雲端';

  @override
  String get shape_net_internet => '網際網路';

  @override
  String get shape_net_router => '路由器';

  @override
  String get shape_net_switch => '交換器';

  @override
  String get shape_net_firewall => '防火牆';

  @override
  String get shape_net_loadBalancer => '負載平衡器';

  @override
  String get shape_net_gateway => 'API 閘道';

  @override
  String get shape_net_queue => '佇列';

  @override
  String get shape_net_storage => '儲存貯體';

  @override
  String get shape_net_cache => '快取';

  @override
  String get shape_net_function => '函式';

  @override
  String get shape_net_container => '容器';

  @override
  String get shape_net_service => '服務';

  @override
  String get shape_net_cdn => 'CDN';

  @override
  String get shape_net_dns => 'DNS';

  @override
  String get shape_net_vm => '虛擬機器';

  @override
  String get shape_net_zone => '區域';

  @override
  String get shape_c4_person => '人員';

  @override
  String get shape_c4_system => '軟體系統';

  @override
  String get shape_c4_externalSystem => '外部系統';

  @override
  String get shape_c4_container => '容器';

  @override
  String get shape_c4_component => '元件';

  @override
  String get shape_c4_database => '資料庫';

  @override
  String get shape_c4_boundary => '邊界';

  @override
  String get sheetHandleLabel => '拖移可調整大小，往下拖可關閉';

  @override
  String get insertLabel => '插入';

  @override
  String get insertShapeLabel => '形狀…';

  @override
  String get insertPhotosLabel => '照片';

  @override
  String get insertPictureFileLabel => '從檔案插入圖片…';

  @override
  String get insertCameraLabel => '拍照';

  @override
  String get backLabel => '返回';

  @override
  String get formatTitle => '格式';

  @override
  String get styleClipboardLabel => '複製和貼上樣式';

  @override
  String get doneLabel => '完成';

  @override
  String get pagesAndLayersLabel => '頁面和圖層';

  @override
  String get drawWithFingerLabel => '用手指繪圖';

  @override
  String get restHandLabel => '手可放在螢幕上';

  @override
  String get restHandDetail => '要移動頁面，請先選「選取」工具。';

  @override
  String get cmd_edit_pasteHere => '貼到這裡';

  @override
  String get cmd_view_zoomTo50 => '縮放至 50%';

  @override
  String get cmd_view_zoomTo200 => '縮放至 200%';

  @override
  String get cmd_edit_selectSameKind => '選取所有同類項目';

  @override
  String get cmd_edit_addLink => '加入連結…';

  @override
  String get cmd_edit_openLink => '打開連結…';

  @override
  String get cmd_tool_lasso => '套索';

  @override
  String get moreShapes => '更多形狀…';

  @override
  String get moreShapesTooltip => '加入圖示庫並查看所有形狀庫';

  @override
  String addIconsOf(String name) {
    return '加入 $name 圖示';
  }

  @override
  String get library_custom => '我的形狀';

  @override
  String get myShapesEmpty => '由 AI 繪製或你上傳的形狀會出現在這裡。';

  @override
  String get myShapesCreateWithAi => '用 AI 建立形狀';

  @override
  String get myShapesUpload => '上傳形狀…';

  @override
  String get myShapesManage => '重新命名或移除…';

  @override
  String get libraryGroupGeneral => '一般';

  @override
  String get libraryGroupSoftware => '軟體';

  @override
  String get libraryGroupNetwork => '網路';

  @override
  String get libraryGroupCloud => '雲端';

  @override
  String get paper_blank => '空白';

  @override
  String get paper_dots => '點陣';

  @override
  String get paper_grid_small => '小方格';

  @override
  String get paper_grid_large => '大方格';

  @override
  String get paper_ruled_narrow => '窄橫線';

  @override
  String get paper_ruled_wide => '寬橫線';

  @override
  String get paper_cornell => '康乃爾筆記';

  @override
  String get paper_legal => 'Legal 便箋';

  @override
  String get paper_column_one => '橫線附邊線';

  @override
  String get paper_column_two => '雙欄';

  @override
  String get paper_todo => '待辦清單';

  @override
  String get paper_day => '日計畫';

  @override
  String get paper_week => '週計畫';

  @override
  String get paper_month => '月計畫';

  @override
  String get paper_engineering => '工程紙';

  @override
  String get paper_isometric => '等角';

  @override
  String get paper_hex => '六邊形';

  @override
  String get paper_music_staff => '五線譜';

  @override
  String get paper_music_tab => '六線譜';

  @override
  String get paper_music_staffTab => '五線譜和六線譜';

  @override
  String get paperGroup_basic => '基本';

  @override
  String get paperGroup_writing => '書寫';

  @override
  String get paperGroup_planner => '計畫本';

  @override
  String get paperGroup_technical => '工程製圖';

  @override
  String get paperGroup_music => '音樂';

  @override
  String get paperColor_white => '白色';

  @override
  String get paperColor_cream => '米白色';

  @override
  String get paperColor_yellow => '黃色';

  @override
  String get paperColor_dark => '深色';

  @override
  String get paperSize_a4 => 'A4';

  @override
  String get paperSize_letter => 'Letter';

  @override
  String get paperSize_a5 => 'A5';

  @override
  String get paperSize_pocket => '手機';

  @override
  String get cover_plain => '素色';

  @override
  String get cover_linen => '亞麻';

  @override
  String get cover_ribbon => '緞帶';

  @override
  String get cover_marble => '大理石';

  @override
  String get cover_bands => '條紋';

  @override
  String get cover_circles => '圓形';

  @override
  String get cover_sunrise => '日出';

  @override
  String get cover_mountains => '山巒';

  @override
  String get cover_tiles => '方塊';

  @override
  String get cover_terrazzo => '磨石子';

  @override
  String get cover_waves => '波浪';

  @override
  String get cover_constellation => '星座';

  @override
  String get cover_halftone => '圓點';

  @override
  String get cover_chevron => '鋸齒';

  @override
  String get coverGroup_plain => '素色';

  @override
  String get coverGroup_geometric => '幾何';

  @override
  String get coverGroup_pattern => '花紋';

  @override
  String get notebookNewTitle => '新增筆記本';

  @override
  String get notebookNameLabel => '名稱';

  @override
  String get notebookCoverTab => '封面';

  @override
  String get notebookPaperTab => '紙張';

  @override
  String get notebookCreate => '建立';

  @override
  String get notebookNoCover => '無封面';

  @override
  String get notebookColorLabel => '顏色';

  @override
  String get notebookSizeLabel => '大小';

  @override
  String get notebookOrientationLabel => '方向';

  @override
  String get notebookPortrait => '直向';

  @override
  String get notebookLandscape => '橫向';

  @override
  String get notebookPaperColorLabel => '紙張顏色';

  @override
  String get notebookPreviewLabel => '封面和第一頁的預覽';

  @override
  String get notebookLikeThisPage => '和這一頁相同';

  @override
  String get addPageFromPdf => '來自 PDF';

  @override
  String get addPageFromPhotos => '來自照片';

  @override
  String get notebookPagesTitle => '頁面';

  @override
  String get notebookContentsTab => '目錄';

  @override
  String notebookPageCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String notebookPageOf(int index, int count) {
    return '第 $index 頁，共 $count 頁';
  }

  @override
  String notebookPageNumber(int number) {
    return '第 $number 頁';
  }

  @override
  String get notebookCurrentPage => '目前頁面';

  @override
  String get notebookPageMenuLabel => '頁面選項';

  @override
  String get notebookPageTitleHint => '顯示在頁面清單中，搜尋也能找到。留空即可移除。';

  @override
  String get notebookMoveEarlier => '往前移一頁';

  @override
  String get notebookMoveLater => '往後移一頁';

  @override
  String get notebookReorderHint => '拖移以重新排序';

  @override
  String get cancelLabel => '取消';

  @override
  String get okLabel => '好';

  @override
  String get searchHint => '搜尋';

  @override
  String get clearTextLabel => '清除文字';

  @override
  String get dismissNoticeLabel => '關閉';

  @override
  String get libraryFilterAll => '全部';

  @override
  String get libraryGroupBusiness => '商務';

  @override
  String get libraryGroupEngineering => '工程';

  @override
  String get libraryGroupDesign => '設計';

  @override
  String get library_bpmn => 'BPMN';

  @override
  String get library_ui => '線框圖';

  @override
  String get library_elec => '電氣';

  @override
  String get library_logic => '邏輯閘';

  @override
  String get library_pid => '製程 (P&ID)';

  @override
  String get library_plan => '平面圖';

  @override
  String get shape_bpmn_startEvent => '開始事件';

  @override
  String get shape_bpmn_startMessage => '訊息開始事件';

  @override
  String get shape_bpmn_startTimer => '計時器開始事件';

  @override
  String get shape_bpmn_startError => '錯誤開始事件';

  @override
  String get shape_bpmn_intermediateEvent => '中間事件';

  @override
  String get shape_bpmn_intermediateMessageCatch => '訊息捕捉事件';

  @override
  String get shape_bpmn_intermediateMessageThrow => '訊息拋出事件';

  @override
  String get shape_bpmn_intermediateTimer => '計時器事件';

  @override
  String get shape_bpmn_intermediateError => '錯誤邊界事件';

  @override
  String get shape_bpmn_endEvent => '結束事件';

  @override
  String get shape_bpmn_endMessage => '訊息結束事件';

  @override
  String get shape_bpmn_endError => '錯誤結束事件';

  @override
  String get shape_bpmn_task => '任務';

  @override
  String get shape_bpmn_userTask => '使用者任務';

  @override
  String get shape_bpmn_serviceTask => '服務任務';

  @override
  String get shape_bpmn_subProcess => '子流程';

  @override
  String get shape_bpmn_exclusiveGateway => '互斥閘道';

  @override
  String get shape_bpmn_parallelGateway => '平行閘道';

  @override
  String get shape_bpmn_inclusiveGateway => '包容閘道';

  @override
  String get shape_bpmn_eventGateway => '事件閘道';

  @override
  String get shape_bpmn_dataObject => '資料物件';

  @override
  String get shape_bpmn_dataStore => '資料儲存';

  @override
  String get shape_bpmn_pool => '集區';

  @override
  String get shape_bpmn_lane => '泳道';

  @override
  String get shape_bpmn_annotation => '文字註解';

  @override
  String get shape_ui_phone => '手機';

  @override
  String get shape_ui_browser => '瀏覽器視窗';

  @override
  String get shape_ui_card => '卡片';

  @override
  String get shape_ui_modal => '互動視窗';

  @override
  String get shape_ui_button => '按鈕';

  @override
  String get shape_ui_textField => '文字欄位';

  @override
  String get shape_ui_dropdown => '下拉式選單';

  @override
  String get shape_ui_checkbox => '核取方塊';

  @override
  String get shape_ui_radio => '選項按鈕';

  @override
  String get shape_ui_toggle => '切換開關';

  @override
  String get shape_ui_slider => '滑桿';

  @override
  String get shape_ui_image => '圖片';

  @override
  String get shape_ui_icon => '圖示';

  @override
  String get shape_ui_navBar => '導覽列';

  @override
  String get shape_ui_tabBar => '標籤列';

  @override
  String get shape_ui_listItem => '清單項目';

  @override
  String get shape_elec_resistor => '電阻器';

  @override
  String get shape_elec_resistorAnsi => '電阻器 (ANSI)';

  @override
  String get shape_elec_variableResistor => '可變電阻器';

  @override
  String get shape_elec_capacitor => '電容器';

  @override
  String get shape_elec_capacitorPolarized => '極性電容器';

  @override
  String get shape_elec_inductor => '電感器';

  @override
  String get shape_elec_diode => '二極體';

  @override
  String get shape_elec_led => 'LED';

  @override
  String get shape_elec_zener => '齊納二極體';

  @override
  String get shape_elec_npn => 'NPN 電晶體';

  @override
  String get shape_elec_pnp => 'PNP 電晶體';

  @override
  String get shape_elec_nmos => 'N 通道 MOSFET';

  @override
  String get shape_elec_pmos => 'P 通道 MOSFET';

  @override
  String get shape_elec_opAmp => '運算放大器';

  @override
  String get shape_elec_ground => '接地';

  @override
  String get shape_elec_chassisGround => '機殼接地';

  @override
  String get shape_elec_battery => '電池';

  @override
  String get shape_elec_dcSource => '直流電壓源';

  @override
  String get shape_elec_acSource => '交流電源';

  @override
  String get shape_elec_currentSource => '電流源';

  @override
  String get shape_elec_dependentVoltage => '相依電壓源';

  @override
  String get shape_elec_dependentCurrent => '相依電流源';

  @override
  String get shape_elec_voltmeter => '電壓表';

  @override
  String get shape_elec_ammeter => '電流表';

  @override
  String get shape_elec_switch => '開關 (SPST)';

  @override
  String get shape_elec_pushButton => '按鈕開關';

  @override
  String get shape_elec_fuse => '保險絲';

  @override
  String get shape_elec_lamp => '燈';

  @override
  String get shape_elec_motor => '馬達';

  @override
  String get shape_elec_transformer => '變壓器';

  @override
  String get shape_elec_speaker => '揚聲器';

  @override
  String get shape_elec_microphone => '麥克風';

  @override
  String get shape_elec_antenna => '天線';

  @override
  String get shape_elec_junction => '接點';

  @override
  String get shape_elec_terminal => '端子';

  @override
  String get shape_logic_and => '及閘 (AND)';

  @override
  String get shape_logic_or => '或閘 (OR)';

  @override
  String get shape_logic_not => '反閘 (NOT)';

  @override
  String get shape_logic_nand => '反及閘 (NAND)';

  @override
  String get shape_logic_nor => '反或閘 (NOR)';

  @override
  String get shape_logic_xor => '互斥或閘 (XOR)';

  @override
  String get shape_logic_xnor => '反互斥或閘 (XNOR)';

  @override
  String get shape_logic_buffer => '緩衝器';

  @override
  String get shape_logic_dFlipFlop => 'D 型正反器';

  @override
  String get shape_logic_jkFlipFlop => 'JK 正反器';

  @override
  String get shape_logic_mux2 => '2:1 多工器';

  @override
  String get shape_logic_decoder => '解碼器';

  @override
  String get shape_logic_clock => '時脈源';

  @override
  String get shape_logic_inputPin => '輸入接腳';

  @override
  String get shape_logic_outputPin => '輸出接腳';

  @override
  String get shape_pid_tank => '儲槽';

  @override
  String get shape_pid_verticalDrum => '立式槽';

  @override
  String get shape_pid_horizontalDrum => '臥式槽';

  @override
  String get shape_pid_column => '塔槽';

  @override
  String get shape_pid_centrifugalPump => '離心泵';

  @override
  String get shape_pid_compressor => '壓縮機';

  @override
  String get shape_pid_heatExchanger => '殼管式熱交換器';

  @override
  String get shape_pid_filter => '過濾器';

  @override
  String get shape_pid_agitator => '攪拌器';

  @override
  String get shape_pid_gateValve => '閘閥';

  @override
  String get shape_pid_globeValve => '球形閥';

  @override
  String get shape_pid_checkValve => '止回閥';

  @override
  String get shape_pid_ballValve => '球閥';

  @override
  String get shape_pid_controlValve => '控制閥';

  @override
  String get shape_pid_reliefValve => '釋壓閥';

  @override
  String get shape_pid_instrumentField => '現場儀表';

  @override
  String get shape_pid_instrumentPanel => '盤面儀表';

  @override
  String get shape_pid_instrumentDcs => 'DCS 功能';

  @override
  String get shape_plan_wall => '牆';

  @override
  String get shape_plan_column => '柱';

  @override
  String get shape_plan_door => '門';

  @override
  String get shape_plan_doubleDoor => '雙開門';

  @override
  String get shape_plan_slidingDoor => '拉門';

  @override
  String get shape_plan_window => '窗';

  @override
  String get shape_plan_stairs => '樓梯';

  @override
  String get shape_plan_table => '桌子';

  @override
  String get shape_plan_chair => '椅子';

  @override
  String get shape_plan_bed => '床';

  @override
  String get shape_plan_sofa => '沙發';

  @override
  String get shape_plan_toilet => '馬桶';

  @override
  String get shape_plan_sink => '洗手台';

  @override
  String get shape_plan_bathtub => '浴缸';

  @override
  String get shape_plan_counter => '廚房檯面';

  @override
  String get shape_plan_dimension => '尺寸線';

  @override
  String notebookPageAdded(int number) {
    return '已加入第 $number 頁';
  }

  @override
  String get allInkColorsLabel => '所有顏色';

  @override
  String get presentLeaveLabel => '結束';

  @override
  String get presentLeaveTooltip => '停止簡報';

  @override
  String get presentShowAll => '顯示全部';

  @override
  String get presentPointerLabel => '指示筆';

  @override
  String get savedPensLabel => '已儲存的筆';

  @override
  String get savePenLabel => '儲存這支筆';

  @override
  String get savedPensFullLabel => '移除一支後才能儲存另一支。';

  @override
  String savedPenName(String brush, String size) {
    return '$brush $size';
  }

  @override
  String removeSavedPenLabel(String pen) {
    return '移除$pen';
  }

  @override
  String get customColorLabel => '自訂顏色';

  @override
  String get colorHueLabel => '色相';

  @override
  String get colorShadeLabel => '飽和度和亮度';

  @override
  String get colorCodeLabel => '顏色代碼';

  @override
  String get useColorLabel => '使用';

  @override
  String get eraserSmallLabel => '小號橡皮擦';

  @override
  String get eraserMediumLabel => '中號橡皮擦';

  @override
  String get eraserLargeLabel => '大號橡皮擦';

  @override
  String get eraserModeLabel => '擦除內容';

  @override
  String get eraserPartLabel => '僅擦過的部分';

  @override
  String get eraserWholeLabel => '整條筆畫';

  @override
  String get eraserHighlighterLabel => '僅螢光筆';

  @override
  String get cmd_tool_wire => '導線';

  @override
  String get writingBoxLabel => '放大書寫框';

  @override
  String get writingBoxDetail => '大字書寫，小字呈現';

  @override
  String get writingBoxCloseLabel => '關閉放大書寫框';

  @override
  String get writingBackLabel => '向左移動';

  @override
  String get writingForwardLabel => '向右移動';

  @override
  String get writingPreviousLineLabel => '上一行';

  @override
  String get writingNextLineLabel => '下一行';

  @override
  String get writingMoveLabel => '移動放大書寫框';
}
