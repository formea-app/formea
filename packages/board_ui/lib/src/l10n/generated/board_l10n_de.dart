// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'board_l10n.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class BoardL10nDe extends BoardL10n {
  BoardL10nDe([String locale = 'de']) : super(locale);

  @override
  String get toolsLabel => 'Werkzeuge';

  @override
  String get allShapes => 'Alle Formen …';

  @override
  String get searchShapesHint => 'Formen suchen';

  @override
  String get clearSearch => 'Suche löschen';

  @override
  String noShapesFound(String query) {
    return 'Keine Formen für „$query“';
  }

  @override
  String librarySectionShow(String library) {
    return '$library einblenden';
  }

  @override
  String librarySectionHide(String library) {
    return '$library ausblenden';
  }

  @override
  String get brushPen => 'Stift';

  @override
  String get brushMarker => 'Marker';

  @override
  String get brushHighlighter => 'Textmarker';

  @override
  String get brushPencil => 'Bleistift';

  @override
  String penSizeLabel(String size) {
    return 'Größe $size';
  }

  @override
  String colorLabel(String hex) {
    return 'Farbe $hex';
  }

  @override
  String get noColorLabel => 'Keine';

  @override
  String get mixedValue => 'Gemischt';

  @override
  String get fillLabel => 'Füllung';

  @override
  String get fillTintsLabel => 'Helle Töne';

  @override
  String get strokeLabel => 'Linie';

  @override
  String get strokeStyleLabel => 'Linienart';

  @override
  String get strokeNoneLabel => 'Keine Linie';

  @override
  String get dashSolid => 'Durchgezogen';

  @override
  String get dashDashed => 'Gestrichelt';

  @override
  String get dashDotted => 'Gepunktet';

  @override
  String get dashDashDot => 'Strichpunkt';

  @override
  String get strokeWidthLabel => 'Breite';

  @override
  String get strokeColorLabel => 'Linienfarbe';

  @override
  String get textLabel => 'Text';

  @override
  String get textColorLabel => 'Textfarbe';

  @override
  String get fontSizeLabel => 'Schriftgröße';

  @override
  String get textAlignLabel => 'Ausrichtung';

  @override
  String get moreLabel => 'Mehr';

  @override
  String get routeLabel => 'Verlauf';

  @override
  String get startMarkerLabel => 'Anfang';

  @override
  String get endMarkerLabel => 'Ende';

  @override
  String get inkColorLabel => 'Tintenfarbe';

  @override
  String get inkSizeLabel => 'Strichstärke';

  @override
  String get opacityLabel => 'Deckkraft';

  @override
  String get shadowLabel => 'Schatten';

  @override
  String get markerNone => 'Keine';

  @override
  String get markerArrow => 'Pfeil';

  @override
  String get markerArrowOpen => 'Offener Pfeil';

  @override
  String get markerTriangle => 'Dreieck';

  @override
  String get markerTriangleOpen => 'Hohles Dreieck';

  @override
  String get markerDiamond => 'Raute';

  @override
  String get markerDiamondOpen => 'Hohle Raute';

  @override
  String get markerCircle => 'Kreis';

  @override
  String get markerCircleOpen => 'Hohler Kreis';

  @override
  String get markerBar => 'Balken';

  @override
  String get markerCrowOne => 'Genau eins';

  @override
  String get markerCrowMany => 'Viele';

  @override
  String get markerCrowOneOrMany => 'Eins oder viele';

  @override
  String get markerCrowZeroOrOne => 'Null oder eins';

  @override
  String get markerCrowZeroOrMany => 'Null oder viele';

  @override
  String get markerSlash => 'Standardfluss';

  @override
  String get inspectorTitle => 'Eigenschaften';

  @override
  String get tabStyle => 'Stil';

  @override
  String get tabText => 'Text';

  @override
  String get tabArrange => 'Anordnen';

  @override
  String get pageSettingsTitle => 'Seite';

  @override
  String get pageBackgroundLabel => 'Hintergrund';

  @override
  String get pageBackgroundPaper => 'Papier';

  @override
  String get gridStyleLabel => 'Raster';

  @override
  String get gridDots => 'Punkte';

  @override
  String get gridLines => 'Linien';

  @override
  String get gridNone => 'Keins';

  @override
  String get gridSizeLabel => 'Rastergröße';

  @override
  String get showGridLabel => 'Raster anzeigen';

  @override
  String get snapLabel => 'Am Raster ausrichten';

  @override
  String get fontLabel => 'Schrift';

  @override
  String get textStyleLabel => 'Stil';

  @override
  String get vAlignLabel => 'Vertikale Position';

  @override
  String get vAlignTop => 'Oben';

  @override
  String get vAlignMiddle => 'Mitte';

  @override
  String get vAlignBottom => 'Unten';

  @override
  String get paddingLabel => 'Innenabstand';

  @override
  String get textFitLabel => 'Anpassen';

  @override
  String get fitNone => 'Fest';

  @override
  String get fitGrow => 'Mitwachsen';

  @override
  String get fitShrink => 'Text verkleinern';

  @override
  String get fitFill => 'Kurzer Text füllt die Notiz';

  @override
  String get positionLabel => 'Position';

  @override
  String get sizeLabel => 'Größe';

  @override
  String get fieldX => 'X';

  @override
  String get fieldY => 'Y';

  @override
  String get fieldWidth => 'B';

  @override
  String get fieldHeight => 'H';

  @override
  String get rotationLabel => 'Drehung';

  @override
  String get alignLabel => 'Ausrichten';

  @override
  String get distributeLabel => 'Verteilen';

  @override
  String get orderLabel => 'Reihenfolge';

  @override
  String get transformLabel => 'Spiegeln und drehen';

  @override
  String get groupingLabel => 'Gruppe und Sperre';

  @override
  String get editSectionLabel => 'Bearbeiten';

  @override
  String get lockedSelectionHint =>
      'Die Auswahl ist gesperrt. Entsperre sie, um den Stil zu ändern.';

  @override
  String get zoomMenuLabel => 'Zoom';

  @override
  String get backToContent => 'Zurück zum Inhalt';

  @override
  String get profileLabel => 'Arbeitsprofil';

  @override
  String get profileBoard => 'Whiteboard';

  @override
  String get profileDiagram => 'Diagramm';

  @override
  String get profileSketch => 'Skizze';

  @override
  String get profileNotebook => 'Notizbuch';

  @override
  String get librariesToggle => 'Formbibliotheken';

  @override
  String get inspectorToggle => 'Eigenschaften';

  @override
  String get menuLabel => 'Menü';

  @override
  String get closeLabel => 'Schließen';

  @override
  String get keyDelete => 'Entf';

  @override
  String get keyBackspace => 'Rücktaste';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyEnter => 'Eingabe';

  @override
  String get keySpace => 'Leertaste';

  @override
  String get keyTab => 'Tab';

  @override
  String get modCtrl => 'Strg';

  @override
  String get modShift => 'Umschalt';

  @override
  String get modAlt => 'Alt';

  @override
  String tooltipWithShortcut(String label, String shortcut) {
    return '$label ($shortcut)';
  }

  @override
  String get cmd_edit_undo => 'Rückgängig';

  @override
  String get cmd_edit_redo => 'Wiederholen';

  @override
  String get cmd_edit_cut => 'Ausschneiden';

  @override
  String get cmd_edit_copy => 'Kopieren';

  @override
  String get cmd_edit_paste => 'Einsetzen';

  @override
  String get cmd_edit_duplicate => 'Duplizieren';

  @override
  String get cmd_edit_delete => 'Löschen';

  @override
  String get cmd_edit_selectAll => 'Alles auswählen';

  @override
  String get cmd_edit_deselect => 'Auswahl aufheben';

  @override
  String get cmd_edit_selectParent => 'Gruppe auswählen';

  @override
  String get cmd_edit_editText => 'Text bearbeiten';

  @override
  String get cmd_insert_shape => 'Formen';

  @override
  String get cmd_insert_sticky => 'Haftnotiz';

  @override
  String get cmd_insert_text => 'Textfeld';

  @override
  String get cmd_insert_line => 'Linie';

  @override
  String get cmd_insert_arrow => 'Pfeil';

  @override
  String get cmd_insert_connector => 'Verbinder';

  @override
  String get cmd_insert_image => 'Bild';

  @override
  String get cmd_arrange_bringForward => 'Nach vorn';

  @override
  String get cmd_arrange_bringToFront => 'Nach ganz vorn';

  @override
  String get cmd_arrange_sendBackward => 'Nach hinten';

  @override
  String get cmd_arrange_sendToBack => 'Nach ganz hinten';

  @override
  String get cmd_arrange_group => 'Gruppieren';

  @override
  String get cmd_arrange_ungroup => 'Gruppierung lösen';

  @override
  String get cmd_arrange_lock => 'Sperren';

  @override
  String get cmd_arrange_unlockAll => 'Alle entsperren';

  @override
  String get cmd_arrange_alignLeft => 'Linksbündig ausrichten';

  @override
  String get cmd_arrange_alignCenter => 'Horizontal zentrieren';

  @override
  String get cmd_arrange_alignRight => 'Rechtsbündig ausrichten';

  @override
  String get cmd_arrange_alignTop => 'Oben ausrichten';

  @override
  String get cmd_arrange_alignMiddle => 'Vertikal zentrieren';

  @override
  String get cmd_arrange_alignBottom => 'Unten ausrichten';

  @override
  String get cmd_arrange_distributeH => 'Horizontal verteilen';

  @override
  String get cmd_arrange_distributeV => 'Vertikal verteilen';

  @override
  String get cmd_arrange_flipH => 'Horizontal spiegeln';

  @override
  String get cmd_arrange_flipV => 'Vertikal spiegeln';

  @override
  String get cmd_arrange_rotateCW => 'Nach rechts drehen';

  @override
  String get cmd_arrange_rotateCCW => 'Nach links drehen';

  @override
  String get cmd_format_bold => 'Fett';

  @override
  String get cmd_format_italic => 'Kursiv';

  @override
  String get cmd_format_underline => 'Unterstrichen';

  @override
  String get cmd_format_strike => 'Durchgestrichen';

  @override
  String get cmd_format_bigger => 'Größerer Text';

  @override
  String get cmd_format_smaller => 'Kleinerer Text';

  @override
  String get cmd_format_alignLeft => 'Text linksbündig';

  @override
  String get cmd_format_alignCenter => 'Text zentriert';

  @override
  String get cmd_format_alignRight => 'Text rechtsbündig';

  @override
  String get cmd_format_copyStyle => 'Stil kopieren';

  @override
  String get cmd_format_pasteStyle => 'Stil einsetzen';

  @override
  String get cmd_connector_straight => 'Gerade';

  @override
  String get cmd_connector_elbow => 'Gewinkelt';

  @override
  String get cmd_connector_curve => 'Gebogen';

  @override
  String get cmd_connector_cycleRoute => 'Verlauf ändern';

  @override
  String get cmd_connector_reverse => 'Richtung umkehren';

  @override
  String get cmd_connector_clearWaypoints => 'Wegpunkte entfernen';

  @override
  String get cmd_view_zoomIn => 'Vergrößern';

  @override
  String get cmd_view_zoomOut => 'Verkleinern';

  @override
  String get cmd_view_actualSize => 'Originalgröße';

  @override
  String get cmd_view_zoomToFit => 'Alles anzeigen';

  @override
  String get cmd_view_zoomToSelection => 'Auswahl anzeigen';

  @override
  String get cmd_view_lockZoom => 'Zoom sperren';

  @override
  String get cmd_view_toggleGrid => 'Raster anzeigen';

  @override
  String get cmd_view_toggleSnap => 'Am Raster ausrichten';

  @override
  String get cmd_view_toggleGuides => 'Hilfslinien';

  @override
  String get cmd_view_toggleConnectorMode => 'Schnell verbinden';

  @override
  String get cmd_tool_select => 'Auswählen';

  @override
  String get cmd_tool_hand => 'Hand';

  @override
  String get cmd_tool_connector => 'Verbinder';

  @override
  String get cmd_tool_text => 'Text';

  @override
  String get cmd_tool_pen => 'Stift';

  @override
  String get cmd_tool_eraser => 'Radierer';

  @override
  String get cmd_tool_shape => 'Form';

  @override
  String get cmd_page_add => 'Seite hinzufügen';

  @override
  String get cmd_page_addFromPdf => 'Seiten aus einer PDF …';

  @override
  String get cmd_page_addFromPictures => 'Seiten aus Bildern …';

  @override
  String get cmd_page_delete => 'Seite löschen';

  @override
  String get cmd_page_clear => 'Seite leeren';

  @override
  String get clearPageConfirmTitle => 'Alles auf dieser Seite löschen?';

  @override
  String get clearPageConfirmMessage =>
      'Mit „Rückgängig“ holst du alles zurück.';

  @override
  String get pageClearedNotice => 'Seite geleert';

  @override
  String elementsDeletedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente gelöscht',
      one: '1 Element gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get cmd_page_goToLinked => 'Zur verlinkten Seite';

  @override
  String get cmd_page_next => 'Nächste Seite';

  @override
  String get cmd_page_previous => 'Vorherige Seite';

  @override
  String get cmd_layer_add => 'Ebene hinzufügen';

  @override
  String get cmd_page_setBackground => 'Seitenhintergrund';

  @override
  String get cmd_page_setGrid => 'Rasterart';

  @override
  String get cmd_page_setGridSize => 'Rastergröße';

  @override
  String get cmd_page_duplicate => 'Seite duplizieren';

  @override
  String get cmd_page_move => 'Seite verschieben';

  @override
  String get cmd_page_rename => 'Seite umbenennen';

  @override
  String get cmd_page_setTitle => 'Seitentitel';

  @override
  String get pageDeletedNotice => 'Seite gelöscht';

  @override
  String get findHint => 'In diesem Dokument suchen';

  @override
  String get findPrevious => 'Vorheriger Treffer';

  @override
  String get findNext => 'Nächster Treffer';

  @override
  String get findClose => 'Suche schließen';

  @override
  String get findNone => 'Keine Treffer';

  @override
  String get findSkipsHandwriting => 'Handschrift wird nicht durchsucht.';

  @override
  String get findMayMissHandwriting =>
      'Manche Handschrift wurde vielleicht nicht erkannt.';

  @override
  String findInPageTitle(int number) {
    return 'Im Titel von Seite $number';
  }

  @override
  String get findReading => 'Seiten werden durchsucht …';

  @override
  String findMatchOf(int current, int count) {
    return 'Treffer $current von $count';
  }

  @override
  String get cmd_page_setPaper => 'Papier ändern';

  @override
  String get cmd_page_goTo => 'Gehe zu Seite';

  @override
  String get cmd_view_fitWidth => 'An Breite anpassen';

  @override
  String get cmd_view_fitPage => 'Ganzes Blatt anzeigen';

  @override
  String get library_basic => 'Grundformen';

  @override
  String get library_note => 'Haftnotizen';

  @override
  String get library_flow => 'Flussdiagramm';

  @override
  String get library_uml => 'UML';

  @override
  String get library_er => 'Entity-Relationship';

  @override
  String get library_net => 'Netzwerk und Infrastruktur';

  @override
  String get library_c4 => 'C4-Modell';

  @override
  String get shape_basic_rect => 'Rechteck';

  @override
  String get shape_basic_roundRect => 'Abgerundetes Rechteck';

  @override
  String get shape_basic_ellipse => 'Ellipse';

  @override
  String get shape_basic_triangle => 'Dreieck';

  @override
  String get shape_basic_rightTriangle => 'Rechtwinkliges Dreieck';

  @override
  String get shape_basic_diamond => 'Raute';

  @override
  String get shape_basic_parallelogram => 'Parallelogramm';

  @override
  String get shape_basic_trapezoid => 'Trapez';

  @override
  String get shape_basic_pentagon => 'Fünfeck';

  @override
  String get shape_basic_hexagon => 'Sechseck';

  @override
  String get shape_basic_octagon => 'Achteck';

  @override
  String get shape_basic_star => 'Stern';

  @override
  String get shape_basic_arrow => 'Blockpfeil';

  @override
  String get shape_basic_doubleArrow => 'Doppelpfeil';

  @override
  String get shape_basic_chevron => 'Chevron';

  @override
  String get shape_basic_cross => 'Kreuz';

  @override
  String get shape_basic_callout => 'Sprechblase';

  @override
  String get shape_basic_cloud => 'Wolke';

  @override
  String get shape_basic_cylinder => 'Zylinder';

  @override
  String get shape_basic_cube => 'Würfel';

  @override
  String get shape_basic_bracketLeft => 'Eckige Klammer links';

  @override
  String get shape_basic_bracketRight => 'Eckige Klammer rechts';

  @override
  String get shape_basic_braceLeft => 'Geschweifte Klammer links';

  @override
  String get shape_basic_braceRight => 'Geschweifte Klammer rechts';

  @override
  String get shape_basic_text => 'Text';

  @override
  String get shape_note_sticky => 'Haftnotiz';

  @override
  String get shape_flow_process => 'Prozess';

  @override
  String get shape_flow_decision => 'Entscheidung';

  @override
  String get shape_flow_terminator => 'Start/Ende';

  @override
  String get shape_flow_data => 'Daten';

  @override
  String get shape_flow_document => 'Dokument';

  @override
  String get shape_flow_multiDocument => 'Mehrere Dokumente';

  @override
  String get shape_flow_predefinedProcess => 'Vordefinierter Prozess';

  @override
  String get shape_flow_manualInput => 'Manuelle Eingabe';

  @override
  String get shape_flow_preparation => 'Vorbereitung';

  @override
  String get shape_flow_database => 'Datenbank';

  @override
  String get shape_flow_storedData => 'Gespeicherte Daten';

  @override
  String get shape_flow_internalStorage => 'Interner Speicher';

  @override
  String get shape_flow_display => 'Anzeige';

  @override
  String get shape_flow_delay => 'Verzögerung';

  @override
  String get shape_flow_manualOperation => 'Manuelle Verarbeitung';

  @override
  String get shape_flow_connector => 'Verbindungsstelle';

  @override
  String get shape_flow_offPage => 'Verweis auf andere Seite';

  @override
  String get shape_flow_merge => 'Zusammenführen';

  @override
  String get shape_flow_or => 'Oder';

  @override
  String get shape_flow_summing => 'Summierstelle';

  @override
  String get shape_flow_card => 'Lochkarte';

  @override
  String get shape_flow_annotation => 'Anmerkung';

  @override
  String get shape_uml_class => 'Klasse';

  @override
  String get shape_uml_interface => 'Schnittstelle';

  @override
  String get shape_uml_package => 'Paket';

  @override
  String get shape_uml_note => 'Notiz';

  @override
  String get shape_uml_actor => 'Akteur';

  @override
  String get shape_uml_useCase => 'Anwendungsfall';

  @override
  String get shape_uml_component => 'Komponente';

  @override
  String get shape_uml_node => 'Knoten';

  @override
  String get shape_uml_artifact => 'Artefakt';

  @override
  String get shape_uml_object => 'Objekt';

  @override
  String get shape_uml_lifeline => 'Lebenslinie';

  @override
  String get shape_uml_activation => 'Aktivierungsbalken';

  @override
  String get shape_uml_state => 'Zustand';

  @override
  String get shape_uml_initial => 'Startzustand';

  @override
  String get shape_uml_final => 'Endzustand';

  @override
  String get shape_uml_choice => 'Entscheidung';

  @override
  String get shape_uml_fork => 'Gabelung / Vereinigung';

  @override
  String get shape_uml_frame => 'Rahmen';

  @override
  String get shape_uml_boundary => 'Grenzklasse';

  @override
  String get shape_uml_control => 'Steuerungsklasse';

  @override
  String get shape_uml_entity => 'Entitätsklasse';

  @override
  String get shape_uml_providedInterface => 'Bereitgestellte Schnittstelle';

  @override
  String get shape_uml_requiredInterface => 'Benötigte Schnittstelle';

  @override
  String get shape_er_entity => 'Entität';

  @override
  String get shape_er_weakEntity => 'Schwache Entität';

  @override
  String get shape_er_attribute => 'Attribut';

  @override
  String get shape_er_keyAttribute => 'Schlüsselattribut';

  @override
  String get shape_er_relationship => 'Beziehung';

  @override
  String get shape_er_weakRelationship => 'Schwache Beziehung';

  @override
  String get shape_er_associativeEntity => 'Assoziative Entität';

  @override
  String get shape_er_multivaluedAttribute => 'Mehrwertiges Attribut';

  @override
  String get shape_er_derivedAttribute => 'Abgeleitetes Attribut';

  @override
  String get shape_er_specialization => 'Spezialisierung';

  @override
  String get shape_er_constraint => 'Disjunkt oder überlappend';

  @override
  String get shape_net_server => 'Server';

  @override
  String get shape_net_database => 'Datenbank';

  @override
  String get shape_net_client => 'Desktop-PC';

  @override
  String get shape_net_laptop => 'Laptop';

  @override
  String get shape_net_mobile => 'Smartphone';

  @override
  String get shape_net_tablet => 'Tablet';

  @override
  String get shape_net_browser => 'Browser';

  @override
  String get shape_net_user => 'Benutzer';

  @override
  String get shape_net_users => 'Benutzergruppe';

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
  String get shape_net_loadBalancer => 'Load Balancer';

  @override
  String get shape_net_gateway => 'API-Gateway';

  @override
  String get shape_net_queue => 'Warteschlange';

  @override
  String get shape_net_storage => 'Speicher-Bucket';

  @override
  String get shape_net_cache => 'Cache';

  @override
  String get shape_net_function => 'Funktion';

  @override
  String get shape_net_container => 'Container';

  @override
  String get shape_net_service => 'Dienst';

  @override
  String get shape_net_cdn => 'CDN';

  @override
  String get shape_net_dns => 'DNS';

  @override
  String get shape_net_vm => 'Virtuelle Maschine';

  @override
  String get shape_net_zone => 'Zone';

  @override
  String get shape_c4_person => 'Person';

  @override
  String get shape_c4_system => 'Softwaresystem';

  @override
  String get shape_c4_externalSystem => 'Externes System';

  @override
  String get shape_c4_container => 'Container';

  @override
  String get shape_c4_component => 'Komponente';

  @override
  String get shape_c4_database => 'Datenbank';

  @override
  String get shape_c4_boundary => 'Systemgrenze';

  @override
  String get sheetHandleLabel =>
      'Ziehen zum Ändern der Größe, nach unten zum Schließen';

  @override
  String get insertLabel => 'Einfügen';

  @override
  String get insertShapeLabel => 'Form …';

  @override
  String get insertPhotosLabel => 'Fotos';

  @override
  String get insertPictureFileLabel => 'Bild aus Dateien …';

  @override
  String get insertCameraLabel => 'Foto aufnehmen';

  @override
  String get backLabel => 'Zurück';

  @override
  String get formatTitle => 'Format';

  @override
  String get styleClipboardLabel => 'Stil kopieren und einsetzen';

  @override
  String get doneLabel => 'Fertig';

  @override
  String get pagesAndLayersLabel => 'Seiten und Ebenen';

  @override
  String get drawWithFingerLabel => 'Mit Finger zeichnen';

  @override
  String get restHandLabel => 'Hand auflegen';

  @override
  String get restHandDetail =>
      'Zum Verschieben der Seite wähle zuerst „Auswählen“.';

  @override
  String get cmd_edit_pasteHere => 'Hier einsetzen';

  @override
  String get cmd_view_zoomTo50 => 'Zoom auf 50 %';

  @override
  String get cmd_view_zoomTo200 => 'Zoom auf 200 %';

  @override
  String get cmd_edit_selectSameKind => 'Alle dieser Art auswählen';

  @override
  String get cmd_edit_addLink => 'Link hinzufügen …';

  @override
  String get cmd_edit_openLink => 'Link öffnen …';

  @override
  String get cmd_tool_lasso => 'Lasso';

  @override
  String get moreShapes => 'Weitere Formen …';

  @override
  String get moreShapesTooltip =>
      'Symbolbibliotheken hinzufügen und alle ansehen';

  @override
  String addIconsOf(String name) {
    return '$name-Symbole hinzufügen';
  }

  @override
  String get library_custom => 'Meine Formen';

  @override
  String get myShapesEmpty =>
      'Hier erscheinen deine eigenen Formen, von der KI gezeichnet oder hochgeladen.';

  @override
  String get myShapesCreateWithAi => 'Form mit KI erstellen';

  @override
  String get myShapesUpload => 'Form hochladen …';

  @override
  String get myShapesManage => 'Umbenennen oder entfernen …';

  @override
  String get libraryGroupGeneral => 'Allgemein';

  @override
  String get libraryGroupSoftware => 'Software';

  @override
  String get libraryGroupNetwork => 'Netzwerk';

  @override
  String get libraryGroupCloud => 'Cloud';

  @override
  String get paper_blank => 'Blanko';

  @override
  String get paper_dots => 'Gepunktet';

  @override
  String get paper_grid_small => 'Klein kariert';

  @override
  String get paper_grid_large => 'Groß kariert';

  @override
  String get paper_ruled_narrow => 'Eng liniert';

  @override
  String get paper_ruled_wide => 'Weit liniert';

  @override
  String get paper_cornell => 'Cornell-Notizen';

  @override
  String get paper_legal => 'Legal Pad';

  @override
  String get paper_column_one => 'Liniert mit Rand';

  @override
  String get paper_column_two => 'Zwei Spalten';

  @override
  String get paper_todo => 'To-do-Liste';

  @override
  String get paper_day => 'Tag';

  @override
  String get paper_week => 'Woche';

  @override
  String get paper_month => 'Monat';

  @override
  String get paper_engineering => 'Millimeterpapier';

  @override
  String get paper_isometric => 'Isometrisch';

  @override
  String get paper_hex => 'Sechsecke';

  @override
  String get paper_music_staff => 'Notenlinien';

  @override
  String get paper_music_tab => 'Tabulatur';

  @override
  String get paper_music_staffTab => 'Noten und Tabulatur';

  @override
  String get paperGroup_basic => 'Standard';

  @override
  String get paperGroup_writing => 'Schreiben';

  @override
  String get paperGroup_planner => 'Planer';

  @override
  String get paperGroup_technical => 'Technik';

  @override
  String get paperGroup_music => 'Musik';

  @override
  String get paperColor_white => 'Weiß';

  @override
  String get paperColor_cream => 'Creme';

  @override
  String get paperColor_yellow => 'Gelb';

  @override
  String get paperColor_dark => 'Dunkel';

  @override
  String get paperSize_a4 => 'A4';

  @override
  String get paperSize_letter => 'Letter';

  @override
  String get paperSize_a5 => 'A5';

  @override
  String get paperSize_pocket => 'Handy';

  @override
  String get cover_plain => 'Schlicht';

  @override
  String get cover_linen => 'Leinen';

  @override
  String get cover_ribbon => 'Band';

  @override
  String get cover_marble => 'Marmor';

  @override
  String get cover_bands => 'Streifen';

  @override
  String get cover_circles => 'Kreise';

  @override
  String get cover_sunrise => 'Sonnenaufgang';

  @override
  String get cover_mountains => 'Berge';

  @override
  String get cover_tiles => 'Kacheln';

  @override
  String get cover_terrazzo => 'Terrazzo';

  @override
  String get cover_waves => 'Wellen';

  @override
  String get cover_constellation => 'Sternbild';

  @override
  String get cover_halftone => 'Punkte';

  @override
  String get cover_chevron => 'Zickzack';

  @override
  String get coverGroup_plain => 'Schlicht';

  @override
  String get coverGroup_geometric => 'Geometrisch';

  @override
  String get coverGroup_pattern => 'Muster';

  @override
  String get notebookNewTitle => 'Neues Notizbuch';

  @override
  String get notebookNameLabel => 'Name';

  @override
  String get notebookCoverTab => 'Cover';

  @override
  String get notebookPaperTab => 'Papier';

  @override
  String get notebookCreate => 'Erstellen';

  @override
  String get notebookNoCover => 'Kein Cover';

  @override
  String get notebookColorLabel => 'Farbe';

  @override
  String get notebookSizeLabel => 'Größe';

  @override
  String get notebookOrientationLabel => 'Ausrichtung';

  @override
  String get notebookPortrait => 'Hochformat';

  @override
  String get notebookLandscape => 'Querformat';

  @override
  String get notebookPaperColorLabel => 'Papierfarbe';

  @override
  String get notebookPreviewLabel => 'Vorschau von Cover und erster Seite';

  @override
  String get notebookLikeThisPage => 'Wie diese Seite';

  @override
  String get addPageFromPdf => 'Aus einer PDF';

  @override
  String get addPageFromPhotos => 'Aus Fotos';

  @override
  String get notebookPagesTitle => 'Seiten';

  @override
  String get notebookContentsTab => 'Inhalt';

  @override
  String notebookPageCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String notebookPageOf(int index, int count) {
    return 'Seite $index von $count';
  }

  @override
  String notebookPageNumber(int number) {
    return 'Seite $number';
  }

  @override
  String get notebookCurrentPage => 'Aktuelle Seite';

  @override
  String get notebookPageMenuLabel => 'Seitenoptionen';

  @override
  String get notebookPageTitleHint =>
      'Steht in der Seitenliste und wird von der Suche gefunden. Leer lassen, um ihn zu entfernen.';

  @override
  String get notebookMoveEarlier => 'Nach vorn';

  @override
  String get notebookMoveLater => 'Nach hinten';

  @override
  String get notebookReorderHint => 'Zum Sortieren ziehen';

  @override
  String get cancelLabel => 'Abbrechen';

  @override
  String get okLabel => 'OK';

  @override
  String get searchHint => 'Suchen';

  @override
  String get clearTextLabel => 'Text löschen';

  @override
  String get dismissNoticeLabel => 'Ausblenden';

  @override
  String get libraryFilterAll => 'Alle';

  @override
  String get libraryGroupBusiness => 'Business';

  @override
  String get libraryGroupEngineering => 'Technik';

  @override
  String get libraryGroupDesign => 'Design';

  @override
  String get library_bpmn => 'BPMN';

  @override
  String get library_ui => 'Wireframes';

  @override
  String get library_elec => 'Elektrotechnik';

  @override
  String get library_logic => 'Logikgatter';

  @override
  String get library_pid => 'R&I (P&ID)';

  @override
  String get library_plan => 'Grundriss';

  @override
  String get shape_bpmn_startEvent => 'Startereignis';

  @override
  String get shape_bpmn_startMessage => 'Nachrichten-Startereignis';

  @override
  String get shape_bpmn_startTimer => 'Zeit-Startereignis';

  @override
  String get shape_bpmn_startError => 'Fehler-Startereignis';

  @override
  String get shape_bpmn_intermediateEvent => 'Zwischenereignis';

  @override
  String get shape_bpmn_intermediateMessageCatch =>
      'Eintretendes Nachrichtenereignis';

  @override
  String get shape_bpmn_intermediateMessageThrow =>
      'Auslösendes Nachrichtenereignis';

  @override
  String get shape_bpmn_intermediateTimer => 'Zeitereignis';

  @override
  String get shape_bpmn_intermediateError => 'Angeheftetes Fehlerereignis';

  @override
  String get shape_bpmn_endEvent => 'Endereignis';

  @override
  String get shape_bpmn_endMessage => 'Nachrichten-Endereignis';

  @override
  String get shape_bpmn_endError => 'Fehler-Endereignis';

  @override
  String get shape_bpmn_task => 'Aufgabe';

  @override
  String get shape_bpmn_userTask => 'Benutzeraufgabe';

  @override
  String get shape_bpmn_serviceTask => 'Serviceaufgabe';

  @override
  String get shape_bpmn_subProcess => 'Teilprozess';

  @override
  String get shape_bpmn_exclusiveGateway => 'Exklusives Gateway';

  @override
  String get shape_bpmn_parallelGateway => 'Paralleles Gateway';

  @override
  String get shape_bpmn_inclusiveGateway => 'Inklusives Gateway';

  @override
  String get shape_bpmn_eventGateway => 'Ereignisbasiertes Gateway';

  @override
  String get shape_bpmn_dataObject => 'Datenobjekt';

  @override
  String get shape_bpmn_dataStore => 'Datenspeicher';

  @override
  String get shape_bpmn_pool => 'Pool';

  @override
  String get shape_bpmn_lane => 'Lane';

  @override
  String get shape_bpmn_annotation => 'Textanmerkung';

  @override
  String get shape_ui_phone => 'Smartphone';

  @override
  String get shape_ui_browser => 'Browserfenster';

  @override
  String get shape_ui_card => 'Karte';

  @override
  String get shape_ui_modal => 'Modaler Dialog';

  @override
  String get shape_ui_button => 'Schaltfläche';

  @override
  String get shape_ui_textField => 'Textfeld';

  @override
  String get shape_ui_dropdown => 'Dropdown-Liste';

  @override
  String get shape_ui_checkbox => 'Kontrollkästchen';

  @override
  String get shape_ui_radio => 'Optionsfeld';

  @override
  String get shape_ui_toggle => 'Schalter';

  @override
  String get shape_ui_slider => 'Schieberegler';

  @override
  String get shape_ui_image => 'Bild';

  @override
  String get shape_ui_icon => 'Symbol';

  @override
  String get shape_ui_navBar => 'Navigationsleiste';

  @override
  String get shape_ui_tabBar => 'Tableiste';

  @override
  String get shape_ui_listItem => 'Listeneintrag';

  @override
  String get shape_elec_resistor => 'Widerstand';

  @override
  String get shape_elec_resistorAnsi => 'Widerstand (ANSI)';

  @override
  String get shape_elec_variableResistor => 'Veränderbarer Widerstand';

  @override
  String get shape_elec_capacitor => 'Kondensator';

  @override
  String get shape_elec_capacitorPolarized => 'Gepolter Kondensator';

  @override
  String get shape_elec_inductor => 'Spule';

  @override
  String get shape_elec_diode => 'Diode';

  @override
  String get shape_elec_led => 'LED';

  @override
  String get shape_elec_zener => 'Z-Diode';

  @override
  String get shape_elec_npn => 'NPN-Transistor';

  @override
  String get shape_elec_pnp => 'PNP-Transistor';

  @override
  String get shape_elec_nmos => 'N-Kanal-MOSFET';

  @override
  String get shape_elec_pmos => 'P-Kanal-MOSFET';

  @override
  String get shape_elec_opAmp => 'Operationsverstärker';

  @override
  String get shape_elec_ground => 'Erde';

  @override
  String get shape_elec_chassisGround => 'Gehäusemasse';

  @override
  String get shape_elec_battery => 'Batterie';

  @override
  String get shape_elec_dcSource => 'Gleichspannungsquelle';

  @override
  String get shape_elec_acSource => 'Wechselspannungsquelle';

  @override
  String get shape_elec_currentSource => 'Stromquelle';

  @override
  String get shape_elec_dependentVoltage => 'Gesteuerte Spannungsquelle';

  @override
  String get shape_elec_dependentCurrent => 'Gesteuerte Stromquelle';

  @override
  String get shape_elec_voltmeter => 'Voltmeter';

  @override
  String get shape_elec_ammeter => 'Amperemeter';

  @override
  String get shape_elec_switch => 'Schalter (Schließer)';

  @override
  String get shape_elec_pushButton => 'Taster';

  @override
  String get shape_elec_fuse => 'Sicherung';

  @override
  String get shape_elec_lamp => 'Lampe';

  @override
  String get shape_elec_motor => 'Motor';

  @override
  String get shape_elec_transformer => 'Transformator';

  @override
  String get shape_elec_speaker => 'Lautsprecher';

  @override
  String get shape_elec_microphone => 'Mikrofon';

  @override
  String get shape_elec_antenna => 'Antenne';

  @override
  String get shape_elec_junction => 'Verbindungspunkt';

  @override
  String get shape_elec_terminal => 'Klemme';

  @override
  String get shape_logic_and => 'UND-Gatter';

  @override
  String get shape_logic_or => 'ODER-Gatter';

  @override
  String get shape_logic_not => 'NICHT-Gatter';

  @override
  String get shape_logic_nand => 'NAND-Gatter';

  @override
  String get shape_logic_nor => 'NOR-Gatter';

  @override
  String get shape_logic_xor => 'XOR-Gatter';

  @override
  String get shape_logic_xnor => 'XNOR-Gatter';

  @override
  String get shape_logic_buffer => 'Puffer';

  @override
  String get shape_logic_dFlipFlop => 'D-Flipflop';

  @override
  String get shape_logic_jkFlipFlop => 'JK-Flipflop';

  @override
  String get shape_logic_mux2 => 'Multiplexer 2:1';

  @override
  String get shape_logic_decoder => 'Decoder';

  @override
  String get shape_logic_clock => 'Taktgeber';

  @override
  String get shape_logic_inputPin => 'Eingang';

  @override
  String get shape_logic_outputPin => 'Ausgang';

  @override
  String get shape_pid_tank => 'Tank';

  @override
  String get shape_pid_verticalDrum => 'Stehender Behälter';

  @override
  String get shape_pid_horizontalDrum => 'Liegender Behälter';

  @override
  String get shape_pid_column => 'Kolonne';

  @override
  String get shape_pid_centrifugalPump => 'Kreiselpumpe';

  @override
  String get shape_pid_compressor => 'Verdichter';

  @override
  String get shape_pid_heatExchanger => 'Rohrbündelwärmeübertrager';

  @override
  String get shape_pid_filter => 'Filter';

  @override
  String get shape_pid_agitator => 'Mischer / Rührwerk';

  @override
  String get shape_pid_gateValve => 'Absperrschieber';

  @override
  String get shape_pid_globeValve => 'Absperrventil';

  @override
  String get shape_pid_checkValve => 'Rückschlagventil';

  @override
  String get shape_pid_ballValve => 'Kugelhahn';

  @override
  String get shape_pid_controlValve => 'Regelventil';

  @override
  String get shape_pid_reliefValve => 'Sicherheitsventil';

  @override
  String get shape_pid_instrumentField => 'Messstelle (vor Ort)';

  @override
  String get shape_pid_instrumentPanel => 'Messstelle (Leitstand)';

  @override
  String get shape_pid_instrumentDcs => 'PLS-Funktion';

  @override
  String get shape_plan_wall => 'Wand';

  @override
  String get shape_plan_column => 'Stütze';

  @override
  String get shape_plan_door => 'Tür';

  @override
  String get shape_plan_doubleDoor => 'Doppeltür';

  @override
  String get shape_plan_slidingDoor => 'Schiebetür';

  @override
  String get shape_plan_window => 'Fenster';

  @override
  String get shape_plan_stairs => 'Treppe';

  @override
  String get shape_plan_table => 'Tisch';

  @override
  String get shape_plan_chair => 'Stuhl';

  @override
  String get shape_plan_bed => 'Bett';

  @override
  String get shape_plan_sofa => 'Sofa';

  @override
  String get shape_plan_toilet => 'WC';

  @override
  String get shape_plan_sink => 'Waschbecken';

  @override
  String get shape_plan_bathtub => 'Badewanne';

  @override
  String get shape_plan_counter => 'Küchenzeile';

  @override
  String get shape_plan_dimension => 'Maßlinie';

  @override
  String notebookPageAdded(int number) {
    return 'Seite $number hinzugefügt';
  }

  @override
  String get allInkColorsLabel => 'Alle Farben';

  @override
  String get presentLeaveLabel => 'Beenden';

  @override
  String get presentLeaveTooltip => 'Präsentation beenden';

  @override
  String get presentShowAll => 'Alles zeigen';

  @override
  String get presentPointerLabel => 'Zeiger';

  @override
  String get savedPensLabel => 'Gespeicherte Stifte';

  @override
  String get savePenLabel => 'Diesen Stift speichern';

  @override
  String get savedPensFullLabel =>
      'Entferne einen, um einen neuen zu speichern.';

  @override
  String savedPenName(String brush, String size) {
    return '$brush $size';
  }

  @override
  String removeSavedPenLabel(String pen) {
    return '$pen entfernen';
  }

  @override
  String get customColorLabel => 'Eigene Farbe';

  @override
  String get colorHueLabel => 'Farbton';

  @override
  String get colorShadeLabel => 'Sättigung und Helligkeit';

  @override
  String get colorCodeLabel => 'Farbcode';

  @override
  String get useColorLabel => 'Verwenden';

  @override
  String get eraserSmallLabel => 'Kleiner Radierer';

  @override
  String get eraserMediumLabel => 'Mittlerer Radierer';

  @override
  String get eraserLargeLabel => 'Großer Radierer';

  @override
  String get eraserModeLabel => 'Was radiert wird';

  @override
  String get eraserPartLabel => 'Nur was berührt wird';

  @override
  String get eraserWholeLabel => 'Ganze Striche';

  @override
  String get eraserHighlighterLabel => 'Nur Textmarker';

  @override
  String get cmd_tool_wire => 'Leitung';

  @override
  String get writingBoxLabel => 'Schreibfeld';

  @override
  String get writingBoxDetail => 'Groß schreiben, klein auf der Seite';

  @override
  String get writingBoxCloseLabel => 'Schreibfeld schließen';

  @override
  String get writingBackLabel => 'Nach links';

  @override
  String get writingForwardLabel => 'Nach rechts';

  @override
  String get writingPreviousLineLabel => 'Vorherige Zeile';

  @override
  String get writingNextLineLabel => 'Nächste Zeile';

  @override
  String get writingMoveLabel => 'Schreibfeld verschieben';
}
