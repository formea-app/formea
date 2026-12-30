// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'board_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class BoardL10nIt extends BoardL10n {
  BoardL10nIt([String locale = 'it']) : super(locale);

  @override
  String get toolsLabel => 'Strumenti';

  @override
  String get allShapes => 'Tutte le forme…';

  @override
  String get searchShapesHint => 'Cerca forme';

  @override
  String get clearSearch => 'Cancella ricerca';

  @override
  String noShapesFound(String query) {
    return 'Nessuna forma per “$query”';
  }

  @override
  String librarySectionShow(String library) {
    return 'Mostra $library';
  }

  @override
  String librarySectionHide(String library) {
    return 'Nascondi $library';
  }

  @override
  String get brushPen => 'Penna';

  @override
  String get brushMarker => 'Pennarello';

  @override
  String get brushHighlighter => 'Evidenziatore';

  @override
  String get brushPencil => 'Matita';

  @override
  String penSizeLabel(String size) {
    return 'Spessore $size';
  }

  @override
  String colorLabel(String hex) {
    return 'Colore $hex';
  }

  @override
  String get noColorLabel => 'Nessuno';

  @override
  String get mixedValue => 'Misto';

  @override
  String get fillLabel => 'Riempimento';

  @override
  String get fillTintsLabel => 'Tinte chiare';

  @override
  String get strokeLabel => 'Linea';

  @override
  String get strokeStyleLabel => 'Stile linea';

  @override
  String get strokeNoneLabel => 'Nessuna linea';

  @override
  String get dashSolid => 'Continua';

  @override
  String get dashDashed => 'Tratteggiata';

  @override
  String get dashDotted => 'Punteggiata';

  @override
  String get dashDashDot => 'Tratto-punto';

  @override
  String get strokeWidthLabel => 'Spessore';

  @override
  String get strokeColorLabel => 'Colore linea';

  @override
  String get textLabel => 'Testo';

  @override
  String get textColorLabel => 'Colore testo';

  @override
  String get fontSizeLabel => 'Dimensione testo';

  @override
  String get textAlignLabel => 'Allineamento';

  @override
  String get moreLabel => 'Altro';

  @override
  String get routeLabel => 'Percorso';

  @override
  String get startMarkerLabel => 'Inizio';

  @override
  String get endMarkerLabel => 'Fine';

  @override
  String get inkColorLabel => 'Colore inchiostro';

  @override
  String get inkSizeLabel => 'Spessore';

  @override
  String get opacityLabel => 'Opacità';

  @override
  String get shadowLabel => 'Ombra';

  @override
  String get markerNone => 'Nessuna';

  @override
  String get markerArrow => 'Freccia';

  @override
  String get markerArrowOpen => 'Freccia aperta';

  @override
  String get markerTriangle => 'Triangolo';

  @override
  String get markerTriangleOpen => 'Triangolo vuoto';

  @override
  String get markerDiamond => 'Rombo';

  @override
  String get markerDiamondOpen => 'Rombo vuoto';

  @override
  String get markerCircle => 'Cerchio';

  @override
  String get markerCircleOpen => 'Cerchio vuoto';

  @override
  String get markerBar => 'Barra';

  @override
  String get markerCrowOne => 'Esattamente uno';

  @override
  String get markerCrowMany => 'Molti';

  @override
  String get markerCrowOneOrMany => 'Uno o molti';

  @override
  String get markerCrowZeroOrOne => 'Zero o uno';

  @override
  String get markerCrowZeroOrMany => 'Zero o molti';

  @override
  String get markerSlash => 'Flusso predefinito';

  @override
  String get inspectorTitle => 'Proprietà';

  @override
  String get tabStyle => 'Stile';

  @override
  String get tabText => 'Testo';

  @override
  String get tabArrange => 'Disponi';

  @override
  String get pageSettingsTitle => 'Pagina';

  @override
  String get pageBackgroundLabel => 'Sfondo';

  @override
  String get pageBackgroundPaper => 'Carta';

  @override
  String get gridStyleLabel => 'Griglia';

  @override
  String get gridDots => 'Punti';

  @override
  String get gridLines => 'Linee';

  @override
  String get gridNone => 'Nessuna';

  @override
  String get gridSizeLabel => 'Dimensione griglia';

  @override
  String get showGridLabel => 'Mostra griglia';

  @override
  String get snapLabel => 'Aggancia alla griglia';

  @override
  String get fontLabel => 'Font';

  @override
  String get textStyleLabel => 'Stile';

  @override
  String get vAlignLabel => 'Posizione verticale';

  @override
  String get vAlignTop => 'In alto';

  @override
  String get vAlignMiddle => 'Al centro';

  @override
  String get vAlignBottom => 'In basso';

  @override
  String get paddingLabel => 'Margine';

  @override
  String get textFitLabel => 'Adatta';

  @override
  String get fitNone => 'Fisso';

  @override
  String get fitGrow => 'Espandi';

  @override
  String get fitShrink => 'Riduci testo';

  @override
  String get fitFill => 'Il testo breve riempie la nota';

  @override
  String get positionLabel => 'Posizione';

  @override
  String get sizeLabel => 'Dimensioni';

  @override
  String get fieldX => 'X';

  @override
  String get fieldY => 'Y';

  @override
  String get fieldWidth => 'L';

  @override
  String get fieldHeight => 'A';

  @override
  String get rotationLabel => 'Rotazione';

  @override
  String get alignLabel => 'Allinea';

  @override
  String get distributeLabel => 'Distribuisci';

  @override
  String get orderLabel => 'Ordine';

  @override
  String get transformLabel => 'Rifletti e ruota';

  @override
  String get groupingLabel => 'Raggruppa e blocca';

  @override
  String get editSectionLabel => 'Modifica';

  @override
  String get lockedSelectionHint =>
      'La selezione è bloccata. Sbloccala per cambiarne lo stile.';

  @override
  String get zoomMenuLabel => 'Zoom';

  @override
  String get backToContent => 'Torna al contenuto';

  @override
  String get profileLabel => 'Profilo di lavoro';

  @override
  String get profileBoard => 'Lavagna';

  @override
  String get profileDiagram => 'Diagramma';

  @override
  String get profileSketch => 'Schizzo';

  @override
  String get profileNotebook => 'Quaderno';

  @override
  String get librariesToggle => 'Librerie di forme';

  @override
  String get inspectorToggle => 'Proprietà';

  @override
  String get menuLabel => 'Menu';

  @override
  String get closeLabel => 'Chiudi';

  @override
  String get keyDelete => 'Canc';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyEnter => 'Invio';

  @override
  String get keySpace => 'Spazio';

  @override
  String get keyTab => 'Tab';

  @override
  String get modCtrl => 'Ctrl';

  @override
  String get modShift => 'Maiusc';

  @override
  String get modAlt => 'Alt';

  @override
  String tooltipWithShortcut(String label, String shortcut) {
    return '$label ($shortcut)';
  }

  @override
  String get cmd_edit_undo => 'Annulla';

  @override
  String get cmd_edit_redo => 'Ripristina';

  @override
  String get cmd_edit_cut => 'Taglia';

  @override
  String get cmd_edit_copy => 'Copia';

  @override
  String get cmd_edit_paste => 'Incolla';

  @override
  String get cmd_edit_duplicate => 'Duplica';

  @override
  String get cmd_edit_delete => 'Elimina';

  @override
  String get cmd_edit_selectAll => 'Seleziona tutto';

  @override
  String get cmd_edit_deselect => 'Deseleziona';

  @override
  String get cmd_edit_selectParent => 'Seleziona gruppo';

  @override
  String get cmd_edit_editText => 'Modifica testo';

  @override
  String get cmd_insert_shape => 'Forme';

  @override
  String get cmd_insert_sticky => 'Nota adesiva';

  @override
  String get cmd_insert_text => 'Casella di testo';

  @override
  String get cmd_insert_line => 'Linea';

  @override
  String get cmd_insert_arrow => 'Freccia';

  @override
  String get cmd_insert_connector => 'Connettore';

  @override
  String get cmd_insert_image => 'Immagine';

  @override
  String get cmd_arrange_bringForward => 'Porta avanti';

  @override
  String get cmd_arrange_bringToFront => 'Porta in primo piano';

  @override
  String get cmd_arrange_sendBackward => 'Porta indietro';

  @override
  String get cmd_arrange_sendToBack => 'Porta in fondo';

  @override
  String get cmd_arrange_group => 'Raggruppa';

  @override
  String get cmd_arrange_ungroup => 'Separa';

  @override
  String get cmd_arrange_lock => 'Blocca';

  @override
  String get cmd_arrange_unlockAll => 'Sblocca tutto';

  @override
  String get cmd_arrange_alignLeft => 'Allinea a sinistra';

  @override
  String get cmd_arrange_alignCenter => 'Allinea i centri in orizzontale';

  @override
  String get cmd_arrange_alignRight => 'Allinea a destra';

  @override
  String get cmd_arrange_alignTop => 'Allinea in alto';

  @override
  String get cmd_arrange_alignMiddle => 'Allinea i centri in verticale';

  @override
  String get cmd_arrange_alignBottom => 'Allinea in basso';

  @override
  String get cmd_arrange_distributeH => 'Distribuisci in orizzontale';

  @override
  String get cmd_arrange_distributeV => 'Distribuisci in verticale';

  @override
  String get cmd_arrange_flipH => 'Rifletti in orizzontale';

  @override
  String get cmd_arrange_flipV => 'Rifletti in verticale';

  @override
  String get cmd_arrange_rotateCW => 'Ruota a destra';

  @override
  String get cmd_arrange_rotateCCW => 'Ruota a sinistra';

  @override
  String get cmd_format_bold => 'Grassetto';

  @override
  String get cmd_format_italic => 'Corsivo';

  @override
  String get cmd_format_underline => 'Sottolineato';

  @override
  String get cmd_format_strike => 'Barrato';

  @override
  String get cmd_format_bigger => 'Testo più grande';

  @override
  String get cmd_format_smaller => 'Testo più piccolo';

  @override
  String get cmd_format_alignLeft => 'Testo a sinistra';

  @override
  String get cmd_format_alignCenter => 'Testo al centro';

  @override
  String get cmd_format_alignRight => 'Testo a destra';

  @override
  String get cmd_format_copyStyle => 'Copia stile';

  @override
  String get cmd_format_pasteStyle => 'Incolla stile';

  @override
  String get cmd_connector_straight => 'Dritto';

  @override
  String get cmd_connector_elbow => 'Ad angolo';

  @override
  String get cmd_connector_curve => 'Curvo';

  @override
  String get cmd_connector_cycleRoute => 'Cambia percorso';

  @override
  String get cmd_connector_reverse => 'Inverti direzione';

  @override
  String get cmd_connector_clearWaypoints => 'Rimuovi punti intermedi';

  @override
  String get cmd_view_zoomIn => 'Ingrandisci';

  @override
  String get cmd_view_zoomOut => 'Riduci';

  @override
  String get cmd_view_actualSize => 'Dimensioni reali';

  @override
  String get cmd_view_zoomToFit => 'Mostra tutto';

  @override
  String get cmd_view_zoomToSelection => 'Zoom sulla selezione';

  @override
  String get cmd_view_lockZoom => 'Blocca zoom';

  @override
  String get cmd_view_toggleGrid => 'Mostra griglia';

  @override
  String get cmd_view_toggleSnap => 'Aggancia alla griglia';

  @override
  String get cmd_view_toggleGuides => 'Guide di allineamento';

  @override
  String get cmd_view_toggleConnectorMode => 'Collegamento rapido';

  @override
  String get cmd_tool_select => 'Seleziona';

  @override
  String get cmd_tool_hand => 'Mano';

  @override
  String get cmd_tool_connector => 'Connettore';

  @override
  String get cmd_tool_text => 'Testo';

  @override
  String get cmd_tool_pen => 'Penna';

  @override
  String get cmd_tool_eraser => 'Gomma';

  @override
  String get cmd_tool_shape => 'Forma';

  @override
  String get cmd_page_add => 'Aggiungi pagina';

  @override
  String get cmd_page_addFromPdf => 'Pagine da un PDF…';

  @override
  String get cmd_page_addFromPictures => 'Pagine da immagini…';

  @override
  String get cmd_page_delete => 'Elimina pagina';

  @override
  String get cmd_page_clear => 'Svuota pagina';

  @override
  String get clearPageConfirmTitle => 'Svuotare questa pagina?';

  @override
  String get clearPageConfirmMessage => 'Puoi recuperare tutto con Annulla.';

  @override
  String get pageClearedNotice => 'Pagina svuotata';

  @override
  String elementsDeletedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi eliminati',
      one: '1 elemento eliminato',
    );
    return '$_temp0';
  }

  @override
  String get cmd_page_goToLinked => 'Vai alla pagina collegata';

  @override
  String get cmd_page_next => 'Pagina successiva';

  @override
  String get cmd_page_previous => 'Pagina precedente';

  @override
  String get cmd_layer_add => 'Aggiungi livello';

  @override
  String get cmd_page_setBackground => 'Sfondo della pagina';

  @override
  String get cmd_page_setGrid => 'Stile griglia';

  @override
  String get cmd_page_setGridSize => 'Dimensione griglia';

  @override
  String get cmd_page_duplicate => 'Duplica pagina';

  @override
  String get cmd_page_move => 'Sposta pagina';

  @override
  String get cmd_page_rename => 'Rinomina pagina';

  @override
  String get cmd_page_setTitle => 'Titolo della pagina';

  @override
  String get pageDeletedNotice => 'Pagina eliminata';

  @override
  String get findHint => 'Cerca in questo documento';

  @override
  String get findPrevious => 'Risultato precedente';

  @override
  String get findNext => 'Risultato successivo';

  @override
  String get findClose => 'Chiudi ricerca';

  @override
  String get findNone => 'Nessun risultato';

  @override
  String get findSkipsHandwriting => 'La scrittura a mano non viene cercata.';

  @override
  String get findMayMissHandwriting =>
      'Parte della scrittura a mano potrebbe non essere stata riconosciuta.';

  @override
  String findInPageTitle(int number) {
    return 'Nel titolo della pagina $number';
  }

  @override
  String get findReading => 'Ricerca nelle pagine…';

  @override
  String findMatchOf(int current, int count) {
    return 'Risultato $current di $count';
  }

  @override
  String get cmd_page_setPaper => 'Cambia carta';

  @override
  String get cmd_page_goTo => 'Vai alla pagina';

  @override
  String get cmd_view_fitWidth => 'Adatta alla larghezza';

  @override
  String get cmd_view_fitPage => 'Mostra tutto il foglio';

  @override
  String get library_basic => 'Forme di base';

  @override
  String get library_note => 'Note adesive';

  @override
  String get library_flow => 'Diagramma di flusso';

  @override
  String get library_uml => 'UML';

  @override
  String get library_er => 'Entità-relazione';

  @override
  String get library_net => 'Rete e infrastruttura';

  @override
  String get library_c4 => 'Modello C4';

  @override
  String get shape_basic_rect => 'Rettangolo';

  @override
  String get shape_basic_roundRect => 'Rettangolo arrotondato';

  @override
  String get shape_basic_ellipse => 'Ellisse';

  @override
  String get shape_basic_triangle => 'Triangolo';

  @override
  String get shape_basic_rightTriangle => 'Triangolo rettangolo';

  @override
  String get shape_basic_diamond => 'Rombo';

  @override
  String get shape_basic_parallelogram => 'Parallelogramma';

  @override
  String get shape_basic_trapezoid => 'Trapezio';

  @override
  String get shape_basic_pentagon => 'Pentagono';

  @override
  String get shape_basic_hexagon => 'Esagono';

  @override
  String get shape_basic_octagon => 'Ottagono';

  @override
  String get shape_basic_star => 'Stella';

  @override
  String get shape_basic_arrow => 'Freccia piena';

  @override
  String get shape_basic_doubleArrow => 'Freccia doppia';

  @override
  String get shape_basic_chevron => 'Gallone';

  @override
  String get shape_basic_cross => 'Croce';

  @override
  String get shape_basic_callout => 'Fumetto';

  @override
  String get shape_basic_cloud => 'Nuvola';

  @override
  String get shape_basic_cylinder => 'Cilindro';

  @override
  String get shape_basic_cube => 'Cubo';

  @override
  String get shape_basic_bracketLeft => 'Quadra sinistra';

  @override
  String get shape_basic_bracketRight => 'Quadra destra';

  @override
  String get shape_basic_braceLeft => 'Graffa sinistra';

  @override
  String get shape_basic_braceRight => 'Graffa destra';

  @override
  String get shape_basic_text => 'Testo';

  @override
  String get shape_note_sticky => 'Nota adesiva';

  @override
  String get shape_flow_process => 'Processo';

  @override
  String get shape_flow_decision => 'Decisione';

  @override
  String get shape_flow_terminator => 'Terminatore';

  @override
  String get shape_flow_data => 'Dati';

  @override
  String get shape_flow_document => 'Documento';

  @override
  String get shape_flow_multiDocument => 'Più documenti';

  @override
  String get shape_flow_predefinedProcess => 'Processo predefinito';

  @override
  String get shape_flow_manualInput => 'Input manuale';

  @override
  String get shape_flow_preparation => 'Preparazione';

  @override
  String get shape_flow_database => 'Database';

  @override
  String get shape_flow_storedData => 'Dati memorizzati';

  @override
  String get shape_flow_internalStorage => 'Memoria interna';

  @override
  String get shape_flow_display => 'Display';

  @override
  String get shape_flow_delay => 'Ritardo';

  @override
  String get shape_flow_manualOperation => 'Operazione manuale';

  @override
  String get shape_flow_connector => 'Connettore';

  @override
  String get shape_flow_offPage => 'Rimando ad altra pagina';

  @override
  String get shape_flow_merge => 'Unione';

  @override
  String get shape_flow_or => 'Or';

  @override
  String get shape_flow_summing => 'Giunzione di somma';

  @override
  String get shape_flow_card => 'Scheda';

  @override
  String get shape_flow_annotation => 'Annotazione';

  @override
  String get shape_uml_class => 'Classe';

  @override
  String get shape_uml_interface => 'Interfaccia';

  @override
  String get shape_uml_package => 'Package';

  @override
  String get shape_uml_note => 'Nota';

  @override
  String get shape_uml_actor => 'Attore';

  @override
  String get shape_uml_useCase => 'Caso d’uso';

  @override
  String get shape_uml_component => 'Componente';

  @override
  String get shape_uml_node => 'Nodo';

  @override
  String get shape_uml_artifact => 'Artefatto';

  @override
  String get shape_uml_object => 'Oggetto';

  @override
  String get shape_uml_lifeline => 'Linea di vita';

  @override
  String get shape_uml_activation => 'Attivazione';

  @override
  String get shape_uml_state => 'Stato';

  @override
  String get shape_uml_initial => 'Stato iniziale';

  @override
  String get shape_uml_final => 'Stato finale';

  @override
  String get shape_uml_choice => 'Scelta';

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
  String get shape_uml_providedInterface => 'Interfaccia fornita';

  @override
  String get shape_uml_requiredInterface => 'Interfaccia richiesta';

  @override
  String get shape_er_entity => 'Entità';

  @override
  String get shape_er_weakEntity => 'Entità debole';

  @override
  String get shape_er_attribute => 'Attributo';

  @override
  String get shape_er_keyAttribute => 'Attributo chiave';

  @override
  String get shape_er_relationship => 'Relazione';

  @override
  String get shape_er_weakRelationship => 'Relazione debole';

  @override
  String get shape_er_associativeEntity => 'Entità associativa';

  @override
  String get shape_er_multivaluedAttribute => 'Attributo multivalore';

  @override
  String get shape_er_derivedAttribute => 'Attributo derivato';

  @override
  String get shape_er_specialization => 'Specializzazione';

  @override
  String get shape_er_constraint => 'Disgiunta o sovrapposta';

  @override
  String get shape_net_server => 'Server';

  @override
  String get shape_net_database => 'Database';

  @override
  String get shape_net_client => 'Desktop';

  @override
  String get shape_net_laptop => 'Portatile';

  @override
  String get shape_net_mobile => 'Cellulare';

  @override
  String get shape_net_tablet => 'Tablet';

  @override
  String get shape_net_browser => 'Browser';

  @override
  String get shape_net_user => 'Utente';

  @override
  String get shape_net_users => 'Utenti';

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
  String get shape_net_loadBalancer => 'Bilanciatore di carico';

  @override
  String get shape_net_gateway => 'API gateway';

  @override
  String get shape_net_queue => 'Coda';

  @override
  String get shape_net_storage => 'Bucket di archiviazione';

  @override
  String get shape_net_cache => 'Cache';

  @override
  String get shape_net_function => 'Funzione';

  @override
  String get shape_net_container => 'Container';

  @override
  String get shape_net_service => 'Servizio';

  @override
  String get shape_net_cdn => 'CDN';

  @override
  String get shape_net_dns => 'DNS';

  @override
  String get shape_net_vm => 'Macchina virtuale';

  @override
  String get shape_net_zone => 'Zona';

  @override
  String get shape_c4_person => 'Persona';

  @override
  String get shape_c4_system => 'Sistema software';

  @override
  String get shape_c4_externalSystem => 'Sistema esterno';

  @override
  String get shape_c4_container => 'Container';

  @override
  String get shape_c4_component => 'Componente';

  @override
  String get shape_c4_database => 'Database';

  @override
  String get shape_c4_boundary => 'Confine';

  @override
  String get sheetHandleLabel =>
      'Trascina per ridimensionare o verso il basso per chiudere';

  @override
  String get insertLabel => 'Inserisci';

  @override
  String get insertShapeLabel => 'Forma…';

  @override
  String get insertPhotosLabel => 'Foto';

  @override
  String get insertPictureFileLabel => 'Immagine da file…';

  @override
  String get insertCameraLabel => 'Scatta foto';

  @override
  String get backLabel => 'Indietro';

  @override
  String get formatTitle => 'Formato';

  @override
  String get styleClipboardLabel => 'Copia e incolla stile';

  @override
  String get doneLabel => 'Fine';

  @override
  String get pagesAndLayersLabel => 'Pagine e livelli';

  @override
  String get drawWithFingerLabel => 'Disegna con il dito';

  @override
  String get restHandLabel => 'Appoggiare la mano';

  @override
  String get restHandDetail => 'Per spostare la pagina scegli prima Seleziona.';

  @override
  String get cmd_edit_pasteHere => 'Incolla qui';

  @override
  String get cmd_view_zoomTo50 => 'Zoom al 50%';

  @override
  String get cmd_view_zoomTo200 => 'Zoom al 200%';

  @override
  String get cmd_edit_selectSameKind => 'Seleziona tutti di questo tipo';

  @override
  String get cmd_edit_addLink => 'Aggiungi link…';

  @override
  String get cmd_edit_openLink => 'Apri link…';

  @override
  String get cmd_tool_lasso => 'Lazo';

  @override
  String get moreShapes => 'Altre forme…';

  @override
  String get moreShapesTooltip =>
      'Aggiungi librerie di icone e vedi tutte le librerie';

  @override
  String addIconsOf(String name) {
    return 'Aggiungi icone $name';
  }

  @override
  String get library_custom => 'Le mie forme';

  @override
  String get myShapesEmpty =>
      'Le tue forme, disegnate dall’IA o caricate, compaiono qui.';

  @override
  String get myShapesCreateWithAi => 'Crea forma con l’IA';

  @override
  String get myShapesUpload => 'Carica forma…';

  @override
  String get myShapesManage => 'Rinomina o rimuovi…';

  @override
  String get libraryGroupGeneral => 'Generali';

  @override
  String get libraryGroupSoftware => 'Software';

  @override
  String get libraryGroupNetwork => 'Rete';

  @override
  String get libraryGroupCloud => 'Cloud';

  @override
  String get paper_blank => 'Bianca';

  @override
  String get paper_dots => 'Puntinata';

  @override
  String get paper_grid_small => 'Quadretti piccoli';

  @override
  String get paper_grid_large => 'Quadretti grandi';

  @override
  String get paper_ruled_narrow => 'Righe strette';

  @override
  String get paper_ruled_wide => 'Righe larghe';

  @override
  String get paper_cornell => 'Appunti Cornell';

  @override
  String get paper_legal => 'Blocco legale';

  @override
  String get paper_column_one => 'Righe con margine';

  @override
  String get paper_column_two => 'Due colonne';

  @override
  String get paper_todo => 'Cose da fare';

  @override
  String get paper_day => 'Giorno';

  @override
  String get paper_week => 'Settimana';

  @override
  String get paper_month => 'Mese';

  @override
  String get paper_engineering => 'Millimetrata';

  @override
  String get paper_isometric => 'Isometrica';

  @override
  String get paper_hex => 'Esagoni';

  @override
  String get paper_music_staff => 'Pentagramma';

  @override
  String get paper_music_tab => 'Tablatura';

  @override
  String get paper_music_staffTab => 'Pentagramma e tab';

  @override
  String get paperGroup_basic => 'Base';

  @override
  String get paperGroup_writing => 'Scrittura';

  @override
  String get paperGroup_planner => 'Agende';

  @override
  String get paperGroup_technical => 'Tecnica';

  @override
  String get paperGroup_music => 'Musica';

  @override
  String get paperColor_white => 'Bianco';

  @override
  String get paperColor_cream => 'Crema';

  @override
  String get paperColor_yellow => 'Giallo';

  @override
  String get paperColor_dark => 'Scuro';

  @override
  String get paperSize_a4 => 'A4';

  @override
  String get paperSize_letter => 'Letter';

  @override
  String get paperSize_a5 => 'A5';

  @override
  String get paperSize_pocket => 'Telefono';

  @override
  String get cover_plain => 'Tinta unita';

  @override
  String get cover_linen => 'Lino';

  @override
  String get cover_ribbon => 'Nastro';

  @override
  String get cover_marble => 'Marmorizzata';

  @override
  String get cover_bands => 'Strisce';

  @override
  String get cover_circles => 'Cerchi';

  @override
  String get cover_sunrise => 'Alba';

  @override
  String get cover_mountains => 'Montagne';

  @override
  String get cover_tiles => 'Piastrelle';

  @override
  String get cover_terrazzo => 'Terrazzo';

  @override
  String get cover_waves => 'Onde';

  @override
  String get cover_constellation => 'Costellazione';

  @override
  String get cover_halftone => 'Puntini';

  @override
  String get cover_chevron => 'Zigzag';

  @override
  String get coverGroup_plain => 'Semplici';

  @override
  String get coverGroup_geometric => 'Geometriche';

  @override
  String get coverGroup_pattern => 'Fantasie';

  @override
  String get notebookNewTitle => 'Nuovo quaderno';

  @override
  String get notebookNameLabel => 'Nome';

  @override
  String get notebookCoverTab => 'Copertina';

  @override
  String get notebookPaperTab => 'Carta';

  @override
  String get notebookCreate => 'Crea';

  @override
  String get notebookNoCover => 'Senza copertina';

  @override
  String get notebookColorLabel => 'Colore';

  @override
  String get notebookSizeLabel => 'Formato';

  @override
  String get notebookOrientationLabel => 'Orientamento';

  @override
  String get notebookPortrait => 'Verticale';

  @override
  String get notebookLandscape => 'Orizzontale';

  @override
  String get notebookPaperColorLabel => 'Colore della carta';

  @override
  String get notebookPreviewLabel =>
      'Anteprima della copertina e della prima pagina';

  @override
  String get notebookLikeThisPage => 'Come questa pagina';

  @override
  String get addPageFromPdf => 'Da un PDF';

  @override
  String get addPageFromPhotos => 'Da foto';

  @override
  String get notebookPagesTitle => 'Pagine';

  @override
  String get notebookContentsTab => 'Indice';

  @override
  String notebookPageCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String notebookPageOf(int index, int count) {
    return 'Pagina $index di $count';
  }

  @override
  String notebookPageNumber(int number) {
    return 'Pagina $number';
  }

  @override
  String get notebookCurrentPage => 'Pagina attuale';

  @override
  String get notebookPageMenuLabel => 'Opzioni pagina';

  @override
  String get notebookPageTitleHint =>
      'Appare nell’elenco delle pagine e lo trova la ricerca. Lascialo vuoto per toglierlo.';

  @override
  String get notebookMoveEarlier => 'Sposta prima';

  @override
  String get notebookMoveLater => 'Sposta dopo';

  @override
  String get notebookReorderHint => 'Trascina per riordinare';

  @override
  String get cancelLabel => 'Annulla';

  @override
  String get okLabel => 'OK';

  @override
  String get searchHint => 'Cerca';

  @override
  String get clearTextLabel => 'Cancella testo';

  @override
  String get dismissNoticeLabel => 'Ignora';

  @override
  String get libraryFilterAll => 'Tutte';

  @override
  String get libraryGroupBusiness => 'Aziende';

  @override
  String get libraryGroupEngineering => 'Ingegneria';

  @override
  String get libraryGroupDesign => 'Design';

  @override
  String get library_bpmn => 'BPMN';

  @override
  String get library_ui => 'Wireframe';

  @override
  String get library_elec => 'Elettrici';

  @override
  String get library_logic => 'Porte logiche';

  @override
  String get library_pid => 'Processo (P&ID)';

  @override
  String get library_plan => 'Planimetria';

  @override
  String get shape_bpmn_startEvent => 'Evento di inizio';

  @override
  String get shape_bpmn_startMessage => 'Inizio con messaggio';

  @override
  String get shape_bpmn_startTimer => 'Inizio con timer';

  @override
  String get shape_bpmn_startError => 'Inizio con errore';

  @override
  String get shape_bpmn_intermediateEvent => 'Evento intermedio';

  @override
  String get shape_bpmn_intermediateMessageCatch => 'Ricezione messaggio';

  @override
  String get shape_bpmn_intermediateMessageThrow => 'Invio messaggio';

  @override
  String get shape_bpmn_intermediateTimer => 'Evento timer';

  @override
  String get shape_bpmn_intermediateError => 'Evento di errore sul bordo';

  @override
  String get shape_bpmn_endEvent => 'Evento di fine';

  @override
  String get shape_bpmn_endMessage => 'Fine con messaggio';

  @override
  String get shape_bpmn_endError => 'Fine con errore';

  @override
  String get shape_bpmn_task => 'Attività';

  @override
  String get shape_bpmn_userTask => 'Attività utente';

  @override
  String get shape_bpmn_serviceTask => 'Attività di servizio';

  @override
  String get shape_bpmn_subProcess => 'Sottoprocesso';

  @override
  String get shape_bpmn_exclusiveGateway => 'Gateway esclusivo';

  @override
  String get shape_bpmn_parallelGateway => 'Gateway parallelo';

  @override
  String get shape_bpmn_inclusiveGateway => 'Gateway inclusivo';

  @override
  String get shape_bpmn_eventGateway => 'Gateway basato su eventi';

  @override
  String get shape_bpmn_dataObject => 'Oggetto dati';

  @override
  String get shape_bpmn_dataStore => 'Archivio dati';

  @override
  String get shape_bpmn_pool => 'Pool';

  @override
  String get shape_bpmn_lane => 'Corsia';

  @override
  String get shape_bpmn_annotation => 'Annotazione testuale';

  @override
  String get shape_ui_phone => 'Telefono';

  @override
  String get shape_ui_browser => 'Finestra del browser';

  @override
  String get shape_ui_card => 'Scheda';

  @override
  String get shape_ui_modal => 'Finestra modale';

  @override
  String get shape_ui_button => 'Pulsante';

  @override
  String get shape_ui_textField => 'Campo di testo';

  @override
  String get shape_ui_dropdown => 'Menu a discesa';

  @override
  String get shape_ui_checkbox => 'Casella di controllo';

  @override
  String get shape_ui_radio => 'Pulsante di opzione';

  @override
  String get shape_ui_toggle => 'Interruttore';

  @override
  String get shape_ui_slider => 'Cursore';

  @override
  String get shape_ui_image => 'Immagine';

  @override
  String get shape_ui_icon => 'Icona';

  @override
  String get shape_ui_navBar => 'Barra di navigazione';

  @override
  String get shape_ui_tabBar => 'Barra dei pannelli';

  @override
  String get shape_ui_listItem => 'Voce di elenco';

  @override
  String get shape_elec_resistor => 'Resistore';

  @override
  String get shape_elec_resistorAnsi => 'Resistore (ANSI)';

  @override
  String get shape_elec_variableResistor => 'Resistore variabile';

  @override
  String get shape_elec_capacitor => 'Condensatore';

  @override
  String get shape_elec_capacitorPolarized => 'Condensatore polarizzato';

  @override
  String get shape_elec_inductor => 'Induttore';

  @override
  String get shape_elec_diode => 'Diodo';

  @override
  String get shape_elec_led => 'LED';

  @override
  String get shape_elec_zener => 'Diodo Zener';

  @override
  String get shape_elec_npn => 'Transistor NPN';

  @override
  String get shape_elec_pnp => 'Transistor PNP';

  @override
  String get shape_elec_nmos => 'MOSFET a canale N';

  @override
  String get shape_elec_pmos => 'MOSFET a canale P';

  @override
  String get shape_elec_opAmp => 'Amplificatore operazionale';

  @override
  String get shape_elec_ground => 'Terra';

  @override
  String get shape_elec_chassisGround => 'Massa (telaio)';

  @override
  String get shape_elec_battery => 'Batteria';

  @override
  String get shape_elec_dcSource => 'Generatore di tensione CC';

  @override
  String get shape_elec_acSource => 'Generatore CA';

  @override
  String get shape_elec_currentSource => 'Generatore di corrente';

  @override
  String get shape_elec_dependentVoltage => 'Generatore di tensione dipendente';

  @override
  String get shape_elec_dependentCurrent => 'Generatore di corrente dipendente';

  @override
  String get shape_elec_voltmeter => 'Voltmetro';

  @override
  String get shape_elec_ammeter => 'Amperometro';

  @override
  String get shape_elec_switch => 'Interruttore (SPST)';

  @override
  String get shape_elec_pushButton => 'Pulsante';

  @override
  String get shape_elec_fuse => 'Fusibile';

  @override
  String get shape_elec_lamp => 'Lampada';

  @override
  String get shape_elec_motor => 'Motore';

  @override
  String get shape_elec_transformer => 'Trasformatore';

  @override
  String get shape_elec_speaker => 'Altoparlante';

  @override
  String get shape_elec_microphone => 'Microfono';

  @override
  String get shape_elec_antenna => 'Antenna';

  @override
  String get shape_elec_junction => 'Nodo';

  @override
  String get shape_elec_terminal => 'Morsetto';

  @override
  String get shape_logic_and => 'Porta AND';

  @override
  String get shape_logic_or => 'Porta OR';

  @override
  String get shape_logic_not => 'Porta NOT';

  @override
  String get shape_logic_nand => 'Porta NAND';

  @override
  String get shape_logic_nor => 'Porta NOR';

  @override
  String get shape_logic_xor => 'Porta XOR';

  @override
  String get shape_logic_xnor => 'Porta XNOR';

  @override
  String get shape_logic_buffer => 'Buffer';

  @override
  String get shape_logic_dFlipFlop => 'Flip-flop D';

  @override
  String get shape_logic_jkFlipFlop => 'Flip-flop JK';

  @override
  String get shape_logic_mux2 => 'Multiplexer 2:1';

  @override
  String get shape_logic_decoder => 'Decoder';

  @override
  String get shape_logic_clock => 'Sorgente di clock';

  @override
  String get shape_logic_inputPin => 'Pin di ingresso';

  @override
  String get shape_logic_outputPin => 'Pin di uscita';

  @override
  String get shape_pid_tank => 'Serbatoio';

  @override
  String get shape_pid_verticalDrum => 'Recipiente verticale';

  @override
  String get shape_pid_horizontalDrum => 'Recipiente orizzontale';

  @override
  String get shape_pid_column => 'Colonna';

  @override
  String get shape_pid_centrifugalPump => 'Pompa centrifuga';

  @override
  String get shape_pid_compressor => 'Compressore';

  @override
  String get shape_pid_heatExchanger => 'Scambiatore a fascio tubiero';

  @override
  String get shape_pid_filter => 'Filtro';

  @override
  String get shape_pid_agitator => 'Miscelatore / agitatore';

  @override
  String get shape_pid_gateValve => 'Valvola a saracinesca';

  @override
  String get shape_pid_globeValve => 'Valvola a globo';

  @override
  String get shape_pid_checkValve => 'Valvola di non ritorno';

  @override
  String get shape_pid_ballValve => 'Valvola a sfera';

  @override
  String get shape_pid_controlValve => 'Valvola di regolazione';

  @override
  String get shape_pid_reliefValve => 'Valvola di sicurezza';

  @override
  String get shape_pid_instrumentField => 'Strumento in campo';

  @override
  String get shape_pid_instrumentPanel => 'Strumento a quadro';

  @override
  String get shape_pid_instrumentDcs => 'Funzione DCS';

  @override
  String get shape_plan_wall => 'Muro';

  @override
  String get shape_plan_column => 'Pilastro';

  @override
  String get shape_plan_door => 'Porta';

  @override
  String get shape_plan_doubleDoor => 'Porta a due ante';

  @override
  String get shape_plan_slidingDoor => 'Porta scorrevole';

  @override
  String get shape_plan_window => 'Finestra';

  @override
  String get shape_plan_stairs => 'Scale';

  @override
  String get shape_plan_table => 'Tavolo';

  @override
  String get shape_plan_chair => 'Sedia';

  @override
  String get shape_plan_bed => 'Letto';

  @override
  String get shape_plan_sofa => 'Divano';

  @override
  String get shape_plan_toilet => 'WC';

  @override
  String get shape_plan_sink => 'Lavandino';

  @override
  String get shape_plan_bathtub => 'Vasca da bagno';

  @override
  String get shape_plan_counter => 'Piano cucina';

  @override
  String get shape_plan_dimension => 'Linea di quota';

  @override
  String notebookPageAdded(int number) {
    return 'Pagina $number aggiunta';
  }

  @override
  String get allInkColorsLabel => 'Tutti i colori';

  @override
  String get presentLeaveLabel => 'Esci';

  @override
  String get presentLeaveTooltip => 'Termina la presentazione';

  @override
  String get presentShowAll => 'Mostra tutto';

  @override
  String get presentPointerLabel => 'Puntatore';

  @override
  String get savedPensLabel => 'Penne salvate';

  @override
  String get savePenLabel => 'Salva questa penna';

  @override
  String get savedPensFullLabel => 'Togline una per salvarne un’altra.';

  @override
  String savedPenName(String brush, String size) {
    return '$brush $size';
  }

  @override
  String removeSavedPenLabel(String pen) {
    return 'Togli $pen';
  }

  @override
  String get customColorLabel => 'Colore personalizzato';

  @override
  String get colorHueLabel => 'Tonalità';

  @override
  String get colorShadeLabel => 'Saturazione e luminosità';

  @override
  String get colorCodeLabel => 'Codice colore';

  @override
  String get useColorLabel => 'Usa';

  @override
  String get eraserSmallLabel => 'Gomma piccola';

  @override
  String get eraserMediumLabel => 'Gomma media';

  @override
  String get eraserLargeLabel => 'Gomma grande';

  @override
  String get eraserModeLabel => 'Cosa cancella';

  @override
  String get eraserPartLabel => 'Solo ciò che tocca';

  @override
  String get eraserWholeLabel => 'Tratti interi';

  @override
  String get eraserHighlighterLabel => 'Solo evidenziatore';

  @override
  String get cmd_tool_wire => 'Filo';

  @override
  String get writingBoxLabel => 'Riquadro di scrittura';

  @override
  String get writingBoxDetail => 'Scrivi in grande, resta piccolo';

  @override
  String get writingBoxCloseLabel => 'Chiudi il riquadro di scrittura';

  @override
  String get writingBackLabel => 'Sposta a sinistra';

  @override
  String get writingForwardLabel => 'Sposta a destra';

  @override
  String get writingPreviousLineLabel => 'Riga precedente';

  @override
  String get writingNextLineLabel => 'Riga successiva';

  @override
  String get writingMoveLabel => 'Sposta il riquadro di scrittura';
}
