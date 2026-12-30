// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'board_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class BoardL10nEs extends BoardL10n {
  BoardL10nEs([String locale = 'es']) : super(locale);

  @override
  String get toolsLabel => 'Herramientas';

  @override
  String get allShapes => 'Todas las formas…';

  @override
  String get searchShapesHint => 'Buscar formas';

  @override
  String get clearSearch => 'Borrar la búsqueda';

  @override
  String noShapesFound(String query) {
    return 'Ninguna forma coincide con «$query»';
  }

  @override
  String librarySectionShow(String library) {
    return 'Mostrar $library';
  }

  @override
  String librarySectionHide(String library) {
    return 'Ocultar $library';
  }

  @override
  String get brushPen => 'Pluma';

  @override
  String get brushMarker => 'Marcador';

  @override
  String get brushHighlighter => 'Resaltador';

  @override
  String get brushPencil => 'Lápiz';

  @override
  String penSizeLabel(String size) {
    return 'Tamaño $size';
  }

  @override
  String colorLabel(String hex) {
    return 'Color $hex';
  }

  @override
  String get noColorLabel => 'Ninguno';

  @override
  String get mixedValue => 'Varios';

  @override
  String get fillLabel => 'Relleno';

  @override
  String get fillTintsLabel => 'Tonos claros';

  @override
  String get strokeLabel => 'Línea';

  @override
  String get strokeStyleLabel => 'Tipo de línea';

  @override
  String get strokeNoneLabel => 'Sin línea';

  @override
  String get dashSolid => 'Continua';

  @override
  String get dashDashed => 'Discontinua';

  @override
  String get dashDotted => 'Punteada';

  @override
  String get dashDashDot => 'Raya y punto';

  @override
  String get strokeWidthLabel => 'Grosor';

  @override
  String get strokeColorLabel => 'Color de la línea';

  @override
  String get textLabel => 'Texto';

  @override
  String get textColorLabel => 'Color del texto';

  @override
  String get fontSizeLabel => 'Tamaño de letra';

  @override
  String get textAlignLabel => 'Alineación';

  @override
  String get moreLabel => 'Más';

  @override
  String get routeLabel => 'Trazado';

  @override
  String get startMarkerLabel => 'Inicio';

  @override
  String get endMarkerLabel => 'Final';

  @override
  String get inkColorLabel => 'Color de la tinta';

  @override
  String get inkSizeLabel => 'Grosor';

  @override
  String get opacityLabel => 'Opacidad';

  @override
  String get shadowLabel => 'Sombra';

  @override
  String get markerNone => 'Ninguno';

  @override
  String get markerArrow => 'Flecha';

  @override
  String get markerArrowOpen => 'Flecha abierta';

  @override
  String get markerTriangle => 'Triángulo';

  @override
  String get markerTriangleOpen => 'Triángulo vacío';

  @override
  String get markerDiamond => 'Rombo';

  @override
  String get markerDiamondOpen => 'Rombo vacío';

  @override
  String get markerCircle => 'Círculo';

  @override
  String get markerCircleOpen => 'Círculo vacío';

  @override
  String get markerBar => 'Barra';

  @override
  String get markerCrowOne => 'Exactamente uno';

  @override
  String get markerCrowMany => 'Muchos';

  @override
  String get markerCrowOneOrMany => 'Uno o muchos';

  @override
  String get markerCrowZeroOrOne => 'Cero o uno';

  @override
  String get markerCrowZeroOrMany => 'Cero o muchos';

  @override
  String get markerSlash => 'Flujo por defecto';

  @override
  String get inspectorTitle => 'Inspector';

  @override
  String get tabStyle => 'Estilo';

  @override
  String get tabText => 'Texto';

  @override
  String get tabArrange => 'Organizar';

  @override
  String get pageSettingsTitle => 'Página';

  @override
  String get pageBackgroundLabel => 'Fondo';

  @override
  String get pageBackgroundPaper => 'Papel';

  @override
  String get gridStyleLabel => 'Cuadrícula';

  @override
  String get gridDots => 'Puntos';

  @override
  String get gridLines => 'Líneas';

  @override
  String get gridNone => 'Ninguna';

  @override
  String get gridSizeLabel => 'Tamaño de la cuadrícula';

  @override
  String get showGridLabel => 'Mostrar cuadrícula';

  @override
  String get snapLabel => 'Ajustar a la cuadrícula';

  @override
  String get fontLabel => 'Fuente';

  @override
  String get textStyleLabel => 'Estilo';

  @override
  String get vAlignLabel => 'Posición vertical';

  @override
  String get vAlignTop => 'Arriba';

  @override
  String get vAlignMiddle => 'Centro';

  @override
  String get vAlignBottom => 'Abajo';

  @override
  String get paddingLabel => 'Margen interior';

  @override
  String get textFitLabel => 'Ajuste';

  @override
  String get fitNone => 'Fijo';

  @override
  String get fitGrow => 'Crecer';

  @override
  String get fitShrink => 'Reducir texto';

  @override
  String get fitFill => 'El texto corto llena la nota';

  @override
  String get positionLabel => 'Posición';

  @override
  String get sizeLabel => 'Tamaño';

  @override
  String get fieldX => 'X';

  @override
  String get fieldY => 'Y';

  @override
  String get fieldWidth => 'An';

  @override
  String get fieldHeight => 'Al';

  @override
  String get rotationLabel => 'Rotación';

  @override
  String get alignLabel => 'Alinear';

  @override
  String get distributeLabel => 'Distribuir';

  @override
  String get orderLabel => 'Orden';

  @override
  String get transformLabel => 'Voltear y girar';

  @override
  String get groupingLabel => 'Agrupar y bloquear';

  @override
  String get editSectionLabel => 'Editar';

  @override
  String get lockedSelectionHint =>
      'La selección está bloqueada. Desbloquéala para cambiar su estilo.';

  @override
  String get zoomMenuLabel => 'Zoom';

  @override
  String get backToContent => 'Volver al contenido';

  @override
  String get profileLabel => 'Perfil de trabajo';

  @override
  String get profileBoard => 'Pizarra';

  @override
  String get profileDiagram => 'Diagrama';

  @override
  String get profileSketch => 'Boceto';

  @override
  String get profileNotebook => 'Cuaderno';

  @override
  String get librariesToggle => 'Bibliotecas de formas';

  @override
  String get inspectorToggle => 'Inspector';

  @override
  String get menuLabel => 'Menú';

  @override
  String get closeLabel => 'Cerrar';

  @override
  String get keyDelete => 'Supr';

  @override
  String get keyBackspace => 'Retroceso';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keySpace => 'Espacio';

  @override
  String get keyTab => 'Tab';

  @override
  String get modCtrl => 'Ctrl';

  @override
  String get modShift => 'Mayús';

  @override
  String get modAlt => 'Alt';

  @override
  String tooltipWithShortcut(String label, String shortcut) {
    return '$label ($shortcut)';
  }

  @override
  String get cmd_edit_undo => 'Deshacer';

  @override
  String get cmd_edit_redo => 'Rehacer';

  @override
  String get cmd_edit_cut => 'Cortar';

  @override
  String get cmd_edit_copy => 'Copiar';

  @override
  String get cmd_edit_paste => 'Pegar';

  @override
  String get cmd_edit_duplicate => 'Duplicar';

  @override
  String get cmd_edit_delete => 'Eliminar';

  @override
  String get cmd_edit_selectAll => 'Seleccionar todo';

  @override
  String get cmd_edit_deselect => 'Deseleccionar';

  @override
  String get cmd_edit_selectParent => 'Seleccionar grupo';

  @override
  String get cmd_edit_editText => 'Editar texto';

  @override
  String get cmd_insert_shape => 'Formas';

  @override
  String get cmd_insert_sticky => 'Nota adhesiva';

  @override
  String get cmd_insert_text => 'Cuadro de texto';

  @override
  String get cmd_insert_line => 'Línea';

  @override
  String get cmd_insert_arrow => 'Flecha';

  @override
  String get cmd_insert_connector => 'Conector';

  @override
  String get cmd_insert_image => 'Imagen';

  @override
  String get cmd_arrange_bringForward => 'Traer adelante';

  @override
  String get cmd_arrange_bringToFront => 'Traer al frente';

  @override
  String get cmd_arrange_sendBackward => 'Enviar atrás';

  @override
  String get cmd_arrange_sendToBack => 'Enviar al fondo';

  @override
  String get cmd_arrange_group => 'Agrupar';

  @override
  String get cmd_arrange_ungroup => 'Desagrupar';

  @override
  String get cmd_arrange_lock => 'Bloquear';

  @override
  String get cmd_arrange_unlockAll => 'Desbloquear todo';

  @override
  String get cmd_arrange_alignLeft => 'Alinear bordes izquierdos';

  @override
  String get cmd_arrange_alignCenter => 'Centrar horizontalmente';

  @override
  String get cmd_arrange_alignRight => 'Alinear bordes derechos';

  @override
  String get cmd_arrange_alignTop => 'Alinear bordes superiores';

  @override
  String get cmd_arrange_alignMiddle => 'Centrar verticalmente';

  @override
  String get cmd_arrange_alignBottom => 'Alinear bordes inferiores';

  @override
  String get cmd_arrange_distributeH => 'Distribuir horizontalmente';

  @override
  String get cmd_arrange_distributeV => 'Distribuir verticalmente';

  @override
  String get cmd_arrange_flipH => 'Voltear horizontalmente';

  @override
  String get cmd_arrange_flipV => 'Voltear verticalmente';

  @override
  String get cmd_arrange_rotateCW => 'Girar a la derecha';

  @override
  String get cmd_arrange_rotateCCW => 'Girar a la izquierda';

  @override
  String get cmd_format_bold => 'Negrita';

  @override
  String get cmd_format_italic => 'Cursiva';

  @override
  String get cmd_format_underline => 'Subrayado';

  @override
  String get cmd_format_strike => 'Tachado';

  @override
  String get cmd_format_bigger => 'Texto más grande';

  @override
  String get cmd_format_smaller => 'Texto más pequeño';

  @override
  String get cmd_format_alignLeft => 'Alinear texto a la izquierda';

  @override
  String get cmd_format_alignCenter => 'Centrar texto';

  @override
  String get cmd_format_alignRight => 'Alinear texto a la derecha';

  @override
  String get cmd_format_copyStyle => 'Copiar estilo';

  @override
  String get cmd_format_pasteStyle => 'Pegar estilo';

  @override
  String get cmd_connector_straight => 'Recto';

  @override
  String get cmd_connector_elbow => 'En ángulo';

  @override
  String get cmd_connector_curve => 'Curvo';

  @override
  String get cmd_connector_cycleRoute => 'Cambiar trazado';

  @override
  String get cmd_connector_reverse => 'Invertir dirección';

  @override
  String get cmd_connector_clearWaypoints => 'Quitar puntos de paso';

  @override
  String get cmd_view_zoomIn => 'Acercar';

  @override
  String get cmd_view_zoomOut => 'Alejar';

  @override
  String get cmd_view_actualSize => 'Tamaño real';

  @override
  String get cmd_view_zoomToFit => 'Ajustar a la vista';

  @override
  String get cmd_view_zoomToSelection => 'Ampliar la selección';

  @override
  String get cmd_view_lockZoom => 'Bloquear zoom';

  @override
  String get cmd_view_toggleGrid => 'Mostrar cuadrícula';

  @override
  String get cmd_view_toggleSnap => 'Ajustar a la cuadrícula';

  @override
  String get cmd_view_toggleGuides => 'Guías de alineación';

  @override
  String get cmd_view_toggleConnectorMode => 'Conexión rápida';

  @override
  String get cmd_tool_select => 'Seleccionar';

  @override
  String get cmd_tool_hand => 'Mano';

  @override
  String get cmd_tool_connector => 'Conector';

  @override
  String get cmd_tool_text => 'Texto';

  @override
  String get cmd_tool_pen => 'Pluma';

  @override
  String get cmd_tool_eraser => 'Borrador';

  @override
  String get cmd_tool_shape => 'Forma';

  @override
  String get cmd_page_add => 'Agregar página';

  @override
  String get cmd_page_addFromPdf => 'Páginas de un PDF…';

  @override
  String get cmd_page_addFromPictures => 'Páginas con imágenes…';

  @override
  String get cmd_page_delete => 'Eliminar página';

  @override
  String get cmd_page_clear => 'Vaciar página';

  @override
  String get clearPageConfirmTitle => '¿Vaciar esta página?';

  @override
  String get clearPageConfirmMessage => 'Puedes recuperarlo todo con Deshacer.';

  @override
  String get pageClearedNotice => 'Página vaciada';

  @override
  String elementsDeletedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos eliminados',
      one: '1 elemento eliminado',
    );
    return '$_temp0';
  }

  @override
  String get cmd_page_goToLinked => 'Ir a la página enlazada';

  @override
  String get cmd_page_next => 'Página siguiente';

  @override
  String get cmd_page_previous => 'Página anterior';

  @override
  String get cmd_layer_add => 'Agregar capa';

  @override
  String get cmd_page_setBackground => 'Fondo de la página';

  @override
  String get cmd_page_setGrid => 'Estilo de cuadrícula';

  @override
  String get cmd_page_setGridSize => 'Tamaño de la cuadrícula';

  @override
  String get cmd_page_duplicate => 'Duplicar página';

  @override
  String get cmd_page_move => 'Mover página';

  @override
  String get cmd_page_rename => 'Renombrar página';

  @override
  String get cmd_page_setTitle => 'Título de la página';

  @override
  String get pageDeletedNotice => 'Página eliminada';

  @override
  String get findHint => 'Buscar en este documento';

  @override
  String get findPrevious => 'Resultado anterior';

  @override
  String get findNext => 'Resultado siguiente';

  @override
  String get findClose => 'Cerrar la búsqueda';

  @override
  String get findNone => 'Sin resultados';

  @override
  String get findSkipsHandwriting =>
      'La búsqueda no incluye lo escrito a mano.';

  @override
  String get findMayMissHandwriting =>
      'Puede que parte de lo escrito a mano no se haya reconocido.';

  @override
  String findInPageTitle(int number) {
    return 'En el título de la página $number';
  }

  @override
  String get findReading => 'Buscando en las páginas…';

  @override
  String findMatchOf(int current, int count) {
    return 'Resultado $current de $count';
  }

  @override
  String get cmd_page_setPaper => 'Cambiar papel';

  @override
  String get cmd_page_goTo => 'Ir a la página';

  @override
  String get cmd_view_fitWidth => 'Ajustar al ancho';

  @override
  String get cmd_view_fitPage => 'Ver la hoja completa';

  @override
  String get library_basic => 'Formas básicas';

  @override
  String get library_note => 'Notas adhesivas';

  @override
  String get library_flow => 'Diagrama de flujo';

  @override
  String get library_uml => 'UML';

  @override
  String get library_er => 'Entidad-relación';

  @override
  String get library_net => 'Red e infraestructura';

  @override
  String get library_c4 => 'Modelo C4';

  @override
  String get shape_basic_rect => 'Rectángulo';

  @override
  String get shape_basic_roundRect => 'Rectángulo redondeado';

  @override
  String get shape_basic_ellipse => 'Elipse';

  @override
  String get shape_basic_triangle => 'Triángulo';

  @override
  String get shape_basic_rightTriangle => 'Triángulo rectángulo';

  @override
  String get shape_basic_diamond => 'Rombo';

  @override
  String get shape_basic_parallelogram => 'Paralelogramo';

  @override
  String get shape_basic_trapezoid => 'Trapecio';

  @override
  String get shape_basic_pentagon => 'Pentágono';

  @override
  String get shape_basic_hexagon => 'Hexágono';

  @override
  String get shape_basic_octagon => 'Octágono';

  @override
  String get shape_basic_star => 'Estrella';

  @override
  String get shape_basic_arrow => 'Flecha de bloque';

  @override
  String get shape_basic_doubleArrow => 'Flecha doble';

  @override
  String get shape_basic_chevron => 'Cheurón';

  @override
  String get shape_basic_cross => 'Cruz';

  @override
  String get shape_basic_callout => 'Globo de texto';

  @override
  String get shape_basic_cloud => 'Nube';

  @override
  String get shape_basic_cylinder => 'Cilindro';

  @override
  String get shape_basic_cube => 'Cubo';

  @override
  String get shape_basic_bracketLeft => 'Corchete izquierdo';

  @override
  String get shape_basic_bracketRight => 'Corchete derecho';

  @override
  String get shape_basic_braceLeft => 'Llave izquierda';

  @override
  String get shape_basic_braceRight => 'Llave derecha';

  @override
  String get shape_basic_text => 'Texto';

  @override
  String get shape_note_sticky => 'Nota adhesiva';

  @override
  String get shape_flow_process => 'Proceso';

  @override
  String get shape_flow_decision => 'Decisión';

  @override
  String get shape_flow_terminator => 'Terminador';

  @override
  String get shape_flow_data => 'Datos';

  @override
  String get shape_flow_document => 'Documento';

  @override
  String get shape_flow_multiDocument => 'Varios documentos';

  @override
  String get shape_flow_predefinedProcess => 'Proceso predefinido';

  @override
  String get shape_flow_manualInput => 'Entrada manual';

  @override
  String get shape_flow_preparation => 'Preparación';

  @override
  String get shape_flow_database => 'Base de datos';

  @override
  String get shape_flow_storedData => 'Datos almacenados';

  @override
  String get shape_flow_internalStorage => 'Almacenamiento interno';

  @override
  String get shape_flow_display => 'Pantalla';

  @override
  String get shape_flow_delay => 'Retraso';

  @override
  String get shape_flow_manualOperation => 'Operación manual';

  @override
  String get shape_flow_connector => 'Conector';

  @override
  String get shape_flow_offPage => 'Referencia a otra página';

  @override
  String get shape_flow_merge => 'Fusión';

  @override
  String get shape_flow_or => 'O';

  @override
  String get shape_flow_summing => 'Unión de suma';

  @override
  String get shape_flow_card => 'Tarjeta';

  @override
  String get shape_flow_annotation => 'Anotación';

  @override
  String get shape_uml_class => 'Clase';

  @override
  String get shape_uml_interface => 'Interfaz';

  @override
  String get shape_uml_package => 'Paquete';

  @override
  String get shape_uml_note => 'Nota';

  @override
  String get shape_uml_actor => 'Actor';

  @override
  String get shape_uml_useCase => 'Caso de uso';

  @override
  String get shape_uml_component => 'Componente';

  @override
  String get shape_uml_node => 'Nodo';

  @override
  String get shape_uml_artifact => 'Artefacto';

  @override
  String get shape_uml_object => 'Objeto';

  @override
  String get shape_uml_lifeline => 'Línea de vida';

  @override
  String get shape_uml_activation => 'Activación';

  @override
  String get shape_uml_state => 'Estado';

  @override
  String get shape_uml_initial => 'Estado inicial';

  @override
  String get shape_uml_final => 'Estado final';

  @override
  String get shape_uml_choice => 'Elección';

  @override
  String get shape_uml_fork => 'Bifurcación / unión';

  @override
  String get shape_uml_frame => 'Marco';

  @override
  String get shape_uml_boundary => 'Frontera';

  @override
  String get shape_uml_control => 'Control';

  @override
  String get shape_uml_entity => 'Entidad';

  @override
  String get shape_uml_providedInterface => 'Interfaz proporcionada';

  @override
  String get shape_uml_requiredInterface => 'Interfaz requerida';

  @override
  String get shape_er_entity => 'Entidad';

  @override
  String get shape_er_weakEntity => 'Entidad débil';

  @override
  String get shape_er_attribute => 'Atributo';

  @override
  String get shape_er_keyAttribute => 'Atributo clave';

  @override
  String get shape_er_relationship => 'Relación';

  @override
  String get shape_er_weakRelationship => 'Relación débil';

  @override
  String get shape_er_associativeEntity => 'Entidad asociativa';

  @override
  String get shape_er_multivaluedAttribute => 'Atributo multivaluado';

  @override
  String get shape_er_derivedAttribute => 'Atributo derivado';

  @override
  String get shape_er_specialization => 'Especialización';

  @override
  String get shape_er_constraint => 'Disjunta o solapada';

  @override
  String get shape_net_server => 'Servidor';

  @override
  String get shape_net_database => 'Base de datos';

  @override
  String get shape_net_client => 'Equipo de escritorio';

  @override
  String get shape_net_laptop => 'Laptop';

  @override
  String get shape_net_mobile => 'Celular';

  @override
  String get shape_net_tablet => 'Tableta';

  @override
  String get shape_net_browser => 'Navegador';

  @override
  String get shape_net_user => 'Usuario';

  @override
  String get shape_net_users => 'Usuarios';

  @override
  String get shape_net_cloud => 'Nube';

  @override
  String get shape_net_internet => 'Internet';

  @override
  String get shape_net_router => 'Router';

  @override
  String get shape_net_switch => 'Switch';

  @override
  String get shape_net_firewall => 'Firewall';

  @override
  String get shape_net_loadBalancer => 'Balanceador de carga';

  @override
  String get shape_net_gateway => 'Puerta de enlace de API';

  @override
  String get shape_net_queue => 'Cola';

  @override
  String get shape_net_storage => 'Contenedor de almacenamiento';

  @override
  String get shape_net_cache => 'Caché';

  @override
  String get shape_net_function => 'Función';

  @override
  String get shape_net_container => 'Contenedor';

  @override
  String get shape_net_service => 'Servicio';

  @override
  String get shape_net_cdn => 'CDN';

  @override
  String get shape_net_dns => 'DNS';

  @override
  String get shape_net_vm => 'Máquina virtual';

  @override
  String get shape_net_zone => 'Zona';

  @override
  String get shape_c4_person => 'Persona';

  @override
  String get shape_c4_system => 'Sistema de software';

  @override
  String get shape_c4_externalSystem => 'Sistema externo';

  @override
  String get shape_c4_container => 'Contenedor';

  @override
  String get shape_c4_component => 'Componente';

  @override
  String get shape_c4_database => 'Base de datos';

  @override
  String get shape_c4_boundary => 'Límite';

  @override
  String get sheetHandleLabel =>
      'Arrastra para cambiar el tamaño, o hacia abajo para cerrar';

  @override
  String get insertLabel => 'Insertar';

  @override
  String get insertShapeLabel => 'Forma…';

  @override
  String get insertPhotosLabel => 'Fotos';

  @override
  String get insertPictureFileLabel => 'Imagen desde archivos…';

  @override
  String get insertCameraLabel => 'Tomar foto';

  @override
  String get backLabel => 'Atrás';

  @override
  String get formatTitle => 'Formato';

  @override
  String get styleClipboardLabel => 'Copiar y pegar estilo';

  @override
  String get doneLabel => 'Listo';

  @override
  String get pagesAndLayersLabel => 'Páginas y capas';

  @override
  String get drawWithFingerLabel => 'Dibujar con el dedo';

  @override
  String get restHandLabel => 'Apoyar la mano';

  @override
  String get restHandDetail => 'Para mover la página, elige antes Seleccionar.';

  @override
  String get cmd_edit_pasteHere => 'Pegar aquí';

  @override
  String get cmd_view_zoomTo50 => 'Zoom al 50 %';

  @override
  String get cmd_view_zoomTo200 => 'Zoom al 200 %';

  @override
  String get cmd_edit_selectSameKind => 'Seleccionar todos de este tipo';

  @override
  String get cmd_edit_addLink => 'Agregar enlace…';

  @override
  String get cmd_edit_openLink => 'Abrir enlace…';

  @override
  String get cmd_tool_lasso => 'Lazo';

  @override
  String get moreShapes => 'Más formas…';

  @override
  String get moreShapesTooltip =>
      'Agregar bibliotecas de iconos y ver todas las bibliotecas';

  @override
  String addIconsOf(String name) {
    return 'Agregar iconos de $name';
  }

  @override
  String get library_custom => 'Mis formas';

  @override
  String get myShapesEmpty =>
      'Aquí aparecen tus propias formas, dibujadas por la IA o subidas por ti.';

  @override
  String get myShapesCreateWithAi => 'Crear forma con IA';

  @override
  String get myShapesUpload => 'Subir forma…';

  @override
  String get myShapesManage => 'Renombrar o quitar…';

  @override
  String get libraryGroupGeneral => 'Generales';

  @override
  String get libraryGroupSoftware => 'Software';

  @override
  String get libraryGroupNetwork => 'Redes';

  @override
  String get libraryGroupCloud => 'Nube';

  @override
  String get paper_blank => 'En blanco';

  @override
  String get paper_dots => 'Punteado';

  @override
  String get paper_grid_small => 'Cuadrícula pequeña';

  @override
  String get paper_grid_large => 'Cuadrícula grande';

  @override
  String get paper_ruled_narrow => 'Rayado angosto';

  @override
  String get paper_ruled_wide => 'Rayado ancho';

  @override
  String get paper_cornell => 'Notas Cornell';

  @override
  String get paper_legal => 'Bloc legal';

  @override
  String get paper_column_one => 'Rayado con margen';

  @override
  String get paper_column_two => 'Dos columnas';

  @override
  String get paper_todo => 'Lista de tareas';

  @override
  String get paper_day => 'Día';

  @override
  String get paper_week => 'Semana';

  @override
  String get paper_month => 'Mes';

  @override
  String get paper_engineering => 'Milimetrado';

  @override
  String get paper_isometric => 'Isométrico';

  @override
  String get paper_hex => 'Hexágonos';

  @override
  String get paper_music_staff => 'Pentagrama';

  @override
  String get paper_music_tab => 'Tablatura';

  @override
  String get paper_music_staffTab => 'Pentagrama y tablatura';

  @override
  String get paperGroup_basic => 'Básicos';

  @override
  String get paperGroup_writing => 'Escritura';

  @override
  String get paperGroup_planner => 'Agendas';

  @override
  String get paperGroup_technical => 'Técnicos';

  @override
  String get paperGroup_music => 'Música';

  @override
  String get paperColor_white => 'Blanco';

  @override
  String get paperColor_cream => 'Crema';

  @override
  String get paperColor_yellow => 'Amarillo';

  @override
  String get paperColor_dark => 'Oscuro';

  @override
  String get paperSize_a4 => 'A4';

  @override
  String get paperSize_letter => 'Carta';

  @override
  String get paperSize_a5 => 'A5';

  @override
  String get paperSize_pocket => 'Celular';

  @override
  String get cover_plain => 'Liso';

  @override
  String get cover_linen => 'Lino';

  @override
  String get cover_ribbon => 'Cinta';

  @override
  String get cover_marble => 'Mármol';

  @override
  String get cover_bands => 'Franjas';

  @override
  String get cover_circles => 'Círculos';

  @override
  String get cover_sunrise => 'Amanecer';

  @override
  String get cover_mountains => 'Montañas';

  @override
  String get cover_tiles => 'Mosaico';

  @override
  String get cover_terrazzo => 'Granito';

  @override
  String get cover_waves => 'Olas';

  @override
  String get cover_constellation => 'Constelación';

  @override
  String get cover_halftone => 'Lunares';

  @override
  String get cover_chevron => 'Zigzag';

  @override
  String get coverGroup_plain => 'Lisas';

  @override
  String get coverGroup_geometric => 'Geométricas';

  @override
  String get coverGroup_pattern => 'Estampados';

  @override
  String get notebookNewTitle => 'Cuaderno nuevo';

  @override
  String get notebookNameLabel => 'Nombre';

  @override
  String get notebookCoverTab => 'Portada';

  @override
  String get notebookPaperTab => 'Papel';

  @override
  String get notebookCreate => 'Crear';

  @override
  String get notebookNoCover => 'Sin portada';

  @override
  String get notebookColorLabel => 'Color';

  @override
  String get notebookSizeLabel => 'Tamaño';

  @override
  String get notebookOrientationLabel => 'Orientación';

  @override
  String get notebookPortrait => 'Vertical';

  @override
  String get notebookLandscape => 'Horizontal';

  @override
  String get notebookPaperColorLabel => 'Color del papel';

  @override
  String get notebookPreviewLabel =>
      'Vista previa de la portada y la primera página';

  @override
  String get notebookLikeThisPage => 'Como esta página';

  @override
  String get addPageFromPdf => 'Desde un PDF';

  @override
  String get addPageFromPhotos => 'Desde fotos';

  @override
  String get notebookPagesTitle => 'Páginas';

  @override
  String get notebookContentsTab => 'Contenido';

  @override
  String notebookPageCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String notebookPageOf(int index, int count) {
    return 'Página $index de $count';
  }

  @override
  String notebookPageNumber(int number) {
    return 'Página $number';
  }

  @override
  String get notebookCurrentPage => 'Página actual';

  @override
  String get notebookPageMenuLabel => 'Opciones de la página';

  @override
  String get notebookPageTitleHint =>
      'Se ve en la lista de páginas y lo encuentra la búsqueda. Déjalo vacío para quitarlo.';

  @override
  String get notebookMoveEarlier => 'Mover antes';

  @override
  String get notebookMoveLater => 'Mover después';

  @override
  String get notebookReorderHint => 'Arrastra para cambiar el orden';

  @override
  String get cancelLabel => 'Cancelar';

  @override
  String get okLabel => 'Aceptar';

  @override
  String get searchHint => 'Buscar';

  @override
  String get clearTextLabel => 'Borrar el texto';

  @override
  String get dismissNoticeLabel => 'Descartar';

  @override
  String get libraryFilterAll => 'Todas';

  @override
  String get libraryGroupBusiness => 'Negocio';

  @override
  String get libraryGroupEngineering => 'Ingeniería';

  @override
  String get libraryGroupDesign => 'Diseño';

  @override
  String get library_bpmn => 'BPMN';

  @override
  String get library_ui => 'Maquetas de interfaz';

  @override
  String get library_elec => 'Electricidad y electrónica';

  @override
  String get library_logic => 'Compuertas lógicas';

  @override
  String get library_pid => 'Procesos (P&ID)';

  @override
  String get library_plan => 'Planos de planta';

  @override
  String get shape_bpmn_startEvent => 'Evento de inicio';

  @override
  String get shape_bpmn_startMessage => 'Evento de inicio de mensaje';

  @override
  String get shape_bpmn_startTimer => 'Evento de inicio de temporizador';

  @override
  String get shape_bpmn_startError => 'Evento de inicio de error';

  @override
  String get shape_bpmn_intermediateEvent => 'Evento intermedio';

  @override
  String get shape_bpmn_intermediateMessageCatch =>
      'Evento de recepción de mensaje';

  @override
  String get shape_bpmn_intermediateMessageThrow =>
      'Evento de envío de mensaje';

  @override
  String get shape_bpmn_intermediateTimer => 'Evento de temporizador';

  @override
  String get shape_bpmn_intermediateError => 'Evento de borde de error';

  @override
  String get shape_bpmn_endEvent => 'Evento de fin';

  @override
  String get shape_bpmn_endMessage => 'Evento de fin de mensaje';

  @override
  String get shape_bpmn_endError => 'Evento de fin de error';

  @override
  String get shape_bpmn_task => 'Tarea';

  @override
  String get shape_bpmn_userTask => 'Tarea de usuario';

  @override
  String get shape_bpmn_serviceTask => 'Tarea de servicio';

  @override
  String get shape_bpmn_subProcess => 'Subproceso';

  @override
  String get shape_bpmn_exclusiveGateway => 'Compuerta exclusiva';

  @override
  String get shape_bpmn_parallelGateway => 'Compuerta paralela';

  @override
  String get shape_bpmn_inclusiveGateway => 'Compuerta inclusiva';

  @override
  String get shape_bpmn_eventGateway => 'Compuerta basada en eventos';

  @override
  String get shape_bpmn_dataObject => 'Objeto de datos';

  @override
  String get shape_bpmn_dataStore => 'Almacén de datos';

  @override
  String get shape_bpmn_pool => 'Piscina';

  @override
  String get shape_bpmn_lane => 'Carril';

  @override
  String get shape_bpmn_annotation => 'Anotación de texto';

  @override
  String get shape_ui_phone => 'Teléfono';

  @override
  String get shape_ui_browser => 'Ventana del navegador';

  @override
  String get shape_ui_card => 'Tarjeta';

  @override
  String get shape_ui_modal => 'Diálogo modal';

  @override
  String get shape_ui_button => 'Botón';

  @override
  String get shape_ui_textField => 'Campo de texto';

  @override
  String get shape_ui_dropdown => 'Lista desplegable';

  @override
  String get shape_ui_checkbox => 'Casilla de verificación';

  @override
  String get shape_ui_radio => 'Botón de opción';

  @override
  String get shape_ui_toggle => 'Interruptor';

  @override
  String get shape_ui_slider => 'Control deslizante';

  @override
  String get shape_ui_image => 'Imagen';

  @override
  String get shape_ui_icon => 'Icono';

  @override
  String get shape_ui_navBar => 'Barra de navegación';

  @override
  String get shape_ui_tabBar => 'Barra de pestañas';

  @override
  String get shape_ui_listItem => 'Elemento de lista';

  @override
  String get shape_elec_resistor => 'Resistencia';

  @override
  String get shape_elec_resistorAnsi => 'Resistencia (ANSI)';

  @override
  String get shape_elec_variableResistor => 'Resistencia variable';

  @override
  String get shape_elec_capacitor => 'Capacitor';

  @override
  String get shape_elec_capacitorPolarized => 'Capacitor polarizado';

  @override
  String get shape_elec_inductor => 'Inductor';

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
  String get shape_elec_nmos => 'MOSFET de canal N';

  @override
  String get shape_elec_pmos => 'MOSFET de canal P';

  @override
  String get shape_elec_opAmp => 'Amplificador operacional';

  @override
  String get shape_elec_ground => 'Tierra';

  @override
  String get shape_elec_chassisGround => 'Tierra de chasis';

  @override
  String get shape_elec_battery => 'Batería';

  @override
  String get shape_elec_dcSource => 'Fuente de voltaje continuo';

  @override
  String get shape_elec_acSource => 'Fuente de corriente alterna';

  @override
  String get shape_elec_currentSource => 'Fuente de corriente';

  @override
  String get shape_elec_dependentVoltage => 'Fuente de voltaje dependiente';

  @override
  String get shape_elec_dependentCurrent => 'Fuente de corriente dependiente';

  @override
  String get shape_elec_voltmeter => 'Voltímetro';

  @override
  String get shape_elec_ammeter => 'Amperímetro';

  @override
  String get shape_elec_switch => 'Interruptor (SPST)';

  @override
  String get shape_elec_pushButton => 'Pulsador';

  @override
  String get shape_elec_fuse => 'Fusible';

  @override
  String get shape_elec_lamp => 'Lámpara';

  @override
  String get shape_elec_motor => 'Motor';

  @override
  String get shape_elec_transformer => 'Transformador';

  @override
  String get shape_elec_speaker => 'Altavoz';

  @override
  String get shape_elec_microphone => 'Micrófono';

  @override
  String get shape_elec_antenna => 'Antena';

  @override
  String get shape_elec_junction => 'Unión';

  @override
  String get shape_elec_terminal => 'Terminal';

  @override
  String get shape_logic_and => 'Compuerta AND';

  @override
  String get shape_logic_or => 'Compuerta OR';

  @override
  String get shape_logic_not => 'Compuerta NOT';

  @override
  String get shape_logic_nand => 'Compuerta NAND';

  @override
  String get shape_logic_nor => 'Compuerta NOR';

  @override
  String get shape_logic_xor => 'Compuerta XOR';

  @override
  String get shape_logic_xnor => 'Compuerta XNOR';

  @override
  String get shape_logic_buffer => 'Búfer';

  @override
  String get shape_logic_dFlipFlop => 'Flip-flop D';

  @override
  String get shape_logic_jkFlipFlop => 'Flip-flop JK';

  @override
  String get shape_logic_mux2 => 'Multiplexor 2:1';

  @override
  String get shape_logic_decoder => 'Decodificador';

  @override
  String get shape_logic_clock => 'Fuente de reloj';

  @override
  String get shape_logic_inputPin => 'Pin de entrada';

  @override
  String get shape_logic_outputPin => 'Pin de salida';

  @override
  String get shape_pid_tank => 'Tanque';

  @override
  String get shape_pid_verticalDrum => 'Recipiente vertical';

  @override
  String get shape_pid_horizontalDrum => 'Recipiente horizontal';

  @override
  String get shape_pid_column => 'Columna';

  @override
  String get shape_pid_centrifugalPump => 'Bomba centrífuga';

  @override
  String get shape_pid_compressor => 'Compresor';

  @override
  String get shape_pid_heatExchanger => 'Intercambiador de carcasa y tubos';

  @override
  String get shape_pid_filter => 'Filtro';

  @override
  String get shape_pid_agitator => 'Mezclador / agitador';

  @override
  String get shape_pid_gateValve => 'Válvula de compuerta';

  @override
  String get shape_pid_globeValve => 'Válvula de globo';

  @override
  String get shape_pid_checkValve => 'Válvula de retención';

  @override
  String get shape_pid_ballValve => 'Válvula de bola';

  @override
  String get shape_pid_controlValve => 'Válvula de control';

  @override
  String get shape_pid_reliefValve => 'Válvula de alivio';

  @override
  String get shape_pid_instrumentField => 'Instrumento en campo';

  @override
  String get shape_pid_instrumentPanel => 'Instrumento en panel';

  @override
  String get shape_pid_instrumentDcs => 'Función de DCS';

  @override
  String get shape_plan_wall => 'Muro';

  @override
  String get shape_plan_column => 'Columna';

  @override
  String get shape_plan_door => 'Puerta batiente';

  @override
  String get shape_plan_doubleDoor => 'Puerta doble';

  @override
  String get shape_plan_slidingDoor => 'Puerta corrediza';

  @override
  String get shape_plan_window => 'Ventana';

  @override
  String get shape_plan_stairs => 'Escalera';

  @override
  String get shape_plan_table => 'Mesa';

  @override
  String get shape_plan_chair => 'Silla';

  @override
  String get shape_plan_bed => 'Cama';

  @override
  String get shape_plan_sofa => 'Sofá';

  @override
  String get shape_plan_toilet => 'Inodoro';

  @override
  String get shape_plan_sink => 'Lavamanos';

  @override
  String get shape_plan_bathtub => 'Bañera';

  @override
  String get shape_plan_counter => 'Cubierta de cocina';

  @override
  String get shape_plan_dimension => 'Cota';

  @override
  String notebookPageAdded(int number) {
    return 'Página $number agregada';
  }

  @override
  String get allInkColorsLabel => 'Todos los colores';

  @override
  String get presentLeaveLabel => 'Salir';

  @override
  String get presentLeaveTooltip => 'Dejar de presentar';

  @override
  String get presentShowAll => 'Mostrar todo';

  @override
  String get presentPointerLabel => 'Puntero';

  @override
  String get savedPensLabel => 'Plumas guardadas';

  @override
  String get savePenLabel => 'Guardar esta pluma';

  @override
  String get savedPensFullLabel => 'Quita una para guardar otra.';

  @override
  String savedPenName(String brush, String size) {
    return '$brush $size';
  }

  @override
  String removeSavedPenLabel(String pen) {
    return 'Quitar $pen';
  }

  @override
  String get customColorLabel => 'Color personalizado';

  @override
  String get colorHueLabel => 'Tono';

  @override
  String get colorShadeLabel => 'Intensidad y brillo';

  @override
  String get colorCodeLabel => 'Código del color';

  @override
  String get useColorLabel => 'Usar';

  @override
  String get eraserSmallLabel => 'Borrador pequeño';

  @override
  String get eraserMediumLabel => 'Borrador mediano';

  @override
  String get eraserLargeLabel => 'Borrador grande';

  @override
  String get eraserModeLabel => 'Qué borra';

  @override
  String get eraserPartLabel => 'Solo lo que toca';

  @override
  String get eraserWholeLabel => 'Trazos completos';

  @override
  String get eraserHighlighterLabel => 'Solo resaltador';

  @override
  String get cmd_tool_wire => 'Cable';

  @override
  String get writingBoxLabel => 'Caja de escritura';

  @override
  String get writingBoxDetail => 'Escribes grande y queda pequeño';

  @override
  String get writingBoxCloseLabel => 'Cerrar la caja de escritura';

  @override
  String get writingBackLabel => 'Mover a la izquierda';

  @override
  String get writingForwardLabel => 'Mover a la derecha';

  @override
  String get writingPreviousLineLabel => 'Renglón anterior';

  @override
  String get writingNextLineLabel => 'Renglón siguiente';

  @override
  String get writingMoveLabel => 'Mover la caja de escritura';
}
