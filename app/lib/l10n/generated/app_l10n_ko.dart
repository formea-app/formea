// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppL10nKo extends AppL10n {
  AppL10nKo([String locale = 'ko']) : super(locale);

  @override
  String get homeBoardHint => '스티커 메모';

  @override
  String get homeDiagramHint => '순서도, UML';

  @override
  String get homeSketchHint => '자유롭게 그리기';

  @override
  String get homeNotebookHint => '손글씨 필기';

  @override
  String get homeTemplates => '템플릿으로 시작';

  @override
  String get homeRecent => '최근 문서';

  @override
  String get homeFavorites => '즐겨찾기';

  @override
  String get homeTrash => '휴지통';

  @override
  String get homeEmpty => '위의 카드를 눌러 첫 문서를 만들어 보세요.';

  @override
  String get homeSearch => '문서 검색';

  @override
  String homeNoMatch(String query) {
    return '“$query”에 맞는 문서가 없어요.';
  }

  @override
  String get homeInside => '문서 안에서';

  @override
  String get homeInsideReading => '문서 안에서 찾는 중…';

  @override
  String get homeInsideHandwriting => '손글씨를 읽고 있어요…';

  @override
  String homeInsideMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count페이지 더',
    );
    return '$_temp0';
  }

  @override
  String homeTrashNote(int days) {
    return '휴지통의 문서는 $days일 뒤에 삭제돼요.';
  }

  @override
  String get homeTrashEmpty => '휴지통이 비어 있어요.';

  @override
  String get homeBack => '문서로 돌아가기';

  @override
  String get homeQuickPage => '바로 쓰기';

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
    return '지금 만드는 문서는 “$name”에 들어가요.';
  }

  @override
  String get homeSubjects => '과목';

  @override
  String get homeAllDocuments => '전체';

  @override
  String get subjectAdd => '과목 추가';

  @override
  String get subjectNewTitle => '새 과목';

  @override
  String get subjectEditTitle => '과목 편집';

  @override
  String get subjectNameLabel => '이름';

  @override
  String get subjectNameHint => '수학, 역사, 화학…';

  @override
  String get subjectColorLabel => '색상';

  @override
  String get subjectIconLabel => '아이콘';

  @override
  String get subjectCreate => '추가';

  @override
  String get subjectSave => '저장';

  @override
  String get subjectRename => '이름 변경…';

  @override
  String get subjectRecolor => '색상 변경…';

  @override
  String get subjectChangeIcon => '아이콘 변경…';

  @override
  String get subjectDelete => '과목 삭제…';

  @override
  String subjectDeleteTitle(String name) {
    return '“$name”을(를) 삭제할까요?';
  }

  @override
  String get subjectDeleteBody => '안에 있던 문서는 지워지지 않고 ‘전체’에 남아요.';

  @override
  String get subjectDeleteAction => '삭제';

  @override
  String get subjectIconBook => '독서';

  @override
  String get subjectIconCalculator => '수학';

  @override
  String get subjectIconFlask => '화학';

  @override
  String get subjectIconAtom => '물리';

  @override
  String get subjectIconLeaf => '생물';

  @override
  String get subjectIconGlobe => '지리';

  @override
  String get subjectIconLandmark => '역사';

  @override
  String get subjectIconLanguages => '외국어';

  @override
  String get subjectIconPalette => '미술';

  @override
  String get subjectIconMusic => '음악';

  @override
  String get subjectIconCode => '컴퓨터';

  @override
  String get subjectIconDumbbell => '체육';

  @override
  String get entryMoveToSubject => '과목으로 이동';

  @override
  String get entryNoSubject => '과목 없음';

  @override
  String get entryNewSubject => '새 과목…';

  @override
  String get entryOpen => '열기';

  @override
  String get entryRename => '이름 변경…';

  @override
  String get entryDuplicate => '복제';

  @override
  String get entryFavorite => '즐겨찾기에 추가';

  @override
  String get entryUnfavorite => '즐겨찾기에서 제거';

  @override
  String get entryTrash => '휴지통으로 이동';

  @override
  String get entryRestore => '복원';

  @override
  String get entryDelete => '영구 삭제';

  @override
  String get entryActions => '더 보기';

  @override
  String get editedJustNow => '방금 편집함';

  @override
  String editedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분 전 편집',
    );
    return '$_temp0';
  }

  @override
  String editedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count시간 전 편집',
    );
    return '$_temp0';
  }

  @override
  String get editedYesterday => '어제 편집함';

  @override
  String editedOn(String date) {
    return '$date 편집';
  }

  @override
  String get untitled => '제목 없음';

  @override
  String copyOf(String title) {
    return '$title 사본';
  }

  @override
  String get defaultPageName => '페이지 1';

  @override
  String get defaultLayerName => '레이어 1';

  @override
  String get cmdNew => '새로 만들기';

  @override
  String get cmdOpen => '열기…';

  @override
  String get cmdSave => '저장';

  @override
  String get cmdSaveAs => '다른 이름으로 저장…';

  @override
  String get cmdClose => '닫기';

  @override
  String get cmdImportDrawio => 'draw.io 가져오기…';

  @override
  String get cmdImportPdf => 'PDF 가져오기…';

  @override
  String get cmdVersions => '이전 버전';

  @override
  String get versionsEmpty => '작업하는 동안 이 문서의 이전 버전이 여기에 표시됩니다.';

  @override
  String get versionsFooter => '이 기기에만 보관됩니다. 공간이 부족하면 오래된 것부터 사라집니다.';

  @override
  String versionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count페이지',
    );
    return '$_temp0';
  }

  @override
  String get versionRestoreMessage => '되돌려도 지금 문서는 이 목록에 남습니다.';

  @override
  String get versionRestore => '이 버전으로 되돌리기';

  @override
  String get versionOpenCopy => '사본으로 열기';

  @override
  String get versionFailed => '이 버전을 열 수 없습니다. 문서는 바뀌지 않았습니다.';

  @override
  String get cmdFind => '찾기…';

  @override
  String get cmdPresent => '프레젠테이션';

  @override
  String importedPageName(int number) {
    return '페이지 $number';
  }

  @override
  String get cmdInsertImage => '그림…';

  @override
  String get cmdHome => '홈';

  @override
  String get cmdSettings => '설정…';

  @override
  String cmdAbout(String appName) {
    return '$appName 정보';
  }

  @override
  String get menuFile => '파일';

  @override
  String get menuEdit => '편집';

  @override
  String get menuInsert => '삽입';

  @override
  String get menuArrange => '정렬';

  @override
  String get menuView => '보기';

  @override
  String get menuWindow => '윈도우';

  @override
  String get menuHelp => '도움말';

  @override
  String get menuOpenRecent => '최근 파일 열기';

  @override
  String get menuNoRecent => '최근 파일 없음';

  @override
  String get menuExport => '내보내기';

  @override
  String get exportEditable => 'Formea에서 편집 가능';

  @override
  String get exportEditableDetail => '그림 안에 문서도 함께 저장해요. 가린 부분도 포함돼요.';

  @override
  String get exportDrawioDetail =>
      '모든 페이지를 내보내 이어서 편집할 수 있어요. 손글씨는 이미지로 들어갑니다.';

  @override
  String get menuButton => '메뉴';

  @override
  String tabClose(String title) {
    return '$title 닫기';
  }

  @override
  String get tabUnsaved => '아직 저장 안 됨';

  @override
  String get statusSaving => '저장 중…';

  @override
  String bannerSaveFailed(String title) {
    return '“$title”을(를) 저장하지 못했어요. 변경한 내용은 여기 그대로 있어요.';
  }

  @override
  String get bannerRetry => '다시 시도';

  @override
  String get bannerSaveCopy => '사본 저장…';

  @override
  String get renameTitle => '이름 변경';

  @override
  String get renameLabel => '제목';

  @override
  String get renameConfirm => '변경';

  @override
  String get dialogCancel => '취소';

  @override
  String get deleteForeverTitle => '영구 삭제할까요?';

  @override
  String deleteForeverBody(String name) {
    return '“$name”을(를) 삭제하면 되돌릴 수 없어요.';
  }

  @override
  String get deleteForeverAction => '삭제';

  @override
  String get importTitle => 'draw.io 파일을 가져올까요?';

  @override
  String importBody(String name) {
    return '“$name”은(는) draw.io 다이어그램이에요. 새 문서로 가져올까요?';
  }

  @override
  String get importAction => '가져오기';

  @override
  String get importWarningsTitle => '일부가 달라진 채 가져왔어요';

  @override
  String get importKeptNote =>
      '바꾸지 않은 부분은 여기에 보이지 않는 것까지 draw.io에 원래 그대로 돌아가요.';

  @override
  String get importWarningsIntro => '원본과 다르게 보이는 부분이 있어요:';

  @override
  String get importWarningsOk => '확인';

  @override
  String importSummaryTitle(int imported, int total) {
    return '파일 $total개 중 $imported개를 가져왔어요';
  }

  @override
  String get importSummaryWhere => '가져온 파일은 라이브러리에 있어요.';

  @override
  String get warnUnknownShape => '맞는 도형이 없어 사각형으로 그린 도형';

  @override
  String get warnApproximatedShape => '가장 비슷한 도형으로 그린 도형';

  @override
  String get warnUnsupportedStyle => '단순하게 바꾼 스타일 설정';

  @override
  String get warnUnsupportedArrow => '가장 비슷한 모양으로 바꾼 화살촉';

  @override
  String get warnUnresolvedEndpoint => '연결되지 않은 연결선 끝';

  @override
  String get warnDroppedLink => '웹 주소가 아니어서 여기서는 열리지 않는 링크';

  @override
  String get warnExternalImage => '자리만 남긴 웹 그림';

  @override
  String get warnUnreadableImage => '읽지 못한 그림';

  @override
  String get warnMisplacedCell => '첫 레이어로 옮긴 요소';

  @override
  String get warnDroppedContent => '여기서는 보이지 않는 내용';

  @override
  String get warnHiddenContent => '원본에서 숨겨진 요소: 계속 숨겨져 있지만 보내는 사본에는 포함돼요';

  @override
  String get warnUnreadablePage => '읽지 못해 빈 채로 가져온 페이지';

  @override
  String openLinkTitle(String site) {
    return '브라우저에서 $site을(를) 열까요?';
  }

  @override
  String get openLinkAction => '열기';

  @override
  String get warnMissingIcons => '라이브러리를 추가할 때까지 상자로 보이는 아이콘';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsAppearance => '화면 모드';

  @override
  String get themeSystem => '시스템 설정';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get settingsLanguage => '언어';

  @override
  String get languageSystem => '시스템 설정';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get settingsNewDocuments => '새 문서 종류';

  @override
  String get settingsPen => '펜으로만 그리기';

  @override
  String get settingsPenHint => '펜을 쓰는 동안 손가락은 그리지 않고 보드를 옮기거나 선택해요.';

  @override
  String get settingsRest => '손을 대고 쓰기';

  @override
  String get settingsRestHint =>
      '손가락이나 배터리 없는 펜을 위한 설정이에요. 펜이나 지우개를 쓰는 동안에는 한 곳의 터치만 인식해서 화면에 손을 올려도 돼요. 페이지를 옮기려면 먼저 선택 도구를 고르세요.';

  @override
  String get settingsHold => '그린 뒤 길게 누르기';

  @override
  String get settingsHoldHint => '획을 끝낸 자리에서 잠시 멈추면 손으로 그린 선이나 도형이 반듯해집니다.';

  @override
  String get settingsScribble => '덧칠해서 지우기';

  @override
  String get settingsScribbleHint =>
      '쓴 글씨 위로 펜을 여러 번 왔다 갔다 하면 지워집니다. 연필과 형광펜으로는 지워지지 않습니다.';

  @override
  String get backupSection => '백업';

  @override
  String get backupAll => '모두 백업…';

  @override
  String get backupRestore => '백업 복원…';

  @override
  String get backupHint =>
      '모든 문서를 파일 하나에 담아 원하는 곳에 보관하세요. 무료이며 계정이 필요 없습니다. 복원은 추가만 하므로 여기 있는 문서가 바뀌거나 삭제되지 않습니다. 이전 버전은 포함되지 않습니다.';

  @override
  String get backupBusy => '처리 중…';

  @override
  String get backupDone => '백업을 저장했습니다';

  @override
  String backupCount(int count) {
    return '백업에 담긴 문서: $count';
  }

  @override
  String backupLeftOut(int count) {
    return '읽을 수 없어 빠진 문서: $count';
  }

  @override
  String get restoreDone => '백업을 복원했습니다';

  @override
  String restoreAdded(int count) {
    return '추가된 문서: $count';
  }

  @override
  String restoreAlready(int count) {
    return '이미 있는 같은 문서: $count';
  }

  @override
  String restoreLeftOut(int count) {
    return '추가하지 못한 문서: $count';
  }

  @override
  String restoreNotABackup(String name) {
    return '“$name”에는 Formea 문서가 없습니다.';
  }

  @override
  String get backupFailed => '완료하지 못했습니다. 남은 저장 공간을 확인하고 다시 시도하세요.';

  @override
  String get settingsDone => '완료';

  @override
  String get aboutBody => '끝없는 캔버스에 그리는 보드와 다이어그램. 계정이 필요 없고, 문서는 이 기기에 남아요.';

  @override
  String noticeSaveFailed(String title) {
    return '“$title”을(를) 저장하지 못했어요.';
  }

  @override
  String noticeNotABoardFile(String name) {
    return '“$name”은(는) 이 앱에서 열 수 없는 문서예요.';
  }

  @override
  String noticeCorruptFile(String name) {
    return '“$name”이(가) 손상되어 열지 못했어요.';
  }

  @override
  String noticeNeedsNewerApp(String name) {
    return '“$name”은(는) 더 새로운 버전에서 만들었어요. 앱을 업데이트하면 열 수 있어요.';
  }

  @override
  String noticeUnreadableFile(String name) {
    return '“$name”을(를) 읽지 못했어요. 옮겨졌거나 삭제되었을 수 있어요.';
  }

  @override
  String noticeNotDrawio(String name) {
    return '“$name”은(는) draw.io 다이어그램이 아니에요.';
  }

  @override
  String noticePictureOnly(String name) {
    return '“$name”은(는) 그림일 뿐이에요. 문서 없이 저장되었어요.';
  }

  @override
  String noticeMalformedDrawio(String name) {
    return '“$name”이(가) 손상되어 가져오지 못했어요.';
  }

  @override
  String noticeDrawioTooLarge(String name) {
    return '“$name”은(는) 너무 커서 가져올 수 없어요.';
  }

  @override
  String noticePdfUnreadable(String name) {
    return 'PDF “$name”을(를) 열지 못했어요.';
  }

  @override
  String noticePdfPassword(String name) {
    return 'PDF “$name”에 비밀번호가 걸려 있어요. 비밀번호를 없앤 뒤 다시 가져오세요.';
  }

  @override
  String noticePdfTooLarge(String name) {
    return 'PDF “$name”은(는) 너무 커서 가져올 수 없어요.';
  }

  @override
  String get noticeExported => '내보냈어요.';

  @override
  String get noticeExportFailed => '내보내지 못했어요.';

  @override
  String get noticeUndoPartial => '일부 변경은 취소하지 못했어요.';

  @override
  String get noticeRedoPartial => '일부 변경은 다시 실행하지 못했어요.';

  @override
  String get noticeRestHand => '화면에 손을 대고 쓸 수 있어요.';

  @override
  String get noticeRestHandAction => '켜기';

  @override
  String get presentKeepTitle => '쓴 내용을 남길까요?';

  @override
  String get presentKeepVersions => '버려도 “이전 버전”에 남아 있어요.';

  @override
  String get presentKeepUndo => '버려도 실행 취소로 되돌릴 수 있어요.';

  @override
  String get presentKeep => '남기기';

  @override
  String get presentDiscard => '쓴 내용 버리기';

  @override
  String outsideUnsupported(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개를 넣지 못했어요.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnreadableImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '그림 $count개를 읽지 못했어요.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnconvertedImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '그림 $count개는 이 기기에서 변환할 수 없는 형식이에요.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideImageTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '그림 $count개가 너무 커요.',
    );
    return '$_temp0';
  }

  @override
  String get outsidePasteTooLarge => '한 번에 넣기에는 너무 많아서 일부가 빠졌어요.';

  @override
  String outsideTooManyPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '한 번에 너무 많아서 그림 $count개가 빠졌어요.',
    );
    return '$_temp0';
  }

  @override
  String get outsideTextTruncated => '텍스트가 너무 길어서 잘렸어요.';

  @override
  String get outsideNewerClipboard => '더 새로운 버전에서 복사한 내용이라 여기에 붙여넣을 수 없어요.';

  @override
  String outsideFailed(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '앱에 문제가 생겨 항목 $count개를 넣지 못했어요.',
    );
    return '$_temp0 $detail';
  }

  @override
  String get tplClassDiagram => '클래스 다이어그램';

  @override
  String get tplSequence => '시퀀스';

  @override
  String get tplFlowchart => '순서도';

  @override
  String get tplClientServer => '클라이언트와 서버';

  @override
  String get tplErModel => '데이터 모델';

  @override
  String get tplNetwork => '네트워크';

  @override
  String get tplCircuit => '회로';

  @override
  String get tplBrainstorm => '브레인스토밍';

  @override
  String get tplKanban => '작업 보드';

  @override
  String get tplRetrospective => '회고';

  @override
  String get tplClassEntity => '엔티티';

  @override
  String get tplClassEntityBody => '+ id: Id\n+ 생성일: 날짜';

  @override
  String get tplClassUser => '사용자';

  @override
  String get tplClassUserBody => '+ 이름: 텍스트\n+ 이메일: 텍스트\n---\n+ 주문하기()';

  @override
  String get tplClassOrder => '주문';

  @override
  String get tplClassOrderBody => '+ 합계: 숫자\n+ 상태: 텍스트\n---\n+ 결제하기()';

  @override
  String get tplClassPlaces => '주문함';

  @override
  String get tplSeqUser => '사용자';

  @override
  String get tplSeqApp => '앱';

  @override
  String get tplSeqServer => '서버';

  @override
  String get tplSeqRequest => '목록 열기';

  @override
  String get tplSeqQuery => '항목 요청';

  @override
  String get tplSeqResult => '항목';

  @override
  String get tplSeqResponse => '목록 표시';

  @override
  String get tplFlowStart => '시작';

  @override
  String get tplFlowStep => '작업하기';

  @override
  String get tplFlowCheck => '맞나요?';

  @override
  String get tplFlowFix => '고치기';

  @override
  String get tplFlowEnd => '끝';

  @override
  String get tplYes => '예';

  @override
  String get tplNo => '아니요';

  @override
  String get tplCsClient => '클라이언트';

  @override
  String get tplCsBalancer => '로드 밸런서';

  @override
  String get tplCsServer => '서버';

  @override
  String get tplCsCache => '캐시';

  @override
  String get tplCsDatabase => '데이터베이스';

  @override
  String get tplErCustomer => '고객';

  @override
  String get tplErCustomerBody => 'PK id\n이름\n이메일';

  @override
  String get tplErOrder => '주문';

  @override
  String get tplErOrderBody => 'PK id\nFK 고객_id\n합계';

  @override
  String get tplErPlaces => '주문함';

  @override
  String get tplNetInternet => '인터넷';

  @override
  String get tplNetFirewall => '방화벽';

  @override
  String get tplNetRouter => '라우터';

  @override
  String get tplNetSwitch => '스위치';

  @override
  String get tplNetServer => '서버';

  @override
  String get tplNetLaptop => '노트북';

  @override
  String get tplBrainTopic => '중심 주제';

  @override
  String tplBrainIdea(int n) {
    return '아이디어 $n';
  }

  @override
  String get tplKanbanTodo => '할 일';

  @override
  String get tplKanbanDoing => '진행 중';

  @override
  String get tplKanbanDone => '완료';

  @override
  String tplKanbanTask(int n) {
    return '작업 $n';
  }

  @override
  String get tplRetroWell => '잘된 점';

  @override
  String get tplRetroImprove => '개선할 점';

  @override
  String get tplRetroActions => '실행할 일';

  @override
  String get tplRetroNote => '메모 추가';

  @override
  String get libManagerTitle => '도형 라이브러리';

  @override
  String libManagerShapes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '도형 $countString개',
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
      other: '아이콘 $countString개',
    );
    return '$_temp0';
  }

  @override
  String libManagerRelease(String release) {
    return '릴리스 $release';
  }

  @override
  String get libManagerAddHeading => '공식 다운로드에서 라이브러리 추가';

  @override
  String get libManagerAddIntro => '제공사가 공개한 zip으로 이 기기에서 아이콘 모음을 만들어요.';

  @override
  String get libManagerAdd => '추가…';

  @override
  String get libManagerUpdate => '업데이트…';

  @override
  String get libManagerRemove => '제거';

  @override
  String libManagerRemoveTitle(String name) {
    return '$name을(를) 제거할까요?';
  }

  @override
  String get libManagerRemoveBody =>
      '아이콘이 도형 패널에서 사라지고, 이 아이콘을 쓴 문서에는 다시 추가할 때까지 빈자리가 표시돼요.';

  @override
  String libManagerRemoveFailed(String name) {
    return '$name을(를) 제거하지 못했어요.';
  }

  @override
  String packImportTitle(String name) {
    return '$name 추가';
  }

  @override
  String packUpdateTitle(String name) {
    return '$name 업데이트';
  }

  @override
  String get packImportStepDownload => '제공사 웹사이트에서 아이콘 패키지를 다운로드하세요.';

  @override
  String get packImportOpenPage => '다운로드 페이지 열기';

  @override
  String get packImportCopyAddress => '주소 복사';

  @override
  String get packImportCopied => '주소를 복사했어요';

  @override
  String get packImportOpenFailed => '브라우저를 열지 못했어요. 주소를 복사해 직접 열어 주세요.';

  @override
  String get packImportStepChoose =>
      '다운로드한 zip 파일을 선택하세요. 파일이 여러 개라면 한꺼번에 모두 선택하세요.';

  @override
  String get packImportChoose => 'zip 파일 선택…';

  @override
  String get packImportBuilding => '라이브러리 만드는 중…';

  @override
  String packImportAdded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '도형 패널에 아이콘 $countString개를 추가했어요.',
    );
    return '$_temp0';
  }

  @override
  String packImportNotThisDownload(String name) {
    return '이 파일은 $name 아이콘 다운로드가 아니에요. 제공사 페이지에서 받은 zip을 선택하세요.';
  }

  @override
  String packImportUnreadable(String file) {
    return '“$file”은(는) 읽을 수 있는 zip 파일이 아니에요.';
  }

  @override
  String get packImportFailed => '라이브러리를 만들거나 저장하지 못했어요.';

  @override
  String get packImportLocal => '라이브러리는 이 기기에서 만들어요. 아무것도 업로드하지 않아요.';

  @override
  String get packImportDone => '완료';

  @override
  String get packImportLocalWeb =>
      '라이브러리는 이 브라우저에서 만들고 여기에 보관돼요. 아무것도 업로드하지 않아요.';

  @override
  String get homeTitle => '문서';

  @override
  String get homeMore => '더 보기';

  @override
  String get homeNewTooltip => '새 문서';

  @override
  String get homeAllTemplates => '모든 템플릿';

  @override
  String get menuOpenDocuments => '열린 문서';

  @override
  String get menuLibraries => '도형 라이브러리…';

  @override
  String get docActions => '문서 메뉴';

  @override
  String get dialogOk => '확인';

  @override
  String get aboutLicenses => '라이선스';

  @override
  String get licensesTitle => '라이선스';

  @override
  String get settingsPenSection => '펜';

  @override
  String plusTitle(String plan) {
    return '$plan';
  }

  @override
  String get plusHeadline => '모든 기능을 제한 없이';

  @override
  String plusReasonPapers(String plan) {
    return '이 속지는 $plan에 포함돼요';
  }

  @override
  String plusReasonCovers(String plan) {
    return '이 표지는 $plan에 포함돼요';
  }

  @override
  String plusReasonTemplates(String plan) {
    return '완성된 템플릿은 $plan에 포함돼요';
  }

  @override
  String plusReasonLibraries(String plan) {
    return '라이브러리 가져오기는 $plan에 포함돼요';
  }

  @override
  String plusReasonShapes(String plan) {
    return '나만의 도형은 $plan에 포함돼요';
  }

  @override
  String get plusBenefitPapers => '모든 속지와 표지';

  @override
  String get plusBenefitPapersDetail => '코넬, 플래너, 악보, 공학용 속지 등';

  @override
  String get plusBenefitTemplates => '완성된 템플릿';

  @override
  String get plusBenefitTemplatesDetail => '클래스 다이어그램, 순서도, 네트워크, 칸반 등';

  @override
  String get plusBenefitLibraries => '도형 라이브러리 가져오기';

  @override
  String get plusBenefitLibrariesDetail => '다른 사람이 만든 라이브러리를 가져오거나 직접 도형을 만들어요';

  @override
  String get plusOfferYearly => '연간';

  @override
  String get plusOfferMonthly => '월간';

  @override
  String get plusOfferLifetime => '평생';

  @override
  String plusPriceYearly(String price) {
    return '연 $price';
  }

  @override
  String plusPriceMonthly(String price) {
    return '월 $price';
  }

  @override
  String plusPriceLifetime(String price) {
    return '$price, 한 번만 결제';
  }

  @override
  String plusTrialBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 무료',
    );
    return '$_temp0';
  }

  @override
  String get plusBuy => '계속';

  @override
  String get plusRestore => '구매 복원';

  @override
  String get plusTerms => '구독은 해지할 때까지 자동으로 갱신돼요.';

  @override
  String get plusPreviewNote => '미리보기예요. 요금은 청구되지 않아요.';

  @override
  String get plusDodoNote =>
      '결제는 리셀러이자 공식 판매자(Merchant of Record)인 Dodo Payments에서 처리해요.';

  @override
  String get plusManageEmailed => '구독을 관리할 수 있는 링크를 이메일로 보냈어요.';

  @override
  String get plusManageFromReceipt =>
      '구독을 관리하려면 Dodo Payments 영수증 이메일의 링크를 열거나 고객 지원에 문의해 주세요.';

  @override
  String get plusUnavailable => '지금 스토어에 연결할 수 없어요. 잠시 후 다시 시도하세요.';

  @override
  String get plusOpenCheckout => '결제 페이지 열기';

  @override
  String get plusRetry => '다시 시도';

  @override
  String get plusFailed => '구매를 완료하지 못했어요.';

  @override
  String get plusNothingToRestore => '이 계정에는 이전 구매 내역이 없어요.';

  @override
  String plusActiveTitle(String plan) {
    return '$plan 이용 중';
  }

  @override
  String get plusActiveBody => '고마워요. 이 기기에서 모든 기능을 쓸 수 있어요.';

  @override
  String get plusDone => '완료';

  @override
  String get settingsPlanFree => '무료 플랜';

  @override
  String settingsPlanSee(String plan) {
    return '$plan 보기';
  }

  @override
  String get audioTitle => '녹음';

  @override
  String get audioRecord => '녹음하기';

  @override
  String get audioStop => '녹음 중지';

  @override
  String get audioHint => '소리는 이 페이지와 함께 저장돼요.';

  @override
  String get audioEmpty => '이 페이지에는 아직 녹음이 없어요.';

  @override
  String get audioPlay => '재생';

  @override
  String get audioPause => '일시 정지';

  @override
  String get audioDelete => '녹음 삭제';

  @override
  String get audioPosition => '녹음 재생 위치';

  @override
  String get audioDenied => '녹음하려면 시스템 설정에서 마이크를 허용하세요.';

  @override
  String get audioUnavailable => '이 기기에서는 녹음할 수 없어요.';

  @override
  String get audioSaved => '녹음을 이 페이지에 저장했어요';

  @override
  String get pageTextTitle => '이 페이지의 텍스트';

  @override
  String get pageTextReading => '페이지를 읽는 중…';

  @override
  String get pageTextEmpty => '이 페이지에서 텍스트를 찾지 못했어요.';

  @override
  String get pageTextFailed => '페이지를 읽지 못했어요.';

  @override
  String get pageTextRetry => '다시 시도';

  @override
  String get pageTextHint => '이 기기에서 읽었어요. 쓰기 전에 확인하세요.';

  @override
  String get pageTextCopy => '텍스트 복사';

  @override
  String get pageTextCopied => '텍스트를 복사했어요';

  @override
  String get cmdAiCreate => 'AI로 만들기…';

  @override
  String get cmdAiOrganize => 'AI로 정리…';

  @override
  String get cmdAiComplete => 'AI로 이어쓰기…';

  @override
  String plusReasonAi(String plan) {
    return '문서 속 AI는 $plan에 포함돼요';
  }

  @override
  String get aiDoneCreate => '추가했어요. ‘실행 취소’ 한 번이면 지워져요.';

  @override
  String get aiDoneOrganize => '페이지를 정리했어요. ‘실행 취소’ 한 번이면 돌아와요.';

  @override
  String get aiDoneComplete => '이어서 썼어요. ‘실행 취소’ 한 번이면 지워져요.';

  @override
  String get aiDoneShape => '‘내 도형’에 추가했어요.';

  @override
  String get aiShapeTitle => 'AI로 도형 만들기';

  @override
  String get aiShapeAction => '도형 만들기';

  @override
  String get aiShapePromptLabel => '도형 설명';

  @override
  String get aiShapePromptHint => '원심 펌프, 볼 밸브, 랙 서버, 간단한 번개 로고…';

  @override
  String get aiShapeNameLabel => '이름';

  @override
  String get aiShapeAdd => '내 도형에 추가';

  @override
  String get aiShapeAddInsert => '추가하고 삽입';

  @override
  String get aiShapeAgain => '다시 만들기';

  @override
  String get aiShapePreviewNote => '문서의 색상을 따르고 다른 도형처럼 연결돼요.';

  @override
  String shapesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '‘내 도형’에 $count개를 추가했어요.',
    );
    return '$_temp0';
  }

  @override
  String get shapesPartsLeftOut => '파일 안의 텍스트와 그림은 빠졌어요.';

  @override
  String shapeUploadNoDrawing(String name) {
    return '“$name”에는 쓸 수 있는 그림이 없어요. 선과 채워진 영역만 도형이 돼요.';
  }

  @override
  String shapeUploadTooLarge(String name) {
    return '“$name”은(는) 너무 복잡해서 도형으로 만들 수 없어요.';
  }

  @override
  String shapeUploadUnreadable(String name) {
    return '“$name”은(는) SVG 그림이 아니에요.';
  }

  @override
  String get shapeUploadFailed => '‘내 도형’을 저장하지 못했어요.';

  @override
  String get myShapesTitle => '내 도형';

  @override
  String get myShapesRename => '이름 변경';

  @override
  String get myShapesRemove => '제거';

  @override
  String myShapesRemoveTitle(String name) {
    return '“$name”을(를) 제거할까요?';
  }

  @override
  String get myShapesRemoveBody => '‘내 도형’에서 사라져요. 이 도형을 쓴 문서에는 그대로 남아요.';

  @override
  String get myShapesNone => '아직 도형이 없어요.';

  @override
  String aiRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이번 달에 AI를 $count번 더 쓸 수 있어요.',
      zero: '이번 달에는 AI를 더 쓸 수 없어요.',
    );
    return '$_temp0';
  }

  @override
  String get aiSignedOut => 'AI를 쓰려면 다시 로그인하세요.';

  @override
  String aiNeedsPlus(String plan) {
    return 'AI를 쓰려면 $plan 플랜이 필요해요.';
  }

  @override
  String get aiLimitReached => '이번 달 AI 사용 횟수를 모두 썼어요. 다음 달에 다시 채워져요.';

  @override
  String get aiDeclined => 'AI가 이 요청을 거절했어요. 다르게 표현해 보세요.';

  @override
  String get aiIncomplete => '답변이 중간에 끊겼어요. 더 작은 요청으로 시도해 보세요.';

  @override
  String get aiTooLarge => '보낼 텍스트가 너무 많아요. 더 짧게 줄여 보세요.';

  @override
  String get aiSlowDown => '짧은 시간에 요청이 너무 많았어요. 잠시 기다렸다가 다시 시도하세요.';

  @override
  String get aiBusy => '지금 AI가 붐벼요. 몇 분 뒤에 다시 시도하세요.';

  @override
  String get aiUnavailable => '지금은 AI를 쓸 수 없어요. 나중에 다시 시도하세요.';

  @override
  String get aiNetwork => '서버에 연결할 수 없어요. 인터넷을 확인하고 다시 시도하세요.';

  @override
  String get aiBadAnswer => 'AI의 답변을 쓸 수 없었어요. 다시 시도하세요.';

  @override
  String aiPlanPending(String plan) {
    return '$plan 구매가 아직 계정에 반영되는 중이에요. 1분 뒤에 다시 시도하세요.';
  }

  @override
  String get aiNothingToOrganize => '이 페이지에는 정리할 텍스트 메모가 없어요.';

  @override
  String get aiNothingToComplete => '이어서 쓸 텍스트를 하나 선택하세요.';

  @override
  String get aiCreateTitle => 'AI로 만들기';

  @override
  String get aiCreateAction => '만들기';

  @override
  String get aiOrganizeTitle => 'AI로 정리';

  @override
  String get aiOrganizeAction => '정리';

  @override
  String get aiCompleteTitle => 'AI로 이어쓰기';

  @override
  String get aiCompleteAction => '이어서 쓰기';

  @override
  String get aiCreatePromptLabel => '그릴 내용 설명';

  @override
  String get aiCreatePromptHint => '하트, 나무가 있는 집, 로그인과 데이터베이스가 있는 웹 앱';

  @override
  String get aiPreparing => '페이지를 읽는 중…';

  @override
  String aiOrganizeSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이 페이지의 메모 $count개를 제목을 붙여 순서대로 정리해요. 아무것도 삭제되지 않아요.',
    );
    return '$_temp0';
  }

  @override
  String get aiCompleteSummary => '선택한 텍스트 뒤에 이어서 써요.';

  @override
  String get aiWorking => 'AI가 작업하고 있어요…';

  @override
  String aiPrivacyNote(String app) {
    return '보낸 내용은 답변을 위해 $app의 AI 서비스로 전송돼요. AI가 쓴 내용은 꼭 확인하세요.';
  }

  @override
  String get aiTryAgain => '다시 시도';

  @override
  String get accountProblemNetwork => '서버에 연결할 수 없어요. 인터넷을 확인하고 다시 시도하세요.';

  @override
  String get accountProblemCredentials => '이메일 또는 비밀번호가 맞지 않아요.';

  @override
  String get accountProblemEmailTaken => '이 이메일로 만든 계정이 이미 있어요. 로그인해 주세요.';

  @override
  String get accountProblemEmail => '이메일 형식이 맞지 않는 것 같아요.';

  @override
  String accountPasswordHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count자 이상',
    );
    return '$_temp0';
  }

  @override
  String get accountProblemSlowDown => '시도 횟수가 너무 많아요. 잠시 후 다시 시도하세요.';

  @override
  String get accountProblemSignedOut => '세션이 끝났어요. 다시 로그인하세요.';

  @override
  String get accountProblemUnavailable => '지금은 서버에서 처리할 수 없어요. 나중에 다시 시도하세요.';

  @override
  String get accountSignedInNotice => '로그인했어요.';

  @override
  String get accountName => '이름';

  @override
  String get accountEmail => '이메일';

  @override
  String get accountPassword => '비밀번호';

  @override
  String get accountShowPassword => '비밀번호 표시';

  @override
  String get accountHidePassword => '비밀번호 숨기기';

  @override
  String accountIntro(String plan) {
    return '계정이 있으면 $plan의 AI를 쓸 수 있어요. 문서는 이 기기에 남아요.';
  }

  @override
  String get accountSignInTab => '로그인';

  @override
  String get accountCreateTab => '계정 만들기';

  @override
  String get accountSignInTitle => '로그인';

  @override
  String get accountCreateTitle => '계정 만들기';

  @override
  String get accountSignInAction => '로그인';

  @override
  String get accountCreateAction => '계정 만들기';

  @override
  String get accountDeletedNotice => '계정을 삭제했어요.';

  @override
  String get accountDeleteTitle => '계정 삭제';

  @override
  String accountDeleteBody(String email) {
    return '$email 계정, 클라우드에 있는 프로젝트와 파일, 공유받은 프로젝트의 참여 정보가 영구 삭제돼요. 이 기기에 있는 문서는 그대로예요.';
  }

  @override
  String accountDeleteStore(String plan) {
    return '계정을 삭제해도 App Store나 Google Play에서 구매한 $plan 구독은 해지되지 않아요. 스토어의 구독 설정에서 해지하세요:';
  }

  @override
  String get accountStoreApple => 'App Store 구독';

  @override
  String get accountStoreGoogle => 'Google Play 구독';

  @override
  String get accountDeleteAction => '내 계정 삭제';

  @override
  String get settingsAccountSection => '계정';

  @override
  String settingsAccountFooter(String plan) {
    return '$plan의 AI를 쓰려면 계정이 필요해요. 문서는 이 기기에 남아요.';
  }

  @override
  String get settingsAccountSignIn => '로그인 또는 계정 만들기';

  @override
  String get settingsAccountSignOut => '로그아웃';

  @override
  String get settingsAccountDelete => '계정 삭제…';

  @override
  String get plusBenefitAi => '그려 주고 정리해 주는 AI';

  @override
  String get plusBenefitAiDetail =>
      '설명만으로 그림과 다이어그램을 만들고, 메모를 묶어 정리하고, 글을 이어 써요';

  @override
  String get cloudSection => '클라우드 저장';

  @override
  String get cloudStatusSynced => '최신 상태';

  @override
  String get cloudStatusSyncing => '동기화 중…';

  @override
  String get cloudStatusOffline => '오프라인';

  @override
  String cloudStatusNeedsPlus(String plan) {
    return '$plan 필요';
  }

  @override
  String cloudStatusTooltip(String state) {
    return '클라우드 저장: $state';
  }

  @override
  String get cloudFooterOn =>
      '문서가 클라우드에도 저장되고, 이 계정으로 로그인한 다른 기기에 나타나요. 이 기기에도 그대로 남아서 오프라인에서도 계속 쓸 수 있어요.';

  @override
  String get cloudFooterOffline => '변경 내용은 이 기기에 보관했다가 다시 온라인이 되면 클라우드로 보내요.';

  @override
  String cloudFooterNeedsPlus(String plan) {
    return '$plan에서는 문서가 클라우드에도 저장되고 다른 기기에 나타나요. 공유받은 프로젝트는 $plan 없이도 동기화돼요.';
  }

  @override
  String get cloudJoin => '공유 프로젝트 참여…';

  @override
  String cloudNoticeRefused(String title) {
    return '“$title”의 변경 내용을 클라우드에 저장하지 못해 되돌렸어요.';
  }

  @override
  String cloudNoticeRemoved(String title) {
    return '“$title”은(는) 더 이상 공유되지 않아요. 이 기기에는 남아 있어요.';
  }

  @override
  String cloudNoticeOwnerNeedsPlus(String title, String plan) {
    return '“$title”의 변경 내용은 소유자가 $plan 플랜을 다시 이용할 때까지 기다려요.';
  }

  @override
  String get shareMenu => '링크 공유…';

  @override
  String get sendPdf => 'PDF로 보내기…';

  @override
  String get savePdf => 'PDF로 저장…';

  @override
  String get sendCopy => '사본 보내기…';

  @override
  String get sendCopyDetail =>
      '문서 전체를 .formea 파일로 보냅니다. Formea에서 편집할 수 있고 계정은 필요 없어요.';

  @override
  String get shareIntro => '링크를 보내 같은 문서에서 함께 작업하세요. 변경 내용은 모두에게 보여요.';

  @override
  String get shareSendLink => '링크 공유';

  @override
  String get shareHaveAccount => '이미 계정이 있어요';

  @override
  String get shareMe => '나';

  @override
  String shareProblemPlanPending(String plan) {
    return '스토어에서 $plan 구매를 확인하고 있어요. 1분 뒤에 다시 시도하세요. 다시 청구되지 않아요.';
  }

  @override
  String get joinInvitedIntro =>
      '공유 문서에 초대받았어요. 참여하면 문서를 열고 변경 내용을 바로 볼 수 있어요.';

  @override
  String get shareUnnamed => '이름 없음';

  @override
  String get shareTitle => '공유';

  @override
  String shareNeedsPlus(String plan) {
    return '내 문서를 공유하려면 $plan 플랜이 필요해요. 공유받은 프로젝트에는 무료로 참여할 수 있어요.';
  }

  @override
  String get shareRoleEdit => '편집 가능';

  @override
  String get shareRoleView => '보기 가능';

  @override
  String get shareRoleOwner => '소유자';

  @override
  String get shareCopyLink => '링크 복사';

  @override
  String get shareLinkCopied => '링크를 복사했어요.';

  @override
  String get shareLinkFooter =>
      '링크가 있으면 누구나 무료로 참여할 수 있어요. 7일 동안, 최대 10명까지 쓸 수 있어요.';

  @override
  String get shareRevoke => '링크 끄기';

  @override
  String get shareRevoked => '링크를 껐어요. 이미 참여한 사람은 그대로예요.';

  @override
  String get sharePeopleSection => '참여자';

  @override
  String shareYou(String name) {
    return '$name (나)';
  }

  @override
  String shareRemoveTitle(String name) {
    return '$name님을 내보낼까요?';
  }

  @override
  String get shareRemoveBody => '기기에 있는 사본은 남지만, 이후의 변경 내용은 볼 수 없어요.';

  @override
  String get shareRemoveAction => '내보내기';

  @override
  String get shareViewOnly => '이 프로젝트는 보기만 할 수 있어요. 소유자가 편집을 허용할 수 있어요.';

  @override
  String get shareLeave => '프로젝트 나가기';

  @override
  String get shareLeaveTitle => '이 프로젝트에서 나갈까요?';

  @override
  String get shareLeaveBody => '문서는 이 기기에 남지만, 앞으로 다른 사람이 바꾸는 내용은 반영되지 않아요.';

  @override
  String get shareDelete => '클라우드 사본 삭제';

  @override
  String get shareDeleteTitle => '클라우드 사본을 삭제할까요?';

  @override
  String get shareDeleteBody =>
      '프로젝트와 파일이 모든 참여자의 클라우드에서 사라져요. 문서는 이 기기와 참여자의 기기에 남아요.';

  @override
  String get shareDeleteAction => '삭제';

  @override
  String get shareProblemNetwork => '클라우드에 연결할 수 없어요. 온라인일 때 다시 시도하세요.';

  @override
  String shareProblemOwnerNeedsPlus(String plan) {
    return '다른 사람이 참여하려면 소유자에게 $plan 플랜이 있어야 해요.';
  }

  @override
  String get shareProblemNotOwner => '프로젝트 소유자만 할 수 있어요.';

  @override
  String get shareProblemBadLink => '초대 링크가 아니에요.';

  @override
  String get shareProblemExpired => '만료되었거나 꺼진 링크예요.';

  @override
  String get shareProblemFull => '이 프로젝트는 한도에 도달했어요.';

  @override
  String get joinTitle => '프로젝트 참여';

  @override
  String get joinIntro => '받은 초대 링크를 붙여넣으세요.';

  @override
  String get joinField => '초대 링크';

  @override
  String get joinAction => '참여';

  @override
  String get joinDone => '참여했어요. 곧 문서가 라이브러리에 나타나요.';

  @override
  String get plusBenefitCloud => '모든 기기에서 클라우드 저장';

  @override
  String get plusBenefitCloudDetail => 'PDF, 그림, 녹음까지 담긴 문서를 어디서나 똑같이';

  @override
  String get plusBenefitShare => '링크로 공유';

  @override
  String get plusBenefitShareDetail => '보기나 편집에 초대하세요. 초대받은 사람은 무료예요';

  @override
  String get aiBarLabel => 'AI';

  @override
  String get aiBarTooltip => 'AI에게 요청';

  @override
  String plusGet(String plan) {
    return '$plan 시작하기';
  }

  @override
  String get settingsHelpSection => '도움말';

  @override
  String get feedbackMenu => '의견 보내기';

  @override
  String get feedbackTitle => '의견 보내기';

  @override
  String get feedbackKindLabel => '어떤 내용인가요?';

  @override
  String get feedbackKindBug => '오류';

  @override
  String get feedbackKindIdea => '제안';

  @override
  String get feedbackKindOther => '기타';

  @override
  String get feedbackTextLabel => '메시지';

  @override
  String get feedbackPlaceholderBug => '어떤 일이 있었고, 원래 어떻게 되어야 했나요?';

  @override
  String get feedbackPlaceholderIdea => '어떤 기능이 있으면 좋을까요?';

  @override
  String get feedbackPlaceholderOther => '무엇이든 들려주세요.';

  @override
  String get feedbackSentAlong =>
      '메시지와 함께 앱 버전, 플랫폼, 언어를 보내요. 그 밖의 정보는 보내지 않아요.';

  @override
  String get feedbackSentAlongSignedIn =>
      '메시지와 함께 앱 버전, 플랫폼, 언어를 보내고, 누가 보냈는지 알 수 있게 계정도 보내요.';

  @override
  String get feedbackSend => '보내기';

  @override
  String get feedbackRetry => '다시 시도';

  @override
  String get feedbackThanks => '고마워요! 모든 메시지를 읽고 있어요.';

  @override
  String get feedbackErrorSlowDown => '짧은 시간에 메시지를 여러 번 보냈어요. 나중에 다시 시도하세요.';

  @override
  String get feedbackErrorNetwork => '서버에 연결하지 못했어요. 연결을 확인하고 다시 시도하세요.';

  @override
  String get feedbackErrorUnavailable => '지금은 메시지를 보낼 수 없어요. 잠시 후 다시 시도하세요.';

  @override
  String get feedbackErrorText => '메시지가 비어 있거나 너무 길어요.';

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
    return '$percent% 할인';
  }

  @override
  String plusPerMonthEquivalent(String price) {
    return '월 $price 꼴';
  }

  @override
  String plusStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 무료 체험 시작',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenYearly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 무료, 이후 연 $price. 언제든 해지할 수 있어요.',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenMonthly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 무료, 이후 월 $price. 언제든 해지할 수 있어요.',
    );
    return '$_temp0';
  }

  @override
  String get plusLifetimeNote => '한 번만 결제하면 평생 쓸 수 있어요.';

  @override
  String get plusTermsOfUse => '이용약관';

  @override
  String get plusPrivacyPolicy => '개인정보 처리방침';

  @override
  String plusReasonCloud(String plan) {
    return '클라우드 백업은 $plan에 포함돼요';
  }

  @override
  String get welcomeSkip => '건너뛰기';

  @override
  String get welcomeNext => '다음';

  @override
  String get welcomeStart => '시작하기';

  @override
  String welcomePageOf(int page, int count) {
    return '$count페이지 중 $page페이지';
  }

  @override
  String get welcomeToolsTitle => '필기, 화이트보드, 다이어그램을 한곳에서';

  @override
  String get welcomeToolsBody => '손글씨 노트, 자유로운 화이트보드, 공학 다이어그램을 앱 하나로.';

  @override
  String get welcomeYoursTitle => '내 문서는 내 것';

  @override
  String get welcomeYoursUnlimited => '이 기기에서는 무제한 무료';

  @override
  String get welcomeYoursExport => 'PDF와 모든 내보내기 포함';

  @override
  String get welcomeYoursNoAccount => '계정 필요 없음';

  @override
  String welcomePlusTitleTrial(String plan) {
    return '$plan 무료로 써 보기';
  }

  @override
  String welcomePlusTitle(String plan) {
    return '$plan에는 더 많은 기능이 있어요';
  }

  @override
  String get welcomePlusTemplates => '템플릿, 속지, 표지';

  @override
  String get welcomePlusNote => '원할 때만 선택하세요. 나머지는 계속 무료예요.';

  @override
  String get welcomeSeePlan => '플랜 보기';

  @override
  String get welcomeContinueFree => '무료로 계속';

  @override
  String backupNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '문서 $count개가 이 기기에만 있어요',
    );
    return '$_temp0';
  }

  @override
  String get backupNudgeBody => '계정 없이 모든 문서를 파일 하나로 무료 백업할 수 있어요.';

  @override
  String backupNudgeCloud(String plan) {
    return '$plan로 클라우드에 저장';
  }

  @override
  String get backupNudgeDismiss => '다시 보지 않기';

  @override
  String get cmdExportVideo => '동영상…';

  @override
  String get videoTitle => '동영상 내보내기';

  @override
  String get videoFormat => '비율';

  @override
  String get videoFormatVertical => '세로';

  @override
  String get videoFormatHorizontal => '가로';

  @override
  String get videoFormatSquare => '정사각형';

  @override
  String get videoLength => '길이';

  @override
  String videoSeconds(int count) {
    return '$count초';
  }

  @override
  String videoMinutes(int count) {
    return '$count분';
  }

  @override
  String get videoHand => '손';

  @override
  String get videoHandHand => '손';

  @override
  String get videoHandPen => '펜만';

  @override
  String get videoHandNone => '없음';

  @override
  String videoWatermark(String app) {
    return '$app에서 만듦';
  }

  @override
  String videoFreeNote(int seconds, String mark, String plan) {
    return '무료 동영상: 화이트보드에서 720p로 최대 $seconds초, 작은 “$mark” 표시가 들어가요. 미리보기에서는 모두 써 볼 수 있고, $plan에서는 1080p로 표시 없이 만들어요.';
  }

  @override
  String get videoEmpty => '이 페이지는 비어 있어서 아직 그릴 내용이 없어요.';

  @override
  String get videoMake => '동영상 만들기';

  @override
  String videoWorking(int percent) {
    return '동영상 만드는 중… $percent%';
  }

  @override
  String get videoDone => '동영상이 준비됐어요.';

  @override
  String get videoShare => '공유';

  @override
  String get videoSave => '저장…';

  @override
  String get videoSaveToPhotos => '사진에 저장';

  @override
  String get videoSavedToPhotos => '사진에 저장했어요.';

  @override
  String get videoPhotosFailed =>
      '동영상을 사진에 저장하지 못했어요. 설정에서 이 앱의 사진 추가를 허용했는지 확인하세요.';

  @override
  String get videoFailed => '이 기기에서 동영상을 만들지 못했어요.';

  @override
  String get videoRetry => '다시 시도';

  @override
  String get videoBoard => '보드';

  @override
  String get videoBoardWhite => '화이트보드';

  @override
  String get videoBoardChalk => '칠판';

  @override
  String get videoBoardGlass => '유리';

  @override
  String get videoBoardGreen => '그린 스크린';

  @override
  String get videoBoardGreenHint =>
      '배경이 초록색 한 가지라서, 편집 앱에서 그림을 다른 영상 위에 얹을 수 있어요.';

  @override
  String get videoTool => '도구';

  @override
  String get videoToolPen => '펜';

  @override
  String get videoToolMarker => '마커';

  @override
  String get videoToolChalk => '분필';

  @override
  String get videoToolPencil => '연필';

  @override
  String get videoSkin => '피부색';

  @override
  String videoSkinTone(int number) {
    return '피부색 $number';
  }

  @override
  String get videoSleeve => '소매';

  @override
  String videoSleeveColor(int number) {
    return '소매 $number';
  }

  @override
  String get videoSleeveNone => '소매 없음';

  @override
  String get videoLeftHanded => '왼손';

  @override
  String get videoPages => '페이지';

  @override
  String get videoPagesCurrent => '이 페이지';

  @override
  String get videoPagesAll => '모든 페이지';

  @override
  String get videoClean => '워터마크 제거';

  @override
  String get videoPlanChalk => '칠판 동영상을 워터마크 없이';

  @override
  String get videoPlanGlass => '유리 보드 동영상을 워터마크 없이';

  @override
  String get videoPlanGreen => '그린 스크린 동영상을 워터마크 없이';

  @override
  String get videoPlanHand => '내가 고른 손으로, 워터마크 없이';

  @override
  String get videoPlanPages => '모든 페이지를 담은 동영상을 워터마크 없이';

  @override
  String videoPlanLength(String length) {
    return '$length 동영상을 워터마크 없이';
  }

  @override
  String get videoPlanClean => '1080p 동영상을 워터마크 없이';

  @override
  String get videoPlanFree => '무료 옵션으로 만들기';

  @override
  String get videoKeepEditing => 'CapCut 같은 편집 앱에서 계속 편집하세요';

  @override
  String get videoAgain => '옵션 바꾸기';

  @override
  String plusReasonVideo(String plan) {
    return '모든 보드와 손, 더 긴 동영상, 워터마크 제거는 $plan에 포함돼요';
  }

  @override
  String get plusBenefitVideo => '워터마크 없이 원하는 대로 만드는 동영상';

  @override
  String get plusBenefitVideoDetail =>
      '칠판, 유리, 그린 스크린, 모든 손, 모든 페이지를 1080p로 최대 3분';

  @override
  String get settingsDeviceAccount => '이 기기의 계정';

  @override
  String settingsDeviceAccountDetail(String plan) {
    return '이메일을 추가하면 다른 기기에서도 $plan 플랜을 쓸 수 있어요';
  }

  @override
  String get settingsDeviceAccountAddEmail => '이메일 추가';

  @override
  String settingsDeviceAccountFooter(String plan) {
    return '이미 있는 계정으로 로그인했다면, 거기서 ‘구매 복원’을 눌러 $plan 플랜을 옮겨 오세요.';
  }

  @override
  String get accountDeleteBodyDevice =>
      '이 기기의 계정, 클라우드에 있는 프로젝트와 파일, 공유받은 프로젝트의 참여 정보가 영구 삭제돼요. 이 기기에 있는 문서는 그대로예요.';

  @override
  String get settingsPlusDetailAi => '그려 주는 AI, 모든 속지와 템플릿 등';

  @override
  String get settingsPlusDetail => '모든 속지, 표지, 템플릿 등';

  @override
  String plusWelcomeTitle(String plan) {
    return '$plan에 오신 것을 환영해요';
  }

  @override
  String get plusWelcomeBody => '이제 이 모든 기능을 쓸 수 있어요.';

  @override
  String get plusWelcomeStart => '시작하기';

  @override
  String get plusTryIt => '써 보기';

  @override
  String plusOwnedTitle(String plan) {
    return '내 $plan';
  }

  @override
  String get plusOwnedManage => '구독 관리';

  @override
  String get plusOwnedOpenPage => '구독 페이지 열기';

  @override
  String get plusOwnedRenews => '구독은 자동으로 갱신돼요. 언제든 변경하거나 해지할 수 있어요.';

  @override
  String get plusOwnedLifetime => '갱신 없이 평생 쓸 수 있어요.';

  @override
  String get settingsPlusOwnedDetail => '모든 기능 이용 가능';

  @override
  String packDownloadUsageBy(String owner) {
    return '이 아이콘에 대한 $owner의 안내';
  }

  @override
  String packDownloadOwnerPage(String owner) {
    return '$owner 페이지 열기';
  }

  @override
  String get packDownloadAdd => '다운로드하고 추가';

  @override
  String get packDownloadUpdate => '다운로드하고 업데이트';

  @override
  String packDownloadFrom(String owner) {
    return 'zip은 $owner에서 이 기기로 바로 받고, 라이브러리를 만든 뒤 삭제해요.';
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

    return '다운로드 중… $doneString/$totalString MB';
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

    return 'zip 다운로드 중($file/$files)… $doneString/$totalString MB';
  }

  @override
  String packDownloadProgressNoSize(double done) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);

    return '다운로드 중… $doneString MB';
  }

  @override
  String get packDownloadCancel => '취소';

  @override
  String get packDownloadCancelled => '다운로드를 중단했어요. 추가된 것은 없어요.';

  @override
  String packDownloadFailed(String owner) {
    return '$owner에서 다운로드하지 못했거나 중간에 끊겼어요. 연결을 확인하고 다시 시도하세요.';
  }

  @override
  String packDownloadUnexpected(String owner) {
    return '$owner에서 받은 파일이 아이콘 모음이 아니에요. 위치가 바뀌었을 수 있어요. 제공사 페이지에서 zip을 다운로드한 뒤 ‘zip이 이미 있어요’를 누르세요.';
  }

  @override
  String get packDownloadHaveZip => 'zip이 이미 있어요';

  @override
  String get accountContinueApple => 'Apple로 계속하기';

  @override
  String get accountContinueGoogle => 'Google로 계속하기';

  @override
  String get accountContinueEmail => '이메일로 계속하기';

  @override
  String get accountSocialEmailTaken =>
      '이 이메일로 만든 계정이 이미 있어요. ‘이메일로 계속하기’를 눌러 비밀번호로 로그인하세요.';

  @override
  String accountSocialFailed(String provider) {
    return '$provider 로그인에 실패했어요. 다시 시도하세요.';
  }

  @override
  String plusWebBody(String plan, String app) {
    return '$plan 플랜은 휴대폰, 태블릿, 컴퓨터용 $app 앱에서 구매할 수 있어요. 앱에서 쓰는 계정으로 여기에 로그인하면 브라우저에서도 쓸 수 있어요.';
  }

  @override
  String get plusWebSignIn => '이미 구독 중이라면 로그인';

  @override
  String get plusWebCheck => '내 플랜 다시 확인';

  @override
  String plusWebNotYet(String plan) {
    return '이 계정에는 아직 $plan 플랜이 없어요.';
  }

  @override
  String get plusWebPricing => '플랜과 가격';

  @override
  String get plusWebDownload => '앱 받기';

  @override
  String get accountStaySignedIn => '이 브라우저에서 로그인 유지';

  @override
  String get accountStaySignedInHint => '함께 쓰는 컴퓨터에서는 꺼 두세요. 탭을 닫으면 로그아웃돼요.';

  @override
  String tabElsewhereTitle(String app) {
    return '다른 탭에 $app 앱이 열려 있어요';
  }

  @override
  String get tabElsewhereBody =>
      '문서는 이 브라우저에 보관돼요. 내용을 덮어쓰지 않도록 한 번에 한 탭에서만 작업해요.';

  @override
  String tabElsewhereUseHere(String app) {
    return '여기서 $app 쓰기';
  }

  @override
  String get cmdInsertMermaid => 'Mermaid로 다이어그램…';

  @override
  String get mermaidTitle => 'Mermaid로 다이어그램 만들기';

  @override
  String get mermaidFieldLabel => 'Mermaid 텍스트';

  @override
  String get mermaidFieldHint =>
      'flowchart TD\n  A[시작] --> B(확인)\n  B -->|OK| C[완료]';

  @override
  String get mermaidPaste => '붙여넣기';

  @override
  String get mermaidInsert => '다이어그램 삽입';

  @override
  String mermaidElements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '요소 $count개',
    );
    return '$_temp0';
  }

  @override
  String mermaidLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '링크 $count개',
      zero: '링크 없음',
    );
    return '$_temp0';
  }

  @override
  String mermaidReady(String elements, String links) {
    return '$elements, $links. 옮기고 편집할 수 있는 도형이 돼요.';
  }

  @override
  String mermaidNotDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '다음 $count줄은 그림에 들어가지 않아요:',
    );
    return '$_temp0';
  }

  @override
  String mermaidNotDrawnLine(int line, String text) {
    return '$line번째 줄: $text';
  }

  @override
  String mermaidNotDrawnMore(int count) {
    return '외 $count줄';
  }

  @override
  String get mermaidNote =>
      '이 기기에서 읽어요. 계정도, 플랜도, 인터넷도 필요 없어요. 순서도와 상태, 시퀀스, 클래스, ER 다이어그램을 지원해요.';

  @override
  String mermaidTooLong(int max) {
    return '텍스트가 너무 길어요. 최대 $max자까지 쓸 수 있어요.';
  }

  @override
  String mermaidUnsupportedKind(String kind) {
    return '“$kind” 다이어그램은 아직 지원하지 않아요. 순서도와 상태, 시퀀스, 클래스, ER 다이어그램을 지원해요.';
  }

  @override
  String get mermaidNoHeader =>
      '다이어그램 종류로 시작하세요: “flowchart TD”, “stateDiagram-v2”, “sequenceDiagram”, “classDiagram” 또는 “erDiagram”.';

  @override
  String mermaidSyntax(int line, String part) {
    return '$line번째 줄: “$part”을(를) 이해하지 못했어요.';
  }

  @override
  String mermaidUnsupported(int line) {
    return '$line번째 줄: Mermaid의 이 기능은 아직 지원하지 않아요.';
  }

  @override
  String mermaidGroupLink(int line, String name) {
    return '$line번째 줄: “$name” 전체로 가는 링크는 지원하지 않아요. 안에 있는 요소 하나에 연결하세요.';
  }

  @override
  String mermaidUnclosed(int line, String name) {
    return '$line번째 줄: “$name”이(가) 닫히지 않았어요.';
  }

  @override
  String mermaidTooMany(int nodes, int links) {
    return '너무 커요. 요소는 $nodes개, 링크는 $links개까지예요.';
  }

  @override
  String get mermaidNoNodes => '아직 그릴 내용이 없어요.';
}
