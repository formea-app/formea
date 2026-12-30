// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppL10nEs extends AppL10n {
  AppL10nEs([String locale = 'es']) : super(locale);

  @override
  String get homeBoardHint => 'Notas e ideas';

  @override
  String get homeDiagramHint => 'Flujos y UML';

  @override
  String get homeSketchHint => 'Dibujo libre';

  @override
  String get homeNotebookHint => 'Apuntes a mano';

  @override
  String get homeTemplates => 'Empieza con una plantilla';

  @override
  String get homeRecent => 'Recientes';

  @override
  String get homeFavorites => 'Favoritos';

  @override
  String get homeTrash => 'Papelera';

  @override
  String get homeEmpty =>
      'Elige una tarjeta de arriba para crear tu primer documento.';

  @override
  String get homeSearch => 'Buscar documentos';

  @override
  String homeNoMatch(String query) {
    return 'Nada coincide con «$query».';
  }

  @override
  String get homeInside => 'Dentro de tus documentos';

  @override
  String get homeInsideReading => 'Buscando dentro de tus documentos…';

  @override
  String get homeInsideHandwriting => 'Aún se está leyendo lo escrito a mano…';

  @override
  String homeInsideMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas más',
      one: '1 página más',
    );
    return '$_temp0';
  }

  @override
  String homeTrashNote(int days) {
    return 'Los documentos de la papelera se eliminan a los $days días.';
  }

  @override
  String get homeTrashEmpty => 'La papelera está vacía.';

  @override
  String get homeBack => 'Volver a los documentos';

  @override
  String get homeQuickPage => 'Página rápida';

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
    return 'Crea algo ahora y quedará en $name.';
  }

  @override
  String get homeSubjects => 'Materias';

  @override
  String get homeAllDocuments => 'Todos';

  @override
  String get subjectAdd => 'Agregar materia';

  @override
  String get subjectNewTitle => 'Materia nueva';

  @override
  String get subjectEditTitle => 'Editar materia';

  @override
  String get subjectNameLabel => 'Nombre';

  @override
  String get subjectNameHint => 'Matemáticas, Historia, Química…';

  @override
  String get subjectColorLabel => 'Color';

  @override
  String get subjectIconLabel => 'Icono';

  @override
  String get subjectCreate => 'Agregar';

  @override
  String get subjectSave => 'Guardar';

  @override
  String get subjectRename => 'Renombrar…';

  @override
  String get subjectRecolor => 'Cambiar color…';

  @override
  String get subjectChangeIcon => 'Cambiar icono…';

  @override
  String get subjectDelete => 'Eliminar materia…';

  @override
  String subjectDeleteTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get subjectDeleteBody =>
      'Sus documentos se conservan y siguen en Todos.';

  @override
  String get subjectDeleteAction => 'Eliminar';

  @override
  String get subjectIconBook => 'Lectura';

  @override
  String get subjectIconCalculator => 'Matemáticas';

  @override
  String get subjectIconFlask => 'Química';

  @override
  String get subjectIconAtom => 'Física';

  @override
  String get subjectIconLeaf => 'Biología';

  @override
  String get subjectIconGlobe => 'Geografía';

  @override
  String get subjectIconLandmark => 'Historia';

  @override
  String get subjectIconLanguages => 'Idiomas';

  @override
  String get subjectIconPalette => 'Arte';

  @override
  String get subjectIconMusic => 'Música';

  @override
  String get subjectIconCode => 'Informática';

  @override
  String get subjectIconDumbbell => 'Deporte';

  @override
  String get entryMoveToSubject => 'Mover a materia';

  @override
  String get entryNoSubject => 'Sin materia';

  @override
  String get entryNewSubject => 'Materia nueva…';

  @override
  String get entryOpen => 'Abrir';

  @override
  String get entryRename => 'Renombrar…';

  @override
  String get entryDuplicate => 'Duplicar';

  @override
  String get entryFavorite => 'Agregar a favoritos';

  @override
  String get entryUnfavorite => 'Quitar de favoritos';

  @override
  String get entryTrash => 'Mover a la papelera';

  @override
  String get entryRestore => 'Restaurar';

  @override
  String get entryDelete => 'Eliminar para siempre';

  @override
  String get entryActions => 'Más acciones';

  @override
  String get editedJustNow => 'Editado hace un momento';

  @override
  String editedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return 'Editado hace $_temp0';
  }

  @override
  String editedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return 'Editado hace $_temp0';
  }

  @override
  String get editedYesterday => 'Editado ayer';

  @override
  String editedOn(String date) {
    return 'Editado el $date';
  }

  @override
  String get untitled => 'Sin título';

  @override
  String copyOf(String title) {
    return '$title (copia)';
  }

  @override
  String get defaultPageName => 'Página 1';

  @override
  String get defaultLayerName => 'Capa 1';

  @override
  String get cmdNew => 'Nuevo';

  @override
  String get cmdOpen => 'Abrir…';

  @override
  String get cmdSave => 'Guardar';

  @override
  String get cmdSaveAs => 'Guardar como…';

  @override
  String get cmdClose => 'Cerrar';

  @override
  String get cmdImportDrawio => 'Importar draw.io…';

  @override
  String get cmdImportPdf => 'Importar PDF…';

  @override
  String get cmdVersions => 'Versiones anteriores';

  @override
  String get versionsEmpty =>
      'Las versiones anteriores de este documento aparecen aquí a medida que trabajas.';

  @override
  String get versionsFooter =>
      'Se guardan solo en este dispositivo. Cuando falta espacio, se van primero las más antiguas.';

  @override
  String versionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '1 página',
    );
    return '$_temp0';
  }

  @override
  String get versionRestoreMessage =>
      'Al volver, el documento tal como está ahora queda en esta lista.';

  @override
  String get versionRestore => 'Volver a esta versión';

  @override
  String get versionOpenCopy => 'Abrir como copia';

  @override
  String get versionFailed =>
      'No se pudo abrir esa versión. El documento no cambió.';

  @override
  String get cmdFind => 'Buscar…';

  @override
  String get cmdPresent => 'Presentar';

  @override
  String importedPageName(int number) {
    return 'Página $number';
  }

  @override
  String get cmdInsertImage => 'Imagen…';

  @override
  String get cmdHome => 'Inicio';

  @override
  String get cmdSettings => 'Ajustes…';

  @override
  String cmdAbout(String appName) {
    return 'Acerca de $appName';
  }

  @override
  String get menuFile => 'Archivo';

  @override
  String get menuEdit => 'Edición';

  @override
  String get menuInsert => 'Insertar';

  @override
  String get menuArrange => 'Organizar';

  @override
  String get menuView => 'Ver';

  @override
  String get menuWindow => 'Ventana';

  @override
  String get menuHelp => 'Ayuda';

  @override
  String get menuOpenRecent => 'Abrir reciente';

  @override
  String get menuNoRecent => 'No hay archivos recientes';

  @override
  String get menuExport => 'Exportar';

  @override
  String get exportEditable => 'Editable en Formea';

  @override
  String get exportEditableDetail =>
      'Guarda también el documento dentro de la imagen, incluso lo tapado.';

  @override
  String get exportDrawioDetail =>
      'Todas las páginas, para seguir editando allí. Lo escrito a mano va como imagen.';

  @override
  String get menuButton => 'Menú';

  @override
  String tabClose(String title) {
    return 'Cerrar $title';
  }

  @override
  String get tabUnsaved => 'Sin guardar';

  @override
  String get statusSaving => 'Guardando…';

  @override
  String bannerSaveFailed(String title) {
    return 'No se pudo guardar «$title». Tus cambios siguen aquí.';
  }

  @override
  String get bannerRetry => 'Reintentar';

  @override
  String get bannerSaveCopy => 'Guardar una copia…';

  @override
  String get renameTitle => 'Renombrar';

  @override
  String get renameLabel => 'Título';

  @override
  String get renameConfirm => 'Renombrar';

  @override
  String get dialogCancel => 'Cancelar';

  @override
  String get deleteForeverTitle => '¿Eliminar para siempre?';

  @override
  String deleteForeverBody(String name) {
    return '«$name» se eliminará y no se podrá recuperar.';
  }

  @override
  String get deleteForeverAction => 'Eliminar';

  @override
  String get importTitle => '¿Importar un archivo de draw.io?';

  @override
  String importBody(String name) {
    return '«$name» es un diagrama de draw.io. ¿Importarlo como un documento nuevo?';
  }

  @override
  String get importAction => 'Importar';

  @override
  String get importWarningsTitle => 'Importado con diferencias';

  @override
  String get importKeptNote =>
      'Lo que no cambies vuelve a draw.io tal como estaba, incluso lo que aquí no se ve.';

  @override
  String get importWarningsIntro =>
      'Algunas cosas se ven distintas del original:';

  @override
  String get importWarningsOk => 'Aceptar';

  @override
  String importSummaryTitle(int imported, int total) {
    return '$imported de $total archivos importados';
  }

  @override
  String get importSummaryWhere => 'Lo importado está en tu biblioteca.';

  @override
  String get warnUnknownShape =>
      'Formas sin equivalente, dibujadas como rectángulos';

  @override
  String get warnApproximatedShape =>
      'Formas dibujadas con el equivalente más parecido';

  @override
  String get warnUnsupportedStyle => 'Ajustes de estilo simplificados';

  @override
  String get warnUnsupportedArrow =>
      'Puntas de flecha cambiadas por la más parecida';

  @override
  String get warnUnresolvedEndpoint =>
      'Extremos de conector que quedaron sueltos';

  @override
  String get warnDroppedLink =>
      'Enlaces que no son direcciones web y aquí no se abren';

  @override
  String get warnExternalImage =>
      'Imágenes de la web, que aquí quedan como recuadros';

  @override
  String get warnUnreadableImage => 'Imágenes que no se pudieron leer';

  @override
  String get warnMisplacedCell => 'Elementos movidos a la primera capa';

  @override
  String get warnDroppedContent => 'Contenido que aquí no se muestra';

  @override
  String get warnHiddenContent =>
      'Ocultos en el original: siguen ocultos, pero van en las copias que envíes';

  @override
  String get warnUnreadablePage =>
      'Páginas que no se pudieron leer, importadas vacías';

  @override
  String openLinkTitle(String site) {
    return '¿Abrir $site en el navegador?';
  }

  @override
  String get openLinkAction => 'Abrir';

  @override
  String get warnMissingIcons =>
      'Iconos que se ven como recuadros hasta que agregues su biblioteca';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get themeSystem => 'Como el sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystem => 'Como el sistema';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get settingsNewDocuments => 'Los documentos nuevos empiezan como';

  @override
  String get settingsPen => 'Dibujar solo con el lápiz óptico';

  @override
  String get settingsPenHint =>
      'Cuando usas un lápiz óptico, los dedos mueven la pizarra y seleccionan en vez de dibujar.';

  @override
  String get settingsRest => 'Apoyar la mano al escribir';

  @override
  String get settingsRestHint =>
      'Para el dedo o un lápiz óptico sin batería. Con Pluma o Borrador solo cuenta un toque, así que puedes apoyar la mano en la pantalla. Para mover la página, elige antes Seleccionar.';

  @override
  String get settingsHold => 'Dibujar y mantener';

  @override
  String get settingsHoldHint =>
      'Si te detienes un momento al final del trazo, la línea o la forma hecha a mano queda limpia y derecha.';

  @override
  String get settingsScribble => 'Tachar para borrar';

  @override
  String get settingsScribbleHint =>
      'Raya de un lado a otro sobre lo escrito y se borra. Las puntas «Lápiz» y «Resaltador» nunca borran.';

  @override
  String get backupSection => 'Copia de seguridad';

  @override
  String get backupAll => 'Guardar todo en una copia…';

  @override
  String get backupRestore => 'Restaurar una copia…';

  @override
  String get backupHint =>
      'Todos tus documentos en un solo archivo, que guardas donde quieras. Gratis y sin cuenta. Restaurar solo agrega: nada de lo que tienes aquí se reemplaza ni se borra. No incluye las versiones anteriores.';

  @override
  String get backupBusy => 'En curso…';

  @override
  String get backupDone => 'Copia guardada';

  @override
  String backupCount(int count) {
    return 'Documentos en la copia: $count';
  }

  @override
  String backupLeftOut(int count) {
    return 'No se pudieron leer y no están en ella: $count';
  }

  @override
  String get restoreDone => 'Copia restaurada';

  @override
  String restoreAdded(int count) {
    return 'Documentos agregados: $count';
  }

  @override
  String restoreAlready(int count) {
    return 'Ya estaban aquí, iguales: $count';
  }

  @override
  String restoreLeftOut(int count) {
    return 'No se pudieron agregar: $count';
  }

  @override
  String restoreNotABackup(String name) {
    return 'En «$name» no hay documentos de Formea.';
  }

  @override
  String get backupFailed =>
      'No se pudo. Revisa que haya espacio libre e inténtalo de nuevo.';

  @override
  String get settingsDone => 'Listo';

  @override
  String get aboutBody =>
      'Pizarras y diagramas en un lienzo sin fin. Sin cuenta: tus documentos se quedan en este dispositivo.';

  @override
  String noticeSaveFailed(String title) {
    return 'No se pudo guardar «$title».';
  }

  @override
  String noticeNotABoardFile(String name) {
    return '«$name» no es un documento que esta app pueda abrir.';
  }

  @override
  String noticeCorruptFile(String name) {
    return '«$name» está dañado y no se pudo abrir.';
  }

  @override
  String noticeNeedsNewerApp(String name) {
    return '«$name» se hizo con una versión más nueva. Actualiza la app para abrirlo.';
  }

  @override
  String noticeUnreadableFile(String name) {
    return 'No se pudo leer «$name». Puede que se haya movido o eliminado.';
  }

  @override
  String noticeNotDrawio(String name) {
    return '«$name» no es un diagrama de draw.io.';
  }

  @override
  String noticePictureOnly(String name) {
    return '«$name» es solo una imagen: se guardó sin el documento dentro.';
  }

  @override
  String noticeMalformedDrawio(String name) {
    return '«$name» está dañado y no se pudo importar.';
  }

  @override
  String noticeDrawioTooLarge(String name) {
    return '«$name» es demasiado grande para importarlo.';
  }

  @override
  String noticePdfUnreadable(String name) {
    return 'No se pudo abrir el PDF «$name».';
  }

  @override
  String noticePdfPassword(String name) {
    return 'El PDF «$name» tiene contraseña. Quítala e impórtalo de nuevo.';
  }

  @override
  String noticePdfTooLarge(String name) {
    return 'El PDF «$name» es demasiado grande para importarlo.';
  }

  @override
  String get noticeExported => 'Exportado.';

  @override
  String get noticeExportFailed => 'No se pudo exportar.';

  @override
  String get noticeUndoPartial => 'Algunos cambios no se pudieron deshacer.';

  @override
  String get noticeRedoPartial => 'Algunos cambios no se pudieron rehacer.';

  @override
  String get noticeRestHand =>
      'Puedes apoyar la mano en la pantalla al escribir.';

  @override
  String get noticeRestHandAction => 'Activar';

  @override
  String get presentKeepTitle => '¿Conservar lo que escribiste?';

  @override
  String get presentKeepVersions =>
      'Si lo descartas, queda en «Versiones anteriores».';

  @override
  String get presentKeepUndo => 'Si lo descartas, Deshacer lo recupera.';

  @override
  String get presentKeep => 'Conservar';

  @override
  String get presentDiscard => 'Descartar lo que escribí';

  @override
  String outsideUnsupported(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron traer $count elementos.',
      one: 'No se pudo traer 1 elemento.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnreadableImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron leer $count imágenes.',
      one: 'No se pudo leer 1 imagen.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnconvertedImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count imágenes están en un formato que este dispositivo no puede convertir.',
      one:
          '1 imagen está en un formato que este dispositivo no puede convertir.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideImageTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imágenes son demasiado grandes.',
      one: '1 imagen es demasiado grande.',
    );
    return '$_temp0';
  }

  @override
  String get outsidePasteTooLarge =>
      'Era demasiado para traerlo de una vez; una parte quedó fuera.';

  @override
  String outsideTooManyPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imágenes quedaron fuera: demasiadas de una vez.',
      one: '1 imagen quedó fuera: demasiadas de una vez.',
    );
    return '$_temp0';
  }

  @override
  String get outsideTextTruncated =>
      'El texto era demasiado largo y se recortó.';

  @override
  String get outsideNewerClipboard =>
      'Esto se copió desde una versión más nueva y no se puede pegar aquí.';

  @override
  String outsideFailed(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron traer $count elementos por un problema de la app.',
      one: 'No se pudo traer 1 elemento por un problema de la app.',
    );
    return '$_temp0 $detail';
  }

  @override
  String get tplClassDiagram => 'Diagrama de clases';

  @override
  String get tplSequence => 'Secuencia';

  @override
  String get tplFlowchart => 'Diagrama de flujo';

  @override
  String get tplClientServer => 'Cliente y servidor';

  @override
  String get tplErModel => 'Modelo de datos';

  @override
  String get tplNetwork => 'Red';

  @override
  String get tplCircuit => 'Circuito';

  @override
  String get tplBrainstorm => 'Lluvia de ideas';

  @override
  String get tplKanban => 'Tablero de tareas';

  @override
  String get tplRetrospective => 'Retrospectiva';

  @override
  String get tplClassEntity => 'Entidad';

  @override
  String get tplClassEntityBody => '+ id: Id\n+ creada: Fecha';

  @override
  String get tplClassUser => 'Usuario';

  @override
  String get tplClassUserBody =>
      '+ nombre: Texto\n+ correo: Texto\n---\n+ hacerPedido()';

  @override
  String get tplClassOrder => 'Pedido';

  @override
  String get tplClassOrderBody =>
      '+ total: Número\n+ estado: Texto\n---\n+ pagar()';

  @override
  String get tplClassPlaces => 'hace';

  @override
  String get tplSeqUser => 'Usuario';

  @override
  String get tplSeqApp => 'Aplicación';

  @override
  String get tplSeqServer => 'Servidor';

  @override
  String get tplSeqRequest => 'Abrir la lista';

  @override
  String get tplSeqQuery => 'Pedir elementos';

  @override
  String get tplSeqResult => 'Elementos';

  @override
  String get tplSeqResponse => 'Mostrar la lista';

  @override
  String get tplFlowStart => 'Inicio';

  @override
  String get tplFlowStep => 'Hacer el trabajo';

  @override
  String get tplFlowCheck => '¿Está bien?';

  @override
  String get tplFlowFix => 'Corregirlo';

  @override
  String get tplFlowEnd => 'Fin';

  @override
  String get tplYes => 'Sí';

  @override
  String get tplNo => 'No';

  @override
  String get tplCsClient => 'Cliente';

  @override
  String get tplCsBalancer => 'Balanceador';

  @override
  String get tplCsServer => 'Servidor';

  @override
  String get tplCsCache => 'Caché';

  @override
  String get tplCsDatabase => 'Base de datos';

  @override
  String get tplErCustomer => 'Cliente';

  @override
  String get tplErCustomerBody => 'PK id\nnombre\ncorreo';

  @override
  String get tplErOrder => 'Pedido';

  @override
  String get tplErOrderBody => 'PK id\nFK cliente_id\ntotal';

  @override
  String get tplErPlaces => 'hace';

  @override
  String get tplNetInternet => 'Internet';

  @override
  String get tplNetFirewall => 'Firewall';

  @override
  String get tplNetRouter => 'Router';

  @override
  String get tplNetSwitch => 'Switch';

  @override
  String get tplNetServer => 'Servidor';

  @override
  String get tplNetLaptop => 'Laptop';

  @override
  String get tplBrainTopic => 'Tema principal';

  @override
  String tplBrainIdea(int n) {
    return 'Idea $n';
  }

  @override
  String get tplKanbanTodo => 'Por hacer';

  @override
  String get tplKanbanDoing => 'En curso';

  @override
  String get tplKanbanDone => 'Hecho';

  @override
  String tplKanbanTask(int n) {
    return 'Tarea $n';
  }

  @override
  String get tplRetroWell => 'Salió bien';

  @override
  String get tplRetroImprove => 'Por mejorar';

  @override
  String get tplRetroActions => 'Acciones';

  @override
  String get tplRetroNote => 'Agrega una nota';

  @override
  String get libManagerTitle => 'Bibliotecas de formas';

  @override
  String libManagerShapes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString formas',
      one: '1 forma',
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
      other: '$countString iconos',
      one: '1 icono',
    );
    return '$_temp0';
  }

  @override
  String libManagerRelease(String release) {
    return 'Versión $release';
  }

  @override
  String get libManagerAddHeading =>
      'Agregar una biblioteca desde la descarga oficial';

  @override
  String get libManagerAddIntro =>
      'Estos conjuntos de iconos se crean en este dispositivo a partir del zip que publica su propietario.';

  @override
  String get libManagerAdd => 'Agregar…';

  @override
  String get libManagerUpdate => 'Actualizar…';

  @override
  String get libManagerRemove => 'Quitar';

  @override
  String libManagerRemoveTitle(String name) {
    return '¿Quitar $name?';
  }

  @override
  String get libManagerRemoveBody =>
      'Sus iconos salen del panel de formas y los documentos que los usan muestran recuadros hasta que la agregues de nuevo.';

  @override
  String libManagerRemoveFailed(String name) {
    return 'No se pudo quitar $name.';
  }

  @override
  String packImportTitle(String name) {
    return 'Agregar $name';
  }

  @override
  String packUpdateTitle(String name) {
    return 'Actualizar $name';
  }

  @override
  String get packImportStepDownload =>
      'Descarga el paquete de iconos desde el sitio web de su propietario.';

  @override
  String get packImportOpenPage => 'Abrir la página de descarga';

  @override
  String get packImportCopyAddress => 'Copiar dirección';

  @override
  String get packImportCopied => 'Dirección copiada';

  @override
  String get packImportOpenFailed =>
      'No se pudo abrir el navegador. Copia la dirección y ábrela tú.';

  @override
  String get packImportStepChoose =>
      'Elige el archivo zip que descargaste. Si los iconos vienen en varios archivos zip, elígelos todos a la vez.';

  @override
  String get packImportChoose => 'Elegir archivos zip…';

  @override
  String get packImportBuilding => 'Creando la biblioteca…';

  @override
  String packImportAdded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se agregaron $countString iconos al panel de formas.',
      one: 'Se agregó 1 icono al panel de formas.',
    );
    return '$_temp0';
  }

  @override
  String packImportNotThisDownload(String name) {
    return 'Estos archivos no son la descarga de iconos de $name. Elige el zip de la página del propietario.';
  }

  @override
  String packImportUnreadable(String file) {
    return '“$file” no es un archivo zip que se pueda leer.';
  }

  @override
  String get packImportFailed => 'No se pudo crear o guardar la biblioteca.';

  @override
  String get packImportLocal =>
      'La biblioteca se crea en este dispositivo. No se sube nada.';

  @override
  String get packImportDone => 'Listo';

  @override
  String get packImportLocalWeb =>
      'La biblioteca se crea en este navegador y se queda en él. No se sube nada.';

  @override
  String get homeTitle => 'Documentos';

  @override
  String get homeMore => 'Más';

  @override
  String get homeNewTooltip => 'Documento nuevo';

  @override
  String get homeAllTemplates => 'Todas las plantillas';

  @override
  String get menuOpenDocuments => 'Documentos abiertos';

  @override
  String get menuLibraries => 'Bibliotecas de formas…';

  @override
  String get docActions => 'Acciones del documento';

  @override
  String get dialogOk => 'Aceptar';

  @override
  String get aboutLicenses => 'Licencias';

  @override
  String get licensesTitle => 'Licencias';

  @override
  String get settingsPenSection => 'Escritura a mano';

  @override
  String plusTitle(String plan) {
    return '$plan';
  }

  @override
  String get plusHeadline => 'Todo, sin límites';

  @override
  String plusReasonPapers(String plan) {
    return 'Este papel es parte de $plan';
  }

  @override
  String plusReasonCovers(String plan) {
    return 'Esta portada es parte de $plan';
  }

  @override
  String plusReasonTemplates(String plan) {
    return 'Las plantillas listas son parte de $plan';
  }

  @override
  String plusReasonLibraries(String plan) {
    return 'Importar bibliotecas es parte de $plan';
  }

  @override
  String plusReasonShapes(String plan) {
    return 'Tus propias formas son parte de $plan';
  }

  @override
  String get plusBenefitPapers => 'Todos los papeles y portadas';

  @override
  String get plusBenefitPapersDetail =>
      'Cornell, agendas, música, ingeniería y más';

  @override
  String get plusBenefitTemplates => 'Plantillas listas';

  @override
  String get plusBenefitTemplatesDetail =>
      'Diagramas de clases, diagramas de flujo, redes, kanban y más';

  @override
  String get plusBenefitLibraries => 'Importa bibliotecas de formas';

  @override
  String get plusBenefitLibrariesDetail =>
      'Trae bibliotecas hechas por otros o crea tus propias formas';

  @override
  String get plusOfferYearly => 'Anual';

  @override
  String get plusOfferMonthly => 'Mensual';

  @override
  String get plusOfferLifetime => 'Para siempre';

  @override
  String plusPriceYearly(String price) {
    return '$price al año';
  }

  @override
  String plusPriceMonthly(String price) {
    return '$price al mes';
  }

  @override
  String plusPriceLifetime(String price) {
    return '$price, un solo pago';
  }

  @override
  String plusTrialBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días gratis',
      one: '$days día gratis',
    );
    return '$_temp0';
  }

  @override
  String get plusBuy => 'Continuar';

  @override
  String get plusRestore => 'Restaurar compras';

  @override
  String get plusTerms => 'Las suscripciones se renuevan hasta que canceles.';

  @override
  String get plusPreviewNote => 'Vista previa: no se cobra nada.';

  @override
  String get plusDodoNote =>
      'Los pagos los procesa Dodo Payments, nuestro revendedor y comerciante registrado.';

  @override
  String get plusManageEmailed =>
      'Te enviamos un correo con el enlace para administrar tu suscripción.';

  @override
  String get plusManageFromReceipt =>
      'Abre el enlace del correo con tu recibo de Dodo Payments para administrar tu suscripción, o escríbenos a soporte.';

  @override
  String get plusUnavailable =>
      'No se pudo conectar con la tienda. Inténtalo de nuevo en un momento.';

  @override
  String get plusOpenCheckout => 'Abrir la página de pago';

  @override
  String get plusRetry => 'Reintentar';

  @override
  String get plusFailed => 'No se pudo completar la compra.';

  @override
  String get plusNothingToRestore =>
      'No hay compras anteriores en esta cuenta.';

  @override
  String plusActiveTitle(String plan) {
    return '$plan está activo';
  }

  @override
  String get plusActiveBody =>
      'Gracias. Todo está desbloqueado en este aparato.';

  @override
  String get plusDone => 'Listo';

  @override
  String get settingsPlanFree => 'Plan gratis';

  @override
  String settingsPlanSee(String plan) {
    return 'Ver $plan';
  }

  @override
  String get audioTitle => 'Grabaciones';

  @override
  String get audioRecord => 'Grabar';

  @override
  String get audioStop => 'Detener grabación';

  @override
  String get audioHint => 'El audio se guarda con esta página.';

  @override
  String get audioEmpty => 'Aún no hay grabaciones en esta página.';

  @override
  String get audioPlay => 'Reproducir';

  @override
  String get audioPause => 'Pausar';

  @override
  String get audioDelete => 'Eliminar grabación';

  @override
  String get audioPosition => 'Posición en la grabación';

  @override
  String get audioDenied =>
      'Permite el micrófono en los ajustes del sistema para grabar.';

  @override
  String get audioUnavailable => 'Este dispositivo no puede grabar audio.';

  @override
  String get audioSaved => 'Grabación guardada en esta página';

  @override
  String get pageTextTitle => 'Texto de esta página';

  @override
  String get pageTextReading => 'Leyendo la página…';

  @override
  String get pageTextEmpty => 'No se encontró texto en esta página.';

  @override
  String get pageTextFailed => 'No se pudo leer la página.';

  @override
  String get pageTextRetry => 'Reintentar';

  @override
  String get pageTextHint =>
      'Se lee en este dispositivo. Revísalo antes de usarlo.';

  @override
  String get pageTextCopy => 'Copiar texto';

  @override
  String get pageTextCopied => 'Texto copiado';

  @override
  String get cmdAiCreate => 'Crear con IA…';

  @override
  String get cmdAiOrganize => 'Organizar con IA…';

  @override
  String get cmdAiComplete => 'Completar con IA…';

  @override
  String plusReasonAi(String plan) {
    return 'La IA en tus documentos es parte de $plan';
  }

  @override
  String get aiDoneCreate => 'Listo. Con un Deshacer se quita.';

  @override
  String get aiDoneOrganize =>
      'Página organizada. Con un Deshacer vuelve a como estaba.';

  @override
  String get aiDoneComplete => 'Texto completado. Con un Deshacer se quita.';

  @override
  String get aiDoneShape => 'Agregada a Mis formas.';

  @override
  String get aiShapeTitle => 'Crear forma con IA';

  @override
  String get aiShapeAction => 'Crear forma';

  @override
  String get aiShapePromptLabel => 'Describe la forma';

  @override
  String get aiShapePromptHint =>
      'Una bomba centrífuga, una válvula de bola, un servidor en rack, un logo simple de un rayo…';

  @override
  String get aiShapeNameLabel => 'Nombre';

  @override
  String get aiShapeAdd => 'Agregar a Mis formas';

  @override
  String get aiShapeAddInsert => 'Agregar e insertar';

  @override
  String get aiShapeAgain => 'Probar otra';

  @override
  String get aiShapePreviewNote =>
      'Sigue los colores de tu documento y se conecta como cualquier forma.';

  @override
  String shapesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count formas agregadas a Mis formas.',
      one: '1 forma agregada a Mis formas.',
    );
    return '$_temp0';
  }

  @override
  String get shapesPartsLeftOut =>
      'Se dejaron fuera el texto y las imágenes de los archivos.';

  @override
  String shapeUploadNoDrawing(String name) {
    return '«$name» no tiene un dibujo que conservar: solo las líneas y las áreas rellenas se vuelven forma.';
  }

  @override
  String shapeUploadTooLarge(String name) {
    return '«$name» tiene demasiado detalle para ser una forma.';
  }

  @override
  String shapeUploadUnreadable(String name) {
    return '«$name» no es un dibujo SVG.';
  }

  @override
  String get shapeUploadFailed => 'No se pudo guardar Mis formas.';

  @override
  String get myShapesTitle => 'Mis formas';

  @override
  String get myShapesRename => 'Renombrar';

  @override
  String get myShapesRemove => 'Quitar';

  @override
  String myShapesRemoveTitle(String name) {
    return '¿Quitar «$name»?';
  }

  @override
  String get myShapesRemoveBody =>
      'Sale de Mis formas. Los documentos que la usan la conservan.';

  @override
  String get myShapesNone => 'Aún no hay formas.';

  @override
  String aiRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Te quedan $count acciones de IA este mes.',
      one: 'Te queda 1 acción de IA este mes.',
      zero: 'No te quedan acciones de IA este mes.',
    );
    return '$_temp0';
  }

  @override
  String get aiSignedOut => 'Vuelve a iniciar sesión para usar la IA.';

  @override
  String aiNeedsPlus(String plan) {
    return 'La IA necesita $plan.';
  }

  @override
  String get aiLimitReached =>
      'Ya usaste todas las acciones de IA de este mes. Se renuevan el próximo mes.';

  @override
  String get aiDeclined =>
      'La IA no aceptó esta solicitud. Intenta decirlo de otra forma.';

  @override
  String get aiIncomplete =>
      'La respuesta llegó incompleta. Prueba con algo más pequeño.';

  @override
  String get aiTooLarge =>
      'Hay demasiado texto para enviar. Prueba con uno más corto.';

  @override
  String get aiSlowDown =>
      'Demasiadas solicitudes en un minuto. Espera un momento y vuelve a intentarlo.';

  @override
  String get aiBusy =>
      'La IA está ocupada en este momento. Vuelve a intentarlo en unos minutos.';

  @override
  String get aiUnavailable =>
      'La IA no está disponible en este momento. Vuelve a intentarlo más tarde.';

  @override
  String get aiNetwork =>
      'No hay conexión con el servidor. Revisa tu internet y vuelve a intentarlo.';

  @override
  String get aiBadAnswer =>
      'No se pudo usar la respuesta de la IA. Vuelve a intentarlo.';

  @override
  String aiPlanPending(String plan) {
    return 'Tu compra de $plan todavía está llegando a tu cuenta. Vuelve a intentarlo en un minuto.';
  }

  @override
  String get aiNothingToOrganize =>
      'No hay notas con texto en esta página para organizar.';

  @override
  String get aiNothingToComplete => 'Selecciona un texto para completarlo.';

  @override
  String get aiCreateTitle => 'Crear con IA';

  @override
  String get aiCreateAction => 'Crear';

  @override
  String get aiOrganizeTitle => 'Organizar con IA';

  @override
  String get aiOrganizeAction => 'Organizar';

  @override
  String get aiCompleteTitle => 'Completar con IA';

  @override
  String get aiCompleteAction => 'Seguir escribiendo';

  @override
  String get aiCreatePromptLabel => 'Describe qué dibujar';

  @override
  String get aiCreatePromptHint =>
      'Un corazón, una casa con un árbol o una app web con inicio de sesión y base de datos';

  @override
  String get aiPreparing => 'Leyendo la página…';

  @override
  String aiOrganizeSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count notas de esta página se ordenarán con títulos de sección. No se borra nada.',
      one:
          '1 nota de esta página se ordenará con títulos de sección. No se borra nada.',
    );
    return '$_temp0';
  }

  @override
  String get aiCompleteSummary =>
      'El texto seleccionado se continuará después de lo que ya dice.';

  @override
  String get aiWorking => 'La IA está trabajando en ello…';

  @override
  String aiPrivacyNote(String app) {
    return 'Lo que envías va al servicio de IA de $app para que lo responda. Revisa lo que escribe.';
  }

  @override
  String get aiTryAgain => 'Reintentar';

  @override
  String get accountProblemNetwork =>
      'No hay conexión con el servidor. Revisa tu internet y vuelve a intentarlo.';

  @override
  String get accountProblemCredentials =>
      'El correo o la contraseña no son correctos.';

  @override
  String get accountProblemEmailTaken =>
      'Ya hay una cuenta con este correo. Mejor inicia sesión.';

  @override
  String get accountProblemEmail => 'Este correo no parece correcto.';

  @override
  String accountPasswordHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Al menos $count caracteres.',
    );
    return '$_temp0';
  }

  @override
  String get accountProblemSlowDown =>
      'Demasiados intentos. Espera un momento y vuelve a intentarlo.';

  @override
  String get accountProblemSignedOut =>
      'Tu sesión terminó. Vuelve a iniciar sesión.';

  @override
  String get accountProblemUnavailable =>
      'El servidor no pudo hacerlo en este momento. Vuelve a intentarlo más tarde.';

  @override
  String get accountSignedInNotice => 'Iniciaste sesión.';

  @override
  String get accountName => 'Nombre';

  @override
  String get accountEmail => 'Correo electrónico';

  @override
  String get accountPassword => 'Contraseña';

  @override
  String get accountShowPassword => 'Mostrar contraseña';

  @override
  String get accountHidePassword => 'Ocultar contraseña';

  @override
  String accountIntro(String plan) {
    return 'Una cuenta te permite usar la IA de $plan. Tus documentos se quedan en este dispositivo.';
  }

  @override
  String get accountSignInTab => 'Iniciar sesión';

  @override
  String get accountCreateTab => 'Crear cuenta';

  @override
  String get accountSignInTitle => 'Inicia sesión';

  @override
  String get accountCreateTitle => 'Crea una cuenta';

  @override
  String get accountSignInAction => 'Iniciar sesión';

  @override
  String get accountCreateAction => 'Crear cuenta';

  @override
  String get accountDeletedNotice => 'Tu cuenta se eliminó.';

  @override
  String get accountDeleteTitle => 'Eliminar cuenta';

  @override
  String accountDeleteBody(String email) {
    return 'Se eliminan para siempre la cuenta $email, tus proyectos en la nube, sus archivos y tu lugar en los proyectos que otros comparten contigo. Los documentos de este dispositivo no se tocan.';
  }

  @override
  String accountDeleteStore(String plan) {
    return 'Eliminar la cuenta no cancela una suscripción a $plan comprada en la App Store o en Google Play. Cancélala en los ajustes de suscripciones de la tienda:';
  }

  @override
  String get accountStoreApple => 'Suscripciones de la App Store';

  @override
  String get accountStoreGoogle => 'Suscripciones de Google Play';

  @override
  String get accountDeleteAction => 'Eliminar mi cuenta';

  @override
  String get settingsAccountSection => 'Cuenta';

  @override
  String settingsAccountFooter(String plan) {
    return 'Se necesita una cuenta para la IA de $plan. Tus documentos se quedan en este dispositivo.';
  }

  @override
  String get settingsAccountSignIn => 'Inicia sesión o crea una cuenta';

  @override
  String get settingsAccountSignOut => 'Cerrar sesión';

  @override
  String get settingsAccountDelete => 'Eliminar cuenta…';

  @override
  String get plusBenefitAi => 'IA que dibuja y organiza por ti';

  @override
  String get plusBenefitAiDetail =>
      'Dibujos y diagramas a partir de una descripción, apuntes ordenados en secciones y textos que continúan';

  @override
  String get cloudSection => 'Copia en la nube';

  @override
  String get cloudStatusSynced => 'Al día';

  @override
  String get cloudStatusSyncing => 'Sincronizando…';

  @override
  String get cloudStatusOffline => 'Sin conexión';

  @override
  String cloudStatusNeedsPlus(String plan) {
    return 'Necesita $plan';
  }

  @override
  String cloudStatusTooltip(String state) {
    return 'Copia en la nube: $state';
  }

  @override
  String get cloudFooterOn =>
      'Tus documentos se copian en la nube y aparecen en tus otros dispositivos con esta cuenta. También se quedan en este dispositivo, y puedes seguir trabajando sin conexión.';

  @override
  String get cloudFooterOffline =>
      'Los cambios se guardan en este dispositivo y van a la nube cuando vuelvas a tener conexión.';

  @override
  String cloudFooterNeedsPlus(String plan) {
    return 'Con $plan, tus documentos se copian en la nube y aparecen en tus otros dispositivos. Los proyectos que otros comparten contigo se mantienen al día sin él.';
  }

  @override
  String get cloudJoin => 'Unirse a un proyecto compartido…';

  @override
  String cloudNoticeRefused(String title) {
    return 'Un cambio en «$title» no se pudo guardar en la nube y se deshizo.';
  }

  @override
  String cloudNoticeRemoved(String title) {
    return '«$title» ya no está compartido contigo. Se queda en este dispositivo.';
  }

  @override
  String cloudNoticeOwnerNeedsPlus(String title, String plan) {
    return 'Los cambios en «$title» esperan a que su dueño vuelva a tener $plan.';
  }

  @override
  String get shareMenu => 'Compartir enlace…';

  @override
  String get sendPdf => 'Enviar como PDF…';

  @override
  String get savePdf => 'Guardar como PDF…';

  @override
  String get sendCopy => 'Enviar una copia…';

  @override
  String get sendCopyDetail =>
      'Todo el documento en un archivo .formea, para editarlo en Formea. Sin cuenta.';

  @override
  String get shareIntro =>
      'Envía un enlace y trabajen juntos en el mismo documento. Todos ven los cambios.';

  @override
  String get shareSendLink => 'Compartir enlace';

  @override
  String get shareHaveAccount => 'Ya tengo una cuenta';

  @override
  String get shareMe => 'Tú';

  @override
  String shareProblemPlanPending(String plan) {
    return 'Estamos confirmando tu $plan con la tienda. Prueba en un minuto: no se te cobra otra vez.';
  }

  @override
  String get joinInvitedIntro =>
      'Te invitaron a un documento compartido. Únete para abrirlo y ver sus cambios al instante.';

  @override
  String get shareUnnamed => 'Alguien';

  @override
  String get shareTitle => 'Compartir';

  @override
  String shareNeedsPlus(String plan) {
    return 'Compartir tus documentos necesita $plan. Unirte a proyectos que otros comparten es gratis.';
  }

  @override
  String get shareRoleEdit => 'Puede editar';

  @override
  String get shareRoleView => 'Puede ver';

  @override
  String get shareRoleOwner => 'Dueño';

  @override
  String get shareCopyLink => 'Copiar enlace';

  @override
  String get shareLinkCopied => 'Enlace copiado.';

  @override
  String get shareLinkFooter =>
      'Cualquiera con el enlace puede unirse, gratis. Sirve 7 días y hasta para 10 personas.';

  @override
  String get shareRevoke => 'Desactivar enlaces';

  @override
  String get shareRevoked =>
      'Enlaces desactivados. Quienes ya entraron se quedan.';

  @override
  String get sharePeopleSection => 'Personas';

  @override
  String shareYou(String name) {
    return '$name (tú)';
  }

  @override
  String shareRemoveTitle(String name) {
    return '¿Quitar a $name?';
  }

  @override
  String get shareRemoveBody =>
      'Conserva la copia en su dispositivo, pero deja de ver los cambios.';

  @override
  String get shareRemoveAction => 'Quitar';

  @override
  String get shareViewOnly =>
      'Puedes ver este proyecto. Su dueño puede dejarte editarlo.';

  @override
  String get shareLeave => 'Salir del proyecto';

  @override
  String get shareLeaveTitle => '¿Salir de este proyecto?';

  @override
  String get shareLeaveBody =>
      'El documento se queda en este dispositivo, sin los cambios que otros hagan desde ahora.';

  @override
  String get shareDelete => 'Eliminar copia en la nube';

  @override
  String get shareDeleteTitle => '¿Eliminar la copia en la nube?';

  @override
  String get shareDeleteBody =>
      'El proyecto y sus archivos salen de la nube para todos. El documento se queda en este dispositivo, y en los suyos.';

  @override
  String get shareDeleteAction => 'Eliminar';

  @override
  String get shareProblemNetwork =>
      'No se puede llegar a la nube. Vuelve a intentarlo cuando tengas conexión.';

  @override
  String shareProblemOwnerNeedsPlus(String plan) {
    return 'Su dueño necesita $plan para que otros se unan.';
  }

  @override
  String get shareProblemNotOwner =>
      'Solo el dueño del proyecto puede hacer eso.';

  @override
  String get shareProblemBadLink => 'Eso no es un enlace de invitación.';

  @override
  String get shareProblemExpired => 'Ese enlace venció o se desactivó.';

  @override
  String get shareProblemFull => 'Este proyecto llegó a su límite.';

  @override
  String get joinTitle => 'Unirse a un proyecto';

  @override
  String get joinIntro => 'Pega el enlace de invitación que te enviaron.';

  @override
  String get joinField => 'Enlace de invitación';

  @override
  String get joinAction => 'Unirse';

  @override
  String get joinDone =>
      'Te uniste. El documento aparece en tu biblioteca en un momento.';

  @override
  String get plusBenefitCloud => 'Copia en la nube en todos tus dispositivos';

  @override
  String get plusBenefitCloudDetail =>
      'Tus documentos, con sus PDF, imágenes y grabaciones, al día en todas partes';

  @override
  String get plusBenefitShare => 'Compartir con un enlace';

  @override
  String get plusBenefitShareDetail => 'Invita a ver o editar; entran gratis';

  @override
  String get aiBarLabel => 'IA';

  @override
  String get aiBarTooltip => 'Pedir a la IA';

  @override
  String plusGet(String plan) {
    return 'Obtener $plan';
  }

  @override
  String get settingsHelpSection => 'Ayuda';

  @override
  String get feedbackMenu => 'Enviar comentarios';

  @override
  String get feedbackTitle => 'Enviar comentarios';

  @override
  String get feedbackKindLabel => '¿De qué se trata?';

  @override
  String get feedbackKindBug => 'Error';

  @override
  String get feedbackKindIdea => 'Idea';

  @override
  String get feedbackKindOther => 'Otro';

  @override
  String get feedbackTextLabel => 'Tu mensaje';

  @override
  String get feedbackPlaceholderBug => '¿Qué pasó y qué esperabas que pasara?';

  @override
  String get feedbackPlaceholderIdea => '¿Qué te gustaría poder hacer?';

  @override
  String get feedbackPlaceholderOther => 'Cuéntanos lo que quieras.';

  @override
  String get feedbackSentAlong =>
      'Con tu mensaje enviamos la versión de la app, la plataforma y el idioma. Nada más sobre ti.';

  @override
  String get feedbackSentAlongSignedIn =>
      'Con tu mensaje enviamos la versión de la app, la plataforma, el idioma y tu cuenta, para saber que es tuyo.';

  @override
  String get feedbackSend => 'Enviar';

  @override
  String get feedbackRetry => 'Reintentar';

  @override
  String get feedbackThanks => '¡Gracias! Leemos todos los mensajes.';

  @override
  String get feedbackErrorSlowDown =>
      'Enviaste varios mensajes en poco tiempo. Inténtalo más tarde.';

  @override
  String get feedbackErrorNetwork =>
      'No se pudo conectar con el servidor. Revisa tu conexión y vuelve a intentarlo.';

  @override
  String get feedbackErrorUnavailable =>
      'No se pudo enviar el mensaje ahora. Vuelve a intentarlo en un momento.';

  @override
  String get feedbackErrorText => 'El mensaje está vacío o es demasiado largo.';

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
    return 'Ahorra $percent %';
  }

  @override
  String plusPerMonthEquivalent(String price) {
    return 'Equivale a $price al mes';
  }

  @override
  String plusStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Empezar $days días gratis',
      one: 'Empezar $days día gratis',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenYearly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Gratis $days días, luego $price al año. Cancela cuando quieras.',
      one: 'Gratis $days día, luego $price al año. Cancela cuando quieras.',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenMonthly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Gratis $days días, luego $price al mes. Cancela cuando quieras.',
      one: 'Gratis $days día, luego $price al mes. Cancela cuando quieras.',
    );
    return '$_temp0';
  }

  @override
  String get plusLifetimeNote => 'Un solo pago. Tuyo para siempre.';

  @override
  String get plusTermsOfUse => 'Términos de uso';

  @override
  String get plusPrivacyPolicy => 'Política de privacidad';

  @override
  String plusReasonCloud(String plan) {
    return 'La copia en la nube es parte de $plan';
  }

  @override
  String get welcomeSkip => 'Omitir';

  @override
  String get welcomeNext => 'Siguiente';

  @override
  String get welcomeStart => 'Empezar';

  @override
  String welcomePageOf(int page, int count) {
    return 'Página $page de $count';
  }

  @override
  String get welcomeToolsTitle =>
      'Apuntes, pizarra y diagramas en un solo lugar';

  @override
  String get welcomeToolsBody =>
      'Cuadernos a mano, una pizarra libre y diagramas de ingeniería, en la misma app.';

  @override
  String get welcomeYoursTitle => 'Tus documentos son tuyos';

  @override
  String get welcomeYoursUnlimited => 'Sin límite y gratis en este dispositivo';

  @override
  String get welcomeYoursExport => 'PDF y todas las exportaciones incluidas';

  @override
  String get welcomeYoursNoAccount => 'No necesitas una cuenta';

  @override
  String welcomePlusTitleTrial(String plan) {
    return 'Prueba $plan gratis';
  }

  @override
  String welcomePlusTitle(String plan) {
    return 'Hay más con $plan';
  }

  @override
  String get welcomePlusTemplates => 'Plantillas, papeles y portadas';

  @override
  String get welcomePlusNote => 'Es opcional. Todo lo demás sigue gratis.';

  @override
  String get welcomeSeePlan => 'Ver el plan';

  @override
  String get welcomeContinueFree => 'Seguir gratis';

  @override
  String backupNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tus $count documentos viven solo en este dispositivo',
      one: 'Tu $count documento vive solo en este dispositivo',
    );
    return '$_temp0';
  }

  @override
  String get backupNudgeBody =>
      'Guarda gratis una copia de todos en un solo archivo, sin cuenta.';

  @override
  String backupNudgeCloud(String plan) {
    return 'Copia en la nube con $plan';
  }

  @override
  String get backupNudgeDismiss => 'No volver a mostrar';

  @override
  String get cmdExportVideo => 'Video…';

  @override
  String get videoTitle => 'Exportar video';

  @override
  String get videoFormat => 'Formato';

  @override
  String get videoFormatVertical => 'Vertical';

  @override
  String get videoFormatHorizontal => 'Horizontal';

  @override
  String get videoFormatSquare => 'Cuadrado';

  @override
  String get videoLength => 'Duración';

  @override
  String videoSeconds(int count) {
    return '$count s';
  }

  @override
  String videoMinutes(int count) {
    return '$count min';
  }

  @override
  String get videoHand => 'Mano';

  @override
  String get videoHandHand => 'Mano';

  @override
  String get videoHandPen => 'Sin mano';

  @override
  String get videoHandNone => 'Nada';

  @override
  String videoWatermark(String app) {
    return 'Hecho con $app';
  }

  @override
  String videoFreeNote(int seconds, String mark, String plan) {
    return 'Videos gratis: hasta $seconds s en 720p, en la pizarra blanca, con un pequeño «$mark». Prueba todo en la vista previa; $plan lo crea en 1080p y sin la marca.';
  }

  @override
  String get videoEmpty =>
      'Esta página está vacía; todavía no hay nada que dibujar.';

  @override
  String get videoMake => 'Crear video';

  @override
  String videoWorking(int percent) {
    return 'Creando el video… $percent %';
  }

  @override
  String get videoDone => 'Tu video está listo.';

  @override
  String get videoShare => 'Compartir';

  @override
  String get videoSave => 'Guardar…';

  @override
  String get videoSaveToPhotos => 'Guardar en Fotos';

  @override
  String get videoSavedToPhotos => 'Guardado en Fotos.';

  @override
  String get videoPhotosFailed =>
      'No se pudo guardar el video en Fotos. Revisa en Ajustes que la app pueda agregar fotos.';

  @override
  String get videoFailed => 'No se pudo crear el video en este dispositivo.';

  @override
  String get videoRetry => 'Reintentar';

  @override
  String get videoBoard => 'Pizarra';

  @override
  String get videoBoardWhite => 'Blanca';

  @override
  String get videoBoardChalk => 'Tiza';

  @override
  String get videoBoardGlass => 'Cristal';

  @override
  String get videoBoardGreen => 'Pantalla verde';

  @override
  String get videoBoardGreenHint =>
      'Un fondo verde liso, para poner el dibujo sobre otro video en tu editor.';

  @override
  String get videoTool => 'Herramienta';

  @override
  String get videoToolPen => 'Pluma';

  @override
  String get videoToolMarker => 'Marcador';

  @override
  String get videoToolChalk => 'Tiza';

  @override
  String get videoToolPencil => 'Lápiz';

  @override
  String get videoSkin => 'Tono de piel';

  @override
  String videoSkinTone(int number) {
    return 'Tono de piel $number';
  }

  @override
  String get videoSleeve => 'Manga';

  @override
  String videoSleeveColor(int number) {
    return 'Manga $number';
  }

  @override
  String get videoSleeveNone => 'Sin manga';

  @override
  String get videoLeftHanded => 'Mano izquierda';

  @override
  String get videoPages => 'Páginas';

  @override
  String get videoPagesCurrent => 'Esta página';

  @override
  String get videoPagesAll => 'Todas las páginas';

  @override
  String get videoClean => 'Quitar marca de agua';

  @override
  String get videoPlanChalk =>
      'Tu video en la pizarra de tiza y sin marca de agua';

  @override
  String get videoPlanGlass =>
      'Tu video en la pizarra de cristal y sin marca de agua';

  @override
  String get videoPlanGreen => 'Tu video en pantalla verde y sin marca de agua';

  @override
  String get videoPlanHand =>
      'Tu video con la mano que elegiste y sin marca de agua';

  @override
  String get videoPlanPages =>
      'Tu video con todas las páginas y sin marca de agua';

  @override
  String videoPlanLength(String length) {
    return 'Tu video de $length y sin marca de agua';
  }

  @override
  String get videoPlanClean => 'Tu video en 1080p y sin marca de agua';

  @override
  String get videoPlanFree => 'Crearlo con las opciones gratis';

  @override
  String get videoKeepEditing =>
      'Sigue editando en CapCut o en cualquier editor';

  @override
  String get videoAgain => 'Cambiar opciones';

  @override
  String plusReasonVideo(String plan) {
    return 'Todas las pizarras y manos, videos más largos y sin marca de agua son parte de $plan';
  }

  @override
  String get plusBenefitVideo => 'Videos a tu manera, sin marca de agua';

  @override
  String get plusBenefitVideoDetail =>
      'Pizarra de tiza, cristal y pantalla verde, todas las manos, todas las páginas, hasta 3 min en 1080p';

  @override
  String get settingsDeviceAccount => 'Cuenta de este dispositivo';

  @override
  String settingsDeviceAccountDetail(String plan) {
    return 'Agrega tu correo para usar $plan en tus otros dispositivos';
  }

  @override
  String get settingsDeviceAccountAddEmail => 'Agregar tu correo';

  @override
  String settingsDeviceAccountFooter(String plan) {
    return 'Si entras con una cuenta que ya tienes, toca Restaurar compras para llevar $plan contigo.';
  }

  @override
  String get accountDeleteBodyDevice =>
      'La cuenta de este dispositivo, tus proyectos en la nube, sus archivos y tu lugar en los proyectos que te compartieron se eliminan para siempre. Los documentos de este dispositivo no se tocan.';

  @override
  String get settingsPlusDetailAi =>
      'IA que dibuja, todos los papeles y plantillas, y más';

  @override
  String get settingsPlusDetail =>
      'Todos los papeles, portadas y plantillas, y más';

  @override
  String plusWelcomeTitle(String plan) {
    return 'Ya tienes $plan';
  }

  @override
  String get plusWelcomeBody => 'Todo esto ya está abierto para ti.';

  @override
  String get plusWelcomeStart => 'Empezar';

  @override
  String get plusTryIt => 'Probar';

  @override
  String plusOwnedTitle(String plan) {
    return 'Tu $plan';
  }

  @override
  String get plusOwnedManage => 'Gestionar suscripción';

  @override
  String get plusOwnedOpenPage => 'Abrir la página de la suscripción';

  @override
  String get plusOwnedRenews =>
      'Tu suscripción se renueva sola. Cámbiala o cancélala cuando quieras.';

  @override
  String get plusOwnedLifetime => 'Tuyo para siempre, sin renovaciones.';

  @override
  String get settingsPlusOwnedDetail => 'Todo está desbloqueado';

  @override
  String packDownloadUsageBy(String owner) {
    return 'Lo que dice $owner sobre estos iconos';
  }

  @override
  String packDownloadOwnerPage(String owner) {
    return 'Abrir la página de $owner';
  }

  @override
  String get packDownloadAdd => 'Descargar y agregar';

  @override
  String get packDownloadUpdate => 'Descargar y actualizar';

  @override
  String packDownloadFrom(String owner) {
    return 'El zip llega directamente de $owner a este dispositivo y se borra en cuanto se crea la biblioteca.';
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

    return 'Descargando… $doneString de $totalString MB';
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

    return 'Descargando zip $file de $files… $doneString de $totalString MB';
  }

  @override
  String packDownloadProgressNoSize(double done) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);

    return 'Descargando… $doneString MB';
  }

  @override
  String get packDownloadCancel => 'Cancelar';

  @override
  String get packDownloadCancelled => 'Descarga detenida. No se agregó nada.';

  @override
  String packDownloadFailed(String owner) {
    return 'No se pudo descargar desde $owner o la descarga se cortó. Revisa la conexión y vuelve a intentarlo.';
  }

  @override
  String packDownloadUnexpected(String owner) {
    return 'Lo que llegó de $owner no es su descarga de iconos; puede que la hayan movido. Abre su página, descarga el zip y usa «Ya tengo el zip».';
  }

  @override
  String get packDownloadHaveZip => 'Ya tengo el zip';

  @override
  String get accountContinueApple => 'Continuar con Apple';

  @override
  String get accountContinueGoogle => 'Continuar con Google';

  @override
  String get accountContinueEmail => 'Continuar con correo';

  @override
  String get accountSocialEmailTaken =>
      'Este correo ya tiene una cuenta. Continúa con correo e inicia sesión con su contraseña.';

  @override
  String accountSocialFailed(String provider) {
    return 'No se pudo iniciar sesión con $provider. Vuelve a intentarlo.';
  }

  @override
  String plusWebBody(String plan, String app) {
    return '$plan se compra en la app de $app para teléfono, tableta o computador. Inicia sesión aquí con la cuenta que usas allí y también funciona en tu navegador.';
  }

  @override
  String get plusWebSignIn => '¿Ya tienes la suscripción? Inicia sesión';

  @override
  String get plusWebCheck => 'Revisar mi plan otra vez';

  @override
  String plusWebNotYet(String plan) {
    return 'Esta cuenta todavía no tiene $plan.';
  }

  @override
  String get plusWebPricing => 'Planes y precios';

  @override
  String get plusWebDownload => 'Descargar la app';

  @override
  String get accountStaySignedIn => 'Mantener la sesión en este navegador';

  @override
  String get accountStaySignedInHint =>
      'Apágalo en un computador compartido: al cerrar la pestaña se cierra la sesión.';

  @override
  String tabElsewhereTitle(String app) {
    return '$app está abierta en otra pestaña';
  }

  @override
  String get tabElsewhereBody =>
      'Tus documentos se guardan en este navegador, y solo una pestaña a la vez trabaja con ellos para que nada se sobrescriba.';

  @override
  String tabElsewhereUseHere(String app) {
    return 'Usar $app aquí';
  }

  @override
  String get cmdInsertMermaid => 'Diagrama Mermaid…';

  @override
  String get mermaidTitle => 'Diagrama Mermaid';

  @override
  String get mermaidFieldLabel => 'Texto en Mermaid';

  @override
  String get mermaidFieldHint =>
      'flowchart TD\n  A[Inicio] --> B(Revisar)\n  B -->|Bien| C[Hecho]';

  @override
  String get mermaidPaste => 'Pegar';

  @override
  String get mermaidInsert => 'Insertar diagrama';

  @override
  String mermaidElements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String mermaidLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conexiones',
      one: '1 conexión',
      zero: 'sin conexiones',
    );
    return '$_temp0';
  }

  @override
  String mermaidReady(String elements, String links) {
    return '$elements, $links. Quedan como formas que puedes mover y editar.';
  }

  @override
  String mermaidNotDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Estas $count líneas no saldrán en el dibujo:',
      one: 'Esta línea no saldrá en el dibujo:',
    );
    return '$_temp0';
  }

  @override
  String mermaidNotDrawnLine(int line, String text) {
    return 'Línea $line: $text';
  }

  @override
  String mermaidNotDrawnMore(int count) {
    return 'y $count más';
  }

  @override
  String get mermaidNote =>
      'Se lee en este dispositivo: sin cuenta, sin plan y sin internet. Diagramas de flujo, de estados, de secuencia, de clases y de entidades.';

  @override
  String mermaidTooLong(int max) {
    return 'El texto es demasiado largo: el límite es de $max caracteres.';
  }

  @override
  String mermaidUnsupportedKind(String kind) {
    return 'Los diagramas «$kind» todavía no se pueden leer. Los de flujo, estados, secuencia, clases y entidades, sí.';
  }

  @override
  String get mermaidNoHeader =>
      'Empieza por el tipo de diagrama: «flowchart TD», «stateDiagram-v2», «sequenceDiagram», «classDiagram» o «erDiagram».';

  @override
  String mermaidSyntax(int line, String part) {
    return 'Línea $line: no se entiende «$part».';
  }

  @override
  String mermaidUnsupported(int line) {
    return 'Línea $line: esta parte de Mermaid todavía no se puede dibujar.';
  }

  @override
  String mermaidGroupLink(int line, String name) {
    return 'Línea $line: no se puede conectar con «$name» entero. Conecta con uno de los elementos que tiene dentro.';
  }

  @override
  String mermaidUnclosed(int line, String name) {
    return 'Línea $line: «$name» no se cierra.';
  }

  @override
  String mermaidTooMany(int nodes, int links) {
    return 'Es demasiado grande: máximo $nodes elementos y $links conexiones.';
  }

  @override
  String get mermaidNoNodes => 'Todavía no hay nada que dibujar.';
}
