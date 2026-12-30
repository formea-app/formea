// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'board_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class BoardL10nVi extends BoardL10n {
  BoardL10nVi([String locale = 'vi']) : super(locale);

  @override
  String get toolsLabel => 'Công cụ';

  @override
  String get allShapes => 'Tất cả hình…';

  @override
  String get searchShapesHint => 'Tìm hình';

  @override
  String get clearSearch => 'Xóa tìm kiếm';

  @override
  String noShapesFound(String query) {
    return 'Không có hình nào khớp với “$query”';
  }

  @override
  String librarySectionShow(String library) {
    return 'Hiện $library';
  }

  @override
  String librarySectionHide(String library) {
    return 'Ẩn $library';
  }

  @override
  String get brushPen => 'Bút';

  @override
  String get brushMarker => 'Bút dạ';

  @override
  String get brushHighlighter => 'Bút dạ quang';

  @override
  String get brushPencil => 'Bút chì';

  @override
  String penSizeLabel(String size) {
    return 'Cỡ $size';
  }

  @override
  String colorLabel(String hex) {
    return 'Màu $hex';
  }

  @override
  String get noColorLabel => 'Không có';

  @override
  String get mixedValue => 'Hỗn hợp';

  @override
  String get fillLabel => 'Tô nền';

  @override
  String get fillTintsLabel => 'Màu nhạt';

  @override
  String get strokeLabel => 'Nét';

  @override
  String get strokeStyleLabel => 'Kiểu nét';

  @override
  String get strokeNoneLabel => 'Không có nét';

  @override
  String get dashSolid => 'Liền';

  @override
  String get dashDashed => 'Gạch';

  @override
  String get dashDotted => 'Chấm';

  @override
  String get dashDashDot => 'Gạch chấm';

  @override
  String get strokeWidthLabel => 'Độ dày';

  @override
  String get strokeColorLabel => 'Màu nét';

  @override
  String get textLabel => 'Văn bản';

  @override
  String get textColorLabel => 'Màu chữ';

  @override
  String get fontSizeLabel => 'Cỡ chữ';

  @override
  String get textAlignLabel => 'Căn chỉnh';

  @override
  String get moreLabel => 'Thêm';

  @override
  String get routeLabel => 'Đường đi';

  @override
  String get startMarkerLabel => 'Đầu';

  @override
  String get endMarkerLabel => 'Cuối';

  @override
  String get inkColorLabel => 'Màu mực';

  @override
  String get inkSizeLabel => 'Độ dày';

  @override
  String get opacityLabel => 'Độ mờ đục';

  @override
  String get shadowLabel => 'Bóng';

  @override
  String get markerNone => 'Không có';

  @override
  String get markerArrow => 'Mũi tên';

  @override
  String get markerArrowOpen => 'Mũi tên hở';

  @override
  String get markerTriangle => 'Tam giác';

  @override
  String get markerTriangleOpen => 'Tam giác rỗng';

  @override
  String get markerDiamond => 'Hình thoi';

  @override
  String get markerDiamondOpen => 'Hình thoi rỗng';

  @override
  String get markerCircle => 'Hình tròn';

  @override
  String get markerCircleOpen => 'Hình tròn rỗng';

  @override
  String get markerBar => 'Vạch';

  @override
  String get markerCrowOne => 'Đúng một';

  @override
  String get markerCrowMany => 'Nhiều';

  @override
  String get markerCrowOneOrMany => 'Một hoặc nhiều';

  @override
  String get markerCrowZeroOrOne => 'Không hoặc một';

  @override
  String get markerCrowZeroOrMany => 'Không hoặc nhiều';

  @override
  String get markerSlash => 'Luồng mặc định';

  @override
  String get inspectorTitle => 'Thuộc tính';

  @override
  String get tabStyle => 'Kiểu';

  @override
  String get tabText => 'Văn bản';

  @override
  String get tabArrange => 'Sắp xếp';

  @override
  String get pageSettingsTitle => 'Trang';

  @override
  String get pageBackgroundLabel => 'Nền';

  @override
  String get pageBackgroundPaper => 'Giấy';

  @override
  String get gridStyleLabel => 'Lưới';

  @override
  String get gridDots => 'Chấm';

  @override
  String get gridLines => 'Đường kẻ';

  @override
  String get gridNone => 'Không có';

  @override
  String get gridSizeLabel => 'Cỡ lưới';

  @override
  String get showGridLabel => 'Hiện lưới';

  @override
  String get snapLabel => 'Bám vào lưới';

  @override
  String get fontLabel => 'Phông chữ';

  @override
  String get textStyleLabel => 'Kiểu';

  @override
  String get vAlignLabel => 'Vị trí dọc';

  @override
  String get vAlignTop => 'Trên';

  @override
  String get vAlignMiddle => 'Giữa';

  @override
  String get vAlignBottom => 'Dưới';

  @override
  String get paddingLabel => 'Khoảng đệm';

  @override
  String get textFitLabel => 'Vừa khung';

  @override
  String get fitNone => 'Cố định';

  @override
  String get fitGrow => 'Mở rộng';

  @override
  String get fitShrink => 'Thu nhỏ chữ';

  @override
  String get fitFill => 'Chữ ngắn lấp đầy giấy nhớ';

  @override
  String get positionLabel => 'Vị trí';

  @override
  String get sizeLabel => 'Kích thước';

  @override
  String get fieldX => 'X';

  @override
  String get fieldY => 'Y';

  @override
  String get fieldWidth => 'R';

  @override
  String get fieldHeight => 'C';

  @override
  String get rotationLabel => 'Góc xoay';

  @override
  String get alignLabel => 'Căn';

  @override
  String get distributeLabel => 'Phân bố';

  @override
  String get orderLabel => 'Thứ tự';

  @override
  String get transformLabel => 'Lật và xoay';

  @override
  String get groupingLabel => 'Nhóm và khóa';

  @override
  String get editSectionLabel => 'Sửa';

  @override
  String get lockedSelectionHint =>
      'Phần đã chọn đang bị khóa. Hãy mở khóa để đổi kiểu.';

  @override
  String get zoomMenuLabel => 'Thu phóng';

  @override
  String get backToContent => 'Quay lại nội dung';

  @override
  String get profileLabel => 'Chế độ làm việc';

  @override
  String get profileBoard => 'Bảng';

  @override
  String get profileDiagram => 'Sơ đồ';

  @override
  String get profileSketch => 'Phác thảo';

  @override
  String get profileNotebook => 'Sổ tay';

  @override
  String get librariesToggle => 'Thư viện hình';

  @override
  String get inspectorToggle => 'Thuộc tính';

  @override
  String get menuLabel => 'Menu';

  @override
  String get closeLabel => 'Đóng';

  @override
  String get keyDelete => 'Delete';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keySpace => 'Phím cách';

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
  String get cmd_edit_undo => 'Hoàn tác';

  @override
  String get cmd_edit_redo => 'Làm lại';

  @override
  String get cmd_edit_cut => 'Cắt';

  @override
  String get cmd_edit_copy => 'Sao chép';

  @override
  String get cmd_edit_paste => 'Dán';

  @override
  String get cmd_edit_duplicate => 'Nhân bản';

  @override
  String get cmd_edit_delete => 'Xóa';

  @override
  String get cmd_edit_selectAll => 'Chọn tất cả';

  @override
  String get cmd_edit_deselect => 'Bỏ chọn';

  @override
  String get cmd_edit_selectParent => 'Chọn nhóm';

  @override
  String get cmd_edit_editText => 'Sửa văn bản';

  @override
  String get cmd_insert_shape => 'Hình';

  @override
  String get cmd_insert_sticky => 'Giấy nhớ';

  @override
  String get cmd_insert_text => 'Hộp văn bản';

  @override
  String get cmd_insert_line => 'Đường thẳng';

  @override
  String get cmd_insert_arrow => 'Mũi tên';

  @override
  String get cmd_insert_connector => 'Đường nối';

  @override
  String get cmd_insert_image => 'Hình ảnh';

  @override
  String get cmd_arrange_bringForward => 'Đưa lên trước';

  @override
  String get cmd_arrange_bringToFront => 'Đưa lên trên cùng';

  @override
  String get cmd_arrange_sendBackward => 'Đưa xuống sau';

  @override
  String get cmd_arrange_sendToBack => 'Đưa xuống dưới cùng';

  @override
  String get cmd_arrange_group => 'Nhóm';

  @override
  String get cmd_arrange_ungroup => 'Bỏ nhóm';

  @override
  String get cmd_arrange_lock => 'Khóa';

  @override
  String get cmd_arrange_unlockAll => 'Mở khóa tất cả';

  @override
  String get cmd_arrange_alignLeft => 'Căn mép trái';

  @override
  String get cmd_arrange_alignCenter => 'Căn giữa theo chiều ngang';

  @override
  String get cmd_arrange_alignRight => 'Căn mép phải';

  @override
  String get cmd_arrange_alignTop => 'Căn mép trên';

  @override
  String get cmd_arrange_alignMiddle => 'Căn giữa theo chiều dọc';

  @override
  String get cmd_arrange_alignBottom => 'Căn mép dưới';

  @override
  String get cmd_arrange_distributeH => 'Phân bố theo chiều ngang';

  @override
  String get cmd_arrange_distributeV => 'Phân bố theo chiều dọc';

  @override
  String get cmd_arrange_flipH => 'Lật ngang';

  @override
  String get cmd_arrange_flipV => 'Lật dọc';

  @override
  String get cmd_arrange_rotateCW => 'Xoay phải';

  @override
  String get cmd_arrange_rotateCCW => 'Xoay trái';

  @override
  String get cmd_format_bold => 'Đậm';

  @override
  String get cmd_format_italic => 'Nghiêng';

  @override
  String get cmd_format_underline => 'Gạch chân';

  @override
  String get cmd_format_strike => 'Gạch ngang';

  @override
  String get cmd_format_bigger => 'Chữ to hơn';

  @override
  String get cmd_format_smaller => 'Chữ nhỏ hơn';

  @override
  String get cmd_format_alignLeft => 'Căn chữ trái';

  @override
  String get cmd_format_alignCenter => 'Căn chữ giữa';

  @override
  String get cmd_format_alignRight => 'Căn chữ phải';

  @override
  String get cmd_format_copyStyle => 'Sao chép kiểu';

  @override
  String get cmd_format_pasteStyle => 'Dán kiểu';

  @override
  String get cmd_connector_straight => 'Thẳng';

  @override
  String get cmd_connector_elbow => 'Gấp khúc';

  @override
  String get cmd_connector_curve => 'Cong';

  @override
  String get cmd_connector_cycleRoute => 'Đổi đường đi';

  @override
  String get cmd_connector_reverse => 'Đảo chiều';

  @override
  String get cmd_connector_clearWaypoints => 'Xóa điểm trung gian';

  @override
  String get cmd_view_zoomIn => 'Phóng to';

  @override
  String get cmd_view_zoomOut => 'Thu nhỏ';

  @override
  String get cmd_view_actualSize => 'Kích thước thật';

  @override
  String get cmd_view_zoomToFit => 'Vừa màn hình';

  @override
  String get cmd_view_zoomToSelection => 'Phóng đến phần đã chọn';

  @override
  String get cmd_view_lockZoom => 'Khóa thu phóng';

  @override
  String get cmd_view_toggleGrid => 'Hiện lưới';

  @override
  String get cmd_view_toggleSnap => 'Bám vào lưới';

  @override
  String get cmd_view_toggleGuides => 'Đường gióng';

  @override
  String get cmd_view_toggleConnectorMode => 'Nối nhanh';

  @override
  String get cmd_tool_select => 'Chọn';

  @override
  String get cmd_tool_hand => 'Bàn tay';

  @override
  String get cmd_tool_connector => 'Đường nối';

  @override
  String get cmd_tool_text => 'Văn bản';

  @override
  String get cmd_tool_pen => 'Bút';

  @override
  String get cmd_tool_eraser => 'Tẩy';

  @override
  String get cmd_tool_shape => 'Hình';

  @override
  String get cmd_page_add => 'Thêm trang';

  @override
  String get cmd_page_addFromPdf => 'Trang từ tệp PDF…';

  @override
  String get cmd_page_addFromPictures => 'Trang từ hình ảnh…';

  @override
  String get cmd_page_delete => 'Xóa trang';

  @override
  String get cmd_page_clear => 'Dọn sạch trang';

  @override
  String get clearPageConfirmTitle => 'Xóa mọi thứ trên trang này?';

  @override
  String get clearPageConfirmMessage =>
      'Bạn có thể lấy lại tất cả bằng Hoàn tác.';

  @override
  String get pageClearedNotice => 'Đã dọn sạch trang';

  @override
  String elementsDeletedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã xóa $count phần tử',
    );
    return '$_temp0';
  }

  @override
  String get cmd_page_goToLinked => 'Đến trang được liên kết';

  @override
  String get cmd_page_next => 'Trang sau';

  @override
  String get cmd_page_previous => 'Trang trước';

  @override
  String get cmd_layer_add => 'Thêm lớp';

  @override
  String get cmd_page_setBackground => 'Nền trang';

  @override
  String get cmd_page_setGrid => 'Kiểu lưới';

  @override
  String get cmd_page_setGridSize => 'Cỡ lưới';

  @override
  String get cmd_page_duplicate => 'Nhân bản trang';

  @override
  String get cmd_page_move => 'Di chuyển trang';

  @override
  String get cmd_page_rename => 'Đổi tên trang';

  @override
  String get cmd_page_setTitle => 'Tiêu đề trang';

  @override
  String get pageDeletedNotice => 'Đã xóa trang';

  @override
  String get findHint => 'Tìm trong tài liệu này';

  @override
  String get findPrevious => 'Kết quả trước';

  @override
  String get findNext => 'Kết quả tiếp theo';

  @override
  String get findClose => 'Đóng tìm kiếm';

  @override
  String get findNone => 'Không có kết quả';

  @override
  String get findSkipsHandwriting => 'Chữ viết tay không được tìm.';

  @override
  String get findMayMissHandwriting =>
      'Một phần chữ viết tay có thể chưa được nhận ra.';

  @override
  String findInPageTitle(int number) {
    return 'Trong tiêu đề trang $number';
  }

  @override
  String get findReading => 'Đang tìm trong các trang…';

  @override
  String findMatchOf(int current, int count) {
    return 'Kết quả $current trên $count';
  }

  @override
  String get cmd_page_setPaper => 'Đổi giấy';

  @override
  String get cmd_page_goTo => 'Đến trang';

  @override
  String get cmd_view_fitWidth => 'Vừa chiều rộng';

  @override
  String get cmd_view_fitPage => 'Hiện cả trang giấy';

  @override
  String get library_basic => 'Hình cơ bản';

  @override
  String get library_note => 'Giấy nhớ';

  @override
  String get library_flow => 'Lưu đồ';

  @override
  String get library_uml => 'UML';

  @override
  String get library_er => 'Thực thể quan hệ';

  @override
  String get library_net => 'Mạng và hạ tầng';

  @override
  String get library_c4 => 'Mô hình C4';

  @override
  String get shape_basic_rect => 'Hình chữ nhật';

  @override
  String get shape_basic_roundRect => 'Hình chữ nhật bo góc';

  @override
  String get shape_basic_ellipse => 'Hình elip';

  @override
  String get shape_basic_triangle => 'Tam giác';

  @override
  String get shape_basic_rightTriangle => 'Tam giác vuông';

  @override
  String get shape_basic_diamond => 'Hình thoi';

  @override
  String get shape_basic_parallelogram => 'Hình bình hành';

  @override
  String get shape_basic_trapezoid => 'Hình thang';

  @override
  String get shape_basic_pentagon => 'Ngũ giác';

  @override
  String get shape_basic_hexagon => 'Lục giác';

  @override
  String get shape_basic_octagon => 'Bát giác';

  @override
  String get shape_basic_star => 'Ngôi sao';

  @override
  String get shape_basic_arrow => 'Mũi tên khối';

  @override
  String get shape_basic_doubleArrow => 'Mũi tên hai chiều';

  @override
  String get shape_basic_chevron => 'Mũi tên chữ V';

  @override
  String get shape_basic_cross => 'Dấu cộng';

  @override
  String get shape_basic_callout => 'Bong bóng thoại';

  @override
  String get shape_basic_cloud => 'Đám mây';

  @override
  String get shape_basic_cylinder => 'Hình trụ';

  @override
  String get shape_basic_cube => 'Hình lập phương';

  @override
  String get shape_basic_bracketLeft => 'Ngoặc vuông trái';

  @override
  String get shape_basic_bracketRight => 'Ngoặc vuông phải';

  @override
  String get shape_basic_braceLeft => 'Ngoặc nhọn trái';

  @override
  String get shape_basic_braceRight => 'Ngoặc nhọn phải';

  @override
  String get shape_basic_text => 'Văn bản';

  @override
  String get shape_note_sticky => 'Giấy nhớ';

  @override
  String get shape_flow_process => 'Xử lý';

  @override
  String get shape_flow_decision => 'Quyết định';

  @override
  String get shape_flow_terminator => 'Bắt đầu / kết thúc';

  @override
  String get shape_flow_data => 'Dữ liệu';

  @override
  String get shape_flow_document => 'Tài liệu';

  @override
  String get shape_flow_multiDocument => 'Nhiều tài liệu';

  @override
  String get shape_flow_predefinedProcess => 'Xử lý định sẵn';

  @override
  String get shape_flow_manualInput => 'Nhập thủ công';

  @override
  String get shape_flow_preparation => 'Chuẩn bị';

  @override
  String get shape_flow_database => 'Cơ sở dữ liệu';

  @override
  String get shape_flow_storedData => 'Dữ liệu lưu trữ';

  @override
  String get shape_flow_internalStorage => 'Bộ nhớ trong';

  @override
  String get shape_flow_display => 'Hiển thị';

  @override
  String get shape_flow_delay => 'Trì hoãn';

  @override
  String get shape_flow_manualOperation => 'Thao tác thủ công';

  @override
  String get shape_flow_connector => 'Điểm nối';

  @override
  String get shape_flow_offPage => 'Nối sang trang khác';

  @override
  String get shape_flow_merge => 'Gộp';

  @override
  String get shape_flow_or => 'Hoặc';

  @override
  String get shape_flow_summing => 'Điểm cộng';

  @override
  String get shape_flow_card => 'Thẻ';

  @override
  String get shape_flow_annotation => 'Chú thích';

  @override
  String get shape_uml_class => 'Lớp';

  @override
  String get shape_uml_interface => 'Giao diện';

  @override
  String get shape_uml_package => 'Gói';

  @override
  String get shape_uml_note => 'Ghi chú';

  @override
  String get shape_uml_actor => 'Tác nhân';

  @override
  String get shape_uml_useCase => 'Ca sử dụng';

  @override
  String get shape_uml_component => 'Thành phần';

  @override
  String get shape_uml_node => 'Nút';

  @override
  String get shape_uml_artifact => 'Artifact';

  @override
  String get shape_uml_object => 'Đối tượng';

  @override
  String get shape_uml_lifeline => 'Đường sống';

  @override
  String get shape_uml_activation => 'Kích hoạt';

  @override
  String get shape_uml_state => 'Trạng thái';

  @override
  String get shape_uml_initial => 'Trạng thái đầu';

  @override
  String get shape_uml_final => 'Trạng thái cuối';

  @override
  String get shape_uml_choice => 'Lựa chọn';

  @override
  String get shape_uml_fork => 'Phân nhánh / hợp nhất';

  @override
  String get shape_uml_frame => 'Khung';

  @override
  String get shape_uml_boundary => 'Biên';

  @override
  String get shape_uml_control => 'Điều khiển';

  @override
  String get shape_uml_entity => 'Thực thể';

  @override
  String get shape_uml_providedInterface => 'Giao diện cung cấp';

  @override
  String get shape_uml_requiredInterface => 'Giao diện yêu cầu';

  @override
  String get shape_er_entity => 'Thực thể';

  @override
  String get shape_er_weakEntity => 'Thực thể yếu';

  @override
  String get shape_er_attribute => 'Thuộc tính';

  @override
  String get shape_er_keyAttribute => 'Thuộc tính khóa';

  @override
  String get shape_er_relationship => 'Mối quan hệ';

  @override
  String get shape_er_weakRelationship => 'Mối quan hệ yếu';

  @override
  String get shape_er_associativeEntity => 'Thực thể kết hợp';

  @override
  String get shape_er_multivaluedAttribute => 'Thuộc tính đa trị';

  @override
  String get shape_er_derivedAttribute => 'Thuộc tính dẫn xuất';

  @override
  String get shape_er_specialization => 'Chuyên biệt hóa';

  @override
  String get shape_er_constraint => 'Tách rời hoặc chồng lấp';

  @override
  String get shape_net_server => 'Máy chủ';

  @override
  String get shape_net_database => 'Cơ sở dữ liệu';

  @override
  String get shape_net_client => 'Máy tính bàn';

  @override
  String get shape_net_laptop => 'Laptop';

  @override
  String get shape_net_mobile => 'Điện thoại';

  @override
  String get shape_net_tablet => 'Máy tính bảng';

  @override
  String get shape_net_browser => 'Trình duyệt';

  @override
  String get shape_net_user => 'Người dùng';

  @override
  String get shape_net_users => 'Nhóm người dùng';

  @override
  String get shape_net_cloud => 'Đám mây';

  @override
  String get shape_net_internet => 'Internet';

  @override
  String get shape_net_router => 'Bộ định tuyến';

  @override
  String get shape_net_switch => 'Bộ chuyển mạch';

  @override
  String get shape_net_firewall => 'Tường lửa';

  @override
  String get shape_net_loadBalancer => 'Bộ cân bằng tải';

  @override
  String get shape_net_gateway => 'Cổng API';

  @override
  String get shape_net_queue => 'Hàng đợi';

  @override
  String get shape_net_storage => 'Kho lưu trữ (bucket)';

  @override
  String get shape_net_cache => 'Bộ nhớ đệm';

  @override
  String get shape_net_function => 'Hàm';

  @override
  String get shape_net_container => 'Container';

  @override
  String get shape_net_service => 'Dịch vụ';

  @override
  String get shape_net_cdn => 'CDN';

  @override
  String get shape_net_dns => 'DNS';

  @override
  String get shape_net_vm => 'Máy ảo';

  @override
  String get shape_net_zone => 'Vùng';

  @override
  String get shape_c4_person => 'Người';

  @override
  String get shape_c4_system => 'Hệ thống phần mềm';

  @override
  String get shape_c4_externalSystem => 'Hệ thống bên ngoài';

  @override
  String get shape_c4_container => 'Container';

  @override
  String get shape_c4_component => 'Thành phần';

  @override
  String get shape_c4_database => 'Cơ sở dữ liệu';

  @override
  String get shape_c4_boundary => 'Biên';

  @override
  String get sheetHandleLabel => 'Kéo để đổi kích thước, kéo xuống để đóng';

  @override
  String get insertLabel => 'Chèn';

  @override
  String get insertShapeLabel => 'Hình…';

  @override
  String get insertPhotosLabel => 'Ảnh';

  @override
  String get insertPictureFileLabel => 'Hình ảnh từ tệp…';

  @override
  String get insertCameraLabel => 'Chụp ảnh';

  @override
  String get backLabel => 'Quay lại';

  @override
  String get formatTitle => 'Định dạng';

  @override
  String get styleClipboardLabel => 'Sao chép và dán kiểu';

  @override
  String get doneLabel => 'Xong';

  @override
  String get pagesAndLayersLabel => 'Trang và lớp';

  @override
  String get drawWithFingerLabel => 'Vẽ bằng ngón tay';

  @override
  String get restHandLabel => 'Tì tay khi viết';

  @override
  String get restHandDetail =>
      'Để di chuyển trang, hãy chọn công cụ Chọn trước.';

  @override
  String get cmd_edit_pasteHere => 'Dán vào đây';

  @override
  String get cmd_view_zoomTo50 => 'Thu phóng 50%';

  @override
  String get cmd_view_zoomTo200 => 'Thu phóng 200%';

  @override
  String get cmd_edit_selectSameKind => 'Chọn tất cả cùng loại';

  @override
  String get cmd_edit_addLink => 'Thêm liên kết…';

  @override
  String get cmd_edit_openLink => 'Mở liên kết…';

  @override
  String get cmd_tool_lasso => 'Khoanh chọn';

  @override
  String get moreShapes => 'Thêm hình khác…';

  @override
  String get moreShapesTooltip =>
      'Thêm thư viện biểu tượng và xem mọi thư viện';

  @override
  String addIconsOf(String name) {
    return 'Thêm biểu tượng $name';
  }

  @override
  String get library_custom => 'Hình của tôi';

  @override
  String get myShapesEmpty =>
      'Hình của riêng bạn, do AI vẽ hoặc tải lên, sẽ hiện ở đây.';

  @override
  String get myShapesCreateWithAi => 'Tạo hình bằng AI';

  @override
  String get myShapesUpload => 'Tải hình lên…';

  @override
  String get myShapesManage => 'Đổi tên hoặc gỡ…';

  @override
  String get libraryGroupGeneral => 'Chung';

  @override
  String get libraryGroupSoftware => 'Phần mềm';

  @override
  String get libraryGroupNetwork => 'Mạng';

  @override
  String get libraryGroupCloud => 'Đám mây';

  @override
  String get paper_blank => 'Trơn';

  @override
  String get paper_dots => 'Chấm';

  @override
  String get paper_grid_small => 'Ô nhỏ';

  @override
  String get paper_grid_large => 'Ô lớn';

  @override
  String get paper_ruled_narrow => 'Kẻ ngang hẹp';

  @override
  String get paper_ruled_wide => 'Kẻ ngang rộng';

  @override
  String get paper_cornell => 'Ghi chú Cornell';

  @override
  String get paper_legal => 'Giấy legal';

  @override
  String get paper_column_one => 'Kẻ ngang có lề';

  @override
  String get paper_column_two => 'Hai cột';

  @override
  String get paper_todo => 'Việc cần làm';

  @override
  String get paper_day => 'Ngày';

  @override
  String get paper_week => 'Tuần';

  @override
  String get paper_month => 'Tháng';

  @override
  String get paper_engineering => 'Giấy kẻ milimet';

  @override
  String get paper_isometric => 'Đẳng cự';

  @override
  String get paper_hex => 'Lục giác';

  @override
  String get paper_music_staff => 'Khuông nhạc';

  @override
  String get paper_music_tab => 'Tab guitar';

  @override
  String get paper_music_staffTab => 'Khuông nhạc và tab';

  @override
  String get paperGroup_basic => 'Cơ bản';

  @override
  String get paperGroup_writing => 'Viết';

  @override
  String get paperGroup_planner => 'Lịch kế hoạch';

  @override
  String get paperGroup_technical => 'Kỹ thuật';

  @override
  String get paperGroup_music => 'Âm nhạc';

  @override
  String get paperColor_white => 'Trắng';

  @override
  String get paperColor_cream => 'Kem';

  @override
  String get paperColor_yellow => 'Vàng';

  @override
  String get paperColor_dark => 'Tối';

  @override
  String get paperSize_a4 => 'A4';

  @override
  String get paperSize_letter => 'Letter';

  @override
  String get paperSize_a5 => 'A5';

  @override
  String get paperSize_pocket => 'Điện thoại';

  @override
  String get cover_plain => 'Trơn';

  @override
  String get cover_linen => 'Vải lanh';

  @override
  String get cover_ribbon => 'Ruy băng';

  @override
  String get cover_marble => 'Vân cẩm thạch';

  @override
  String get cover_bands => 'Sọc';

  @override
  String get cover_circles => 'Hình tròn';

  @override
  String get cover_sunrise => 'Bình minh';

  @override
  String get cover_mountains => 'Núi';

  @override
  String get cover_tiles => 'Gạch ô';

  @override
  String get cover_terrazzo => 'Terrazzo';

  @override
  String get cover_waves => 'Sóng';

  @override
  String get cover_constellation => 'Chòm sao';

  @override
  String get cover_halftone => 'Chấm';

  @override
  String get cover_chevron => 'Zigzag';

  @override
  String get coverGroup_plain => 'Trơn';

  @override
  String get coverGroup_geometric => 'Hình học';

  @override
  String get coverGroup_pattern => 'Họa tiết';

  @override
  String get notebookNewTitle => 'Sổ tay mới';

  @override
  String get notebookNameLabel => 'Tên';

  @override
  String get notebookCoverTab => 'Bìa';

  @override
  String get notebookPaperTab => 'Giấy';

  @override
  String get notebookCreate => 'Tạo';

  @override
  String get notebookNoCover => 'Không có bìa';

  @override
  String get notebookColorLabel => 'Màu';

  @override
  String get notebookSizeLabel => 'Kích thước';

  @override
  String get notebookOrientationLabel => 'Hướng';

  @override
  String get notebookPortrait => 'Dọc';

  @override
  String get notebookLandscape => 'Ngang';

  @override
  String get notebookPaperColorLabel => 'Màu giấy';

  @override
  String get notebookPreviewLabel => 'Xem trước bìa và trang đầu tiên';

  @override
  String get notebookLikeThisPage => 'Giống trang này';

  @override
  String get addPageFromPdf => 'Từ tệp PDF';

  @override
  String get addPageFromPhotos => 'Từ ảnh';

  @override
  String get notebookPagesTitle => 'Trang';

  @override
  String get notebookContentsTab => 'Mục lục';

  @override
  String notebookPageCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String notebookPageOf(int index, int count) {
    return 'Trang $index trên $count';
  }

  @override
  String notebookPageNumber(int number) {
    return 'Trang $number';
  }

  @override
  String get notebookCurrentPage => 'Trang hiện tại';

  @override
  String get notebookPageMenuLabel => 'Tùy chọn trang';

  @override
  String get notebookPageTitleHint =>
      'Hiện trong danh sách trang và tìm thấy khi tìm kiếm. Để trống để xóa.';

  @override
  String get notebookMoveEarlier => 'Chuyển lên trước';

  @override
  String get notebookMoveLater => 'Chuyển ra sau';

  @override
  String get notebookReorderHint => 'Kéo để sắp xếp lại';

  @override
  String get cancelLabel => 'Hủy';

  @override
  String get okLabel => 'OK';

  @override
  String get searchHint => 'Tìm kiếm';

  @override
  String get clearTextLabel => 'Xóa văn bản';

  @override
  String get dismissNoticeLabel => 'Bỏ qua';

  @override
  String get libraryFilterAll => 'Tất cả';

  @override
  String get libraryGroupBusiness => 'Kinh doanh';

  @override
  String get libraryGroupEngineering => 'Kỹ thuật';

  @override
  String get libraryGroupDesign => 'Thiết kế';

  @override
  String get library_bpmn => 'BPMN';

  @override
  String get library_ui => 'Wireframe';

  @override
  String get library_elec => 'Điện';

  @override
  String get library_logic => 'Cổng logic';

  @override
  String get library_pid => 'Quy trình (P&ID)';

  @override
  String get library_plan => 'Mặt bằng';

  @override
  String get shape_bpmn_startEvent => 'Sự kiện bắt đầu';

  @override
  String get shape_bpmn_startMessage => 'Bắt đầu bằng thông điệp';

  @override
  String get shape_bpmn_startTimer => 'Bắt đầu theo hẹn giờ';

  @override
  String get shape_bpmn_startError => 'Bắt đầu do lỗi';

  @override
  String get shape_bpmn_intermediateEvent => 'Sự kiện trung gian';

  @override
  String get shape_bpmn_intermediateMessageCatch => 'Sự kiện nhận thông điệp';

  @override
  String get shape_bpmn_intermediateMessageThrow => 'Sự kiện gửi thông điệp';

  @override
  String get shape_bpmn_intermediateTimer => 'Sự kiện hẹn giờ';

  @override
  String get shape_bpmn_intermediateError => 'Sự kiện biên lỗi';

  @override
  String get shape_bpmn_endEvent => 'Sự kiện kết thúc';

  @override
  String get shape_bpmn_endMessage => 'Kết thúc bằng thông điệp';

  @override
  String get shape_bpmn_endError => 'Kết thúc do lỗi';

  @override
  String get shape_bpmn_task => 'Tác vụ';

  @override
  String get shape_bpmn_userTask => 'Tác vụ người dùng';

  @override
  String get shape_bpmn_serviceTask => 'Tác vụ dịch vụ';

  @override
  String get shape_bpmn_subProcess => 'Quy trình con';

  @override
  String get shape_bpmn_exclusiveGateway => 'Cổng loại trừ';

  @override
  String get shape_bpmn_parallelGateway => 'Cổng song song';

  @override
  String get shape_bpmn_inclusiveGateway => 'Cổng bao hàm';

  @override
  String get shape_bpmn_eventGateway => 'Cổng theo sự kiện';

  @override
  String get shape_bpmn_dataObject => 'Đối tượng dữ liệu';

  @override
  String get shape_bpmn_dataStore => 'Kho dữ liệu';

  @override
  String get shape_bpmn_pool => 'Pool';

  @override
  String get shape_bpmn_lane => 'Lane';

  @override
  String get shape_bpmn_annotation => 'Chú thích văn bản';

  @override
  String get shape_ui_phone => 'Điện thoại';

  @override
  String get shape_ui_browser => 'Cửa sổ trình duyệt';

  @override
  String get shape_ui_card => 'Thẻ';

  @override
  String get shape_ui_modal => 'Hộp thoại';

  @override
  String get shape_ui_button => 'Nút';

  @override
  String get shape_ui_textField => 'Ô nhập văn bản';

  @override
  String get shape_ui_dropdown => 'Danh sách xổ';

  @override
  String get shape_ui_checkbox => 'Hộp kiểm';

  @override
  String get shape_ui_radio => 'Nút chọn';

  @override
  String get shape_ui_toggle => 'Công tắc';

  @override
  String get shape_ui_slider => 'Thanh trượt';

  @override
  String get shape_ui_image => 'Hình ảnh';

  @override
  String get shape_ui_icon => 'Biểu tượng';

  @override
  String get shape_ui_navBar => 'Thanh điều hướng';

  @override
  String get shape_ui_tabBar => 'Thanh tab';

  @override
  String get shape_ui_listItem => 'Mục danh sách';

  @override
  String get shape_elec_resistor => 'Điện trở';

  @override
  String get shape_elec_resistorAnsi => 'Điện trở (ANSI)';

  @override
  String get shape_elec_variableResistor => 'Biến trở';

  @override
  String get shape_elec_capacitor => 'Tụ điện';

  @override
  String get shape_elec_capacitorPolarized => 'Tụ phân cực';

  @override
  String get shape_elec_inductor => 'Cuộn cảm';

  @override
  String get shape_elec_diode => 'Điốt';

  @override
  String get shape_elec_led => 'LED';

  @override
  String get shape_elec_zener => 'Điốt Zener';

  @override
  String get shape_elec_npn => 'Transistor NPN';

  @override
  String get shape_elec_pnp => 'Transistor PNP';

  @override
  String get shape_elec_nmos => 'MOSFET kênh N';

  @override
  String get shape_elec_pmos => 'MOSFET kênh P';

  @override
  String get shape_elec_opAmp => 'Khuếch đại thuật toán';

  @override
  String get shape_elec_ground => 'Nối đất';

  @override
  String get shape_elec_chassisGround => 'Nối vỏ máy';

  @override
  String get shape_elec_battery => 'Pin';

  @override
  String get shape_elec_dcSource => 'Nguồn áp DC';

  @override
  String get shape_elec_acSource => 'Nguồn AC';

  @override
  String get shape_elec_currentSource => 'Nguồn dòng';

  @override
  String get shape_elec_dependentVoltage => 'Nguồn áp phụ thuộc';

  @override
  String get shape_elec_dependentCurrent => 'Nguồn dòng phụ thuộc';

  @override
  String get shape_elec_voltmeter => 'Vôn kế';

  @override
  String get shape_elec_ammeter => 'Ampe kế';

  @override
  String get shape_elec_switch => 'Công tắc (SPST)';

  @override
  String get shape_elec_pushButton => 'Nút nhấn';

  @override
  String get shape_elec_fuse => 'Cầu chì';

  @override
  String get shape_elec_lamp => 'Đèn';

  @override
  String get shape_elec_motor => 'Động cơ';

  @override
  String get shape_elec_transformer => 'Máy biến áp';

  @override
  String get shape_elec_speaker => 'Loa';

  @override
  String get shape_elec_microphone => 'Micrô';

  @override
  String get shape_elec_antenna => 'Ăng-ten';

  @override
  String get shape_elec_junction => 'Điểm nối';

  @override
  String get shape_elec_terminal => 'Cực đấu nối';

  @override
  String get shape_logic_and => 'Cổng AND';

  @override
  String get shape_logic_or => 'Cổng OR';

  @override
  String get shape_logic_not => 'Cổng NOT';

  @override
  String get shape_logic_nand => 'Cổng NAND';

  @override
  String get shape_logic_nor => 'Cổng NOR';

  @override
  String get shape_logic_xor => 'Cổng XOR';

  @override
  String get shape_logic_xnor => 'Cổng XNOR';

  @override
  String get shape_logic_buffer => 'Bộ đệm';

  @override
  String get shape_logic_dFlipFlop => 'Flip-flop D';

  @override
  String get shape_logic_jkFlipFlop => 'Flip-flop JK';

  @override
  String get shape_logic_mux2 => 'Bộ dồn kênh 2:1';

  @override
  String get shape_logic_decoder => 'Bộ giải mã';

  @override
  String get shape_logic_clock => 'Nguồn xung nhịp';

  @override
  String get shape_logic_inputPin => 'Chân vào';

  @override
  String get shape_logic_outputPin => 'Chân ra';

  @override
  String get shape_pid_tank => 'Bồn chứa';

  @override
  String get shape_pid_verticalDrum => 'Bình đứng';

  @override
  String get shape_pid_horizontalDrum => 'Bình ngang';

  @override
  String get shape_pid_column => 'Tháp';

  @override
  String get shape_pid_centrifugalPump => 'Bơm ly tâm';

  @override
  String get shape_pid_compressor => 'Máy nén';

  @override
  String get shape_pid_heatExchanger => 'Trao đổi nhiệt ống chùm';

  @override
  String get shape_pid_filter => 'Bộ lọc';

  @override
  String get shape_pid_agitator => 'Máy khuấy';

  @override
  String get shape_pid_gateValve => 'Van cổng';

  @override
  String get shape_pid_globeValve => 'Van cầu';

  @override
  String get shape_pid_checkValve => 'Van một chiều';

  @override
  String get shape_pid_ballValve => 'Van bi';

  @override
  String get shape_pid_controlValve => 'Van điều khiển';

  @override
  String get shape_pid_reliefValve => 'Van xả áp';

  @override
  String get shape_pid_instrumentField => 'Thiết bị đo hiện trường';

  @override
  String get shape_pid_instrumentPanel => 'Thiết bị đo trên bảng';

  @override
  String get shape_pid_instrumentDcs => 'Chức năng DCS';

  @override
  String get shape_plan_wall => 'Tường';

  @override
  String get shape_plan_column => 'Cột';

  @override
  String get shape_plan_door => 'Cửa';

  @override
  String get shape_plan_doubleDoor => 'Cửa đôi';

  @override
  String get shape_plan_slidingDoor => 'Cửa trượt';

  @override
  String get shape_plan_window => 'Cửa sổ';

  @override
  String get shape_plan_stairs => 'Cầu thang';

  @override
  String get shape_plan_table => 'Bàn';

  @override
  String get shape_plan_chair => 'Ghế';

  @override
  String get shape_plan_bed => 'Giường';

  @override
  String get shape_plan_sofa => 'Sofa';

  @override
  String get shape_plan_toilet => 'Bồn cầu';

  @override
  String get shape_plan_sink => 'Bồn rửa';

  @override
  String get shape_plan_bathtub => 'Bồn tắm';

  @override
  String get shape_plan_counter => 'Quầy bếp';

  @override
  String get shape_plan_dimension => 'Đường kích thước';

  @override
  String notebookPageAdded(int number) {
    return 'Đã thêm trang $number';
  }

  @override
  String get allInkColorsLabel => 'Tất cả màu';

  @override
  String get presentLeaveLabel => 'Thoát';

  @override
  String get presentLeaveTooltip => 'Dừng trình bày';

  @override
  String get presentShowAll => 'Hiện tất cả';

  @override
  String get presentPointerLabel => 'Con trỏ';

  @override
  String get savedPensLabel => 'Bút đã lưu';

  @override
  String get savePenLabel => 'Lưu bút này';

  @override
  String get savedPensFullLabel => 'Xóa bớt một bút để lưu bút khác.';

  @override
  String savedPenName(String brush, String size) {
    return '$brush $size';
  }

  @override
  String removeSavedPenLabel(String pen) {
    return 'Xóa $pen';
  }

  @override
  String get customColorLabel => 'Màu tùy chỉnh';

  @override
  String get colorHueLabel => 'Sắc độ';

  @override
  String get colorShadeLabel => 'Độ bão hòa và độ sáng';

  @override
  String get colorCodeLabel => 'Mã màu';

  @override
  String get useColorLabel => 'Dùng';

  @override
  String get eraserSmallLabel => 'Tẩy nhỏ';

  @override
  String get eraserMediumLabel => 'Tẩy vừa';

  @override
  String get eraserLargeLabel => 'Tẩy lớn';

  @override
  String get eraserModeLabel => 'Tẩy những gì';

  @override
  String get eraserPartLabel => 'Chỉ phần chạm vào';

  @override
  String get eraserWholeLabel => 'Cả nét';

  @override
  String get eraserHighlighterLabel => 'Chỉ bút dạ quang';

  @override
  String get cmd_tool_wire => 'Dây dẫn';

  @override
  String get writingBoxLabel => 'Khung viết';

  @override
  String get writingBoxDetail => 'Viết to, hiện nhỏ trên trang';

  @override
  String get writingBoxCloseLabel => 'Đóng khung viết';

  @override
  String get writingBackLabel => 'Sang trái';

  @override
  String get writingForwardLabel => 'Sang phải';

  @override
  String get writingPreviousLineLabel => 'Dòng trước';

  @override
  String get writingNextLineLabel => 'Dòng tiếp theo';

  @override
  String get writingMoveLabel => 'Di chuyển khung viết';
}
