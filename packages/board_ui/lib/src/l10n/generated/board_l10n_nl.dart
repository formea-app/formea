// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'board_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class BoardL10nNl extends BoardL10n {
  BoardL10nNl([String locale = 'nl']) : super(locale);

  @override
  String get toolsLabel => 'Gereedschap';

  @override
  String get allShapes => 'Alle vormen…';

  @override
  String get searchShapesHint => 'Vormen zoeken';

  @override
  String get clearSearch => 'Zoekopdracht wissen';

  @override
  String noShapesFound(String query) {
    return 'Geen vormen voor “$query”';
  }

  @override
  String librarySectionShow(String library) {
    return '$library tonen';
  }

  @override
  String librarySectionHide(String library) {
    return '$library verbergen';
  }

  @override
  String get brushPen => 'Pen';

  @override
  String get brushMarker => 'Stift';

  @override
  String get brushHighlighter => 'Markeerstift';

  @override
  String get brushPencil => 'Potlood';

  @override
  String penSizeLabel(String size) {
    return 'Grootte $size';
  }

  @override
  String colorLabel(String hex) {
    return 'Kleur $hex';
  }

  @override
  String get noColorLabel => 'Geen';

  @override
  String get mixedValue => 'Gemengd';

  @override
  String get fillLabel => 'Vulling';

  @override
  String get fillTintsLabel => 'Lichte tinten';

  @override
  String get strokeLabel => 'Lijn';

  @override
  String get strokeStyleLabel => 'Lijnstijl';

  @override
  String get strokeNoneLabel => 'Geen lijn';

  @override
  String get dashSolid => 'Doorgetrokken';

  @override
  String get dashDashed => 'Gestreept';

  @override
  String get dashDotted => 'Gestippeld';

  @override
  String get dashDashDot => 'Streep-stip';

  @override
  String get strokeWidthLabel => 'Dikte';

  @override
  String get strokeColorLabel => 'Lijnkleur';

  @override
  String get textLabel => 'Tekst';

  @override
  String get textColorLabel => 'Tekstkleur';

  @override
  String get fontSizeLabel => 'Lettergrootte';

  @override
  String get textAlignLabel => 'Uitlijning';

  @override
  String get moreLabel => 'Meer';

  @override
  String get routeLabel => 'Route';

  @override
  String get startMarkerLabel => 'Begin';

  @override
  String get endMarkerLabel => 'Einde';

  @override
  String get inkColorLabel => 'Inktkleur';

  @override
  String get inkSizeLabel => 'Dikte';

  @override
  String get opacityLabel => 'Dekking';

  @override
  String get shadowLabel => 'Schaduw';

  @override
  String get markerNone => 'Geen';

  @override
  String get markerArrow => 'Pijl';

  @override
  String get markerArrowOpen => 'Open pijl';

  @override
  String get markerTriangle => 'Driehoek';

  @override
  String get markerTriangleOpen => 'Open driehoek';

  @override
  String get markerDiamond => 'Ruit';

  @override
  String get markerDiamondOpen => 'Open ruit';

  @override
  String get markerCircle => 'Cirkel';

  @override
  String get markerCircleOpen => 'Open cirkel';

  @override
  String get markerBar => 'Streep';

  @override
  String get markerCrowOne => 'Precies één';

  @override
  String get markerCrowMany => 'Veel';

  @override
  String get markerCrowOneOrMany => 'Eén of veel';

  @override
  String get markerCrowZeroOrOne => 'Nul of één';

  @override
  String get markerCrowZeroOrMany => 'Nul of veel';

  @override
  String get markerSlash => 'Standaardstroom';

  @override
  String get inspectorTitle => 'Eigenschappen';

  @override
  String get tabStyle => 'Stijl';

  @override
  String get tabText => 'Tekst';

  @override
  String get tabArrange => 'Schikken';

  @override
  String get pageSettingsTitle => 'Pagina';

  @override
  String get pageBackgroundLabel => 'Achtergrond';

  @override
  String get pageBackgroundPaper => 'Papier';

  @override
  String get gridStyleLabel => 'Raster';

  @override
  String get gridDots => 'Punten';

  @override
  String get gridLines => 'Lijnen';

  @override
  String get gridNone => 'Geen';

  @override
  String get gridSizeLabel => 'Rastergrootte';

  @override
  String get showGridLabel => 'Raster tonen';

  @override
  String get snapLabel => 'Uitlijnen op raster';

  @override
  String get fontLabel => 'Lettertype';

  @override
  String get textStyleLabel => 'Stijl';

  @override
  String get vAlignLabel => 'Verticale positie';

  @override
  String get vAlignTop => 'Boven';

  @override
  String get vAlignMiddle => 'Midden';

  @override
  String get vAlignBottom => 'Onder';

  @override
  String get paddingLabel => 'Binnenmarge';

  @override
  String get textFitLabel => 'Passend';

  @override
  String get fitNone => 'Vast';

  @override
  String get fitGrow => 'Meegroeien';

  @override
  String get fitShrink => 'Tekst verkleinen';

  @override
  String get fitFill => 'Korte tekst vult de notitie';

  @override
  String get positionLabel => 'Positie';

  @override
  String get sizeLabel => 'Grootte';

  @override
  String get fieldX => 'X';

  @override
  String get fieldY => 'Y';

  @override
  String get fieldWidth => 'B';

  @override
  String get fieldHeight => 'H';

  @override
  String get rotationLabel => 'Draaiing';

  @override
  String get alignLabel => 'Uitlijnen';

  @override
  String get distributeLabel => 'Verdelen';

  @override
  String get orderLabel => 'Volgorde';

  @override
  String get transformLabel => 'Spiegelen en draaien';

  @override
  String get groupingLabel => 'Groep en vergrendeling';

  @override
  String get editSectionLabel => 'Bewerken';

  @override
  String get lockedSelectionHint =>
      'De selectie is vergrendeld. Ontgrendel deze om de stijl te wijzigen.';

  @override
  String get zoomMenuLabel => 'Zoom';

  @override
  String get backToContent => 'Terug naar inhoud';

  @override
  String get profileLabel => 'Werkprofiel';

  @override
  String get profileBoard => 'Whiteboard';

  @override
  String get profileDiagram => 'Diagram';

  @override
  String get profileSketch => 'Schets';

  @override
  String get profileNotebook => 'Notitieboek';

  @override
  String get librariesToggle => 'Vormenbibliotheken';

  @override
  String get inspectorToggle => 'Eigenschappen';

  @override
  String get menuLabel => 'Menu';

  @override
  String get closeLabel => 'Sluiten';

  @override
  String get keyDelete => 'Delete';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keySpace => 'Spatie';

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
  String get cmd_edit_undo => 'Ongedaan maken';

  @override
  String get cmd_edit_redo => 'Opnieuw';

  @override
  String get cmd_edit_cut => 'Knippen';

  @override
  String get cmd_edit_copy => 'Kopiëren';

  @override
  String get cmd_edit_paste => 'Plakken';

  @override
  String get cmd_edit_duplicate => 'Dupliceren';

  @override
  String get cmd_edit_delete => 'Verwijderen';

  @override
  String get cmd_edit_selectAll => 'Alles selecteren';

  @override
  String get cmd_edit_deselect => 'Deselecteren';

  @override
  String get cmd_edit_selectParent => 'Groep selecteren';

  @override
  String get cmd_edit_editText => 'Tekst bewerken';

  @override
  String get cmd_insert_shape => 'Vormen';

  @override
  String get cmd_insert_sticky => 'Plaknotitie';

  @override
  String get cmd_insert_text => 'Tekstvak';

  @override
  String get cmd_insert_line => 'Lijn';

  @override
  String get cmd_insert_arrow => 'Pijl';

  @override
  String get cmd_insert_connector => 'Verbinding';

  @override
  String get cmd_insert_image => 'Afbeelding';

  @override
  String get cmd_arrange_bringForward => 'Naar voren';

  @override
  String get cmd_arrange_bringToFront => 'Naar voorgrond';

  @override
  String get cmd_arrange_sendBackward => 'Naar achteren';

  @override
  String get cmd_arrange_sendToBack => 'Naar achtergrond';

  @override
  String get cmd_arrange_group => 'Groeperen';

  @override
  String get cmd_arrange_ungroup => 'Groep opheffen';

  @override
  String get cmd_arrange_lock => 'Vergrendelen';

  @override
  String get cmd_arrange_unlockAll => 'Alles ontgrendelen';

  @override
  String get cmd_arrange_alignLeft => 'Links uitlijnen';

  @override
  String get cmd_arrange_alignCenter => 'Horizontaal centreren';

  @override
  String get cmd_arrange_alignRight => 'Rechts uitlijnen';

  @override
  String get cmd_arrange_alignTop => 'Boven uitlijnen';

  @override
  String get cmd_arrange_alignMiddle => 'Verticaal centreren';

  @override
  String get cmd_arrange_alignBottom => 'Onder uitlijnen';

  @override
  String get cmd_arrange_distributeH => 'Horizontaal verdelen';

  @override
  String get cmd_arrange_distributeV => 'Verticaal verdelen';

  @override
  String get cmd_arrange_flipH => 'Horizontaal spiegelen';

  @override
  String get cmd_arrange_flipV => 'Verticaal spiegelen';

  @override
  String get cmd_arrange_rotateCW => 'Rechtsom draaien';

  @override
  String get cmd_arrange_rotateCCW => 'Linksom draaien';

  @override
  String get cmd_format_bold => 'Vet';

  @override
  String get cmd_format_italic => 'Cursief';

  @override
  String get cmd_format_underline => 'Onderstrepen';

  @override
  String get cmd_format_strike => 'Doorhalen';

  @override
  String get cmd_format_bigger => 'Grotere tekst';

  @override
  String get cmd_format_smaller => 'Kleinere tekst';

  @override
  String get cmd_format_alignLeft => 'Tekst links';

  @override
  String get cmd_format_alignCenter => 'Tekst centreren';

  @override
  String get cmd_format_alignRight => 'Tekst rechts';

  @override
  String get cmd_format_copyStyle => 'Stijl kopiëren';

  @override
  String get cmd_format_pasteStyle => 'Stijl plakken';

  @override
  String get cmd_connector_straight => 'Recht';

  @override
  String get cmd_connector_elbow => 'Haaks';

  @override
  String get cmd_connector_curve => 'Gebogen';

  @override
  String get cmd_connector_cycleRoute => 'Route wijzigen';

  @override
  String get cmd_connector_reverse => 'Richting omkeren';

  @override
  String get cmd_connector_clearWaypoints => 'Tussenpunten wissen';

  @override
  String get cmd_view_zoomIn => 'Inzoomen';

  @override
  String get cmd_view_zoomOut => 'Uitzoomen';

  @override
  String get cmd_view_actualSize => 'Ware grootte';

  @override
  String get cmd_view_zoomToFit => 'Alles tonen';

  @override
  String get cmd_view_zoomToSelection => 'Selectie tonen';

  @override
  String get cmd_view_lockZoom => 'Zoom vergrendelen';

  @override
  String get cmd_view_toggleGrid => 'Raster tonen';

  @override
  String get cmd_view_toggleSnap => 'Uitlijnen op raster';

  @override
  String get cmd_view_toggleGuides => 'Hulplijnen';

  @override
  String get cmd_view_toggleConnectorMode => 'Snel verbinden';

  @override
  String get cmd_tool_select => 'Selecteren';

  @override
  String get cmd_tool_hand => 'Hand';

  @override
  String get cmd_tool_connector => 'Verbinding';

  @override
  String get cmd_tool_text => 'Tekst';

  @override
  String get cmd_tool_pen => 'Pen';

  @override
  String get cmd_tool_eraser => 'Gum';

  @override
  String get cmd_tool_shape => 'Vorm';

  @override
  String get cmd_page_add => 'Pagina toevoegen';

  @override
  String get cmd_page_addFromPdf => 'Pagina’s uit een pdf…';

  @override
  String get cmd_page_addFromPictures => 'Pagina’s uit afbeeldingen…';

  @override
  String get cmd_page_delete => 'Pagina verwijderen';

  @override
  String get cmd_page_clear => 'Pagina wissen';

  @override
  String get clearPageConfirmTitle => 'Alles op deze pagina wissen?';

  @override
  String get clearPageConfirmMessage =>
      'Met “Ongedaan maken” haal je alles weer terug.';

  @override
  String get pageClearedNotice => 'Pagina gewist';

  @override
  String elementsDeletedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementen verwijderd',
      one: '1 element verwijderd',
    );
    return '$_temp0';
  }

  @override
  String get cmd_page_goToLinked => 'Naar de gekoppelde pagina';

  @override
  String get cmd_page_next => 'Volgende pagina';

  @override
  String get cmd_page_previous => 'Vorige pagina';

  @override
  String get cmd_layer_add => 'Laag toevoegen';

  @override
  String get cmd_page_setBackground => 'Pagina-achtergrond';

  @override
  String get cmd_page_setGrid => 'Rasterstijl';

  @override
  String get cmd_page_setGridSize => 'Rastergrootte';

  @override
  String get cmd_page_duplicate => 'Pagina dupliceren';

  @override
  String get cmd_page_move => 'Pagina verplaatsen';

  @override
  String get cmd_page_rename => 'Paginanaam wijzigen';

  @override
  String get cmd_page_setTitle => 'Paginatitel';

  @override
  String get pageDeletedNotice => 'Pagina verwijderd';

  @override
  String get findHint => 'Zoek in dit document';

  @override
  String get findPrevious => 'Vorig resultaat';

  @override
  String get findNext => 'Volgend resultaat';

  @override
  String get findClose => 'Zoeken sluiten';

  @override
  String get findNone => 'Geen resultaten';

  @override
  String get findSkipsHandwriting => 'Handschrift wordt niet doorzocht.';

  @override
  String get findMayMissHandwriting =>
      'Sommig handschrift is misschien niet herkend.';

  @override
  String findInPageTitle(int number) {
    return 'In de titel van pagina $number';
  }

  @override
  String get findReading => 'Pagina\'s doorzoeken…';

  @override
  String findMatchOf(int current, int count) {
    return 'Resultaat $current van $count';
  }

  @override
  String get cmd_page_setPaper => 'Papier wijzigen';

  @override
  String get cmd_page_goTo => 'Ga naar pagina';

  @override
  String get cmd_view_fitWidth => 'Paginabreedte';

  @override
  String get cmd_view_fitPage => 'Hele vel tonen';

  @override
  String get library_basic => 'Basisvormen';

  @override
  String get library_note => 'Plaknotities';

  @override
  String get library_flow => 'Stroomdiagram';

  @override
  String get library_uml => 'UML';

  @override
  String get library_er => 'Entiteit-relatie';

  @override
  String get library_net => 'Netwerk en infrastructuur';

  @override
  String get library_c4 => 'C4-model';

  @override
  String get shape_basic_rect => 'Rechthoek';

  @override
  String get shape_basic_roundRect => 'Afgeronde rechthoek';

  @override
  String get shape_basic_ellipse => 'Ellips';

  @override
  String get shape_basic_triangle => 'Driehoek';

  @override
  String get shape_basic_rightTriangle => 'Rechthoekige driehoek';

  @override
  String get shape_basic_diamond => 'Ruit';

  @override
  String get shape_basic_parallelogram => 'Parallellogram';

  @override
  String get shape_basic_trapezoid => 'Trapezium';

  @override
  String get shape_basic_pentagon => 'Vijfhoek';

  @override
  String get shape_basic_hexagon => 'Zeshoek';

  @override
  String get shape_basic_octagon => 'Achthoek';

  @override
  String get shape_basic_star => 'Ster';

  @override
  String get shape_basic_arrow => 'Blokpijl';

  @override
  String get shape_basic_doubleArrow => 'Dubbele pijl';

  @override
  String get shape_basic_chevron => 'Punthaak';

  @override
  String get shape_basic_cross => 'Kruis';

  @override
  String get shape_basic_callout => 'Tekstballon';

  @override
  String get shape_basic_cloud => 'Wolk';

  @override
  String get shape_basic_cylinder => 'Cilinder';

  @override
  String get shape_basic_cube => 'Kubus';

  @override
  String get shape_basic_bracketLeft => 'Vierkante haak links';

  @override
  String get shape_basic_bracketRight => 'Vierkante haak rechts';

  @override
  String get shape_basic_braceLeft => 'Accolade links';

  @override
  String get shape_basic_braceRight => 'Accolade rechts';

  @override
  String get shape_basic_text => 'Tekst';

  @override
  String get shape_note_sticky => 'Plaknotitie';

  @override
  String get shape_flow_process => 'Proces';

  @override
  String get shape_flow_decision => 'Beslissing';

  @override
  String get shape_flow_terminator => 'Begin/einde';

  @override
  String get shape_flow_data => 'Gegevens';

  @override
  String get shape_flow_document => 'Document';

  @override
  String get shape_flow_multiDocument => 'Meerdere documenten';

  @override
  String get shape_flow_predefinedProcess => 'Voorgedefinieerd proces';

  @override
  String get shape_flow_manualInput => 'Handmatige invoer';

  @override
  String get shape_flow_preparation => 'Voorbereiding';

  @override
  String get shape_flow_database => 'Database';

  @override
  String get shape_flow_storedData => 'Opgeslagen gegevens';

  @override
  String get shape_flow_internalStorage => 'Interne opslag';

  @override
  String get shape_flow_display => 'Weergave';

  @override
  String get shape_flow_delay => 'Vertraging';

  @override
  String get shape_flow_manualOperation => 'Handmatige bewerking';

  @override
  String get shape_flow_connector => 'Verbindingspunt';

  @override
  String get shape_flow_offPage => 'Verwijzing naar andere pagina';

  @override
  String get shape_flow_merge => 'Samenvoegen';

  @override
  String get shape_flow_or => 'Of';

  @override
  String get shape_flow_summing => 'Sommatiepunt';

  @override
  String get shape_flow_card => 'Ponskaart';

  @override
  String get shape_flow_annotation => 'Annotatie';

  @override
  String get shape_uml_class => 'Klasse';

  @override
  String get shape_uml_interface => 'Interface';

  @override
  String get shape_uml_package => 'Package';

  @override
  String get shape_uml_note => 'Notitie';

  @override
  String get shape_uml_actor => 'Actor';

  @override
  String get shape_uml_useCase => 'Use case';

  @override
  String get shape_uml_component => 'Component';

  @override
  String get shape_uml_node => 'Node';

  @override
  String get shape_uml_artifact => 'Artefact';

  @override
  String get shape_uml_object => 'Object';

  @override
  String get shape_uml_lifeline => 'Levenslijn';

  @override
  String get shape_uml_activation => 'Activatie';

  @override
  String get shape_uml_state => 'Toestand';

  @override
  String get shape_uml_initial => 'Begintoestand';

  @override
  String get shape_uml_final => 'Eindtoestand';

  @override
  String get shape_uml_choice => 'Keuze';

  @override
  String get shape_uml_fork => 'Splitsing / samenvoeging';

  @override
  String get shape_uml_frame => 'Kader';

  @override
  String get shape_uml_boundary => 'Boundary-klasse';

  @override
  String get shape_uml_control => 'Control-klasse';

  @override
  String get shape_uml_entity => 'Entity-klasse';

  @override
  String get shape_uml_providedInterface => 'Aangeboden interface';

  @override
  String get shape_uml_requiredInterface => 'Vereiste interface';

  @override
  String get shape_er_entity => 'Entiteit';

  @override
  String get shape_er_weakEntity => 'Zwakke entiteit';

  @override
  String get shape_er_attribute => 'Attribuut';

  @override
  String get shape_er_keyAttribute => 'Sleutelattribuut';

  @override
  String get shape_er_relationship => 'Relatie';

  @override
  String get shape_er_weakRelationship => 'Zwakke relatie';

  @override
  String get shape_er_associativeEntity => 'Associatieve entiteit';

  @override
  String get shape_er_multivaluedAttribute => 'Meerwaardig attribuut';

  @override
  String get shape_er_derivedAttribute => 'Afgeleid attribuut';

  @override
  String get shape_er_specialization => 'Specialisatie';

  @override
  String get shape_er_constraint => 'Disjunct of overlappend';

  @override
  String get shape_net_server => 'Server';

  @override
  String get shape_net_database => 'Database';

  @override
  String get shape_net_client => 'Desktop';

  @override
  String get shape_net_laptop => 'Laptop';

  @override
  String get shape_net_mobile => 'Smartphone';

  @override
  String get shape_net_tablet => 'Tablet';

  @override
  String get shape_net_browser => 'Browser';

  @override
  String get shape_net_user => 'Gebruiker';

  @override
  String get shape_net_users => 'Gebruikers';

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
  String get shape_net_gateway => 'API-gateway';

  @override
  String get shape_net_queue => 'Wachtrij';

  @override
  String get shape_net_storage => 'Opslagbucket';

  @override
  String get shape_net_cache => 'Cache';

  @override
  String get shape_net_function => 'Functie';

  @override
  String get shape_net_container => 'Container';

  @override
  String get shape_net_service => 'Service';

  @override
  String get shape_net_cdn => 'CDN';

  @override
  String get shape_net_dns => 'DNS';

  @override
  String get shape_net_vm => 'Virtuele machine';

  @override
  String get shape_net_zone => 'Zone';

  @override
  String get shape_c4_person => 'Persoon';

  @override
  String get shape_c4_system => 'Softwaresysteem';

  @override
  String get shape_c4_externalSystem => 'Extern systeem';

  @override
  String get shape_c4_container => 'Container';

  @override
  String get shape_c4_component => 'Component';

  @override
  String get shape_c4_database => 'Database';

  @override
  String get shape_c4_boundary => 'Systeemgrens';

  @override
  String get sheetHandleLabel =>
      'Sleep om de grootte te wijzigen, of omlaag om te sluiten';

  @override
  String get insertLabel => 'Invoegen';

  @override
  String get insertShapeLabel => 'Vorm…';

  @override
  String get insertPhotosLabel => 'Foto’s';

  @override
  String get insertPictureFileLabel => 'Afbeelding uit bestanden…';

  @override
  String get insertCameraLabel => 'Foto maken';

  @override
  String get backLabel => 'Terug';

  @override
  String get formatTitle => 'Opmaak';

  @override
  String get styleClipboardLabel => 'Stijl kopiëren en plakken';

  @override
  String get doneLabel => 'Gereed';

  @override
  String get pagesAndLayersLabel => 'Pagina’s en lagen';

  @override
  String get drawWithFingerLabel => 'Tekenen met vinger';

  @override
  String get restHandLabel => 'Hand laten rusten';

  @override
  String get restHandDetail =>
      'Kies eerst Selecteren om de pagina te verplaatsen.';

  @override
  String get cmd_edit_pasteHere => 'Hier plakken';

  @override
  String get cmd_view_zoomTo50 => 'Zoomen naar 50%';

  @override
  String get cmd_view_zoomTo200 => 'Zoomen naar 200%';

  @override
  String get cmd_edit_selectSameKind => 'Alles van dit type selecteren';

  @override
  String get cmd_edit_addLink => 'Link toevoegen…';

  @override
  String get cmd_edit_openLink => 'Link openen…';

  @override
  String get cmd_tool_lasso => 'Lasso';

  @override
  String get moreShapes => 'Meer vormen…';

  @override
  String get moreShapesTooltip =>
      'Symbolenbibliotheken toevoegen en alles bekijken';

  @override
  String addIconsOf(String name) {
    return '$name-symbolen toevoegen';
  }

  @override
  String get library_custom => 'Mijn vormen';

  @override
  String get myShapesEmpty =>
      'Hier verschijnen je eigen vormen, getekend door de AI of geüpload.';

  @override
  String get myShapesCreateWithAi => 'Vorm maken met AI';

  @override
  String get myShapesUpload => 'Vorm uploaden…';

  @override
  String get myShapesManage => 'Naam wijzigen of verwijderen…';

  @override
  String get libraryGroupGeneral => 'Algemeen';

  @override
  String get libraryGroupSoftware => 'Software';

  @override
  String get libraryGroupNetwork => 'Netwerk';

  @override
  String get libraryGroupCloud => 'Cloud';

  @override
  String get paper_blank => 'Blanco';

  @override
  String get paper_dots => 'Gestippeld';

  @override
  String get paper_grid_small => 'Kleine ruitjes';

  @override
  String get paper_grid_large => 'Grote ruitjes';

  @override
  String get paper_ruled_narrow => 'Smal gelinieerd';

  @override
  String get paper_ruled_wide => 'Breed gelinieerd';

  @override
  String get paper_cornell => 'Cornell-notities';

  @override
  String get paper_legal => 'Legal pad';

  @override
  String get paper_column_one => 'Lijnen met kantlijn';

  @override
  String get paper_column_two => 'Twee kolommen';

  @override
  String get paper_todo => 'Takenlijst';

  @override
  String get paper_day => 'Dag';

  @override
  String get paper_week => 'Week';

  @override
  String get paper_month => 'Maand';

  @override
  String get paper_engineering => 'Millimeterpapier';

  @override
  String get paper_isometric => 'Isometrisch';

  @override
  String get paper_hex => 'Zeshoeken';

  @override
  String get paper_music_staff => 'Notenbalken';

  @override
  String get paper_music_tab => 'Tabulatuur';

  @override
  String get paper_music_staffTab => 'Notenbalk en tabs';

  @override
  String get paperGroup_basic => 'Basis';

  @override
  String get paperGroup_writing => 'Schrijven';

  @override
  String get paperGroup_planner => 'Planners';

  @override
  String get paperGroup_technical => 'Technisch';

  @override
  String get paperGroup_music => 'Muziek';

  @override
  String get paperColor_white => 'Wit';

  @override
  String get paperColor_cream => 'Crème';

  @override
  String get paperColor_yellow => 'Geel';

  @override
  String get paperColor_dark => 'Donker';

  @override
  String get paperSize_a4 => 'A4';

  @override
  String get paperSize_letter => 'Letter';

  @override
  String get paperSize_a5 => 'A5';

  @override
  String get paperSize_pocket => 'Telefoon';

  @override
  String get cover_plain => 'Effen';

  @override
  String get cover_linen => 'Linnen';

  @override
  String get cover_ribbon => 'Lint';

  @override
  String get cover_marble => 'Marmer';

  @override
  String get cover_bands => 'Strepen';

  @override
  String get cover_circles => 'Cirkels';

  @override
  String get cover_sunrise => 'Zonsopgang';

  @override
  String get cover_mountains => 'Bergen';

  @override
  String get cover_tiles => 'Tegels';

  @override
  String get cover_terrazzo => 'Terrazzo';

  @override
  String get cover_waves => 'Golven';

  @override
  String get cover_constellation => 'Sterrenbeeld';

  @override
  String get cover_halftone => 'Stippen';

  @override
  String get cover_chevron => 'Zigzag';

  @override
  String get coverGroup_plain => 'Effen';

  @override
  String get coverGroup_geometric => 'Geometrisch';

  @override
  String get coverGroup_pattern => 'Patronen';

  @override
  String get notebookNewTitle => 'Nieuw notitieboek';

  @override
  String get notebookNameLabel => 'Naam';

  @override
  String get notebookCoverTab => 'Omslag';

  @override
  String get notebookPaperTab => 'Papier';

  @override
  String get notebookCreate => 'Maken';

  @override
  String get notebookNoCover => 'Geen omslag';

  @override
  String get notebookColorLabel => 'Kleur';

  @override
  String get notebookSizeLabel => 'Formaat';

  @override
  String get notebookOrientationLabel => 'Stand';

  @override
  String get notebookPortrait => 'Staand';

  @override
  String get notebookLandscape => 'Liggend';

  @override
  String get notebookPaperColorLabel => 'Papierkleur';

  @override
  String get notebookPreviewLabel =>
      'Voorbeeld van de omslag en de eerste pagina';

  @override
  String get notebookLikeThisPage => 'Zoals deze pagina';

  @override
  String get addPageFromPdf => 'Uit een pdf';

  @override
  String get addPageFromPhotos => 'Uit foto’s';

  @override
  String get notebookPagesTitle => 'Pagina’s';

  @override
  String get notebookContentsTab => 'Inhoud';

  @override
  String notebookPageCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String notebookPageOf(int index, int count) {
    return 'Pagina $index van $count';
  }

  @override
  String notebookPageNumber(int number) {
    return 'Pagina $number';
  }

  @override
  String get notebookCurrentPage => 'Huidige pagina';

  @override
  String get notebookPageMenuLabel => 'Pagina-opties';

  @override
  String get notebookPageTitleHint =>
      'Staat in de paginalijst en wordt gevonden door de zoekfunctie. Laat leeg om hem te verwijderen.';

  @override
  String get notebookMoveEarlier => 'Eerder plaatsen';

  @override
  String get notebookMoveLater => 'Later plaatsen';

  @override
  String get notebookReorderHint => 'Sleep om te ordenen';

  @override
  String get cancelLabel => 'Annuleren';

  @override
  String get okLabel => 'OK';

  @override
  String get searchHint => 'Zoeken';

  @override
  String get clearTextLabel => 'Tekst wissen';

  @override
  String get dismissNoticeLabel => 'Sluiten';

  @override
  String get libraryFilterAll => 'Alle';

  @override
  String get libraryGroupBusiness => 'Zakelijk';

  @override
  String get libraryGroupEngineering => 'Techniek';

  @override
  String get libraryGroupDesign => 'Ontwerp';

  @override
  String get library_bpmn => 'BPMN';

  @override
  String get library_ui => 'Wireframes';

  @override
  String get library_elec => 'Elektrotechniek';

  @override
  String get library_logic => 'Logische poorten';

  @override
  String get library_pid => 'Proces (P&ID)';

  @override
  String get library_plan => 'Plattegrond';

  @override
  String get shape_bpmn_startEvent => 'Startgebeurtenis';

  @override
  String get shape_bpmn_startMessage => 'Startgebeurtenis bericht';

  @override
  String get shape_bpmn_startTimer => 'Startgebeurtenis timer';

  @override
  String get shape_bpmn_startError => 'Startgebeurtenis fout';

  @override
  String get shape_bpmn_intermediateEvent => 'Tussengebeurtenis';

  @override
  String get shape_bpmn_intermediateMessageCatch =>
      'Bericht ontvangen (gebeurtenis)';

  @override
  String get shape_bpmn_intermediateMessageThrow =>
      'Bericht verzenden (gebeurtenis)';

  @override
  String get shape_bpmn_intermediateTimer => 'Timergebeurtenis';

  @override
  String get shape_bpmn_intermediateError => 'Foutgebeurtenis op rand';

  @override
  String get shape_bpmn_endEvent => 'Eindgebeurtenis';

  @override
  String get shape_bpmn_endMessage => 'Eindgebeurtenis bericht';

  @override
  String get shape_bpmn_endError => 'Eindgebeurtenis fout';

  @override
  String get shape_bpmn_task => 'Taak';

  @override
  String get shape_bpmn_userTask => 'Gebruikerstaak';

  @override
  String get shape_bpmn_serviceTask => 'Servicetaak';

  @override
  String get shape_bpmn_subProcess => 'Subproces';

  @override
  String get shape_bpmn_exclusiveGateway => 'Exclusieve gateway';

  @override
  String get shape_bpmn_parallelGateway => 'Parallelle gateway';

  @override
  String get shape_bpmn_inclusiveGateway => 'Inclusieve gateway';

  @override
  String get shape_bpmn_eventGateway => 'Gebeurtenisgestuurde gateway';

  @override
  String get shape_bpmn_dataObject => 'Gegevensobject';

  @override
  String get shape_bpmn_dataStore => 'Gegevensopslag';

  @override
  String get shape_bpmn_pool => 'Pool';

  @override
  String get shape_bpmn_lane => 'Lane';

  @override
  String get shape_bpmn_annotation => 'Tekstannotatie';

  @override
  String get shape_ui_phone => 'Telefoon';

  @override
  String get shape_ui_browser => 'Browservenster';

  @override
  String get shape_ui_card => 'Kaart';

  @override
  String get shape_ui_modal => 'Modaal venster';

  @override
  String get shape_ui_button => 'Knop';

  @override
  String get shape_ui_textField => 'Tekstveld';

  @override
  String get shape_ui_dropdown => 'Keuzelijst';

  @override
  String get shape_ui_checkbox => 'Selectievakje';

  @override
  String get shape_ui_radio => 'Keuzerondje';

  @override
  String get shape_ui_toggle => 'Schakelaar';

  @override
  String get shape_ui_slider => 'Schuifregelaar';

  @override
  String get shape_ui_image => 'Afbeelding';

  @override
  String get shape_ui_icon => 'Pictogram';

  @override
  String get shape_ui_navBar => 'Navigatiebalk';

  @override
  String get shape_ui_tabBar => 'Tabbalk';

  @override
  String get shape_ui_listItem => 'Lijstitem';

  @override
  String get shape_elec_resistor => 'Weerstand';

  @override
  String get shape_elec_resistorAnsi => 'Weerstand (ANSI)';

  @override
  String get shape_elec_variableResistor => 'Regelbare weerstand';

  @override
  String get shape_elec_capacitor => 'Condensator';

  @override
  String get shape_elec_capacitorPolarized => 'Gepolariseerde condensator';

  @override
  String get shape_elec_inductor => 'Spoel';

  @override
  String get shape_elec_diode => 'Diode';

  @override
  String get shape_elec_led => 'Led';

  @override
  String get shape_elec_zener => 'Zenerdiode';

  @override
  String get shape_elec_npn => 'NPN-transistor';

  @override
  String get shape_elec_pnp => 'PNP-transistor';

  @override
  String get shape_elec_nmos => 'N-kanaal-MOSFET';

  @override
  String get shape_elec_pmos => 'P-kanaal-MOSFET';

  @override
  String get shape_elec_opAmp => 'Operationele versterker';

  @override
  String get shape_elec_ground => 'Aarde';

  @override
  String get shape_elec_chassisGround => 'Massa (chassis)';

  @override
  String get shape_elec_battery => 'Batterij';

  @override
  String get shape_elec_dcSource => 'Gelijkspanningsbron';

  @override
  String get shape_elec_acSource => 'Wisselspanningsbron';

  @override
  String get shape_elec_currentSource => 'Stroombron';

  @override
  String get shape_elec_dependentVoltage => 'Afhankelijke spanningsbron';

  @override
  String get shape_elec_dependentCurrent => 'Afhankelijke stroombron';

  @override
  String get shape_elec_voltmeter => 'Voltmeter';

  @override
  String get shape_elec_ammeter => 'Ampèremeter';

  @override
  String get shape_elec_switch => 'Schakelaar (enkelpolig)';

  @override
  String get shape_elec_pushButton => 'Drukknop';

  @override
  String get shape_elec_fuse => 'Zekering';

  @override
  String get shape_elec_lamp => 'Lamp';

  @override
  String get shape_elec_motor => 'Motor';

  @override
  String get shape_elec_transformer => 'Transformator';

  @override
  String get shape_elec_speaker => 'Luidspreker';

  @override
  String get shape_elec_microphone => 'Microfoon';

  @override
  String get shape_elec_antenna => 'Antenne';

  @override
  String get shape_elec_junction => 'Knooppunt';

  @override
  String get shape_elec_terminal => 'Aansluitklem';

  @override
  String get shape_logic_and => 'EN-poort';

  @override
  String get shape_logic_or => 'OF-poort';

  @override
  String get shape_logic_not => 'NIET-poort';

  @override
  String get shape_logic_nand => 'NAND-poort';

  @override
  String get shape_logic_nor => 'NOR-poort';

  @override
  String get shape_logic_xor => 'XOR-poort';

  @override
  String get shape_logic_xnor => 'XNOR-poort';

  @override
  String get shape_logic_buffer => 'Buffer';

  @override
  String get shape_logic_dFlipFlop => 'D-flipflop';

  @override
  String get shape_logic_jkFlipFlop => 'JK-flipflop';

  @override
  String get shape_logic_mux2 => 'Multiplexer 2:1';

  @override
  String get shape_logic_decoder => 'Decoder';

  @override
  String get shape_logic_clock => 'Klokbron';

  @override
  String get shape_logic_inputPin => 'Ingang';

  @override
  String get shape_logic_outputPin => 'Uitgang';

  @override
  String get shape_pid_tank => 'Tank';

  @override
  String get shape_pid_verticalDrum => 'Verticaal vat';

  @override
  String get shape_pid_horizontalDrum => 'Horizontaal vat';

  @override
  String get shape_pid_column => 'Kolom';

  @override
  String get shape_pid_centrifugalPump => 'Centrifugaalpomp';

  @override
  String get shape_pid_compressor => 'Compressor';

  @override
  String get shape_pid_heatExchanger => 'Buizenwarmtewisselaar';

  @override
  String get shape_pid_filter => 'Filter';

  @override
  String get shape_pid_agitator => 'Menger / roerwerk';

  @override
  String get shape_pid_gateValve => 'Schuifafsluiter';

  @override
  String get shape_pid_globeValve => 'Klepafsluiter';

  @override
  String get shape_pid_checkValve => 'Terugslagklep';

  @override
  String get shape_pid_ballValve => 'Kogelkraan';

  @override
  String get shape_pid_controlValve => 'Regelklep';

  @override
  String get shape_pid_reliefValve => 'Veiligheidsklep';

  @override
  String get shape_pid_instrumentField => 'Instrument (veld)';

  @override
  String get shape_pid_instrumentPanel => 'Instrument (paneel)';

  @override
  String get shape_pid_instrumentDcs => 'DCS-functie';

  @override
  String get shape_plan_wall => 'Muur';

  @override
  String get shape_plan_column => 'Kolom';

  @override
  String get shape_plan_door => 'Deur';

  @override
  String get shape_plan_doubleDoor => 'Dubbele deur';

  @override
  String get shape_plan_slidingDoor => 'Schuifdeur';

  @override
  String get shape_plan_window => 'Raam';

  @override
  String get shape_plan_stairs => 'Trap';

  @override
  String get shape_plan_table => 'Tafel';

  @override
  String get shape_plan_chair => 'Stoel';

  @override
  String get shape_plan_bed => 'Bed';

  @override
  String get shape_plan_sofa => 'Bank';

  @override
  String get shape_plan_toilet => 'Toilet';

  @override
  String get shape_plan_sink => 'Wastafel';

  @override
  String get shape_plan_bathtub => 'Bad';

  @override
  String get shape_plan_counter => 'Aanrecht';

  @override
  String get shape_plan_dimension => 'Maatlijn';

  @override
  String notebookPageAdded(int number) {
    return 'Pagina $number toegevoegd';
  }

  @override
  String get allInkColorsLabel => 'Alle kleuren';

  @override
  String get presentLeaveLabel => 'Stoppen';

  @override
  String get presentLeaveTooltip => 'Presentatie stoppen';

  @override
  String get presentShowAll => 'Alles tonen';

  @override
  String get presentPointerLabel => 'Aanwijzer';

  @override
  String get savedPensLabel => 'Bewaarde pennen';

  @override
  String get savePenLabel => 'Deze pen bewaren';

  @override
  String get savedPensFullLabel => 'Verwijder er een om een andere te bewaren.';

  @override
  String savedPenName(String brush, String size) {
    return '$brush $size';
  }

  @override
  String removeSavedPenLabel(String pen) {
    return '$pen verwijderen';
  }

  @override
  String get customColorLabel => 'Eigen kleur';

  @override
  String get colorHueLabel => 'Tint';

  @override
  String get colorShadeLabel => 'Verzadiging en helderheid';

  @override
  String get colorCodeLabel => 'Kleurcode';

  @override
  String get useColorLabel => 'Gebruiken';

  @override
  String get eraserSmallLabel => 'Kleine gum';

  @override
  String get eraserMediumLabel => 'Middelgrote gum';

  @override
  String get eraserLargeLabel => 'Grote gum';

  @override
  String get eraserModeLabel => 'Wat er wordt gewist';

  @override
  String get eraserPartLabel => 'Alleen wat hij raakt';

  @override
  String get eraserWholeLabel => 'Hele streken';

  @override
  String get eraserHighlighterLabel => 'Alleen markeerstift';

  @override
  String get cmd_tool_wire => 'Draad';

  @override
  String get writingBoxLabel => 'Schrijfvak';

  @override
  String get writingBoxDetail => 'Groot schrijven, klein op de pagina';

  @override
  String get writingBoxCloseLabel => 'Schrijfvak sluiten';

  @override
  String get writingBackLabel => 'Naar links';

  @override
  String get writingForwardLabel => 'Naar rechts';

  @override
  String get writingPreviousLineLabel => 'Vorige regel';

  @override
  String get writingNextLineLabel => 'Volgende regel';

  @override
  String get writingMoveLabel => 'Schrijfvak verplaatsen';
}
