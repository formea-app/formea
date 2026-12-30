// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppL10nVi extends AppL10n {
  AppL10nVi([String locale = 'vi']) : super(locale);

  @override
  String get homeBoardHint => 'Giấy nhớ';

  @override
  String get homeDiagramHint => 'Lưu đồ, UML';

  @override
  String get homeSketchHint => 'Vẽ tự do';

  @override
  String get homeNotebookHint => 'Ghi chú viết tay';

  @override
  String get homeTemplates => 'Bắt đầu từ mẫu';

  @override
  String get homeRecent => 'Gần đây';

  @override
  String get homeFavorites => 'Yêu thích';

  @override
  String get homeTrash => 'Thùng rác';

  @override
  String get homeEmpty =>
      'Chọn một thẻ ở trên để tạo tài liệu đầu tiên của bạn.';

  @override
  String get homeSearch => 'Tìm tài liệu';

  @override
  String homeNoMatch(String query) {
    return 'Không có gì khớp với “$query”.';
  }

  @override
  String get homeInside => 'Trong tài liệu của bạn';

  @override
  String get homeInsideReading => 'Đang tìm trong tài liệu của bạn…';

  @override
  String get homeInsideHandwriting => 'Vẫn đang đọc chữ viết tay…';

  @override
  String homeInsideMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trang nữa',
    );
    return '$_temp0';
  }

  @override
  String homeTrashNote(int days) {
    return 'Tài liệu trong thùng rác sẽ bị xóa sau $days ngày.';
  }

  @override
  String get homeTrashEmpty => 'Thùng rác trống.';

  @override
  String get homeBack => 'Quay lại tài liệu';

  @override
  String get homeQuickPage => 'Trang nhanh';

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
    return 'Tạo gì đó ngay bây giờ, nó sẽ nằm trong $name.';
  }

  @override
  String get homeSubjects => 'Môn học';

  @override
  String get homeAllDocuments => 'Tất cả';

  @override
  String get subjectAdd => 'Thêm môn học';

  @override
  String get subjectNewTitle => 'Môn học mới';

  @override
  String get subjectEditTitle => 'Sửa môn học';

  @override
  String get subjectNameLabel => 'Tên';

  @override
  String get subjectNameHint => 'Toán, Lịch sử, Hóa học…';

  @override
  String get subjectColorLabel => 'Màu';

  @override
  String get subjectIconLabel => 'Biểu tượng';

  @override
  String get subjectCreate => 'Thêm';

  @override
  String get subjectSave => 'Lưu';

  @override
  String get subjectRename => 'Đổi tên…';

  @override
  String get subjectRecolor => 'Đổi màu…';

  @override
  String get subjectChangeIcon => 'Đổi biểu tượng…';

  @override
  String get subjectDelete => 'Xóa môn học…';

  @override
  String subjectDeleteTitle(String name) {
    return 'Xóa “$name”?';
  }

  @override
  String get subjectDeleteBody =>
      'Các tài liệu vẫn được giữ và nằm trong Tất cả.';

  @override
  String get subjectDeleteAction => 'Xóa';

  @override
  String get subjectIconBook => 'Đọc';

  @override
  String get subjectIconCalculator => 'Toán';

  @override
  String get subjectIconFlask => 'Hóa học';

  @override
  String get subjectIconAtom => 'Vật lý';

  @override
  String get subjectIconLeaf => 'Sinh học';

  @override
  String get subjectIconGlobe => 'Địa lý';

  @override
  String get subjectIconLandmark => 'Lịch sử';

  @override
  String get subjectIconLanguages => 'Ngoại ngữ';

  @override
  String get subjectIconPalette => 'Mỹ thuật';

  @override
  String get subjectIconMusic => 'Âm nhạc';

  @override
  String get subjectIconCode => 'Tin học';

  @override
  String get subjectIconDumbbell => 'Thể dục';

  @override
  String get entryMoveToSubject => 'Chuyển vào môn học';

  @override
  String get entryNoSubject => 'Không có môn học';

  @override
  String get entryNewSubject => 'Môn học mới…';

  @override
  String get entryOpen => 'Mở';

  @override
  String get entryRename => 'Đổi tên…';

  @override
  String get entryDuplicate => 'Nhân bản';

  @override
  String get entryFavorite => 'Thêm vào yêu thích';

  @override
  String get entryUnfavorite => 'Bỏ khỏi yêu thích';

  @override
  String get entryTrash => 'Chuyển vào thùng rác';

  @override
  String get entryRestore => 'Khôi phục';

  @override
  String get entryDelete => 'Xóa vĩnh viễn';

  @override
  String get entryActions => 'Thao tác khác';

  @override
  String get editedJustNow => 'Vừa sửa xong';

  @override
  String editedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phút trước',
    );
    return 'Đã sửa $_temp0';
  }

  @override
  String editedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giờ trước',
    );
    return 'Đã sửa $_temp0';
  }

  @override
  String get editedYesterday => 'Đã sửa hôm qua';

  @override
  String editedOn(String date) {
    return 'Đã sửa $date';
  }

  @override
  String get untitled => 'Chưa đặt tên';

  @override
  String copyOf(String title) {
    return 'Bản sao của $title';
  }

  @override
  String get defaultPageName => 'Trang 1';

  @override
  String get defaultLayerName => 'Lớp 1';

  @override
  String get cmdNew => 'Mới';

  @override
  String get cmdOpen => 'Mở…';

  @override
  String get cmdSave => 'Lưu';

  @override
  String get cmdSaveAs => 'Lưu thành…';

  @override
  String get cmdClose => 'Đóng';

  @override
  String get cmdImportDrawio => 'Nhập draw.io…';

  @override
  String get cmdImportPdf => 'Nhập PDF…';

  @override
  String get cmdVersions => 'Các phiên bản trước';

  @override
  String get versionsEmpty =>
      'Các phiên bản trước của tài liệu này hiện ở đây trong khi bạn làm việc.';

  @override
  String get versionsFooter =>
      'Chỉ lưu trên thiết bị này. Khi hết chỗ, bản cũ nhất bị xóa trước.';

  @override
  String versionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trang',
    );
    return '$_temp0';
  }

  @override
  String get versionRestoreMessage =>
      'Khi quay lại, tài liệu hiện tại vẫn nằm trong danh sách này.';

  @override
  String get versionRestore => 'Quay lại phiên bản này';

  @override
  String get versionOpenCopy => 'Mở thành bản sao';

  @override
  String get versionFailed =>
      'Không mở được phiên bản đó. Tài liệu không thay đổi.';

  @override
  String get cmdFind => 'Tìm…';

  @override
  String get cmdPresent => 'Trình bày';

  @override
  String importedPageName(int number) {
    return 'Trang $number';
  }

  @override
  String get cmdInsertImage => 'Hình ảnh…';

  @override
  String get cmdHome => 'Trang chủ';

  @override
  String get cmdSettings => 'Cài đặt…';

  @override
  String cmdAbout(String appName) {
    return 'Giới thiệu về $appName';
  }

  @override
  String get menuFile => 'Tệp';

  @override
  String get menuEdit => 'Sửa';

  @override
  String get menuInsert => 'Chèn';

  @override
  String get menuArrange => 'Sắp xếp';

  @override
  String get menuView => 'Xem';

  @override
  String get menuWindow => 'Cửa sổ';

  @override
  String get menuHelp => 'Trợ giúp';

  @override
  String get menuOpenRecent => 'Mở gần đây';

  @override
  String get menuNoRecent => 'Không có tệp gần đây';

  @override
  String get menuExport => 'Xuất';

  @override
  String get exportEditable => 'Sửa được trong Formea';

  @override
  String get exportEditableDetail =>
      'Lưu cả tài liệu vào trong hình, kể cả phần bị che.';

  @override
  String get exportDrawioDetail =>
      'Mọi trang, để chỉnh sửa tiếp ở đó. Chữ viết tay được đưa vào dưới dạng ảnh.';

  @override
  String get menuButton => 'Menu';

  @override
  String tabClose(String title) {
    return 'Đóng $title';
  }

  @override
  String get tabUnsaved => 'Chưa lưu';

  @override
  String get statusSaving => 'Đang lưu…';

  @override
  String bannerSaveFailed(String title) {
    return 'Không thể lưu “$title”. Các thay đổi của bạn vẫn còn ở đây.';
  }

  @override
  String get bannerRetry => 'Thử lại';

  @override
  String get bannerSaveCopy => 'Lưu bản sao…';

  @override
  String get renameTitle => 'Đổi tên';

  @override
  String get renameLabel => 'Tiêu đề';

  @override
  String get renameConfirm => 'Đổi tên';

  @override
  String get dialogCancel => 'Hủy';

  @override
  String get deleteForeverTitle => 'Xóa vĩnh viễn?';

  @override
  String deleteForeverBody(String name) {
    return '“$name” sẽ bị xóa và không thể khôi phục.';
  }

  @override
  String get deleteForeverAction => 'Xóa';

  @override
  String get importTitle => 'Nhập tệp draw.io?';

  @override
  String importBody(String name) {
    return '“$name” là sơ đồ draw.io. Nhập thành tài liệu mới?';
  }

  @override
  String get importAction => 'Nhập';

  @override
  String get importWarningsTitle => 'Đã nhập, có khác biệt';

  @override
  String get importKeptNote =>
      'Những gì bạn không đổi sẽ trở lại draw.io như cũ, kể cả phần không hiện ở đây.';

  @override
  String get importWarningsIntro => 'Một số phần trông khác với bản gốc:';

  @override
  String get importWarningsOk => 'OK';

  @override
  String importSummaryTitle(int imported, int total) {
    return 'Đã nhập $imported/$total tệp';
  }

  @override
  String get importSummaryWhere => 'Các tệp đã nhập nằm trong thư viện.';

  @override
  String get warnUnknownShape =>
      'Hình không có hình tương đương, được vẽ thành hình chữ nhật';

  @override
  String get warnApproximatedShape =>
      'Hình được vẽ bằng hình tương đương gần nhất';

  @override
  String get warnUnsupportedStyle => 'Thiết lập kiểu đã được đơn giản hóa';

  @override
  String get warnUnsupportedArrow => 'Đầu mũi tên được thay bằng loại gần nhất';

  @override
  String get warnUnresolvedEndpoint => 'Đầu đường nối không gắn vào đâu';

  @override
  String get warnDroppedLink =>
      'Liên kết không phải địa chỉ web, không mở được ở đây';

  @override
  String get warnExternalImage =>
      'Hình ảnh từ web, được giữ dưới dạng ô giữ chỗ';

  @override
  String get warnUnreadableImage => 'Hình ảnh không đọc được';

  @override
  String get warnMisplacedCell => 'Phần tử được chuyển sang lớp đầu tiên';

  @override
  String get warnDroppedContent => 'Nội dung không hiển thị ở đây';

  @override
  String get warnHiddenContent =>
      'Bị ẩn trong bản gốc: vẫn ẩn, nhưng có trong các bản sao bạn gửi';

  @override
  String get warnUnreadablePage => 'Trang không đọc được, được nhập trống';

  @override
  String openLinkTitle(String site) {
    return 'Mở $site trong trình duyệt?';
  }

  @override
  String get openLinkAction => 'Mở';

  @override
  String get warnMissingIcons =>
      'Biểu tượng hiện dưới dạng ô cho đến khi bạn thêm thư viện của chúng';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsAppearance => 'Giao diện';

  @override
  String get themeSystem => 'Theo hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get languageSystem => 'Theo hệ thống';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get settingsNewDocuments => 'Tài liệu mới bắt đầu là';

  @override
  String get settingsPen => 'Chỉ vẽ bằng bút';

  @override
  String get settingsPenHint =>
      'Khi dùng bút, ngón tay sẽ di chuyển bảng và chọn thay vì vẽ.';

  @override
  String get settingsRest => 'Tì tay khi viết';

  @override
  String get settingsRestHint =>
      'Dành cho ngón tay hoặc bút không pin. Khi đang cầm bút hoặc tẩy, chỉ một điểm chạm được tính nên bạn có thể tì tay lên màn hình. Để di chuyển trang, hãy chọn công cụ Chọn trước.';

  @override
  String get settingsHold => 'Vẽ rồi giữ';

  @override
  String get settingsHoldHint =>
      'Giữ yên một chút ở cuối nét vẽ, đường hoặc hình vẽ tay sẽ trở nên ngay ngắn.';

  @override
  String get settingsScribble => 'Gạch xóa để tẩy';

  @override
  String get settingsScribbleHint =>
      'Đưa bút qua lại trên nét đã viết và nét đó biến mất. Bút chì và bút dạ quang không bao giờ xóa.';

  @override
  String get backupSection => 'Sao lưu';

  @override
  String get backupAll => 'Sao lưu tất cả…';

  @override
  String get backupRestore => 'Khôi phục bản sao lưu…';

  @override
  String get backupHint =>
      'Mọi tài liệu trong một tệp để bạn giữ ở bất cứ đâu. Miễn phí, không cần tài khoản. Khôi phục chỉ thêm vào: không có gì ở đây bị thay thế hay xóa. Không bao gồm các phiên bản trước.';

  @override
  String get backupBusy => 'Đang xử lý…';

  @override
  String get backupDone => 'Đã lưu bản sao lưu';

  @override
  String backupCount(int count) {
    return 'Tài liệu trong bản sao lưu: $count';
  }

  @override
  String backupLeftOut(int count) {
    return 'Không đọc được nên không có trong đó: $count';
  }

  @override
  String get restoreDone => 'Đã khôi phục bản sao lưu';

  @override
  String restoreAdded(int count) {
    return 'Tài liệu đã thêm: $count';
  }

  @override
  String restoreAlready(int count) {
    return 'Đã có sẵn, giống hệt: $count';
  }

  @override
  String restoreLeftOut(int count) {
    return 'Không thể thêm: $count';
  }

  @override
  String restoreNotABackup(String name) {
    return 'Không có tài liệu Formea nào trong “$name”.';
  }

  @override
  String get backupFailed =>
      'Không thành công. Hãy kiểm tra dung lượng trống rồi thử lại.';

  @override
  String get settingsDone => 'Xong';

  @override
  String get aboutBody =>
      'Bảng và sơ đồ trên khung vẽ vô tận. Không cần tài khoản: tài liệu của bạn ở lại trên thiết bị này.';

  @override
  String noticeSaveFailed(String title) {
    return 'Không thể lưu “$title”.';
  }

  @override
  String noticeNotABoardFile(String name) {
    return '“$name” không phải tài liệu mà ứng dụng này mở được.';
  }

  @override
  String noticeCorruptFile(String name) {
    return '“$name” bị hỏng và không mở được.';
  }

  @override
  String noticeNeedsNewerApp(String name) {
    return '“$name” được tạo bằng phiên bản mới hơn. Hãy cập nhật ứng dụng để mở.';
  }

  @override
  String noticeUnreadableFile(String name) {
    return 'Không đọc được “$name”. Có thể tệp đã bị di chuyển hoặc xóa.';
  }

  @override
  String noticeNotDrawio(String name) {
    return '“$name” không phải sơ đồ draw.io.';
  }

  @override
  String noticePictureOnly(String name) {
    return '“$name” chỉ là hình ảnh: tệp được lưu mà không kèm tài liệu bên trong.';
  }

  @override
  String noticeMalformedDrawio(String name) {
    return '“$name” bị hỏng và không nhập được.';
  }

  @override
  String noticeDrawioTooLarge(String name) {
    return '“$name” quá lớn để nhập.';
  }

  @override
  String noticePdfUnreadable(String name) {
    return 'Không mở được PDF “$name”.';
  }

  @override
  String noticePdfPassword(String name) {
    return 'PDF “$name” có mật khẩu. Hãy gỡ mật khẩu rồi nhập lại.';
  }

  @override
  String noticePdfTooLarge(String name) {
    return 'PDF “$name” quá lớn để nhập.';
  }

  @override
  String get noticeExported => 'Đã xuất.';

  @override
  String get noticeExportFailed => 'Xuất không thành công.';

  @override
  String get noticeUndoPartial => 'Không thể hoàn tác một số thay đổi.';

  @override
  String get noticeRedoPartial => 'Không thể làm lại một số thay đổi.';

  @override
  String get noticeRestHand => 'Bạn có thể tì tay lên màn hình khi viết.';

  @override
  String get noticeRestHandAction => 'Bật';

  @override
  String get presentKeepTitle => 'Giữ lại những gì bạn đã viết?';

  @override
  String get presentKeepVersions =>
      'Nếu bỏ đi, phần đó vẫn còn trong “Các phiên bản trước”.';

  @override
  String get presentKeepUndo => 'Nếu bỏ đi, Hoàn tác sẽ khôi phục lại.';

  @override
  String get presentKeep => 'Giữ lại';

  @override
  String get presentDiscard => 'Bỏ những gì tôi đã viết';

  @override
  String outsideUnsupported(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Không thể đưa vào $count mục.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnreadableImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Không đọc được $count hình ảnh.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnconvertedImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count hình ảnh có định dạng mà thiết bị này không chuyển đổi được.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideImageTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hình ảnh quá lớn.',
    );
    return '$_temp0';
  }

  @override
  String get outsidePasteTooLarge =>
      'Quá nhiều nội dung cho một lần; một phần đã bị bỏ lại.';

  @override
  String outsideTooManyPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hình ảnh bị bỏ lại: quá nhiều cùng lúc.',
    );
    return '$_temp0';
  }

  @override
  String get outsideTextTruncated => 'Văn bản quá dài nên đã bị cắt bớt.';

  @override
  String get outsideNewerClipboard =>
      'Nội dung này được sao chép từ phiên bản mới hơn và không dán được ở đây.';

  @override
  String outsideFailed(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Không thể đưa vào $count mục do sự cố trong ứng dụng.',
    );
    return '$_temp0 $detail';
  }

  @override
  String get tplClassDiagram => 'Sơ đồ lớp';

  @override
  String get tplSequence => 'Tuần tự';

  @override
  String get tplFlowchart => 'Lưu đồ';

  @override
  String get tplClientServer => 'Máy khách và máy chủ';

  @override
  String get tplErModel => 'Mô hình dữ liệu';

  @override
  String get tplNetwork => 'Mạng';

  @override
  String get tplCircuit => 'Mạch điện';

  @override
  String get tplBrainstorm => 'Động não';

  @override
  String get tplKanban => 'Bảng công việc';

  @override
  String get tplRetrospective => 'Nhìn lại';

  @override
  String get tplClassEntity => 'Thực thể';

  @override
  String get tplClassEntityBody => '+ id: Id\n+ ngayTao: Ngay';

  @override
  String get tplClassUser => 'Người dùng';

  @override
  String get tplClassUserBody =>
      '+ ten: VanBan\n+ email: VanBan\n---\n+ datHang()';

  @override
  String get tplClassOrder => 'Đơn hàng';

  @override
  String get tplClassOrderBody =>
      '+ tong: So\n+ trangThai: VanBan\n---\n+ thanhToan()';

  @override
  String get tplClassPlaces => 'đặt';

  @override
  String get tplSeqUser => 'Người dùng';

  @override
  String get tplSeqApp => 'Ứng dụng';

  @override
  String get tplSeqServer => 'Máy chủ';

  @override
  String get tplSeqRequest => 'Mở danh sách';

  @override
  String get tplSeqQuery => 'Lấy các mục';

  @override
  String get tplSeqResult => 'Các mục';

  @override
  String get tplSeqResponse => 'Hiện danh sách';

  @override
  String get tplFlowStart => 'Bắt đầu';

  @override
  String get tplFlowStep => 'Làm việc';

  @override
  String get tplFlowCheck => 'Đúng chưa?';

  @override
  String get tplFlowFix => 'Sửa lại';

  @override
  String get tplFlowEnd => 'Xong';

  @override
  String get tplYes => 'Có';

  @override
  String get tplNo => 'Không';

  @override
  String get tplCsClient => 'Máy khách';

  @override
  String get tplCsBalancer => 'Cân bằng tải';

  @override
  String get tplCsServer => 'Máy chủ';

  @override
  String get tplCsCache => 'Bộ nhớ đệm';

  @override
  String get tplCsDatabase => 'Cơ sở dữ liệu';

  @override
  String get tplErCustomer => 'Khách hàng';

  @override
  String get tplErCustomerBody => 'PK id\nten\nemail';

  @override
  String get tplErOrder => 'Đơn hàng';

  @override
  String get tplErOrderBody => 'PK id\nFK khach_hang_id\ntong';

  @override
  String get tplErPlaces => 'đặt';

  @override
  String get tplNetInternet => 'Internet';

  @override
  String get tplNetFirewall => 'Tường lửa';

  @override
  String get tplNetRouter => 'Bộ định tuyến';

  @override
  String get tplNetSwitch => 'Switch';

  @override
  String get tplNetServer => 'Máy chủ';

  @override
  String get tplNetLaptop => 'Laptop';

  @override
  String get tplBrainTopic => 'Chủ đề chính';

  @override
  String tplBrainIdea(int n) {
    return 'Ý tưởng $n';
  }

  @override
  String get tplKanbanTodo => 'Cần làm';

  @override
  String get tplKanbanDoing => 'Đang làm';

  @override
  String get tplKanbanDone => 'Đã xong';

  @override
  String tplKanbanTask(int n) {
    return 'Việc $n';
  }

  @override
  String get tplRetroWell => 'Làm tốt';

  @override
  String get tplRetroImprove => 'Cần cải thiện';

  @override
  String get tplRetroActions => 'Hành động';

  @override
  String get tplRetroNote => 'Thêm ghi chú';

  @override
  String get libManagerTitle => 'Thư viện hình';

  @override
  String libManagerShapes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString hình',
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
      other: '$countString biểu tượng',
    );
    return '$_temp0';
  }

  @override
  String libManagerRelease(String release) {
    return 'Bản phát hành $release';
  }

  @override
  String get libManagerAddHeading => 'Thêm thư viện từ bản tải chính thức';

  @override
  String get libManagerAddIntro =>
      'Các bộ biểu tượng này được tạo ngay trên thiết bị từ tệp zip do chủ sở hữu phát hành.';

  @override
  String get libManagerAdd => 'Thêm…';

  @override
  String get libManagerUpdate => 'Cập nhật…';

  @override
  String get libManagerRemove => 'Gỡ';

  @override
  String libManagerRemoveTitle(String name) {
    return 'Gỡ $name?';
  }

  @override
  String get libManagerRemoveBody =>
      'Các biểu tượng sẽ rời khỏi bảng hình, và tài liệu dùng chúng sẽ hiện ô giữ chỗ cho đến khi bạn thêm lại.';

  @override
  String libManagerRemoveFailed(String name) {
    return 'Không thể gỡ $name.';
  }

  @override
  String packImportTitle(String name) {
    return 'Thêm $name';
  }

  @override
  String packUpdateTitle(String name) {
    return 'Cập nhật $name';
  }

  @override
  String get packImportStepDownload =>
      'Tải gói biểu tượng từ trang web của chủ sở hữu.';

  @override
  String get packImportOpenPage => 'Mở trang tải xuống';

  @override
  String get packImportCopyAddress => 'Sao chép địa chỉ';

  @override
  String get packImportCopied => 'Đã sao chép địa chỉ';

  @override
  String get packImportOpenFailed =>
      'Không mở được trình duyệt. Hãy sao chép địa chỉ và tự mở.';

  @override
  String get packImportStepChoose =>
      'Chọn tệp zip bạn đã tải. Nếu biểu tượng nằm trong nhiều tệp zip, hãy chọn tất cả cùng lúc.';

  @override
  String get packImportChoose => 'Chọn tệp zip…';

  @override
  String get packImportBuilding => 'Đang tạo thư viện…';

  @override
  String packImportAdded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã thêm $countString biểu tượng vào bảng hình.',
    );
    return '$_temp0';
  }

  @override
  String packImportNotThisDownload(String name) {
    return 'Các tệp này không phải bản tải biểu tượng $name. Hãy chọn tệp zip từ trang của chủ sở hữu.';
  }

  @override
  String packImportUnreadable(String file) {
    return '“$file” không phải tệp zip đọc được.';
  }

  @override
  String get packImportFailed => 'Không thể tạo hoặc lưu thư viện.';

  @override
  String get packImportLocal =>
      'Thư viện được tạo trên thiết bị này. Không có gì được tải lên.';

  @override
  String get packImportDone => 'Xong';

  @override
  String get packImportLocalWeb =>
      'Thư viện được tạo trong trình duyệt này và ở lại đây. Không có gì được tải lên.';

  @override
  String get homeTitle => 'Tài liệu';

  @override
  String get homeMore => 'Thêm';

  @override
  String get homeNewTooltip => 'Tài liệu mới';

  @override
  String get homeAllTemplates => 'Tất cả mẫu';

  @override
  String get menuOpenDocuments => 'Tài liệu đang mở';

  @override
  String get menuLibraries => 'Thư viện hình…';

  @override
  String get docActions => 'Thao tác với tài liệu';

  @override
  String get dialogOk => 'OK';

  @override
  String get aboutLicenses => 'Giấy phép';

  @override
  String get licensesTitle => 'Giấy phép';

  @override
  String get settingsPenSection => 'Bút';

  @override
  String plusTitle(String plan) {
    return '$plan';
  }

  @override
  String get plusHeadline => 'Tất cả, không giới hạn';

  @override
  String plusReasonPapers(String plan) {
    return 'Loại giấy này thuộc $plan';
  }

  @override
  String plusReasonCovers(String plan) {
    return 'Bìa này thuộc $plan';
  }

  @override
  String plusReasonTemplates(String plan) {
    return 'Mẫu làm sẵn thuộc $plan';
  }

  @override
  String plusReasonLibraries(String plan) {
    return 'Nhập thư viện thuộc $plan';
  }

  @override
  String plusReasonShapes(String plan) {
    return 'Hình của riêng bạn thuộc $plan';
  }

  @override
  String get plusBenefitPapers => 'Mọi loại giấy và bìa';

  @override
  String get plusBenefitPapersDetail =>
      'Cornell, lịch kế hoạch, nhạc, kỹ thuật và nhiều hơn nữa';

  @override
  String get plusBenefitTemplates => 'Mẫu làm sẵn';

  @override
  String get plusBenefitTemplatesDetail =>
      'Sơ đồ lớp, lưu đồ, mạng, kanban và nhiều hơn nữa';

  @override
  String get plusBenefitLibraries => 'Nhập thư viện hình';

  @override
  String get plusBenefitLibrariesDetail =>
      'Đưa vào thư viện do người khác làm, hoặc tự tạo hình của bạn';

  @override
  String get plusOfferYearly => 'Hằng năm';

  @override
  String get plusOfferMonthly => 'Hằng tháng';

  @override
  String get plusOfferLifetime => 'Trọn đời';

  @override
  String plusPriceYearly(String price) {
    return '$price mỗi năm';
  }

  @override
  String plusPriceMonthly(String price) {
    return '$price mỗi tháng';
  }

  @override
  String plusPriceLifetime(String price) {
    return '$price, trả một lần';
  }

  @override
  String plusTrialBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Miễn phí $days ngày',
    );
    return '$_temp0';
  }

  @override
  String get plusBuy => 'Tiếp tục';

  @override
  String get plusRestore => 'Khôi phục giao dịch mua';

  @override
  String get plusTerms => 'Gói đăng ký tự gia hạn cho đến khi bạn hủy.';

  @override
  String get plusPreviewNote => 'Bản xem trước: không tính phí.';

  @override
  String get plusDodoNote =>
      'Thanh toán do Dodo Payments xử lý, đại lý bán lại và đơn vị bán hàng chính thức của chúng tôi.';

  @override
  String get plusManageEmailed =>
      'Chúng tôi đã gửi cho bạn email có liên kết để quản lý gói đăng ký.';

  @override
  String get plusManageFromReceipt =>
      'Mở liên kết trong email biên nhận của Dodo Payments để quản lý gói đăng ký, hoặc viết cho bộ phận hỗ trợ.';

  @override
  String get plusUnavailable =>
      'Hiện không kết nối được với cửa hàng ứng dụng. Hãy thử lại sau giây lát.';

  @override
  String get plusOpenCheckout => 'Mở trang thanh toán';

  @override
  String get plusRetry => 'Thử lại';

  @override
  String get plusFailed => 'Không thể hoàn tất giao dịch mua.';

  @override
  String get plusNothingToRestore =>
      'Tài khoản này chưa có giao dịch mua nào trước đó.';

  @override
  String plusActiveTitle(String plan) {
    return '$plan đang hoạt động';
  }

  @override
  String get plusActiveBody =>
      'Cảm ơn bạn. Mọi thứ đã được mở khóa trên thiết bị này.';

  @override
  String get plusDone => 'Xong';

  @override
  String get settingsPlanFree => 'Gói miễn phí';

  @override
  String settingsPlanSee(String plan) {
    return 'Xem $plan';
  }

  @override
  String get audioTitle => 'Bản ghi âm';

  @override
  String get audioRecord => 'Ghi âm';

  @override
  String get audioStop => 'Dừng ghi âm';

  @override
  String get audioHint => 'Âm thanh được lưu cùng trang này.';

  @override
  String get audioEmpty => 'Trang này chưa có bản ghi âm nào.';

  @override
  String get audioPlay => 'Phát';

  @override
  String get audioPause => 'Tạm dừng';

  @override
  String get audioDelete => 'Xóa bản ghi âm';

  @override
  String get audioPosition => 'Vị trí trong bản ghi âm';

  @override
  String get audioDenied =>
      'Hãy cho phép dùng micrô trong cài đặt hệ thống để ghi âm.';

  @override
  String get audioUnavailable => 'Thiết bị này không ghi âm được.';

  @override
  String get audioSaved => 'Đã lưu bản ghi âm vào trang này';

  @override
  String get pageTextTitle => 'Văn bản của trang này';

  @override
  String get pageTextReading => 'Đang đọc trang…';

  @override
  String get pageTextEmpty => 'Không tìm thấy văn bản nào trên trang này.';

  @override
  String get pageTextFailed => 'Không đọc được trang.';

  @override
  String get pageTextRetry => 'Thử lại';

  @override
  String get pageTextHint =>
      'Được đọc trên thiết bị này. Hãy kiểm tra trước khi dùng.';

  @override
  String get pageTextCopy => 'Sao chép văn bản';

  @override
  String get pageTextCopied => 'Đã sao chép văn bản';

  @override
  String get cmdAiCreate => 'Tạo bằng AI…';

  @override
  String get cmdAiOrganize => 'Sắp xếp bằng AI…';

  @override
  String get cmdAiComplete => 'Viết tiếp bằng AI…';

  @override
  String plusReasonAi(String plan) {
    return 'AI trong tài liệu của bạn thuộc $plan';
  }

  @override
  String get aiDoneCreate => 'Đã thêm. Bấm Hoàn tác một lần để bỏ.';

  @override
  String get aiDoneOrganize =>
      'Đã sắp xếp trang. Bấm Hoàn tác một lần để trở lại như cũ.';

  @override
  String get aiDoneComplete => 'Đã viết tiếp. Bấm Hoàn tác một lần để bỏ.';

  @override
  String get aiDoneShape => 'Đã thêm vào Hình của tôi.';

  @override
  String get aiShapeTitle => 'Tạo hình bằng AI';

  @override
  String get aiShapeAction => 'Tạo hình';

  @override
  String get aiShapePromptLabel => 'Mô tả hình';

  @override
  String get aiShapePromptHint =>
      'Bơm ly tâm, van bi, máy chủ rack, logo tia sét đơn giản…';

  @override
  String get aiShapeNameLabel => 'Tên';

  @override
  String get aiShapeAdd => 'Thêm vào Hình của tôi';

  @override
  String get aiShapeAddInsert => 'Thêm và chèn';

  @override
  String get aiShapeAgain => 'Thử hình khác';

  @override
  String get aiShapePreviewNote =>
      'Hình theo màu của tài liệu và nối được như mọi hình khác.';

  @override
  String shapesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã thêm $count hình vào Hình của tôi.',
    );
    return '$_temp0';
  }

  @override
  String get shapesPartsLeftOut =>
      'Văn bản và hình ảnh trong tệp đã bị bỏ lại.';

  @override
  String shapeUploadNoDrawing(String name) {
    return '“$name” không có hình vẽ nào để giữ: chỉ đường nét và vùng tô mới thành hình.';
  }

  @override
  String shapeUploadTooLarge(String name) {
    return '“$name” quá chi tiết để làm một hình.';
  }

  @override
  String shapeUploadUnreadable(String name) {
    return '“$name” không phải bản vẽ SVG.';
  }

  @override
  String get shapeUploadFailed => 'Không thể lưu Hình của tôi.';

  @override
  String get myShapesTitle => 'Hình của tôi';

  @override
  String get myShapesRename => 'Đổi tên';

  @override
  String get myShapesRemove => 'Gỡ';

  @override
  String myShapesRemoveTitle(String name) {
    return 'Gỡ “$name”?';
  }

  @override
  String get myShapesRemoveBody =>
      'Hình sẽ rời khỏi Hình của tôi. Các tài liệu đang dùng vẫn giữ hình này.';

  @override
  String get myShapesNone => 'Chưa có hình nào.';

  @override
  String aiRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $count lượt AI trong tháng này.',
      zero: 'Bạn đã hết lượt AI trong tháng này.',
    );
    return '$_temp0';
  }

  @override
  String get aiSignedOut => 'Hãy đăng nhập lại để dùng AI.';

  @override
  String aiNeedsPlus(String plan) {
    return 'AI cần có $plan.';
  }

  @override
  String get aiLimitReached =>
      'Bạn đã dùng hết lượt AI của tháng này. Lượt mới sẽ có vào tháng sau.';

  @override
  String get aiDeclined =>
      'AI đã từ chối yêu cầu này. Hãy thử diễn đạt khác đi.';

  @override
  String get aiIncomplete =>
      'Câu trả lời chưa đầy đủ. Hãy thử yêu cầu nhỏ hơn.';

  @override
  String get aiTooLarge => 'Văn bản gửi đi quá dài. Hãy thử đoạn ngắn hơn.';

  @override
  String get aiSlowDown =>
      'Quá nhiều yêu cầu trong một phút. Hãy đợi một chút rồi thử lại.';

  @override
  String get aiBusy => 'AI đang bận. Hãy thử lại sau vài phút.';

  @override
  String get aiUnavailable => 'AI hiện không khả dụng. Hãy thử lại sau.';

  @override
  String get aiNetwork =>
      'Không kết nối được với máy chủ. Hãy kiểm tra internet rồi thử lại.';

  @override
  String get aiBadAnswer => 'Không dùng được câu trả lời của AI. Hãy thử lại.';

  @override
  String aiPlanPending(String plan) {
    return 'Giao dịch mua $plan đang được chuyển đến tài khoản của bạn. Hãy thử lại sau một phút.';
  }

  @override
  String get aiNothingToOrganize =>
      'Trang này không có ghi chú nào có chữ để sắp xếp.';

  @override
  String get aiNothingToComplete => 'Chọn một đoạn văn bản để viết tiếp.';

  @override
  String get aiCreateTitle => 'Tạo bằng AI';

  @override
  String get aiCreateAction => 'Tạo';

  @override
  String get aiOrganizeTitle => 'Sắp xếp bằng AI';

  @override
  String get aiOrganizeAction => 'Sắp xếp';

  @override
  String get aiCompleteTitle => 'Viết tiếp bằng AI';

  @override
  String get aiCompleteAction => 'Viết tiếp';

  @override
  String get aiCreatePromptLabel => 'Mô tả thứ cần vẽ';

  @override
  String get aiCreatePromptHint =>
      'Một trái tim, ngôi nhà có cây, hoặc ứng dụng web có đăng nhập và cơ sở dữ liệu';

  @override
  String get aiPreparing => 'Đang đọc trang…';

  @override
  String aiOrganizeSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ghi chú trên trang này sẽ được xếp theo thứ tự với tiêu đề từng phần. Không có gì bị xóa.',
    );
    return '$_temp0';
  }

  @override
  String get aiCompleteSummary =>
      'Văn bản đã chọn sẽ được viết tiếp từ phần đang có.';

  @override
  String get aiWorking => 'AI đang thực hiện…';

  @override
  String aiPrivacyNote(String app) {
    return 'Nội dung bạn gửi được chuyển đến dịch vụ AI của $app để trả lời. Hãy kiểm tra những gì AI viết.';
  }

  @override
  String get aiTryAgain => 'Thử lại';

  @override
  String get accountProblemNetwork =>
      'Không kết nối được với máy chủ. Hãy kiểm tra internet rồi thử lại.';

  @override
  String get accountProblemCredentials => 'Email hoặc mật khẩu không đúng.';

  @override
  String get accountProblemEmailTaken =>
      'Email này đã có tài khoản. Hãy đăng nhập.';

  @override
  String get accountProblemEmail => 'Email này có vẻ không đúng.';

  @override
  String accountPasswordHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ít nhất $count ký tự.',
    );
    return '$_temp0';
  }

  @override
  String get accountProblemSlowDown =>
      'Quá nhiều lần thử. Hãy đợi một chút rồi thử lại.';

  @override
  String get accountProblemSignedOut =>
      'Phiên của bạn đã kết thúc. Hãy đăng nhập lại.';

  @override
  String get accountProblemUnavailable =>
      'Máy chủ hiện chưa làm được việc này. Hãy thử lại sau.';

  @override
  String get accountSignedInNotice => 'Bạn đã đăng nhập.';

  @override
  String get accountName => 'Tên';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountPassword => 'Mật khẩu';

  @override
  String get accountShowPassword => 'Hiện mật khẩu';

  @override
  String get accountHidePassword => 'Ẩn mật khẩu';

  @override
  String accountIntro(String plan) {
    return 'Có tài khoản, bạn dùng được AI của $plan. Tài liệu của bạn vẫn ở lại trên thiết bị này.';
  }

  @override
  String get accountSignInTab => 'Đăng nhập';

  @override
  String get accountCreateTab => 'Tạo tài khoản';

  @override
  String get accountSignInTitle => 'Đăng nhập';

  @override
  String get accountCreateTitle => 'Tạo tài khoản';

  @override
  String get accountSignInAction => 'Đăng nhập';

  @override
  String get accountCreateAction => 'Tạo tài khoản';

  @override
  String get accountDeletedNotice => 'Tài khoản của bạn đã bị xóa.';

  @override
  String get accountDeleteTitle => 'Xóa tài khoản';

  @override
  String accountDeleteBody(String email) {
    return 'Tài khoản $email, các dự án của bạn trên đám mây, tệp của chúng và chỗ của bạn trong các dự án được chia sẻ sẽ bị xóa vĩnh viễn. Tài liệu trên thiết bị này không bị ảnh hưởng.';
  }

  @override
  String accountDeleteStore(String plan) {
    return 'Xóa tài khoản không hủy gói đăng ký $plan đã mua trên App Store hoặc Google Play. Hãy hủy trong phần cài đặt gói đăng ký của cửa hàng:';
  }

  @override
  String get accountStoreApple => 'Gói đăng ký trên App Store';

  @override
  String get accountStoreGoogle => 'Gói đăng ký trên Google Play';

  @override
  String get accountDeleteAction => 'Xóa tài khoản của tôi';

  @override
  String get settingsAccountSection => 'Tài khoản';

  @override
  String settingsAccountFooter(String plan) {
    return 'AI của $plan cần có tài khoản. Tài liệu của bạn ở lại trên thiết bị này.';
  }

  @override
  String get settingsAccountSignIn => 'Đăng nhập hoặc tạo tài khoản';

  @override
  String get settingsAccountSignOut => 'Đăng xuất';

  @override
  String get settingsAccountDelete => 'Xóa tài khoản…';

  @override
  String get plusBenefitAi => 'AI vẽ và sắp xếp giúp bạn';

  @override
  String get plusBenefitAiDetail =>
      'Hình vẽ và sơ đồ từ mô tả, ghi chú chia thành từng phần, văn bản được viết tiếp';

  @override
  String get cloudSection => 'Bản sao đám mây';

  @override
  String get cloudStatusSynced => 'Đã cập nhật';

  @override
  String get cloudStatusSyncing => 'Đang đồng bộ…';

  @override
  String get cloudStatusOffline => 'Ngoại tuyến';

  @override
  String cloudStatusNeedsPlus(String plan) {
    return 'Cần $plan';
  }

  @override
  String cloudStatusTooltip(String state) {
    return 'Bản sao đám mây: $state';
  }

  @override
  String get cloudFooterOn =>
      'Tài liệu của bạn được sao chép lên đám mây và xuất hiện trên các thiết bị khác đã đăng nhập tài khoản này. Chúng cũng ở lại trên thiết bị này, và bạn vẫn làm việc được khi ngoại tuyến.';

  @override
  String get cloudFooterOffline =>
      'Các thay đổi được giữ trên thiết bị này và sẽ lên đám mây khi bạn có mạng trở lại.';

  @override
  String cloudFooterNeedsPlus(String plan) {
    return 'Với $plan, tài liệu của bạn được sao chép lên đám mây và xuất hiện trên các thiết bị khác. Dự án người khác chia sẻ với bạn vẫn đồng bộ mà không cần gói này.';
  }

  @override
  String get cloudJoin => 'Tham gia dự án chung…';

  @override
  String cloudNoticeRefused(String title) {
    return 'Không thể lưu một thay đổi của “$title” lên đám mây nên đã hoàn tác.';
  }

  @override
  String cloudNoticeRemoved(String title) {
    return '“$title” không còn được chia sẻ với bạn. Tài liệu vẫn ở lại trên thiết bị này.';
  }

  @override
  String cloudNoticeOwnerNeedsPlus(String title, String plan) {
    return 'Các thay đổi của “$title” sẽ chờ đến khi chủ sở hữu có lại $plan.';
  }

  @override
  String get shareMenu => 'Chia sẻ liên kết…';

  @override
  String get sendPdf => 'Gửi dưới dạng PDF…';

  @override
  String get savePdf => 'Lưu dưới dạng PDF…';

  @override
  String get sendCopy => 'Gửi một bản sao…';

  @override
  String get sendCopyDetail =>
      'Toàn bộ tài liệu trong một tệp .formea, để chỉnh sửa trong Formea. Không cần tài khoản.';

  @override
  String get shareIntro =>
      'Gửi liên kết và cùng làm việc trên một tài liệu. Mọi người đều thấy các thay đổi.';

  @override
  String get shareSendLink => 'Chia sẻ liên kết';

  @override
  String get shareHaveAccount => 'Tôi đã có tài khoản';

  @override
  String get shareMe => 'Bạn';

  @override
  String shareProblemPlanPending(String plan) {
    return 'Chúng tôi đang xác nhận $plan của bạn với cửa hàng. Hãy thử lại sau một phút: bạn sẽ không bị tính phí lần nữa.';
  }

  @override
  String get joinInvitedIntro =>
      'Bạn được mời vào một tài liệu chung. Tham gia để mở và xem các thay đổi ngay khi chúng diễn ra.';

  @override
  String get shareUnnamed => 'Ai đó';

  @override
  String get shareTitle => 'Chia sẻ';

  @override
  String shareNeedsPlus(String plan) {
    return 'Chia sẻ tài liệu của bạn cần có $plan. Tham gia dự án người khác chia sẻ thì miễn phí.';
  }

  @override
  String get shareRoleEdit => 'Có thể sửa';

  @override
  String get shareRoleView => 'Có thể xem';

  @override
  String get shareRoleOwner => 'Chủ sở hữu';

  @override
  String get shareCopyLink => 'Sao chép liên kết';

  @override
  String get shareLinkCopied => 'Đã sao chép liên kết.';

  @override
  String get shareLinkFooter =>
      'Ai có liên kết đều tham gia được, miễn phí. Liên kết dùng được trong 7 ngày và cho tối đa 10 người.';

  @override
  String get shareRevoke => 'Tắt các liên kết';

  @override
  String get shareRevoked =>
      'Đã tắt các liên kết. Những người đã tham gia vẫn ở lại.';

  @override
  String get sharePeopleSection => 'Mọi người';

  @override
  String shareYou(String name) {
    return '$name (bạn)';
  }

  @override
  String shareRemoveTitle(String name) {
    return 'Xóa $name khỏi dự án?';
  }

  @override
  String get shareRemoveBody =>
      'Họ giữ bản sao trên thiết bị của mình nhưng không còn thấy thay đổi nữa.';

  @override
  String get shareRemoveAction => 'Xóa';

  @override
  String get shareViewOnly =>
      'Bạn có thể xem dự án này. Chủ sở hữu có thể cho phép bạn sửa.';

  @override
  String get shareLeave => 'Rời dự án';

  @override
  String get shareLeaveTitle => 'Rời dự án này?';

  @override
  String get shareLeaveBody =>
      'Tài liệu ở lại trên thiết bị này, nhưng không có các thay đổi của người khác từ bây giờ.';

  @override
  String get shareDelete => 'Xóa bản sao đám mây';

  @override
  String get shareDeleteTitle => 'Xóa bản sao đám mây?';

  @override
  String get shareDeleteBody =>
      'Dự án và các tệp của nó sẽ rời khỏi đám mây với tất cả mọi người trong đó. Tài liệu vẫn ở lại trên thiết bị này và trên thiết bị của họ.';

  @override
  String get shareDeleteAction => 'Xóa';

  @override
  String get shareProblemNetwork =>
      'Không kết nối được với đám mây. Hãy thử lại khi có mạng.';

  @override
  String shareProblemOwnerNeedsPlus(String plan) {
    return 'Chủ sở hữu cần có $plan thì mọi người mới tham gia được.';
  }

  @override
  String get shareProblemNotOwner =>
      'Chỉ chủ sở hữu dự án mới làm được việc này.';

  @override
  String get shareProblemBadLink => 'Đó không phải liên kết mời.';

  @override
  String get shareProblemExpired => 'Liên kết đó đã hết hạn hoặc đã bị tắt.';

  @override
  String get shareProblemFull => 'Dự án này đã đạt giới hạn.';

  @override
  String get joinTitle => 'Tham gia dự án';

  @override
  String get joinIntro => 'Dán liên kết mời mà bạn nhận được.';

  @override
  String get joinField => 'Liên kết mời';

  @override
  String get joinAction => 'Tham gia';

  @override
  String get joinDone =>
      'Bạn đã tham gia. Tài liệu sẽ xuất hiện trong thư viện sau giây lát.';

  @override
  String get plusBenefitCloud => 'Bản sao đám mây trên mọi thiết bị';

  @override
  String get plusBenefitCloudDetail =>
      'Tài liệu của bạn, cùng PDF, hình ảnh và bản ghi âm, luôn đồng bộ ở mọi nơi';

  @override
  String get plusBenefitShare => 'Chia sẻ qua liên kết';

  @override
  String get plusBenefitShareDetail =>
      'Mời người khác xem hoặc sửa; họ tham gia miễn phí';

  @override
  String get aiBarLabel => 'AI';

  @override
  String get aiBarTooltip => 'Hỏi AI';

  @override
  String plusGet(String plan) {
    return 'Nhận $plan';
  }

  @override
  String get settingsHelpSection => 'Trợ giúp';

  @override
  String get feedbackMenu => 'Gửi góp ý';

  @override
  String get feedbackTitle => 'Gửi góp ý';

  @override
  String get feedbackKindLabel => 'Góp ý về điều gì?';

  @override
  String get feedbackKindBug => 'Lỗi';

  @override
  String get feedbackKindIdea => 'Ý tưởng';

  @override
  String get feedbackKindOther => 'Khác';

  @override
  String get feedbackTextLabel => 'Lời nhắn của bạn';

  @override
  String get feedbackPlaceholderBug =>
      'Chuyện gì đã xảy ra, và bạn mong đợi điều gì?';

  @override
  String get feedbackPlaceholderIdea => 'Bạn muốn làm được điều gì?';

  @override
  String get feedbackPlaceholderOther => 'Hãy viết bất cứ điều gì.';

  @override
  String get feedbackSentAlong =>
      'Gửi kèm lời nhắn: phiên bản ứng dụng, nền tảng và ngôn ngữ. Không có gì khác về bạn.';

  @override
  String get feedbackSentAlongSignedIn =>
      'Gửi kèm lời nhắn: phiên bản ứng dụng, nền tảng, ngôn ngữ và tài khoản của bạn, để chúng tôi biết đó là của bạn.';

  @override
  String get feedbackSend => 'Gửi';

  @override
  String get feedbackRetry => 'Thử lại';

  @override
  String get feedbackThanks => 'Cảm ơn bạn! Chúng tôi đọc mọi lời nhắn.';

  @override
  String get feedbackErrorSlowDown =>
      'Bạn đã gửi nhiều lời nhắn trong thời gian ngắn. Hãy thử lại sau.';

  @override
  String get feedbackErrorNetwork =>
      'Không kết nối được với máy chủ. Hãy kiểm tra mạng rồi thử lại.';

  @override
  String get feedbackErrorUnavailable =>
      'Hiện chưa gửi được lời nhắn. Hãy thử lại sau giây lát.';

  @override
  String get feedbackErrorText => 'Lời nhắn trống hoặc quá dài.';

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
    return 'Tiết kiệm $percent%';
  }

  @override
  String plusPerMonthEquivalent(String price) {
    return 'Tương đương $price mỗi tháng';
  }

  @override
  String plusStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dùng thử miễn phí $days ngày',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenYearly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Miễn phí $days ngày, sau đó $price mỗi năm. Hủy bất cứ lúc nào.',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenMonthly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Miễn phí $days ngày, sau đó $price mỗi tháng. Hủy bất cứ lúc nào.',
    );
    return '$_temp0';
  }

  @override
  String get plusLifetimeNote => 'Trả một lần. Của bạn mãi mãi.';

  @override
  String get plusTermsOfUse => 'Điều khoản sử dụng';

  @override
  String get plusPrivacyPolicy => 'Chính sách quyền riêng tư';

  @override
  String plusReasonCloud(String plan) {
    return 'Sao lưu đám mây thuộc $plan';
  }

  @override
  String get welcomeSkip => 'Bỏ qua';

  @override
  String get welcomeNext => 'Tiếp';

  @override
  String get welcomeStart => 'Bắt đầu';

  @override
  String welcomePageOf(int page, int count) {
    return 'Trang $page trên $count';
  }

  @override
  String get welcomeToolsTitle => 'Ghi chú, bảng trắng và sơ đồ ở cùng một nơi';

  @override
  String get welcomeToolsBody =>
      'Sổ tay viết tay, bảng trắng tự do và sơ đồ kỹ thuật, trong cùng một ứng dụng.';

  @override
  String get welcomeYoursTitle => 'Tài liệu của bạn là của bạn';

  @override
  String get welcomeYoursUnlimited =>
      'Không giới hạn và miễn phí trên thiết bị này';

  @override
  String get welcomeYoursExport => 'Có sẵn PDF và mọi kiểu xuất';

  @override
  String get welcomeYoursNoAccount => 'Không cần tài khoản';

  @override
  String welcomePlusTitleTrial(String plan) {
    return 'Dùng thử $plan miễn phí';
  }

  @override
  String welcomePlusTitle(String plan) {
    return 'Còn nhiều hơn với $plan';
  }

  @override
  String get welcomePlusTemplates => 'Mẫu, giấy và bìa';

  @override
  String get welcomePlusNote => 'Không bắt buộc. Mọi thứ khác vẫn miễn phí.';

  @override
  String get welcomeSeePlan => 'Xem gói';

  @override
  String get welcomeContinueFree => 'Tiếp tục miễn phí';

  @override
  String backupNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tài liệu của bạn chỉ có trên thiết bị này',
    );
    return '$_temp0';
  }

  @override
  String get backupNudgeBody =>
      'Giữ miễn phí một bản sao của tất cả trong một tệp, không cần tài khoản.';

  @override
  String backupNudgeCloud(String plan) {
    return 'Bản sao đám mây với $plan';
  }

  @override
  String get backupNudgeDismiss => 'Không hiện lại';

  @override
  String get cmdExportVideo => 'Video…';

  @override
  String get videoTitle => 'Xuất video';

  @override
  String get videoFormat => 'Khung hình';

  @override
  String get videoFormatVertical => 'Dọc';

  @override
  String get videoFormatHorizontal => 'Ngang';

  @override
  String get videoFormatSquare => 'Vuông';

  @override
  String get videoLength => 'Thời lượng';

  @override
  String videoSeconds(int count) {
    return '$count giây';
  }

  @override
  String videoMinutes(int count) {
    return '$count phút';
  }

  @override
  String get videoHand => 'Bàn tay';

  @override
  String get videoHandHand => 'Bàn tay';

  @override
  String get videoHandPen => 'Chỉ có bút';

  @override
  String get videoHandNone => 'Không có';

  @override
  String videoWatermark(String app) {
    return 'Tạo bằng $app';
  }

  @override
  String videoFreeNote(int seconds, String mark, String plan) {
    return 'Video miễn phí: tối đa $seconds giây ở 720p, trên bảng trắng, có dòng chữ nhỏ “$mark”. Hãy thử mọi thứ trong bản xem trước; $plan tạo video 1080p không có dòng chữ đó.';
  }

  @override
  String get videoEmpty => 'Trang này trống nên chưa có gì để vẽ.';

  @override
  String get videoMake => 'Tạo video';

  @override
  String videoWorking(int percent) {
    return 'Đang tạo video… $percent %';
  }

  @override
  String get videoDone => 'Video của bạn đã sẵn sàng.';

  @override
  String get videoShare => 'Chia sẻ';

  @override
  String get videoSave => 'Lưu…';

  @override
  String get videoSaveToPhotos => 'Lưu vào Ảnh';

  @override
  String get videoSavedToPhotos => 'Đã lưu vào Ảnh.';

  @override
  String get videoPhotosFailed =>
      'Không thể lưu video vào Ảnh. Hãy kiểm tra quyền thêm ảnh của ứng dụng trong Cài đặt.';

  @override
  String get videoFailed => 'Không thể tạo video trên thiết bị này.';

  @override
  String get videoRetry => 'Thử lại';

  @override
  String get videoBoard => 'Bảng';

  @override
  String get videoBoardWhite => 'Bảng trắng';

  @override
  String get videoBoardChalk => 'Bảng phấn';

  @override
  String get videoBoardGlass => 'Bảng kính';

  @override
  String get videoBoardGreen => 'Phông xanh';

  @override
  String get videoBoardGreenHint =>
      'Nền xanh lá phẳng, để ghép hình vẽ lên cảnh quay khác trong trình dựng video của bạn.';

  @override
  String get videoTool => 'Công cụ';

  @override
  String get videoToolPen => 'Bút';

  @override
  String get videoToolMarker => 'Bút dạ';

  @override
  String get videoToolChalk => 'Phấn';

  @override
  String get videoToolPencil => 'Bút chì';

  @override
  String get videoSkin => 'Màu da';

  @override
  String videoSkinTone(int number) {
    return 'Màu da $number';
  }

  @override
  String get videoSleeve => 'Tay áo';

  @override
  String videoSleeveColor(int number) {
    return 'Tay áo $number';
  }

  @override
  String get videoSleeveNone => 'Không tay áo';

  @override
  String get videoLeftHanded => 'Tay trái';

  @override
  String get videoPages => 'Trang';

  @override
  String get videoPagesCurrent => 'Trang này';

  @override
  String get videoPagesAll => 'Tất cả các trang';

  @override
  String get videoClean => 'Bỏ hình mờ';

  @override
  String get videoPlanChalk =>
      'Video của bạn với bảng phấn và không có hình mờ';

  @override
  String get videoPlanGlass =>
      'Video của bạn với bảng kính và không có hình mờ';

  @override
  String get videoPlanGreen =>
      'Video của bạn với phông xanh và không có hình mờ';

  @override
  String get videoPlanHand =>
      'Video của bạn với bàn tay bạn chọn và không có hình mờ';

  @override
  String get videoPlanPages =>
      'Video của bạn với tất cả các trang và không có hình mờ';

  @override
  String videoPlanLength(String length) {
    return 'Video $length của bạn không có hình mờ';
  }

  @override
  String get videoPlanClean => 'Video 1080p của bạn không có hình mờ';

  @override
  String get videoPlanFree => 'Tạo với tùy chọn miễn phí';

  @override
  String get videoKeepEditing =>
      'Chỉnh sửa tiếp trong CapCut hoặc trình dựng video bất kỳ';

  @override
  String get videoAgain => 'Đổi tùy chọn';

  @override
  String plusReasonVideo(String plan) {
    return 'Mọi loại bảng và bàn tay, video dài hơn và không có hình mờ thuộc $plan';
  }

  @override
  String get plusBenefitVideo => 'Video theo ý bạn, không có hình mờ';

  @override
  String get plusBenefitVideoDetail =>
      'Bảng phấn, bảng kính và phông xanh, mọi bàn tay, tất cả các trang, tối đa 3 phút ở 1080p';

  @override
  String get settingsDeviceAccount => 'Tài khoản trên thiết bị này';

  @override
  String settingsDeviceAccountDetail(String plan) {
    return 'Thêm email để dùng $plan trên các thiết bị khác của bạn';
  }

  @override
  String get settingsDeviceAccountAddEmail => 'Thêm email';

  @override
  String settingsDeviceAccountFooter(String plan) {
    return 'Nếu bạn đăng nhập vào tài khoản đã có, hãy chạm Khôi phục giao dịch mua ở đó để mang $plan theo.';
  }

  @override
  String get accountDeleteBodyDevice =>
      'Tài khoản trên thiết bị này, các dự án của bạn trên đám mây, tệp của chúng và chỗ của bạn trong các dự án được chia sẻ sẽ bị xóa vĩnh viễn. Tài liệu trên thiết bị này không bị ảnh hưởng.';

  @override
  String get settingsPlusDetailAi =>
      'AI biết vẽ, mọi loại giấy và mẫu, cùng nhiều thứ khác';

  @override
  String get settingsPlusDetail =>
      'Mọi loại giấy, bìa và mẫu, cùng nhiều thứ khác';

  @override
  String plusWelcomeTitle(String plan) {
    return 'Chào mừng đến với $plan';
  }

  @override
  String get plusWelcomeBody => 'Tất cả những điều này giờ đã mở cho bạn.';

  @override
  String get plusWelcomeStart => 'Bắt đầu';

  @override
  String get plusTryIt => 'Dùng thử';

  @override
  String plusOwnedTitle(String plan) {
    return '$plan của bạn';
  }

  @override
  String get plusOwnedManage => 'Quản lý gói đăng ký';

  @override
  String get plusOwnedOpenPage => 'Mở trang gói đăng ký';

  @override
  String get plusOwnedRenews =>
      'Gói đăng ký của bạn tự động gia hạn. Bạn có thể đổi hoặc hủy bất cứ lúc nào.';

  @override
  String get plusOwnedLifetime => 'Của bạn trọn đời, không cần gia hạn.';

  @override
  String get settingsPlusOwnedDetail => 'Mọi thứ đã được mở khóa';

  @override
  String packDownloadUsageBy(String owner) {
    return '$owner nói gì về các biểu tượng này';
  }

  @override
  String packDownloadOwnerPage(String owner) {
    return 'Mở trang của $owner';
  }

  @override
  String get packDownloadAdd => 'Tải xuống và thêm';

  @override
  String get packDownloadUpdate => 'Tải xuống và cập nhật';

  @override
  String packDownloadFrom(String owner) {
    return 'Tệp zip đi thẳng từ $owner đến thiết bị này và bị xóa khi thư viện được tạo xong.';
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

    return 'Đang tải… $doneString trên $totalString MB';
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

    return 'Đang tải tệp zip $file trên $files… $doneString trên $totalString MB';
  }

  @override
  String packDownloadProgressNoSize(double done) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);

    return 'Đang tải… $doneString MB';
  }

  @override
  String get packDownloadCancel => 'Hủy';

  @override
  String get packDownloadCancelled =>
      'Đã dừng tải xuống. Không có gì được thêm.';

  @override
  String packDownloadFailed(String owner) {
    return 'Không tải được từ $owner, hoặc việc tải bị ngắt giữa chừng. Hãy kiểm tra kết nối rồi thử lại.';
  }

  @override
  String packDownloadUnexpected(String owner) {
    return 'Thứ nhận được từ $owner không phải bản tải biểu tượng; có thể họ đã chuyển nó đi. Hãy mở trang của họ, tải tệp zip và dùng “Tôi đã có tệp zip”.';
  }

  @override
  String get packDownloadHaveZip => 'Tôi đã có tệp zip';

  @override
  String get accountContinueApple => 'Tiếp tục với Apple';

  @override
  String get accountContinueGoogle => 'Tiếp tục với Google';

  @override
  String get accountContinueEmail => 'Tiếp tục với email';

  @override
  String get accountSocialEmailTaken =>
      'Email này đã có tài khoản. Hãy tiếp tục với email và đăng nhập bằng mật khẩu.';

  @override
  String accountSocialFailed(String provider) {
    return 'Không đăng nhập được với $provider. Hãy thử lại.';
  }

  @override
  String plusWebBody(String plan, String app) {
    return '$plan được mua trong ứng dụng $app cho điện thoại, máy tính bảng hoặc máy tính. Đăng nhập ở đây bằng tài khoản bạn dùng ở đó, và gói cũng dùng được trong trình duyệt.';
  }

  @override
  String get plusWebSignIn => 'Đã đăng ký gói? Đăng nhập';

  @override
  String get plusWebCheck => 'Kiểm tra lại gói của tôi';

  @override
  String plusWebNotYet(String plan) {
    return 'Tài khoản này chưa có $plan.';
  }

  @override
  String get plusWebPricing => 'Gói và giá';

  @override
  String get plusWebDownload => 'Tải ứng dụng';

  @override
  String get accountStaySignedIn => 'Duy trì đăng nhập trên trình duyệt này';

  @override
  String get accountStaySignedInHint =>
      'Hãy tắt trên máy tính dùng chung: đóng thẻ là bạn sẽ đăng xuất.';

  @override
  String tabElsewhereTitle(String app) {
    return '$app đang mở ở thẻ khác';
  }

  @override
  String get tabElsewhereBody =>
      'Tài liệu của bạn được giữ trong trình duyệt này, và mỗi lúc chỉ một thẻ làm việc với chúng để không có gì bị ghi đè.';

  @override
  String tabElsewhereUseHere(String app) {
    return 'Dùng $app ở đây';
  }

  @override
  String get cmdInsertMermaid => 'Sơ đồ từ Mermaid…';

  @override
  String get mermaidTitle => 'Sơ đồ từ Mermaid';

  @override
  String get mermaidFieldLabel => 'Văn bản Mermaid';

  @override
  String get mermaidFieldHint =>
      'flowchart TD\n  A[Bắt đầu] --> B(Kiểm tra)\n  B -->|OK| C[Xong]';

  @override
  String get mermaidPaste => 'Dán';

  @override
  String get mermaidInsert => 'Chèn sơ đồ';

  @override
  String mermaidElements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phần tử',
    );
    return '$_temp0';
  }

  @override
  String mermaidLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count đường nối',
      zero: 'không có đường nối',
    );
    return '$_temp0';
  }

  @override
  String mermaidReady(String elements, String links) {
    return '$elements, $links. Chúng sẽ thành các hình bạn có thể di chuyển và sửa.';
  }

  @override
  String mermaidNotDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dòng này sẽ không có trong hình vẽ:',
    );
    return '$_temp0';
  }

  @override
  String mermaidNotDrawnLine(int line, String text) {
    return 'Dòng $line: $text';
  }

  @override
  String mermaidNotDrawnMore(int count) {
    return 'và $count dòng nữa';
  }

  @override
  String get mermaidNote =>
      'Được đọc trên thiết bị này: không cần tài khoản, gói hay internet. Hỗ trợ lưu đồ và các sơ đồ trạng thái, tuần tự, lớp, thực thể.';

  @override
  String mermaidTooLong(int max) {
    return 'Văn bản quá dài: giới hạn là $max ký tự.';
  }

  @override
  String mermaidUnsupportedKind(String kind) {
    return 'Chưa hỗ trợ sơ đồ “$kind”. Hiện hỗ trợ lưu đồ và các sơ đồ trạng thái, tuần tự, lớp, thực thể.';
  }

  @override
  String get mermaidNoHeader =>
      'Hãy bắt đầu bằng loại sơ đồ: “flowchart TD”, “stateDiagram-v2”, “sequenceDiagram”, “classDiagram” hoặc “erDiagram”.';

  @override
  String mermaidSyntax(int line, String part) {
    return 'Dòng $line: không hiểu: “$part”.';
  }

  @override
  String mermaidUnsupported(int line) {
    return 'Dòng $line: phần này của Mermaid chưa được hỗ trợ.';
  }

  @override
  String mermaidGroupLink(int line, String name) {
    return 'Dòng $line: không hỗ trợ nối tới toàn bộ “$name”. Hãy nối tới một phần tử bên trong.';
  }

  @override
  String mermaidUnclosed(int line, String name) {
    return 'Dòng $line: “$name” chưa được đóng.';
  }

  @override
  String mermaidTooMany(int nodes, int links) {
    return 'Quá lớn: tối đa $nodes phần tử và $links đường nối.';
  }

  @override
  String get mermaidNoNodes => 'Chưa có gì để vẽ.';
}
