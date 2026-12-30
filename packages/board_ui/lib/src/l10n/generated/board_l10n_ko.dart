// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'board_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class BoardL10nKo extends BoardL10n {
  BoardL10nKo([String locale = 'ko']) : super(locale);

  @override
  String get toolsLabel => '도구';

  @override
  String get allShapes => '모든 도형…';

  @override
  String get searchShapesHint => '도형 검색';

  @override
  String get clearSearch => '검색 지우기';

  @override
  String noShapesFound(String query) {
    return '“$query”에 맞는 도형이 없어요';
  }

  @override
  String librarySectionShow(String library) {
    return '$library 보기';
  }

  @override
  String librarySectionHide(String library) {
    return '$library 숨기기';
  }

  @override
  String get brushPen => '펜';

  @override
  String get brushMarker => '마커';

  @override
  String get brushHighlighter => '형광펜';

  @override
  String get brushPencil => '연필';

  @override
  String penSizeLabel(String size) {
    return '굵기 $size';
  }

  @override
  String colorLabel(String hex) {
    return '색상 $hex';
  }

  @override
  String get noColorLabel => '없음';

  @override
  String get mixedValue => '혼합';

  @override
  String get fillLabel => '채우기';

  @override
  String get fillTintsLabel => '연한 색';

  @override
  String get strokeLabel => '선';

  @override
  String get strokeStyleLabel => '선 종류';

  @override
  String get strokeNoneLabel => '선 없음';

  @override
  String get dashSolid => '실선';

  @override
  String get dashDashed => '파선';

  @override
  String get dashDotted => '점선';

  @override
  String get dashDashDot => '일점쇄선';

  @override
  String get strokeWidthLabel => '굵기';

  @override
  String get strokeColorLabel => '선 색상';

  @override
  String get textLabel => '텍스트';

  @override
  String get textColorLabel => '글자 색상';

  @override
  String get fontSizeLabel => '글자 크기';

  @override
  String get textAlignLabel => '정렬';

  @override
  String get moreLabel => '더 보기';

  @override
  String get routeLabel => '경로';

  @override
  String get startMarkerLabel => '시작';

  @override
  String get endMarkerLabel => '끝';

  @override
  String get inkColorLabel => '잉크 색상';

  @override
  String get inkSizeLabel => '굵기';

  @override
  String get opacityLabel => '불투명도';

  @override
  String get shadowLabel => '그림자';

  @override
  String get markerNone => '없음';

  @override
  String get markerArrow => '화살표';

  @override
  String get markerArrowOpen => '열린 화살표';

  @override
  String get markerTriangle => '삼각형';

  @override
  String get markerTriangleOpen => '빈 삼각형';

  @override
  String get markerDiamond => '마름모';

  @override
  String get markerDiamondOpen => '빈 마름모';

  @override
  String get markerCircle => '원';

  @override
  String get markerCircleOpen => '빈 원';

  @override
  String get markerBar => '막대';

  @override
  String get markerCrowOne => '정확히 하나';

  @override
  String get markerCrowMany => '다수';

  @override
  String get markerCrowOneOrMany => '하나 이상';

  @override
  String get markerCrowZeroOrOne => '0 또는 1';

  @override
  String get markerCrowZeroOrMany => '0 이상';

  @override
  String get markerSlash => '기본 흐름';

  @override
  String get inspectorTitle => '속성';

  @override
  String get tabStyle => '스타일';

  @override
  String get tabText => '텍스트';

  @override
  String get tabArrange => '정렬';

  @override
  String get pageSettingsTitle => '페이지';

  @override
  String get pageBackgroundLabel => '배경';

  @override
  String get pageBackgroundPaper => '속지';

  @override
  String get gridStyleLabel => '격자';

  @override
  String get gridDots => '점';

  @override
  String get gridLines => '선';

  @override
  String get gridNone => '없음';

  @override
  String get gridSizeLabel => '격자 간격';

  @override
  String get showGridLabel => '격자 표시';

  @override
  String get snapLabel => '격자에 맞추기';

  @override
  String get fontLabel => '서체';

  @override
  String get textStyleLabel => '스타일';

  @override
  String get vAlignLabel => '세로 위치';

  @override
  String get vAlignTop => '위';

  @override
  String get vAlignMiddle => '가운데';

  @override
  String get vAlignBottom => '아래';

  @override
  String get paddingLabel => '여백';

  @override
  String get textFitLabel => '맞춤';

  @override
  String get fitNone => '고정';

  @override
  String get fitGrow => '늘리기';

  @override
  String get fitShrink => '글자 줄이기';

  @override
  String get fitFill => '짧은 글을 메모에 꽉 채우기';

  @override
  String get positionLabel => '위치';

  @override
  String get sizeLabel => '크기';

  @override
  String get fieldX => 'X';

  @override
  String get fieldY => 'Y';

  @override
  String get fieldWidth => '너비';

  @override
  String get fieldHeight => '높이';

  @override
  String get rotationLabel => '회전';

  @override
  String get alignLabel => '맞춤';

  @override
  String get distributeLabel => '균등 배치';

  @override
  String get orderLabel => '순서';

  @override
  String get transformLabel => '뒤집기와 회전';

  @override
  String get groupingLabel => '그룹과 잠금';

  @override
  String get editSectionLabel => '편집';

  @override
  String get lockedSelectionHint => '선택한 항목이 잠겨 있어요. 스타일을 바꾸려면 잠금을 해제하세요.';

  @override
  String get zoomMenuLabel => '확대/축소';

  @override
  String get backToContent => '내용으로 돌아가기';

  @override
  String get profileLabel => '작업 종류';

  @override
  String get profileBoard => '보드';

  @override
  String get profileDiagram => '다이어그램';

  @override
  String get profileSketch => '스케치';

  @override
  String get profileNotebook => '노트';

  @override
  String get librariesToggle => '도형 라이브러리';

  @override
  String get inspectorToggle => '속성';

  @override
  String get menuLabel => '메뉴';

  @override
  String get closeLabel => '닫기';

  @override
  String get keyDelete => 'Delete';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keySpace => '스페이스';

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
  String get cmd_edit_undo => '실행 취소';

  @override
  String get cmd_edit_redo => '다시 실행';

  @override
  String get cmd_edit_cut => '잘라내기';

  @override
  String get cmd_edit_copy => '복사';

  @override
  String get cmd_edit_paste => '붙여넣기';

  @override
  String get cmd_edit_duplicate => '복제';

  @override
  String get cmd_edit_delete => '삭제';

  @override
  String get cmd_edit_selectAll => '전체 선택';

  @override
  String get cmd_edit_deselect => '선택 해제';

  @override
  String get cmd_edit_selectParent => '그룹 선택';

  @override
  String get cmd_edit_editText => '텍스트 편집';

  @override
  String get cmd_insert_shape => '도형';

  @override
  String get cmd_insert_sticky => '스티커 메모';

  @override
  String get cmd_insert_text => '텍스트 상자';

  @override
  String get cmd_insert_line => '선';

  @override
  String get cmd_insert_arrow => '화살표';

  @override
  String get cmd_insert_connector => '연결선';

  @override
  String get cmd_insert_image => '이미지';

  @override
  String get cmd_arrange_bringForward => '앞으로 가져오기';

  @override
  String get cmd_arrange_bringToFront => '맨 앞으로 가져오기';

  @override
  String get cmd_arrange_sendBackward => '뒤로 보내기';

  @override
  String get cmd_arrange_sendToBack => '맨 뒤로 보내기';

  @override
  String get cmd_arrange_group => '그룹화';

  @override
  String get cmd_arrange_ungroup => '그룹 해제';

  @override
  String get cmd_arrange_lock => '잠금';

  @override
  String get cmd_arrange_unlockAll => '모두 잠금 해제';

  @override
  String get cmd_arrange_alignLeft => '왼쪽 맞춤';

  @override
  String get cmd_arrange_alignCenter => '가로 가운데 맞춤';

  @override
  String get cmd_arrange_alignRight => '오른쪽 맞춤';

  @override
  String get cmd_arrange_alignTop => '위쪽 맞춤';

  @override
  String get cmd_arrange_alignMiddle => '세로 가운데 맞춤';

  @override
  String get cmd_arrange_alignBottom => '아래쪽 맞춤';

  @override
  String get cmd_arrange_distributeH => '가로 간격 균등';

  @override
  String get cmd_arrange_distributeV => '세로 간격 균등';

  @override
  String get cmd_arrange_flipH => '좌우 뒤집기';

  @override
  String get cmd_arrange_flipV => '상하 뒤집기';

  @override
  String get cmd_arrange_rotateCW => '오른쪽으로 회전';

  @override
  String get cmd_arrange_rotateCCW => '왼쪽으로 회전';

  @override
  String get cmd_format_bold => '볼드체';

  @override
  String get cmd_format_italic => '이탤릭체';

  @override
  String get cmd_format_underline => '밑줄';

  @override
  String get cmd_format_strike => '취소선';

  @override
  String get cmd_format_bigger => '글자 크게';

  @override
  String get cmd_format_smaller => '글자 작게';

  @override
  String get cmd_format_alignLeft => '텍스트 왼쪽 정렬';

  @override
  String get cmd_format_alignCenter => '텍스트 가운데 정렬';

  @override
  String get cmd_format_alignRight => '텍스트 오른쪽 정렬';

  @override
  String get cmd_format_copyStyle => '스타일 복사';

  @override
  String get cmd_format_pasteStyle => '스타일 붙여넣기';

  @override
  String get cmd_connector_straight => '직선';

  @override
  String get cmd_connector_elbow => '꺾은선';

  @override
  String get cmd_connector_curve => '곡선';

  @override
  String get cmd_connector_cycleRoute => '경로 변경';

  @override
  String get cmd_connector_reverse => '방향 반전';

  @override
  String get cmd_connector_clearWaypoints => '경유점 제거';

  @override
  String get cmd_view_zoomIn => '확대';

  @override
  String get cmd_view_zoomOut => '축소';

  @override
  String get cmd_view_actualSize => '실제 크기';

  @override
  String get cmd_view_zoomToFit => '전체 보기';

  @override
  String get cmd_view_zoomToSelection => '선택 항목 확대';

  @override
  String get cmd_view_lockZoom => '확대/축소 잠금';

  @override
  String get cmd_view_toggleGrid => '격자 표시';

  @override
  String get cmd_view_toggleSnap => '격자에 맞추기';

  @override
  String get cmd_view_toggleGuides => '정렬 안내선';

  @override
  String get cmd_view_toggleConnectorMode => '빠른 연결';

  @override
  String get cmd_tool_select => '선택';

  @override
  String get cmd_tool_hand => '손';

  @override
  String get cmd_tool_connector => '연결선';

  @override
  String get cmd_tool_text => '텍스트';

  @override
  String get cmd_tool_pen => '펜';

  @override
  String get cmd_tool_eraser => '지우개';

  @override
  String get cmd_tool_shape => '도형';

  @override
  String get cmd_page_add => '페이지 추가';

  @override
  String get cmd_page_addFromPdf => 'PDF의 페이지 추가…';

  @override
  String get cmd_page_addFromPictures => '그림을 페이지로 추가…';

  @override
  String get cmd_page_delete => '페이지 삭제';

  @override
  String get cmd_page_clear => '페이지 비우기';

  @override
  String get clearPageConfirmTitle => '이 페이지의 내용을 모두 지울까요?';

  @override
  String get clearPageConfirmMessage => '‘실행 취소’로 모두 되돌릴 수 있어요.';

  @override
  String get pageClearedNotice => '페이지를 비웠어요';

  @override
  String elementsDeletedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '요소 $count개를 삭제했어요',
    );
    return '$_temp0';
  }

  @override
  String get cmd_page_goToLinked => '연결된 페이지로 이동';

  @override
  String get cmd_page_next => '다음 페이지';

  @override
  String get cmd_page_previous => '이전 페이지';

  @override
  String get cmd_layer_add => '레이어 추가';

  @override
  String get cmd_page_setBackground => '페이지 배경';

  @override
  String get cmd_page_setGrid => '격자 종류';

  @override
  String get cmd_page_setGridSize => '격자 간격';

  @override
  String get cmd_page_duplicate => '페이지 복제';

  @override
  String get cmd_page_move => '페이지 이동';

  @override
  String get cmd_page_rename => '페이지 이름 바꾸기';

  @override
  String get cmd_page_setTitle => '페이지 제목';

  @override
  String get pageDeletedNotice => '페이지를 삭제했어요';

  @override
  String get findHint => '이 문서에서 찾기';

  @override
  String get findPrevious => '이전 결과';

  @override
  String get findNext => '다음 결과';

  @override
  String get findClose => '검색 닫기';

  @override
  String get findNone => '결과 없음';

  @override
  String get findSkipsHandwriting => '손글씨는 검색하지 않아요.';

  @override
  String get findMayMissHandwriting => '일부 손글씨는 인식되지 않았을 수 있어요.';

  @override
  String findInPageTitle(int number) {
    return '$number페이지 제목에 있음';
  }

  @override
  String get findReading => '페이지에서 찾는 중…';

  @override
  String findMatchOf(int current, int count) {
    return '결과 $count개 중 $current번째';
  }

  @override
  String get cmd_page_setPaper => '속지 변경';

  @override
  String get cmd_page_goTo => '페이지로 이동';

  @override
  String get cmd_view_fitWidth => '너비에 맞추기';

  @override
  String get cmd_view_fitPage => '전체 용지 보기';

  @override
  String get library_basic => '기본 도형';

  @override
  String get library_note => '스티커 메모';

  @override
  String get library_flow => '순서도';

  @override
  String get library_uml => 'UML';

  @override
  String get library_er => '개체 관계(ER)';

  @override
  String get library_net => '네트워크와 인프라';

  @override
  String get library_c4 => 'C4 모델';

  @override
  String get shape_basic_rect => '직사각형';

  @override
  String get shape_basic_roundRect => '둥근 직사각형';

  @override
  String get shape_basic_ellipse => '타원';

  @override
  String get shape_basic_triangle => '삼각형';

  @override
  String get shape_basic_rightTriangle => '직각삼각형';

  @override
  String get shape_basic_diamond => '마름모';

  @override
  String get shape_basic_parallelogram => '평행사변형';

  @override
  String get shape_basic_trapezoid => '사다리꼴';

  @override
  String get shape_basic_pentagon => '오각형';

  @override
  String get shape_basic_hexagon => '육각형';

  @override
  String get shape_basic_octagon => '팔각형';

  @override
  String get shape_basic_star => '별';

  @override
  String get shape_basic_arrow => '블록 화살표';

  @override
  String get shape_basic_doubleArrow => '양방향 화살표';

  @override
  String get shape_basic_chevron => '갈매기형';

  @override
  String get shape_basic_cross => '십자형';

  @override
  String get shape_basic_callout => '말풍선';

  @override
  String get shape_basic_cloud => '구름';

  @override
  String get shape_basic_cylinder => '원통';

  @override
  String get shape_basic_cube => '정육면체';

  @override
  String get shape_basic_bracketLeft => '왼쪽 대괄호';

  @override
  String get shape_basic_bracketRight => '오른쪽 대괄호';

  @override
  String get shape_basic_braceLeft => '왼쪽 중괄호';

  @override
  String get shape_basic_braceRight => '오른쪽 중괄호';

  @override
  String get shape_basic_text => '텍스트';

  @override
  String get shape_note_sticky => '스티커 메모';

  @override
  String get shape_flow_process => '처리';

  @override
  String get shape_flow_decision => '판단';

  @override
  String get shape_flow_terminator => '단말';

  @override
  String get shape_flow_data => '데이터';

  @override
  String get shape_flow_document => '문서';

  @override
  String get shape_flow_multiDocument => '여러 문서';

  @override
  String get shape_flow_predefinedProcess => '미리 정의된 처리';

  @override
  String get shape_flow_manualInput => '수동 입력';

  @override
  String get shape_flow_preparation => '준비';

  @override
  String get shape_flow_database => '데이터베이스';

  @override
  String get shape_flow_storedData => '저장 데이터';

  @override
  String get shape_flow_internalStorage => '내부 저장소';

  @override
  String get shape_flow_display => '표시';

  @override
  String get shape_flow_delay => '지연';

  @override
  String get shape_flow_manualOperation => '수동 작업';

  @override
  String get shape_flow_connector => '연결자';

  @override
  String get shape_flow_offPage => '페이지 간 연결자';

  @override
  String get shape_flow_merge => '병합';

  @override
  String get shape_flow_or => '논리합';

  @override
  String get shape_flow_summing => '가산 접합';

  @override
  String get shape_flow_card => '카드';

  @override
  String get shape_flow_annotation => '주석';

  @override
  String get shape_uml_class => '클래스';

  @override
  String get shape_uml_interface => '인터페이스';

  @override
  String get shape_uml_package => '패키지';

  @override
  String get shape_uml_note => '노트';

  @override
  String get shape_uml_actor => '액터';

  @override
  String get shape_uml_useCase => '유스케이스';

  @override
  String get shape_uml_component => '컴포넌트';

  @override
  String get shape_uml_node => '노드';

  @override
  String get shape_uml_artifact => '아티팩트';

  @override
  String get shape_uml_object => '객체';

  @override
  String get shape_uml_lifeline => '생명선';

  @override
  String get shape_uml_activation => '활성 구간';

  @override
  String get shape_uml_state => '상태';

  @override
  String get shape_uml_initial => '시작 상태';

  @override
  String get shape_uml_final => '종료 상태';

  @override
  String get shape_uml_choice => '선택';

  @override
  String get shape_uml_fork => '포크/조인';

  @override
  String get shape_uml_frame => '프레임';

  @override
  String get shape_uml_boundary => '바운더리';

  @override
  String get shape_uml_control => '컨트롤';

  @override
  String get shape_uml_entity => '엔티티';

  @override
  String get shape_uml_providedInterface => '제공 인터페이스';

  @override
  String get shape_uml_requiredInterface => '요구 인터페이스';

  @override
  String get shape_er_entity => '개체';

  @override
  String get shape_er_weakEntity => '약한 개체';

  @override
  String get shape_er_attribute => '속성';

  @override
  String get shape_er_keyAttribute => '키 속성';

  @override
  String get shape_er_relationship => '관계';

  @override
  String get shape_er_weakRelationship => '약한 관계';

  @override
  String get shape_er_associativeEntity => '연관 개체';

  @override
  String get shape_er_multivaluedAttribute => '다중값 속성';

  @override
  String get shape_er_derivedAttribute => '유도 속성';

  @override
  String get shape_er_specialization => '특수화';

  @override
  String get shape_er_constraint => '배타/중첩';

  @override
  String get shape_net_server => '서버';

  @override
  String get shape_net_database => '데이터베이스';

  @override
  String get shape_net_client => '데스크톱';

  @override
  String get shape_net_laptop => '노트북';

  @override
  String get shape_net_mobile => '휴대폰';

  @override
  String get shape_net_tablet => '태블릿';

  @override
  String get shape_net_browser => '브라우저';

  @override
  String get shape_net_user => '사용자';

  @override
  String get shape_net_users => '사용자 그룹';

  @override
  String get shape_net_cloud => '클라우드';

  @override
  String get shape_net_internet => '인터넷';

  @override
  String get shape_net_router => '라우터';

  @override
  String get shape_net_switch => '스위치';

  @override
  String get shape_net_firewall => '방화벽';

  @override
  String get shape_net_loadBalancer => '로드 밸런서';

  @override
  String get shape_net_gateway => 'API 게이트웨이';

  @override
  String get shape_net_queue => '큐';

  @override
  String get shape_net_storage => '스토리지 버킷';

  @override
  String get shape_net_cache => '캐시';

  @override
  String get shape_net_function => '함수';

  @override
  String get shape_net_container => '컨테이너';

  @override
  String get shape_net_service => '서비스';

  @override
  String get shape_net_cdn => 'CDN';

  @override
  String get shape_net_dns => 'DNS';

  @override
  String get shape_net_vm => '가상 머신';

  @override
  String get shape_net_zone => '영역';

  @override
  String get shape_c4_person => '사람';

  @override
  String get shape_c4_system => '소프트웨어 시스템';

  @override
  String get shape_c4_externalSystem => '외부 시스템';

  @override
  String get shape_c4_container => '컨테이너';

  @override
  String get shape_c4_component => '컴포넌트';

  @override
  String get shape_c4_database => '데이터베이스';

  @override
  String get shape_c4_boundary => '경계';

  @override
  String get sheetHandleLabel => '드래그해 크기 조절, 아래로 내리면 닫힘';

  @override
  String get insertLabel => '삽입';

  @override
  String get insertShapeLabel => '도형…';

  @override
  String get insertPhotosLabel => '사진';

  @override
  String get insertPictureFileLabel => '파일에서 그림…';

  @override
  String get insertCameraLabel => '사진 찍기';

  @override
  String get backLabel => '뒤로';

  @override
  String get formatTitle => '서식';

  @override
  String get styleClipboardLabel => '스타일 복사와 붙여넣기';

  @override
  String get doneLabel => '완료';

  @override
  String get pagesAndLayersLabel => '페이지와 레이어';

  @override
  String get drawWithFingerLabel => '손가락으로 그리기';

  @override
  String get restHandLabel => '손을 대고 쓰기';

  @override
  String get restHandDetail => '페이지를 옮기려면 먼저 선택 도구를 고르세요.';

  @override
  String get cmd_edit_pasteHere => '여기에 붙여넣기';

  @override
  String get cmd_view_zoomTo50 => '50%로 축소';

  @override
  String get cmd_view_zoomTo200 => '200%로 확대';

  @override
  String get cmd_edit_selectSameKind => '같은 종류 모두 선택';

  @override
  String get cmd_edit_addLink => '링크 추가…';

  @override
  String get cmd_edit_openLink => '링크 열기…';

  @override
  String get cmd_tool_lasso => '올가미';

  @override
  String get moreShapes => '도형 더 보기…';

  @override
  String get moreShapesTooltip => '아이콘 라이브러리를 추가하고 모든 라이브러리 보기';

  @override
  String addIconsOf(String name) {
    return '$name 아이콘 추가';
  }

  @override
  String get library_custom => '내 도형';

  @override
  String get myShapesEmpty => 'AI가 그리거나 직접 업로드한 도형이 여기에 나타나요.';

  @override
  String get myShapesCreateWithAi => 'AI로 도형 만들기';

  @override
  String get myShapesUpload => '도형 업로드…';

  @override
  String get myShapesManage => '이름 변경 또는 제거…';

  @override
  String get libraryGroupGeneral => '일반';

  @override
  String get libraryGroupSoftware => '소프트웨어';

  @override
  String get libraryGroupNetwork => '네트워크';

  @override
  String get libraryGroupCloud => '클라우드';

  @override
  String get paper_blank => '무지';

  @override
  String get paper_dots => '도트';

  @override
  String get paper_grid_small => '작은 모눈';

  @override
  String get paper_grid_large => '큰 모눈';

  @override
  String get paper_ruled_narrow => '좁은 줄';

  @override
  String get paper_ruled_wide => '넓은 줄';

  @override
  String get paper_cornell => '코넬 노트';

  @override
  String get paper_legal => '리걸 패드';

  @override
  String get paper_column_one => '여백 있는 줄';

  @override
  String get paper_column_two => '2단';

  @override
  String get paper_todo => '할 일 목록';

  @override
  String get paper_day => '하루';

  @override
  String get paper_week => '한 주';

  @override
  String get paper_month => '한 달';

  @override
  String get paper_engineering => '밀리미터 모눈';

  @override
  String get paper_isometric => '아이소메트릭';

  @override
  String get paper_hex => '육각형';

  @override
  String get paper_music_staff => '오선지';

  @override
  String get paper_music_tab => '타브 악보';

  @override
  String get paper_music_staffTab => '오선과 타브';

  @override
  String get paperGroup_basic => '기본';

  @override
  String get paperGroup_writing => '필기';

  @override
  String get paperGroup_planner => '플래너';

  @override
  String get paperGroup_technical => '제도';

  @override
  String get paperGroup_music => '음악';

  @override
  String get paperColor_white => '흰색';

  @override
  String get paperColor_cream => '크림색';

  @override
  String get paperColor_yellow => '노란색';

  @override
  String get paperColor_dark => '어두운색';

  @override
  String get paperSize_a4 => 'A4';

  @override
  String get paperSize_letter => '레터';

  @override
  String get paperSize_a5 => 'A5';

  @override
  String get paperSize_pocket => '휴대폰';

  @override
  String get cover_plain => '무지';

  @override
  String get cover_linen => '리넨';

  @override
  String get cover_ribbon => '리본';

  @override
  String get cover_marble => '마블';

  @override
  String get cover_bands => '줄무늬';

  @override
  String get cover_circles => '원';

  @override
  String get cover_sunrise => '해돋이';

  @override
  String get cover_mountains => '산';

  @override
  String get cover_tiles => '타일';

  @override
  String get cover_terrazzo => '테라초';

  @override
  String get cover_waves => '물결';

  @override
  String get cover_constellation => '별자리';

  @override
  String get cover_halftone => '도트';

  @override
  String get cover_chevron => '지그재그';

  @override
  String get coverGroup_plain => '무지';

  @override
  String get coverGroup_geometric => '기하학';

  @override
  String get coverGroup_pattern => '무늬';

  @override
  String get notebookNewTitle => '새 노트';

  @override
  String get notebookNameLabel => '이름';

  @override
  String get notebookCoverTab => '표지';

  @override
  String get notebookPaperTab => '속지';

  @override
  String get notebookCreate => '만들기';

  @override
  String get notebookNoCover => '표지 없음';

  @override
  String get notebookColorLabel => '색상';

  @override
  String get notebookSizeLabel => '크기';

  @override
  String get notebookOrientationLabel => '방향';

  @override
  String get notebookPortrait => '세로';

  @override
  String get notebookLandscape => '가로';

  @override
  String get notebookPaperColorLabel => '속지 색상';

  @override
  String get notebookPreviewLabel => '표지와 첫 페이지 미리보기';

  @override
  String get notebookLikeThisPage => '이 페이지와 같게';

  @override
  String get addPageFromPdf => 'PDF에서';

  @override
  String get addPageFromPhotos => '사진에서';

  @override
  String get notebookPagesTitle => '페이지';

  @override
  String get notebookContentsTab => '목차';

  @override
  String notebookPageCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String notebookPageOf(int index, int count) {
    return '$count페이지 중 $index페이지';
  }

  @override
  String notebookPageNumber(int number) {
    return '페이지 $number';
  }

  @override
  String get notebookCurrentPage => '현재 페이지';

  @override
  String get notebookPageMenuLabel => '페이지 옵션';

  @override
  String get notebookPageTitleHint =>
      '페이지 목록에 표시되고 검색으로 찾을 수 있습니다. 비워 두면 삭제됩니다.';

  @override
  String get notebookMoveEarlier => '앞으로 이동';

  @override
  String get notebookMoveLater => '뒤로 이동';

  @override
  String get notebookReorderHint => '드래그해 순서 변경';

  @override
  String get cancelLabel => '취소';

  @override
  String get okLabel => '확인';

  @override
  String get searchHint => '검색';

  @override
  String get clearTextLabel => '텍스트 지우기';

  @override
  String get dismissNoticeLabel => '닫기';

  @override
  String get libraryFilterAll => '전체';

  @override
  String get libraryGroupBusiness => '비즈니스';

  @override
  String get libraryGroupEngineering => '공학';

  @override
  String get libraryGroupDesign => '디자인';

  @override
  String get library_bpmn => 'BPMN';

  @override
  String get library_ui => '와이어프레임';

  @override
  String get library_elec => '전기 회로';

  @override
  String get library_logic => '논리 게이트';

  @override
  String get library_pid => '공정(P&ID)';

  @override
  String get library_plan => '평면도';

  @override
  String get shape_bpmn_startEvent => '시작 이벤트';

  @override
  String get shape_bpmn_startMessage => '메시지 시작 이벤트';

  @override
  String get shape_bpmn_startTimer => '타이머 시작 이벤트';

  @override
  String get shape_bpmn_startError => '오류 시작 이벤트';

  @override
  String get shape_bpmn_intermediateEvent => '중간 이벤트';

  @override
  String get shape_bpmn_intermediateMessageCatch => '메시지 수신 이벤트';

  @override
  String get shape_bpmn_intermediateMessageThrow => '메시지 발신 이벤트';

  @override
  String get shape_bpmn_intermediateTimer => '타이머 이벤트';

  @override
  String get shape_bpmn_intermediateError => '오류 경계 이벤트';

  @override
  String get shape_bpmn_endEvent => '종료 이벤트';

  @override
  String get shape_bpmn_endMessage => '메시지 종료 이벤트';

  @override
  String get shape_bpmn_endError => '오류 종료 이벤트';

  @override
  String get shape_bpmn_task => '태스크';

  @override
  String get shape_bpmn_userTask => '사용자 태스크';

  @override
  String get shape_bpmn_serviceTask => '서비스 태스크';

  @override
  String get shape_bpmn_subProcess => '하위 프로세스';

  @override
  String get shape_bpmn_exclusiveGateway => '배타적 게이트웨이';

  @override
  String get shape_bpmn_parallelGateway => '병렬 게이트웨이';

  @override
  String get shape_bpmn_inclusiveGateway => '포괄적 게이트웨이';

  @override
  String get shape_bpmn_eventGateway => '이벤트 기반 게이트웨이';

  @override
  String get shape_bpmn_dataObject => '데이터 객체';

  @override
  String get shape_bpmn_dataStore => '데이터 저장소';

  @override
  String get shape_bpmn_pool => '풀';

  @override
  String get shape_bpmn_lane => '레인';

  @override
  String get shape_bpmn_annotation => '텍스트 주석';

  @override
  String get shape_ui_phone => '휴대폰';

  @override
  String get shape_ui_browser => '브라우저 창';

  @override
  String get shape_ui_card => '카드';

  @override
  String get shape_ui_modal => '모달 대화상자';

  @override
  String get shape_ui_button => '버튼';

  @override
  String get shape_ui_textField => '텍스트 필드';

  @override
  String get shape_ui_dropdown => '드롭다운';

  @override
  String get shape_ui_checkbox => '체크박스';

  @override
  String get shape_ui_radio => '라디오 버튼';

  @override
  String get shape_ui_toggle => '스위치';

  @override
  String get shape_ui_slider => '슬라이더';

  @override
  String get shape_ui_image => '이미지';

  @override
  String get shape_ui_icon => '아이콘';

  @override
  String get shape_ui_navBar => '내비게이션 바';

  @override
  String get shape_ui_tabBar => '탭 바';

  @override
  String get shape_ui_listItem => '목록 항목';

  @override
  String get shape_elec_resistor => '저항기';

  @override
  String get shape_elec_resistorAnsi => '저항기(ANSI)';

  @override
  String get shape_elec_variableResistor => '가변 저항기';

  @override
  String get shape_elec_capacitor => '커패시터';

  @override
  String get shape_elec_capacitorPolarized => '유극성 커패시터';

  @override
  String get shape_elec_inductor => '인덕터';

  @override
  String get shape_elec_diode => '다이오드';

  @override
  String get shape_elec_led => 'LED';

  @override
  String get shape_elec_zener => '제너 다이오드';

  @override
  String get shape_elec_npn => 'NPN 트랜지스터';

  @override
  String get shape_elec_pnp => 'PNP 트랜지스터';

  @override
  String get shape_elec_nmos => 'N채널 MOSFET';

  @override
  String get shape_elec_pmos => 'P채널 MOSFET';

  @override
  String get shape_elec_opAmp => '연산 증폭기';

  @override
  String get shape_elec_ground => '접지';

  @override
  String get shape_elec_chassisGround => '섀시 접지';

  @override
  String get shape_elec_battery => '전지';

  @override
  String get shape_elec_dcSource => '직류 전압원';

  @override
  String get shape_elec_acSource => '교류 전원';

  @override
  String get shape_elec_currentSource => '전류원';

  @override
  String get shape_elec_dependentVoltage => '종속 전압원';

  @override
  String get shape_elec_dependentCurrent => '종속 전류원';

  @override
  String get shape_elec_voltmeter => '전압계';

  @override
  String get shape_elec_ammeter => '전류계';

  @override
  String get shape_elec_switch => '스위치(SPST)';

  @override
  String get shape_elec_pushButton => '푸시 버튼';

  @override
  String get shape_elec_fuse => '퓨즈';

  @override
  String get shape_elec_lamp => '램프';

  @override
  String get shape_elec_motor => '전동기';

  @override
  String get shape_elec_transformer => '변압기';

  @override
  String get shape_elec_speaker => '스피커';

  @override
  String get shape_elec_microphone => '마이크';

  @override
  String get shape_elec_antenna => '안테나';

  @override
  String get shape_elec_junction => '접속점';

  @override
  String get shape_elec_terminal => '단자';

  @override
  String get shape_logic_and => 'AND 게이트';

  @override
  String get shape_logic_or => 'OR 게이트';

  @override
  String get shape_logic_not => 'NOT 게이트';

  @override
  String get shape_logic_nand => 'NAND 게이트';

  @override
  String get shape_logic_nor => 'NOR 게이트';

  @override
  String get shape_logic_xor => 'XOR 게이트';

  @override
  String get shape_logic_xnor => 'XNOR 게이트';

  @override
  String get shape_logic_buffer => '버퍼';

  @override
  String get shape_logic_dFlipFlop => 'D 플립플롭';

  @override
  String get shape_logic_jkFlipFlop => 'JK 플립플롭';

  @override
  String get shape_logic_mux2 => '멀티플렉서 2:1';

  @override
  String get shape_logic_decoder => '디코더';

  @override
  String get shape_logic_clock => '클록 소스';

  @override
  String get shape_logic_inputPin => '입력 핀';

  @override
  String get shape_logic_outputPin => '출력 핀';

  @override
  String get shape_pid_tank => '탱크';

  @override
  String get shape_pid_verticalDrum => '수직형 드럼';

  @override
  String get shape_pid_horizontalDrum => '수평형 드럼';

  @override
  String get shape_pid_column => '탑';

  @override
  String get shape_pid_centrifugalPump => '원심 펌프';

  @override
  String get shape_pid_compressor => '압축기';

  @override
  String get shape_pid_heatExchanger => '다관식 열교환기';

  @override
  String get shape_pid_filter => '여과기';

  @override
  String get shape_pid_agitator => '교반기';

  @override
  String get shape_pid_gateValve => '게이트 밸브';

  @override
  String get shape_pid_globeValve => '글로브 밸브';

  @override
  String get shape_pid_checkValve => '체크 밸브';

  @override
  String get shape_pid_ballValve => '볼 밸브';

  @override
  String get shape_pid_controlValve => '제어 밸브';

  @override
  String get shape_pid_reliefValve => '안전 밸브';

  @override
  String get shape_pid_instrumentField => '현장 계기';

  @override
  String get shape_pid_instrumentPanel => '패널 계기';

  @override
  String get shape_pid_instrumentDcs => 'DCS 기능';

  @override
  String get shape_plan_wall => '벽';

  @override
  String get shape_plan_column => '기둥';

  @override
  String get shape_plan_door => '여닫이문';

  @override
  String get shape_plan_doubleDoor => '양여닫이문';

  @override
  String get shape_plan_slidingDoor => '미닫이문';

  @override
  String get shape_plan_window => '창문';

  @override
  String get shape_plan_stairs => '계단';

  @override
  String get shape_plan_table => '테이블';

  @override
  String get shape_plan_chair => '의자';

  @override
  String get shape_plan_bed => '침대';

  @override
  String get shape_plan_sofa => '소파';

  @override
  String get shape_plan_toilet => '변기';

  @override
  String get shape_plan_sink => '세면대';

  @override
  String get shape_plan_bathtub => '욕조';

  @override
  String get shape_plan_counter => '주방 조리대';

  @override
  String get shape_plan_dimension => '치수선';

  @override
  String notebookPageAdded(int number) {
    return '$number페이지를 추가했어요';
  }

  @override
  String get allInkColorsLabel => '모든 색상';

  @override
  String get presentLeaveLabel => '종료';

  @override
  String get presentLeaveTooltip => '프레젠테이션 종료';

  @override
  String get presentShowAll => '전체 보기';

  @override
  String get presentPointerLabel => '포인터';

  @override
  String get savedPensLabel => '저장한 펜';

  @override
  String get savePenLabel => '이 펜 저장';

  @override
  String get savedPensFullLabel => '다른 펜을 저장하려면 하나를 삭제하세요.';

  @override
  String savedPenName(String brush, String size) {
    return '$brush $size';
  }

  @override
  String removeSavedPenLabel(String pen) {
    return '$pen 삭제';
  }

  @override
  String get customColorLabel => '사용자 지정 색상';

  @override
  String get colorHueLabel => '색조';

  @override
  String get colorShadeLabel => '채도와 밝기';

  @override
  String get colorCodeLabel => '색상 코드';

  @override
  String get useColorLabel => '사용';

  @override
  String get eraserSmallLabel => '작은 지우개';

  @override
  String get eraserMediumLabel => '중간 지우개';

  @override
  String get eraserLargeLabel => '큰 지우개';

  @override
  String get eraserModeLabel => '지울 대상';

  @override
  String get eraserPartLabel => '닿은 부분만';

  @override
  String get eraserWholeLabel => '획 전체';

  @override
  String get eraserHighlighterLabel => '형광펜만';

  @override
  String get cmd_tool_wire => '전선';

  @override
  String get writingBoxLabel => '확대 필기 창';

  @override
  String get writingBoxDetail => '크게 쓰면 작게 적힙니다';

  @override
  String get writingBoxCloseLabel => '확대 필기 창 닫기';

  @override
  String get writingBackLabel => '왼쪽으로 이동';

  @override
  String get writingForwardLabel => '오른쪽으로 이동';

  @override
  String get writingPreviousLineLabel => '이전 줄';

  @override
  String get writingNextLineLabel => '다음 줄';

  @override
  String get writingMoveLabel => '확대 필기 창 이동';
}
