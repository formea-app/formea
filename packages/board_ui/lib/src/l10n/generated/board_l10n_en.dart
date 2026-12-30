// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'board_l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class BoardL10nEn extends BoardL10n {
  BoardL10nEn([String locale = 'en']) : super(locale);

  @override
  String get toolsLabel => 'Tools';

  @override
  String get allShapes => 'All shapes…';

  @override
  String get searchShapesHint => 'Search shapes';

  @override
  String get clearSearch => 'Clear search';

  @override
  String noShapesFound(String query) {
    return 'No shapes match “$query”';
  }

  @override
  String librarySectionShow(String library) {
    return 'Show $library';
  }

  @override
  String librarySectionHide(String library) {
    return 'Hide $library';
  }

  @override
  String get brushPen => 'Pen';

  @override
  String get brushMarker => 'Marker';

  @override
  String get brushHighlighter => 'Highlighter';

  @override
  String get brushPencil => 'Pencil';

  @override
  String penSizeLabel(String size) {
    return 'Size $size';
  }

  @override
  String colorLabel(String hex) {
    return 'Colour $hex';
  }

  @override
  String get noColorLabel => 'None';

  @override
  String get mixedValue => 'Mixed';

  @override
  String get fillLabel => 'Fill';

  @override
  String get fillTintsLabel => 'Light tints';

  @override
  String get strokeLabel => 'Line';

  @override
  String get strokeStyleLabel => 'Line style';

  @override
  String get strokeNoneLabel => 'No line';

  @override
  String get dashSolid => 'Solid';

  @override
  String get dashDashed => 'Dashed';

  @override
  String get dashDotted => 'Dotted';

  @override
  String get dashDashDot => 'Dash-dot';

  @override
  String get strokeWidthLabel => 'Width';

  @override
  String get strokeColorLabel => 'Line colour';

  @override
  String get textLabel => 'Text';

  @override
  String get textColorLabel => 'Text colour';

  @override
  String get fontSizeLabel => 'Font size';

  @override
  String get textAlignLabel => 'Alignment';

  @override
  String get moreLabel => 'More';

  @override
  String get routeLabel => 'Route';

  @override
  String get startMarkerLabel => 'Start';

  @override
  String get endMarkerLabel => 'End';

  @override
  String get inkColorLabel => 'Ink colour';

  @override
  String get inkSizeLabel => 'Thickness';

  @override
  String get opacityLabel => 'Opacity';

  @override
  String get shadowLabel => 'Shadow';

  @override
  String get markerNone => 'None';

  @override
  String get markerArrow => 'Arrow';

  @override
  String get markerArrowOpen => 'Open arrow';

  @override
  String get markerTriangle => 'Triangle';

  @override
  String get markerTriangleOpen => 'Hollow triangle';

  @override
  String get markerDiamond => 'Diamond';

  @override
  String get markerDiamondOpen => 'Hollow diamond';

  @override
  String get markerCircle => 'Circle';

  @override
  String get markerCircleOpen => 'Hollow circle';

  @override
  String get markerBar => 'Bar';

  @override
  String get markerCrowOne => 'Exactly one';

  @override
  String get markerCrowMany => 'Many';

  @override
  String get markerCrowOneOrMany => 'One or many';

  @override
  String get markerCrowZeroOrOne => 'Zero or one';

  @override
  String get markerCrowZeroOrMany => 'Zero or many';

  @override
  String get markerSlash => 'Default flow';

  @override
  String get inspectorTitle => 'Inspector';

  @override
  String get tabStyle => 'Style';

  @override
  String get tabText => 'Text';

  @override
  String get tabArrange => 'Arrange';

  @override
  String get pageSettingsTitle => 'Page';

  @override
  String get pageBackgroundLabel => 'Background';

  @override
  String get pageBackgroundPaper => 'Paper';

  @override
  String get gridStyleLabel => 'Grid';

  @override
  String get gridDots => 'Dots';

  @override
  String get gridLines => 'Lines';

  @override
  String get gridNone => 'None';

  @override
  String get gridSizeLabel => 'Grid size';

  @override
  String get showGridLabel => 'Show grid';

  @override
  String get snapLabel => 'Snap to grid';

  @override
  String get fontLabel => 'Font';

  @override
  String get textStyleLabel => 'Style';

  @override
  String get vAlignLabel => 'Vertical position';

  @override
  String get vAlignTop => 'Top';

  @override
  String get vAlignMiddle => 'Middle';

  @override
  String get vAlignBottom => 'Bottom';

  @override
  String get paddingLabel => 'Padding';

  @override
  String get textFitLabel => 'Fit';

  @override
  String get fitNone => 'Fixed';

  @override
  String get fitGrow => 'Grow';

  @override
  String get fitShrink => 'Shrink text';

  @override
  String get fitFill => 'Short text fills the note';

  @override
  String get positionLabel => 'Position';

  @override
  String get sizeLabel => 'Size';

  @override
  String get fieldX => 'X';

  @override
  String get fieldY => 'Y';

  @override
  String get fieldWidth => 'W';

  @override
  String get fieldHeight => 'H';

  @override
  String get rotationLabel => 'Rotation';

  @override
  String get alignLabel => 'Align';

  @override
  String get distributeLabel => 'Distribute';

  @override
  String get orderLabel => 'Order';

  @override
  String get transformLabel => 'Flip and rotate';

  @override
  String get groupingLabel => 'Group and lock';

  @override
  String get editSectionLabel => 'Edit';

  @override
  String get lockedSelectionHint =>
      'The selection is locked. Unlock it to change its style.';

  @override
  String get zoomMenuLabel => 'Zoom';

  @override
  String get backToContent => 'Back to content';

  @override
  String get profileLabel => 'Work profile';

  @override
  String get profileBoard => 'Board';

  @override
  String get profileDiagram => 'Diagram';

  @override
  String get profileSketch => 'Sketch';

  @override
  String get profileNotebook => 'Notebook';

  @override
  String get librariesToggle => 'Shape libraries';

  @override
  String get inspectorToggle => 'Inspector';

  @override
  String get menuLabel => 'Menu';

  @override
  String get closeLabel => 'Close';

  @override
  String get keyDelete => 'Delete';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keySpace => 'Space';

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
  String get cmd_edit_undo => 'Undo';

  @override
  String get cmd_edit_redo => 'Redo';

  @override
  String get cmd_edit_cut => 'Cut';

  @override
  String get cmd_edit_copy => 'Copy';

  @override
  String get cmd_edit_paste => 'Paste';

  @override
  String get cmd_edit_duplicate => 'Duplicate';

  @override
  String get cmd_edit_delete => 'Delete';

  @override
  String get cmd_edit_selectAll => 'Select all';

  @override
  String get cmd_edit_deselect => 'Deselect';

  @override
  String get cmd_edit_selectParent => 'Select group';

  @override
  String get cmd_edit_editText => 'Edit text';

  @override
  String get cmd_insert_shape => 'Shapes';

  @override
  String get cmd_insert_sticky => 'Sticky note';

  @override
  String get cmd_insert_text => 'Text box';

  @override
  String get cmd_insert_line => 'Line';

  @override
  String get cmd_insert_arrow => 'Arrow';

  @override
  String get cmd_insert_connector => 'Connector';

  @override
  String get cmd_insert_image => 'Image';

  @override
  String get cmd_arrange_bringForward => 'Bring forward';

  @override
  String get cmd_arrange_bringToFront => 'Bring to front';

  @override
  String get cmd_arrange_sendBackward => 'Send backward';

  @override
  String get cmd_arrange_sendToBack => 'Send to back';

  @override
  String get cmd_arrange_group => 'Group';

  @override
  String get cmd_arrange_ungroup => 'Ungroup';

  @override
  String get cmd_arrange_lock => 'Lock';

  @override
  String get cmd_arrange_unlockAll => 'Unlock all';

  @override
  String get cmd_arrange_alignLeft => 'Align left edges';

  @override
  String get cmd_arrange_alignCenter => 'Align centres horizontally';

  @override
  String get cmd_arrange_alignRight => 'Align right edges';

  @override
  String get cmd_arrange_alignTop => 'Align top edges';

  @override
  String get cmd_arrange_alignMiddle => 'Align centres vertically';

  @override
  String get cmd_arrange_alignBottom => 'Align bottom edges';

  @override
  String get cmd_arrange_distributeH => 'Distribute horizontally';

  @override
  String get cmd_arrange_distributeV => 'Distribute vertically';

  @override
  String get cmd_arrange_flipH => 'Flip horizontally';

  @override
  String get cmd_arrange_flipV => 'Flip vertically';

  @override
  String get cmd_arrange_rotateCW => 'Rotate right';

  @override
  String get cmd_arrange_rotateCCW => 'Rotate left';

  @override
  String get cmd_format_bold => 'Bold';

  @override
  String get cmd_format_italic => 'Italic';

  @override
  String get cmd_format_underline => 'Underline';

  @override
  String get cmd_format_strike => 'Strikethrough';

  @override
  String get cmd_format_bigger => 'Larger text';

  @override
  String get cmd_format_smaller => 'Smaller text';

  @override
  String get cmd_format_alignLeft => 'Align text left';

  @override
  String get cmd_format_alignCenter => 'Centre text';

  @override
  String get cmd_format_alignRight => 'Align text right';

  @override
  String get cmd_format_copyStyle => 'Copy style';

  @override
  String get cmd_format_pasteStyle => 'Paste style';

  @override
  String get cmd_connector_straight => 'Straight';

  @override
  String get cmd_connector_elbow => 'Elbow';

  @override
  String get cmd_connector_curve => 'Curved';

  @override
  String get cmd_connector_cycleRoute => 'Change route';

  @override
  String get cmd_connector_reverse => 'Reverse direction';

  @override
  String get cmd_connector_clearWaypoints => 'Remove waypoints';

  @override
  String get cmd_view_zoomIn => 'Zoom in';

  @override
  String get cmd_view_zoomOut => 'Zoom out';

  @override
  String get cmd_view_actualSize => 'Actual size';

  @override
  String get cmd_view_zoomToFit => 'Zoom to fit';

  @override
  String get cmd_view_zoomToSelection => 'Zoom to selection';

  @override
  String get cmd_view_lockZoom => 'Lock zoom';

  @override
  String get cmd_view_toggleGrid => 'Show grid';

  @override
  String get cmd_view_toggleSnap => 'Snap to grid';

  @override
  String get cmd_view_toggleGuides => 'Alignment guides';

  @override
  String get cmd_view_toggleConnectorMode => 'Quick connect';

  @override
  String get cmd_tool_select => 'Select';

  @override
  String get cmd_tool_hand => 'Hand';

  @override
  String get cmd_tool_connector => 'Connector';

  @override
  String get cmd_tool_text => 'Text';

  @override
  String get cmd_tool_pen => 'Pen';

  @override
  String get cmd_tool_eraser => 'Eraser';

  @override
  String get cmd_tool_shape => 'Shape';

  @override
  String get cmd_page_add => 'Add page';

  @override
  String get cmd_page_addFromPdf => 'Pages from a PDF…';

  @override
  String get cmd_page_addFromPictures => 'Pages from pictures…';

  @override
  String get cmd_page_delete => 'Delete page';

  @override
  String get cmd_page_clear => 'Clear page';

  @override
  String get clearPageConfirmTitle => 'Clear everything on this page?';

  @override
  String get clearPageConfirmMessage => 'You can bring it all back with Undo.';

  @override
  String get pageClearedNotice => 'Page cleared';

  @override
  String elementsDeletedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elements deleted',
      one: '1 element deleted',
    );
    return '$_temp0';
  }

  @override
  String get cmd_page_goToLinked => 'Go to the linked page';

  @override
  String get cmd_page_next => 'Next page';

  @override
  String get cmd_page_previous => 'Previous page';

  @override
  String get cmd_layer_add => 'Add layer';

  @override
  String get cmd_page_setBackground => 'Page background';

  @override
  String get cmd_page_setGrid => 'Grid style';

  @override
  String get cmd_page_setGridSize => 'Grid size';

  @override
  String get cmd_page_duplicate => 'Duplicate page';

  @override
  String get cmd_page_move => 'Move page';

  @override
  String get cmd_page_rename => 'Rename page';

  @override
  String get cmd_page_setTitle => 'Page title';

  @override
  String get pageDeletedNotice => 'Page deleted';

  @override
  String get findHint => 'Find in this document';

  @override
  String get findPrevious => 'Previous match';

  @override
  String get findNext => 'Next match';

  @override
  String get findClose => 'Close search';

  @override
  String get findNone => 'No matches';

  @override
  String get findSkipsHandwriting => 'Handwriting is not searched.';

  @override
  String get findMayMissHandwriting =>
      'Some handwriting may not have been recognized.';

  @override
  String findInPageTitle(int number) {
    return 'In the title of page $number';
  }

  @override
  String get findReading => 'Searching the pages…';

  @override
  String findMatchOf(int current, int count) {
    return 'Match $current of $count';
  }

  @override
  String get cmd_page_setPaper => 'Change paper';

  @override
  String get cmd_page_goTo => 'Go to page';

  @override
  String get cmd_view_fitWidth => 'Fit to width';

  @override
  String get cmd_view_fitPage => 'Show the whole sheet';

  @override
  String get library_basic => 'Basic shapes';

  @override
  String get library_note => 'Sticky notes';

  @override
  String get library_flow => 'Flowchart';

  @override
  String get library_uml => 'UML';

  @override
  String get library_er => 'Entity relationship';

  @override
  String get library_net => 'Network and infrastructure';

  @override
  String get library_c4 => 'C4 model';

  @override
  String get shape_basic_rect => 'Rectangle';

  @override
  String get shape_basic_roundRect => 'Rounded rectangle';

  @override
  String get shape_basic_ellipse => 'Ellipse';

  @override
  String get shape_basic_triangle => 'Triangle';

  @override
  String get shape_basic_rightTriangle => 'Right triangle';

  @override
  String get shape_basic_diamond => 'Diamond';

  @override
  String get shape_basic_parallelogram => 'Parallelogram';

  @override
  String get shape_basic_trapezoid => 'Trapezoid';

  @override
  String get shape_basic_pentagon => 'Pentagon';

  @override
  String get shape_basic_hexagon => 'Hexagon';

  @override
  String get shape_basic_octagon => 'Octagon';

  @override
  String get shape_basic_star => 'Star';

  @override
  String get shape_basic_arrow => 'Block arrow';

  @override
  String get shape_basic_doubleArrow => 'Double arrow';

  @override
  String get shape_basic_chevron => 'Chevron';

  @override
  String get shape_basic_cross => 'Cross';

  @override
  String get shape_basic_callout => 'Speech bubble';

  @override
  String get shape_basic_cloud => 'Cloud';

  @override
  String get shape_basic_cylinder => 'Cylinder';

  @override
  String get shape_basic_cube => 'Cube';

  @override
  String get shape_basic_bracketLeft => 'Left bracket';

  @override
  String get shape_basic_bracketRight => 'Right bracket';

  @override
  String get shape_basic_braceLeft => 'Left brace';

  @override
  String get shape_basic_braceRight => 'Right brace';

  @override
  String get shape_basic_text => 'Text';

  @override
  String get shape_note_sticky => 'Sticky note';

  @override
  String get shape_flow_process => 'Process';

  @override
  String get shape_flow_decision => 'Decision';

  @override
  String get shape_flow_terminator => 'Terminator';

  @override
  String get shape_flow_data => 'Data';

  @override
  String get shape_flow_document => 'Document';

  @override
  String get shape_flow_multiDocument => 'Multiple documents';

  @override
  String get shape_flow_predefinedProcess => 'Predefined process';

  @override
  String get shape_flow_manualInput => 'Manual input';

  @override
  String get shape_flow_preparation => 'Preparation';

  @override
  String get shape_flow_database => 'Database';

  @override
  String get shape_flow_storedData => 'Stored data';

  @override
  String get shape_flow_internalStorage => 'Internal storage';

  @override
  String get shape_flow_display => 'Display';

  @override
  String get shape_flow_delay => 'Delay';

  @override
  String get shape_flow_manualOperation => 'Manual operation';

  @override
  String get shape_flow_connector => 'Connector';

  @override
  String get shape_flow_offPage => 'Off-page reference';

  @override
  String get shape_flow_merge => 'Merge';

  @override
  String get shape_flow_or => 'Or';

  @override
  String get shape_flow_summing => 'Summing junction';

  @override
  String get shape_flow_card => 'Card';

  @override
  String get shape_flow_annotation => 'Annotation';

  @override
  String get shape_uml_class => 'Class';

  @override
  String get shape_uml_interface => 'Interface';

  @override
  String get shape_uml_package => 'Package';

  @override
  String get shape_uml_note => 'Note';

  @override
  String get shape_uml_actor => 'Actor';

  @override
  String get shape_uml_useCase => 'Use case';

  @override
  String get shape_uml_component => 'Component';

  @override
  String get shape_uml_node => 'Node';

  @override
  String get shape_uml_artifact => 'Artifact';

  @override
  String get shape_uml_object => 'Object';

  @override
  String get shape_uml_lifeline => 'Lifeline';

  @override
  String get shape_uml_activation => 'Activation';

  @override
  String get shape_uml_state => 'State';

  @override
  String get shape_uml_initial => 'Initial state';

  @override
  String get shape_uml_final => 'Final state';

  @override
  String get shape_uml_choice => 'Choice';

  @override
  String get shape_uml_fork => 'Fork / join';

  @override
  String get shape_uml_frame => 'Frame';

  @override
  String get shape_uml_boundary => 'Boundary';

  @override
  String get shape_uml_control => 'Control';

  @override
  String get shape_uml_entity => 'Entity';

  @override
  String get shape_uml_providedInterface => 'Provided interface';

  @override
  String get shape_uml_requiredInterface => 'Required interface';

  @override
  String get shape_er_entity => 'Entity';

  @override
  String get shape_er_weakEntity => 'Weak entity';

  @override
  String get shape_er_attribute => 'Attribute';

  @override
  String get shape_er_keyAttribute => 'Key attribute';

  @override
  String get shape_er_relationship => 'Relationship';

  @override
  String get shape_er_weakRelationship => 'Weak relationship';

  @override
  String get shape_er_associativeEntity => 'Associative entity';

  @override
  String get shape_er_multivaluedAttribute => 'Multivalued attribute';

  @override
  String get shape_er_derivedAttribute => 'Derived attribute';

  @override
  String get shape_er_specialization => 'Specialization';

  @override
  String get shape_er_constraint => 'Disjoint or overlap';

  @override
  String get shape_net_server => 'Server';

  @override
  String get shape_net_database => 'Database';

  @override
  String get shape_net_client => 'Desktop';

  @override
  String get shape_net_laptop => 'Laptop';

  @override
  String get shape_net_mobile => 'Mobile phone';

  @override
  String get shape_net_tablet => 'Tablet';

  @override
  String get shape_net_browser => 'Browser';

  @override
  String get shape_net_user => 'User';

  @override
  String get shape_net_users => 'Users';

  @override
  String get shape_net_cloud => 'Cloud';

  @override
  String get shape_net_internet => 'Internet';

  @override
  String get shape_net_router => 'Router';

  @override
  String get shape_net_switch => 'Switch';

  @override
  String get shape_net_firewall => 'Firewall';

  @override
  String get shape_net_loadBalancer => 'Load balancer';

  @override
  String get shape_net_gateway => 'API gateway';

  @override
  String get shape_net_queue => 'Queue';

  @override
  String get shape_net_storage => 'Storage bucket';

  @override
  String get shape_net_cache => 'Cache';

  @override
  String get shape_net_function => 'Function';

  @override
  String get shape_net_container => 'Container';

  @override
  String get shape_net_service => 'Service';

  @override
  String get shape_net_cdn => 'CDN';

  @override
  String get shape_net_dns => 'DNS';

  @override
  String get shape_net_vm => 'Virtual machine';

  @override
  String get shape_net_zone => 'Zone';

  @override
  String get shape_c4_person => 'Person';

  @override
  String get shape_c4_system => 'Software system';

  @override
  String get shape_c4_externalSystem => 'External system';

  @override
  String get shape_c4_container => 'Container';

  @override
  String get shape_c4_component => 'Component';

  @override
  String get shape_c4_database => 'Database';

  @override
  String get shape_c4_boundary => 'Boundary';

  @override
  String get sheetHandleLabel => 'Drag to resize, or down to close';

  @override
  String get insertLabel => 'Insert';

  @override
  String get insertShapeLabel => 'Shape…';

  @override
  String get insertPhotosLabel => 'Photos';

  @override
  String get insertPictureFileLabel => 'Picture from files…';

  @override
  String get insertCameraLabel => 'Take photo';

  @override
  String get backLabel => 'Back';

  @override
  String get formatTitle => 'Format';

  @override
  String get styleClipboardLabel => 'Copy and paste style';

  @override
  String get doneLabel => 'Done';

  @override
  String get pagesAndLayersLabel => 'Pages and layers';

  @override
  String get drawWithFingerLabel => 'Draw with finger';

  @override
  String get restHandLabel => 'Rest your hand';

  @override
  String get restHandDetail => 'To move the page, choose Select first.';

  @override
  String get cmd_edit_pasteHere => 'Paste here';

  @override
  String get cmd_view_zoomTo50 => 'Zoom to 50%';

  @override
  String get cmd_view_zoomTo200 => 'Zoom to 200%';

  @override
  String get cmd_edit_selectSameKind => 'Select all of this kind';

  @override
  String get cmd_edit_addLink => 'Add link…';

  @override
  String get cmd_edit_openLink => 'Open link…';

  @override
  String get cmd_tool_lasso => 'Lasso';

  @override
  String get moreShapes => 'More shapes…';

  @override
  String get moreShapesTooltip => 'Add icon libraries and see every library';

  @override
  String addIconsOf(String name) {
    return 'Add $name icons';
  }

  @override
  String get library_custom => 'My shapes';

  @override
  String get myShapesEmpty =>
      'Your own shapes, drawn by the AI or uploaded, appear here.';

  @override
  String get myShapesCreateWithAi => 'Create shape with AI';

  @override
  String get myShapesUpload => 'Upload shape…';

  @override
  String get myShapesManage => 'Rename or remove…';

  @override
  String get libraryGroupGeneral => 'General';

  @override
  String get libraryGroupSoftware => 'Software';

  @override
  String get libraryGroupNetwork => 'Network';

  @override
  String get libraryGroupCloud => 'Cloud';

  @override
  String get paper_blank => 'Blank';

  @override
  String get paper_dots => 'Dotted';

  @override
  String get paper_grid_small => 'Small grid';

  @override
  String get paper_grid_large => 'Large grid';

  @override
  String get paper_ruled_narrow => 'Narrow ruled';

  @override
  String get paper_ruled_wide => 'Wide ruled';

  @override
  String get paper_cornell => 'Cornell notes';

  @override
  String get paper_legal => 'Legal pad';

  @override
  String get paper_column_one => 'Ruled with margin';

  @override
  String get paper_column_two => 'Two columns';

  @override
  String get paper_todo => 'To-do list';

  @override
  String get paper_day => 'Day';

  @override
  String get paper_week => 'Week';

  @override
  String get paper_month => 'Month';

  @override
  String get paper_engineering => 'Engineering';

  @override
  String get paper_isometric => 'Isometric';

  @override
  String get paper_hex => 'Hexagons';

  @override
  String get paper_music_staff => 'Music staff';

  @override
  String get paper_music_tab => 'Tablature';

  @override
  String get paper_music_staffTab => 'Staff and tab';

  @override
  String get paperGroup_basic => 'Basic';

  @override
  String get paperGroup_writing => 'Writing';

  @override
  String get paperGroup_planner => 'Planners';

  @override
  String get paperGroup_technical => 'Technical';

  @override
  String get paperGroup_music => 'Music';

  @override
  String get paperColor_white => 'White';

  @override
  String get paperColor_cream => 'Cream';

  @override
  String get paperColor_yellow => 'Yellow';

  @override
  String get paperColor_dark => 'Dark';

  @override
  String get paperSize_a4 => 'A4';

  @override
  String get paperSize_letter => 'Letter';

  @override
  String get paperSize_a5 => 'A5';

  @override
  String get paperSize_pocket => 'Phone';

  @override
  String get cover_plain => 'Plain';

  @override
  String get cover_linen => 'Linen';

  @override
  String get cover_ribbon => 'Ribbon';

  @override
  String get cover_marble => 'Marble';

  @override
  String get cover_bands => 'Stripes';

  @override
  String get cover_circles => 'Circles';

  @override
  String get cover_sunrise => 'Sunrise';

  @override
  String get cover_mountains => 'Mountains';

  @override
  String get cover_tiles => 'Tiles';

  @override
  String get cover_terrazzo => 'Terrazzo';

  @override
  String get cover_waves => 'Waves';

  @override
  String get cover_constellation => 'Constellation';

  @override
  String get cover_halftone => 'Dots';

  @override
  String get cover_chevron => 'Zigzag';

  @override
  String get coverGroup_plain => 'Plain';

  @override
  String get coverGroup_geometric => 'Geometric';

  @override
  String get coverGroup_pattern => 'Patterns';

  @override
  String get notebookNewTitle => 'New notebook';

  @override
  String get notebookNameLabel => 'Name';

  @override
  String get notebookCoverTab => 'Cover';

  @override
  String get notebookPaperTab => 'Paper';

  @override
  String get notebookCreate => 'Create';

  @override
  String get notebookNoCover => 'No cover';

  @override
  String get notebookColorLabel => 'Colour';

  @override
  String get notebookSizeLabel => 'Size';

  @override
  String get notebookOrientationLabel => 'Orientation';

  @override
  String get notebookPortrait => 'Portrait';

  @override
  String get notebookLandscape => 'Landscape';

  @override
  String get notebookPaperColorLabel => 'Paper colour';

  @override
  String get notebookPreviewLabel => 'Preview of the cover and the first page';

  @override
  String get notebookLikeThisPage => 'Like this page';

  @override
  String get addPageFromPdf => 'From a PDF';

  @override
  String get addPageFromPhotos => 'From photos';

  @override
  String get notebookPagesTitle => 'Pages';

  @override
  String get notebookContentsTab => 'Contents';

  @override
  String notebookPageCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String notebookPageOf(int index, int count) {
    return 'Page $index of $count';
  }

  @override
  String notebookPageNumber(int number) {
    return 'Page $number';
  }

  @override
  String get notebookCurrentPage => 'Current page';

  @override
  String get notebookPageMenuLabel => 'Page options';

  @override
  String get notebookPageTitleHint =>
      'Shown in the page list and found by the search. Leave it empty to remove it.';

  @override
  String get notebookMoveEarlier => 'Move earlier';

  @override
  String get notebookMoveLater => 'Move later';

  @override
  String get notebookReorderHint => 'Drag to reorder';

  @override
  String get cancelLabel => 'Cancel';

  @override
  String get okLabel => 'OK';

  @override
  String get searchHint => 'Search';

  @override
  String get clearTextLabel => 'Clear text';

  @override
  String get dismissNoticeLabel => 'Dismiss';

  @override
  String get libraryFilterAll => 'All';

  @override
  String get libraryGroupBusiness => 'Business';

  @override
  String get libraryGroupEngineering => 'Engineering';

  @override
  String get libraryGroupDesign => 'Design';

  @override
  String get library_bpmn => 'BPMN';

  @override
  String get library_ui => 'Wireframes';

  @override
  String get library_elec => 'Electrical';

  @override
  String get library_logic => 'Logic gates';

  @override
  String get library_pid => 'Process (P&ID)';

  @override
  String get library_plan => 'Floor plan';

  @override
  String get shape_bpmn_startEvent => 'Start event';

  @override
  String get shape_bpmn_startMessage => 'Message start event';

  @override
  String get shape_bpmn_startTimer => 'Timer start event';

  @override
  String get shape_bpmn_startError => 'Error start event';

  @override
  String get shape_bpmn_intermediateEvent => 'Intermediate event';

  @override
  String get shape_bpmn_intermediateMessageCatch => 'Message catch event';

  @override
  String get shape_bpmn_intermediateMessageThrow => 'Message throw event';

  @override
  String get shape_bpmn_intermediateTimer => 'Timer event';

  @override
  String get shape_bpmn_intermediateError => 'Error boundary event';

  @override
  String get shape_bpmn_endEvent => 'End event';

  @override
  String get shape_bpmn_endMessage => 'Message end event';

  @override
  String get shape_bpmn_endError => 'Error end event';

  @override
  String get shape_bpmn_task => 'Task';

  @override
  String get shape_bpmn_userTask => 'User task';

  @override
  String get shape_bpmn_serviceTask => 'Service task';

  @override
  String get shape_bpmn_subProcess => 'Sub-process';

  @override
  String get shape_bpmn_exclusiveGateway => 'Exclusive gateway';

  @override
  String get shape_bpmn_parallelGateway => 'Parallel gateway';

  @override
  String get shape_bpmn_inclusiveGateway => 'Inclusive gateway';

  @override
  String get shape_bpmn_eventGateway => 'Event-based gateway';

  @override
  String get shape_bpmn_dataObject => 'Data object';

  @override
  String get shape_bpmn_dataStore => 'Data store';

  @override
  String get shape_bpmn_pool => 'Pool';

  @override
  String get shape_bpmn_lane => 'Lane';

  @override
  String get shape_bpmn_annotation => 'Text annotation';

  @override
  String get shape_ui_phone => 'Phone';

  @override
  String get shape_ui_browser => 'Browser window';

  @override
  String get shape_ui_card => 'Card';

  @override
  String get shape_ui_modal => 'Modal dialog';

  @override
  String get shape_ui_button => 'Button';

  @override
  String get shape_ui_textField => 'Text field';

  @override
  String get shape_ui_dropdown => 'Dropdown';

  @override
  String get shape_ui_checkbox => 'Checkbox';

  @override
  String get shape_ui_radio => 'Radio button';

  @override
  String get shape_ui_toggle => 'Switch';

  @override
  String get shape_ui_slider => 'Slider';

  @override
  String get shape_ui_image => 'Image';

  @override
  String get shape_ui_icon => 'Icon';

  @override
  String get shape_ui_navBar => 'Navigation bar';

  @override
  String get shape_ui_tabBar => 'Tab bar';

  @override
  String get shape_ui_listItem => 'List item';

  @override
  String get shape_elec_resistor => 'Resistor';

  @override
  String get shape_elec_resistorAnsi => 'Resistor (ANSI)';

  @override
  String get shape_elec_variableResistor => 'Variable resistor';

  @override
  String get shape_elec_capacitor => 'Capacitor';

  @override
  String get shape_elec_capacitorPolarized => 'Polarized capacitor';

  @override
  String get shape_elec_inductor => 'Inductor';

  @override
  String get shape_elec_diode => 'Diode';

  @override
  String get shape_elec_led => 'LED';

  @override
  String get shape_elec_zener => 'Zener diode';

  @override
  String get shape_elec_npn => 'NPN transistor';

  @override
  String get shape_elec_pnp => 'PNP transistor';

  @override
  String get shape_elec_nmos => 'N-channel MOSFET';

  @override
  String get shape_elec_pmos => 'P-channel MOSFET';

  @override
  String get shape_elec_opAmp => 'Operational amplifier';

  @override
  String get shape_elec_ground => 'Ground';

  @override
  String get shape_elec_chassisGround => 'Chassis ground';

  @override
  String get shape_elec_battery => 'Battery';

  @override
  String get shape_elec_dcSource => 'DC voltage source';

  @override
  String get shape_elec_acSource => 'AC source';

  @override
  String get shape_elec_currentSource => 'Current source';

  @override
  String get shape_elec_dependentVoltage => 'Dependent voltage source';

  @override
  String get shape_elec_dependentCurrent => 'Dependent current source';

  @override
  String get shape_elec_voltmeter => 'Voltmeter';

  @override
  String get shape_elec_ammeter => 'Ammeter';

  @override
  String get shape_elec_switch => 'Switch (SPST)';

  @override
  String get shape_elec_pushButton => 'Push button';

  @override
  String get shape_elec_fuse => 'Fuse';

  @override
  String get shape_elec_lamp => 'Lamp';

  @override
  String get shape_elec_motor => 'Motor';

  @override
  String get shape_elec_transformer => 'Transformer';

  @override
  String get shape_elec_speaker => 'Speaker';

  @override
  String get shape_elec_microphone => 'Microphone';

  @override
  String get shape_elec_antenna => 'Antenna';

  @override
  String get shape_elec_junction => 'Junction';

  @override
  String get shape_elec_terminal => 'Terminal';

  @override
  String get shape_logic_and => 'AND gate';

  @override
  String get shape_logic_or => 'OR gate';

  @override
  String get shape_logic_not => 'NOT gate';

  @override
  String get shape_logic_nand => 'NAND gate';

  @override
  String get shape_logic_nor => 'NOR gate';

  @override
  String get shape_logic_xor => 'XOR gate';

  @override
  String get shape_logic_xnor => 'XNOR gate';

  @override
  String get shape_logic_buffer => 'Buffer';

  @override
  String get shape_logic_dFlipFlop => 'D flip-flop';

  @override
  String get shape_logic_jkFlipFlop => 'JK flip-flop';

  @override
  String get shape_logic_mux2 => 'Multiplexer 2:1';

  @override
  String get shape_logic_decoder => 'Decoder';

  @override
  String get shape_logic_clock => 'Clock source';

  @override
  String get shape_logic_inputPin => 'Input pin';

  @override
  String get shape_logic_outputPin => 'Output pin';

  @override
  String get shape_pid_tank => 'Tank';

  @override
  String get shape_pid_verticalDrum => 'Vertical drum';

  @override
  String get shape_pid_horizontalDrum => 'Horizontal drum';

  @override
  String get shape_pid_column => 'Column';

  @override
  String get shape_pid_centrifugalPump => 'Centrifugal pump';

  @override
  String get shape_pid_compressor => 'Compressor';

  @override
  String get shape_pid_heatExchanger => 'Shell and tube heat exchanger';

  @override
  String get shape_pid_filter => 'Filter';

  @override
  String get shape_pid_agitator => 'Mixer / agitator';

  @override
  String get shape_pid_gateValve => 'Gate valve';

  @override
  String get shape_pid_globeValve => 'Globe valve';

  @override
  String get shape_pid_checkValve => 'Check valve';

  @override
  String get shape_pid_ballValve => 'Ball valve';

  @override
  String get shape_pid_controlValve => 'Control valve';

  @override
  String get shape_pid_reliefValve => 'Relief valve';

  @override
  String get shape_pid_instrumentField => 'Field instrument';

  @override
  String get shape_pid_instrumentPanel => 'Panel instrument';

  @override
  String get shape_pid_instrumentDcs => 'DCS function';

  @override
  String get shape_plan_wall => 'Wall';

  @override
  String get shape_plan_column => 'Column';

  @override
  String get shape_plan_door => 'Door';

  @override
  String get shape_plan_doubleDoor => 'Double door';

  @override
  String get shape_plan_slidingDoor => 'Sliding door';

  @override
  String get shape_plan_window => 'Window';

  @override
  String get shape_plan_stairs => 'Stairs';

  @override
  String get shape_plan_table => 'Table';

  @override
  String get shape_plan_chair => 'Chair';

  @override
  String get shape_plan_bed => 'Bed';

  @override
  String get shape_plan_sofa => 'Sofa';

  @override
  String get shape_plan_toilet => 'Toilet';

  @override
  String get shape_plan_sink => 'Sink';

  @override
  String get shape_plan_bathtub => 'Bathtub';

  @override
  String get shape_plan_counter => 'Kitchen counter';

  @override
  String get shape_plan_dimension => 'Dimension line';

  @override
  String notebookPageAdded(int number) {
    return 'Page $number added';
  }

  @override
  String get allInkColorsLabel => 'All colours';

  @override
  String get presentLeaveLabel => 'Exit';

  @override
  String get presentLeaveTooltip => 'Stop presenting';

  @override
  String get presentShowAll => 'Show all';

  @override
  String get presentPointerLabel => 'Pointer';

  @override
  String get savedPensLabel => 'Saved pens';

  @override
  String get savePenLabel => 'Save this pen';

  @override
  String get savedPensFullLabel => 'Remove one to save another.';

  @override
  String savedPenName(String brush, String size) {
    return '$brush $size';
  }

  @override
  String removeSavedPenLabel(String pen) {
    return 'Remove $pen';
  }

  @override
  String get customColorLabel => 'Custom colour';

  @override
  String get colorHueLabel => 'Hue';

  @override
  String get colorShadeLabel => 'Shade';

  @override
  String get colorCodeLabel => 'Colour code';

  @override
  String get useColorLabel => 'Use';

  @override
  String get eraserSmallLabel => 'Small eraser';

  @override
  String get eraserMediumLabel => 'Medium eraser';

  @override
  String get eraserLargeLabel => 'Large eraser';

  @override
  String get eraserModeLabel => 'What it erases';

  @override
  String get eraserPartLabel => 'Only what it touches';

  @override
  String get eraserWholeLabel => 'Whole strokes';

  @override
  String get eraserHighlighterLabel => 'Highlighter only';

  @override
  String get cmd_tool_wire => 'Wire';

  @override
  String get writingBoxLabel => 'Writing box';

  @override
  String get writingBoxDetail => 'Write large, it lands small';

  @override
  String get writingBoxCloseLabel => 'Close writing box';

  @override
  String get writingBackLabel => 'Move left';

  @override
  String get writingForwardLabel => 'Move right';

  @override
  String get writingPreviousLineLabel => 'Line above';

  @override
  String get writingNextLineLabel => 'Next line';

  @override
  String get writingMoveLabel => 'Move the writing box';
}
