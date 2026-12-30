// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppL10nIt extends AppL10n {
  AppL10nIt([String locale = 'it']) : super(locale);

  @override
  String get homeBoardHint => 'Note adesive';

  @override
  String get homeDiagramHint => 'Flowchart, UML';

  @override
  String get homeSketchHint => 'Disegno libero';

  @override
  String get homeNotebookHint => 'Appunti a mano';

  @override
  String get homeTemplates => 'Parti da un modello';

  @override
  String get homeRecent => 'Recenti';

  @override
  String get homeFavorites => 'Preferiti';

  @override
  String get homeTrash => 'Cestino';

  @override
  String get homeEmpty =>
      'Scegli una scheda qui sopra per creare il tuo primo documento.';

  @override
  String get homeSearch => 'Cerca nei documenti';

  @override
  String homeNoMatch(String query) {
    return 'Nessun risultato per “$query”.';
  }

  @override
  String get homeInside => 'Nei tuoi documenti';

  @override
  String get homeInsideReading => 'Ricerca nei tuoi documenti…';

  @override
  String get homeInsideHandwriting =>
      'Sto ancora leggendo la scrittura a mano…';

  @override
  String homeInsideMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Altre $count pagine',
      one: 'Un\'altra pagina',
    );
    return '$_temp0';
  }

  @override
  String homeTrashNote(int days) {
    return 'I documenti nel cestino vengono eliminati dopo $days giorni.';
  }

  @override
  String get homeTrashEmpty => 'Il cestino è vuoto.';

  @override
  String get homeBack => 'Torna ai documenti';

  @override
  String get homeQuickPage => 'Pagina rapida';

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
    return 'Crea qualcosa ora e finirà in $name.';
  }

  @override
  String get homeSubjects => 'Materie';

  @override
  String get homeAllDocuments => 'Tutti';

  @override
  String get subjectAdd => 'Aggiungi materia';

  @override
  String get subjectNewTitle => 'Nuova materia';

  @override
  String get subjectEditTitle => 'Modifica materia';

  @override
  String get subjectNameLabel => 'Nome';

  @override
  String get subjectNameHint => 'Matematica, Storia, Chimica…';

  @override
  String get subjectColorLabel => 'Colore';

  @override
  String get subjectIconLabel => 'Icona';

  @override
  String get subjectCreate => 'Aggiungi';

  @override
  String get subjectSave => 'Salva';

  @override
  String get subjectRename => 'Rinomina…';

  @override
  String get subjectRecolor => 'Cambia colore…';

  @override
  String get subjectChangeIcon => 'Cambia icona…';

  @override
  String get subjectDelete => 'Elimina materia…';

  @override
  String subjectDeleteTitle(String name) {
    return 'Eliminare “$name”?';
  }

  @override
  String get subjectDeleteBody =>
      'I suoi documenti non vengono eliminati e restano in Tutti.';

  @override
  String get subjectDeleteAction => 'Elimina';

  @override
  String get subjectIconBook => 'Lettura';

  @override
  String get subjectIconCalculator => 'Matematica';

  @override
  String get subjectIconFlask => 'Chimica';

  @override
  String get subjectIconAtom => 'Fisica';

  @override
  String get subjectIconLeaf => 'Biologia';

  @override
  String get subjectIconGlobe => 'Geografia';

  @override
  String get subjectIconLandmark => 'Storia';

  @override
  String get subjectIconLanguages => 'Lingue';

  @override
  String get subjectIconPalette => 'Arte';

  @override
  String get subjectIconMusic => 'Musica';

  @override
  String get subjectIconCode => 'Informatica';

  @override
  String get subjectIconDumbbell => 'Sport';

  @override
  String get entryMoveToSubject => 'Sposta nella materia';

  @override
  String get entryNoSubject => 'Nessuna materia';

  @override
  String get entryNewSubject => 'Nuova materia…';

  @override
  String get entryOpen => 'Apri';

  @override
  String get entryRename => 'Rinomina…';

  @override
  String get entryDuplicate => 'Duplica';

  @override
  String get entryFavorite => 'Aggiungi ai preferiti';

  @override
  String get entryUnfavorite => 'Rimuovi dai preferiti';

  @override
  String get entryTrash => 'Sposta nel cestino';

  @override
  String get entryRestore => 'Ripristina';

  @override
  String get entryDelete => 'Elimina per sempre';

  @override
  String get entryActions => 'Altre azioni';

  @override
  String get editedJustNow => 'Modificato ora';

  @override
  String editedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuti fa',
      one: '1 minuto fa',
    );
    return 'Modificato $_temp0';
  }

  @override
  String editedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ore fa',
      one: '1 ora fa',
    );
    return 'Modificato $_temp0';
  }

  @override
  String get editedYesterday => 'Modificato ieri';

  @override
  String editedOn(String date) {
    return 'Modificato: $date';
  }

  @override
  String get untitled => 'Senza titolo';

  @override
  String copyOf(String title) {
    return '$title copia';
  }

  @override
  String get defaultPageName => 'Pagina 1';

  @override
  String get defaultLayerName => 'Livello 1';

  @override
  String get cmdNew => 'Nuovo';

  @override
  String get cmdOpen => 'Apri…';

  @override
  String get cmdSave => 'Salva';

  @override
  String get cmdSaveAs => 'Salva con nome…';

  @override
  String get cmdClose => 'Chiudi';

  @override
  String get cmdImportDrawio => 'Importa draw.io…';

  @override
  String get cmdImportPdf => 'Importa PDF…';

  @override
  String get cmdVersions => 'Versioni precedenti';

  @override
  String get versionsEmpty =>
      'Le versioni precedenti di questo documento appaiono qui mentre lavori.';

  @override
  String get versionsFooter =>
      'Conservate solo su questo dispositivo. Quando manca spazio, le più vecchie vanno via per prime.';

  @override
  String versionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagine',
      one: '1 pagina',
    );
    return '$_temp0';
  }

  @override
  String get versionRestoreMessage =>
      'Se torni indietro, il documento com’è ora resta in questo elenco.';

  @override
  String get versionRestore => 'Torna a questa versione';

  @override
  String get versionOpenCopy => 'Apri come copia';

  @override
  String get versionFailed =>
      'Impossibile aprire quella versione. Il documento non è cambiato.';

  @override
  String get cmdFind => 'Trova…';

  @override
  String get cmdPresent => 'Presenta';

  @override
  String importedPageName(int number) {
    return 'Pagina $number';
  }

  @override
  String get cmdInsertImage => 'Immagine…';

  @override
  String get cmdHome => 'Home';

  @override
  String get cmdSettings => 'Impostazioni…';

  @override
  String cmdAbout(String appName) {
    return 'Informazioni su $appName';
  }

  @override
  String get menuFile => 'File';

  @override
  String get menuEdit => 'Modifica';

  @override
  String get menuInsert => 'Inserisci';

  @override
  String get menuArrange => 'Disponi';

  @override
  String get menuView => 'Vista';

  @override
  String get menuWindow => 'Finestra';

  @override
  String get menuHelp => 'Aiuto';

  @override
  String get menuOpenRecent => 'Apri recenti';

  @override
  String get menuNoRecent => 'Nessun file recente';

  @override
  String get menuExport => 'Esporta';

  @override
  String get exportEditable => 'Modificabile in Formea';

  @override
  String get exportEditableDetail =>
      'Conserva nell’immagine anche il documento, compreso ciò che è coperto.';

  @override
  String get exportDrawioDetail =>
      'Tutte le pagine, da continuare lì. La scrittura a mano va come immagine.';

  @override
  String get menuButton => 'Menu';

  @override
  String tabClose(String title) {
    return 'Chiudi $title';
  }

  @override
  String get tabUnsaved => 'Non ancora salvato';

  @override
  String get statusSaving => 'Salvataggio…';

  @override
  String bannerSaveFailed(String title) {
    return 'Impossibile salvare “$title”. Le tue modifiche sono ancora qui.';
  }

  @override
  String get bannerRetry => 'Riprova';

  @override
  String get bannerSaveCopy => 'Salva una copia…';

  @override
  String get renameTitle => 'Rinomina';

  @override
  String get renameLabel => 'Titolo';

  @override
  String get renameConfirm => 'Rinomina';

  @override
  String get dialogCancel => 'Annulla';

  @override
  String get deleteForeverTitle => 'Eliminare per sempre?';

  @override
  String deleteForeverBody(String name) {
    return '“$name” verrà eliminato e non potrà essere recuperato.';
  }

  @override
  String get deleteForeverAction => 'Elimina';

  @override
  String get importTitle => 'Importare un file draw.io?';

  @override
  String importBody(String name) {
    return '“$name” è un diagramma draw.io. Vuoi importarlo come nuovo documento?';
  }

  @override
  String get importAction => 'Importa';

  @override
  String get importWarningsTitle => 'Importato con differenze';

  @override
  String get importKeptNote =>
      'Ciò che non modifichi torna in draw.io com’era, anche quello che qui non si vede.';

  @override
  String get importWarningsIntro =>
      'Alcuni elementi sono diversi dall’originale:';

  @override
  String get importWarningsOk => 'OK';

  @override
  String importSummaryTitle(int imported, int total) {
    return '$imported file importati su $total';
  }

  @override
  String get importSummaryWhere => 'I file importati sono nella tua libreria.';

  @override
  String get warnUnknownShape =>
      'Forme senza equivalente, disegnate come rettangoli';

  @override
  String get warnApproximatedShape =>
      'Forme disegnate con l’equivalente più simile';

  @override
  String get warnUnsupportedStyle => 'Impostazioni di stile semplificate';

  @override
  String get warnUnsupportedArrow =>
      'Punte di freccia sostituite con la più simile';

  @override
  String get warnUnresolvedEndpoint =>
      'Estremità di connettori rimaste scollegate';

  @override
  String get warnDroppedLink =>
      'Link che non sono indirizzi web e qui non si aprono';

  @override
  String get warnExternalImage => 'Immagini dal web, sostituite da segnaposto';

  @override
  String get warnUnreadableImage => 'Immagini impossibili da leggere';

  @override
  String get warnMisplacedCell => 'Elementi spostati nel primo livello';

  @override
  String get warnDroppedContent => 'Contenuti che qui non vengono mostrati';

  @override
  String get warnHiddenContent =>
      'Nascosti nell’originale: restano nascosti, ma sono nelle copie che invii';

  @override
  String get warnUnreadablePage =>
      'Pagine impossibili da leggere, importate vuote';

  @override
  String openLinkTitle(String site) {
    return 'Aprire $site nel browser?';
  }

  @override
  String get openLinkAction => 'Apri';

  @override
  String get warnMissingIcons =>
      'Icone mostrate come riquadri finché non aggiungi la loro libreria';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsAppearance => 'Aspetto';

  @override
  String get themeSystem => 'Come il sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get languageSystem => 'Come il sistema';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get settingsNewDocuments => 'Tipo dei nuovi documenti';

  @override
  String get settingsPen => 'Disegna solo con la penna';

  @override
  String get settingsPenHint =>
      'Quando usi una penna, le dita spostano la lavagna e selezionano invece di disegnare.';

  @override
  String get settingsRest => 'Appoggiare la mano mentre scrivi';

  @override
  String get settingsRestHint =>
      'Per il dito o una penna senza batteria. Con la penna o la gomma in mano conta un solo tocco, quindi puoi appoggiare la mano sullo schermo. Per spostare la pagina scegli prima Seleziona.';

  @override
  String get settingsHold => 'Disegna e tieni premuto';

  @override
  String get settingsHoldHint =>
      'Fermati un attimo alla fine del tratto e la linea o la forma tracciata a mano diventa precisa.';

  @override
  String get settingsScribble => 'Scarabocchia per cancellare';

  @override
  String get settingsScribbleHint =>
      'Passa la penna avanti e indietro su ciò che hai scritto e sparisce. La matita e l’evidenziatore non cancellano mai.';

  @override
  String get backupSection => 'Backup';

  @override
  String get backupAll => 'Salva tutto in un backup…';

  @override
  String get backupRestore => 'Ripristina un backup…';

  @override
  String get backupHint =>
      'Tutti i documenti in un solo file, che conservi dove vuoi. Gratis e senza account. Il ripristino aggiunge soltanto: niente di ciò che hai qui viene sostituito o eliminato. Non include le versioni precedenti.';

  @override
  String get backupBusy => 'In corso…';

  @override
  String get backupDone => 'Backup salvato';

  @override
  String backupCount(int count) {
    return 'Documenti nel backup: $count';
  }

  @override
  String backupLeftOut(int count) {
    return 'Non leggibili e quindi assenti: $count';
  }

  @override
  String get restoreDone => 'Backup ripristinato';

  @override
  String restoreAdded(int count) {
    return 'Documenti aggiunti: $count';
  }

  @override
  String restoreAlready(int count) {
    return 'Già presenti, identici: $count';
  }

  @override
  String restoreLeftOut(int count) {
    return 'Non è stato possibile aggiungere: $count';
  }

  @override
  String restoreNotABackup(String name) {
    return 'In “$name” non ci sono documenti di Formea.';
  }

  @override
  String get backupFailed =>
      'Non ha funzionato. Controlla che ci sia spazio libero e riprova.';

  @override
  String get settingsDone => 'Fine';

  @override
  String get aboutBody =>
      'Lavagne e diagrammi su uno spazio senza limiti. Non serve un account: i tuoi documenti restano su questo dispositivo.';

  @override
  String noticeSaveFailed(String title) {
    return 'Impossibile salvare “$title”.';
  }

  @override
  String noticeNotABoardFile(String name) {
    return '“$name” non è un documento che questa app può aprire.';
  }

  @override
  String noticeCorruptFile(String name) {
    return '“$name” è danneggiato e non può essere aperto.';
  }

  @override
  String noticeNeedsNewerApp(String name) {
    return '“$name” è stato creato con una versione più recente. Aggiorna l’app per aprirlo.';
  }

  @override
  String noticeUnreadableFile(String name) {
    return 'Impossibile leggere “$name”. Potrebbe essere stato spostato o eliminato.';
  }

  @override
  String noticeNotDrawio(String name) {
    return '“$name” non è un diagramma draw.io.';
  }

  @override
  String noticePictureOnly(String name) {
    return '“$name” è solo un’immagine: è stata salvata senza il documento al suo interno.';
  }

  @override
  String noticeMalformedDrawio(String name) {
    return '“$name” è danneggiato e non può essere importato.';
  }

  @override
  String noticeDrawioTooLarge(String name) {
    return '“$name” è troppo grande per essere importato.';
  }

  @override
  String noticePdfUnreadable(String name) {
    return 'Impossibile aprire il PDF “$name”.';
  }

  @override
  String noticePdfPassword(String name) {
    return 'Il PDF “$name” è protetto da password. Rimuovila e importalo di nuovo.';
  }

  @override
  String noticePdfTooLarge(String name) {
    return 'Il PDF “$name” è troppo grande per essere importato.';
  }

  @override
  String get noticeExported => 'Esportato.';

  @override
  String get noticeExportFailed => 'Esportazione non riuscita.';

  @override
  String get noticeUndoPartial => 'Impossibile annullare alcune modifiche.';

  @override
  String get noticeRedoPartial => 'Impossibile ripristinare alcune modifiche.';

  @override
  String get noticeRestHand =>
      'Puoi appoggiare la mano sullo schermo mentre scrivi.';

  @override
  String get noticeRestHandAction => 'Attiva';

  @override
  String get presentKeepTitle => 'Vuoi tenere quello che hai scritto?';

  @override
  String get presentKeepVersions =>
      'Se lo scarti, resta in «Versioni precedenti».';

  @override
  String get presentKeepUndo => 'Se lo scarti, Annulla lo recupera.';

  @override
  String get presentKeep => 'Tieni';

  @override
  String get presentDiscard => 'Scarta ciò che ho scritto';

  @override
  String outsideUnsupported(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile aggiungere $count elementi.',
      one: 'Impossibile aggiungere 1 elemento.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnreadableImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile leggere $count immagini.',
      one: 'Impossibile leggere 1 immagine.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnconvertedImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count immagini sono in un formato che questo dispositivo non può convertire.',
      one:
          '1 immagine è in un formato che questo dispositivo non può convertire.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideImageTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count immagini sono troppo grandi.',
      one: '1 immagine è troppo grande.',
    );
    return '$_temp0';
  }

  @override
  String get outsidePasteTooLarge =>
      'Troppi contenuti in una volta: una parte è stata esclusa.';

  @override
  String outsideTooManyPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count immagini escluse: troppe in una volta.',
      one: '1 immagine esclusa: troppe in una volta.',
    );
    return '$_temp0';
  }

  @override
  String get outsideTextTruncated =>
      'Il testo era troppo lungo ed è stato tagliato.';

  @override
  String get outsideNewerClipboard =>
      'Contenuto copiato da una versione più recente: non può essere incollato qui.';

  @override
  String outsideFailed(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile aggiungere $count elementi per un problema dell’app.',
      one: 'Impossibile aggiungere 1 elemento per un problema dell’app.',
    );
    return '$_temp0 $detail';
  }

  @override
  String get tplClassDiagram => 'Diagramma delle classi';

  @override
  String get tplSequence => 'Sequenza';

  @override
  String get tplFlowchart => 'Diagramma di flusso';

  @override
  String get tplClientServer => 'Client e server';

  @override
  String get tplErModel => 'Modello dei dati';

  @override
  String get tplNetwork => 'Rete';

  @override
  String get tplCircuit => 'Circuito';

  @override
  String get tplBrainstorm => 'Brainstorming';

  @override
  String get tplKanban => 'Bacheca attività';

  @override
  String get tplRetrospective => 'Retrospettiva';

  @override
  String get tplClassEntity => 'Entità';

  @override
  String get tplClassEntityBody => '+ id: Id\n+ creato: Data';

  @override
  String get tplClassUser => 'Utente';

  @override
  String get tplClassUserBody =>
      '+ nome: Testo\n+ email: Testo\n---\n+ creaOrdine()';

  @override
  String get tplClassOrder => 'Ordine';

  @override
  String get tplClassOrderBody =>
      '+ totale: Numero\n+ stato: Testo\n---\n+ paga()';

  @override
  String get tplClassPlaces => 'effettua';

  @override
  String get tplSeqUser => 'Utente';

  @override
  String get tplSeqApp => 'App';

  @override
  String get tplSeqServer => 'Server';

  @override
  String get tplSeqRequest => 'Apre l’elenco';

  @override
  String get tplSeqQuery => 'Chiede elementi';

  @override
  String get tplSeqResult => 'Elementi';

  @override
  String get tplSeqResponse => 'Mostra l’elenco';

  @override
  String get tplFlowStart => 'Inizio';

  @override
  String get tplFlowStep => 'Svolgi il lavoro';

  @override
  String get tplFlowCheck => 'È corretto?';

  @override
  String get tplFlowFix => 'Correggi';

  @override
  String get tplFlowEnd => 'Fine';

  @override
  String get tplYes => 'Sì';

  @override
  String get tplNo => 'No';

  @override
  String get tplCsClient => 'Client';

  @override
  String get tplCsBalancer => 'Bilanciatore';

  @override
  String get tplCsServer => 'Server';

  @override
  String get tplCsCache => 'Cache';

  @override
  String get tplCsDatabase => 'Database';

  @override
  String get tplErCustomer => 'Cliente';

  @override
  String get tplErCustomerBody => 'PK id\nnome\nemail';

  @override
  String get tplErOrder => 'Ordine';

  @override
  String get tplErOrderBody => 'PK id\nFK cliente_id\ntotale';

  @override
  String get tplErPlaces => 'effettua';

  @override
  String get tplNetInternet => 'Internet';

  @override
  String get tplNetFirewall => 'Firewall';

  @override
  String get tplNetRouter => 'Router';

  @override
  String get tplNetSwitch => 'Switch';

  @override
  String get tplNetServer => 'Server';

  @override
  String get tplNetLaptop => 'Portatile';

  @override
  String get tplBrainTopic => 'Tema principale';

  @override
  String tplBrainIdea(int n) {
    return 'Idea $n';
  }

  @override
  String get tplKanbanTodo => 'Da fare';

  @override
  String get tplKanbanDoing => 'In corso';

  @override
  String get tplKanbanDone => 'Fatto';

  @override
  String tplKanbanTask(int n) {
    return 'Attività $n';
  }

  @override
  String get tplRetroWell => 'È andato bene';

  @override
  String get tplRetroImprove => 'Da migliorare';

  @override
  String get tplRetroActions => 'Azioni';

  @override
  String get tplRetroNote => 'Aggiungi una nota';

  @override
  String get libManagerTitle => 'Librerie di forme';

  @override
  String libManagerShapes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString forme',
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
      other: '$countString icone',
      one: '1 icona',
    );
    return '$_temp0';
  }

  @override
  String libManagerRelease(String release) {
    return 'Versione $release';
  }

  @override
  String get libManagerAddHeading =>
      'Aggiungi una libreria dal download ufficiale';

  @override
  String get libManagerAddIntro =>
      'Questi set di icone vengono creati su questo dispositivo dallo zip pubblicato dal proprietario.';

  @override
  String get libManagerAdd => 'Aggiungi…';

  @override
  String get libManagerUpdate => 'Aggiorna…';

  @override
  String get libManagerRemove => 'Rimuovi';

  @override
  String libManagerRemoveTitle(String name) {
    return 'Rimuovere $name?';
  }

  @override
  String get libManagerRemoveBody =>
      'Le sue icone spariscono dal pannello delle forme e i documenti che le usano mostrano dei segnaposto finché non la aggiungi di nuovo.';

  @override
  String libManagerRemoveFailed(String name) {
    return 'Impossibile rimuovere $name.';
  }

  @override
  String packImportTitle(String name) {
    return 'Aggiungi $name';
  }

  @override
  String packUpdateTitle(String name) {
    return 'Aggiorna $name';
  }

  @override
  String get packImportStepDownload =>
      'Scarica il pacchetto di icone dal sito del proprietario.';

  @override
  String get packImportOpenPage => 'Apri la pagina di download';

  @override
  String get packImportCopyAddress => 'Copia indirizzo';

  @override
  String get packImportCopied => 'Indirizzo copiato';

  @override
  String get packImportOpenFailed =>
      'Impossibile aprire il browser. Copia l’indirizzo e aprilo tu.';

  @override
  String get packImportStepChoose =>
      'Scegli il file zip che hai scaricato. Se le icone sono divise in più zip, selezionali tutti insieme.';

  @override
  String get packImportChoose => 'Scegli i file zip…';

  @override
  String get packImportBuilding => 'Creazione della libreria…';

  @override
  String packImportAdded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString icone aggiunte al pannello delle forme.',
      one: '1 icona aggiunta al pannello delle forme.',
    );
    return '$_temp0';
  }

  @override
  String packImportNotThisDownload(String name) {
    return 'Questi file non sono il download delle icone di $name. Scegli lo zip dalla pagina del proprietario.';
  }

  @override
  String packImportUnreadable(String file) {
    return '“$file” non è un file zip leggibile.';
  }

  @override
  String get packImportFailed => 'Impossibile creare o salvare la libreria.';

  @override
  String get packImportLocal =>
      'La libreria viene creata su questo dispositivo. Non viene caricato nulla.';

  @override
  String get packImportDone => 'Fine';

  @override
  String get packImportLocalWeb =>
      'La libreria viene creata in questo browser e resta qui. Non viene caricato nulla.';

  @override
  String get homeTitle => 'Documenti';

  @override
  String get homeMore => 'Altro';

  @override
  String get homeNewTooltip => 'Nuovo documento';

  @override
  String get homeAllTemplates => 'Tutti i modelli';

  @override
  String get menuOpenDocuments => 'Documenti aperti';

  @override
  String get menuLibraries => 'Librerie di forme…';

  @override
  String get docActions => 'Azioni del documento';

  @override
  String get dialogOk => 'OK';

  @override
  String get aboutLicenses => 'Licenze';

  @override
  String get licensesTitle => 'Licenze';

  @override
  String get settingsPenSection => 'Penna';

  @override
  String plusTitle(String plan) {
    return '$plan';
  }

  @override
  String get plusHeadline => 'Tutto, senza limiti';

  @override
  String plusReasonPapers(String plan) {
    return 'Questa carta fa parte di $plan';
  }

  @override
  String plusReasonCovers(String plan) {
    return 'Questa copertina fa parte di $plan';
  }

  @override
  String plusReasonTemplates(String plan) {
    return 'I modelli pronti fanno parte di $plan';
  }

  @override
  String plusReasonLibraries(String plan) {
    return 'L’importazione di librerie fa parte di $plan';
  }

  @override
  String plusReasonShapes(String plan) {
    return 'Le tue forme personali fanno parte di $plan';
  }

  @override
  String get plusBenefitPapers => 'Tutte le carte e le copertine';

  @override
  String get plusBenefitPapersDetail =>
      'Cornell, agende, musica, ingegneria e altro';

  @override
  String get plusBenefitTemplates => 'Modelli pronti';

  @override
  String get plusBenefitTemplatesDetail =>
      'Diagrammi delle classi, di flusso, reti, kanban e altro';

  @override
  String get plusBenefitLibraries => 'Importa librerie di forme';

  @override
  String get plusBenefitLibrariesDetail =>
      'Aggiungi librerie create da altri o disegna le tue forme';

  @override
  String get plusOfferYearly => 'Annuale';

  @override
  String get plusOfferMonthly => 'Mensile';

  @override
  String get plusOfferLifetime => 'Per sempre';

  @override
  String plusPriceYearly(String price) {
    return '$price all’anno';
  }

  @override
  String plusPriceMonthly(String price) {
    return '$price al mese';
  }

  @override
  String plusPriceLifetime(String price) {
    return '$price, una volta sola';
  }

  @override
  String plusTrialBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni gratis',
      one: '$days giorno gratis',
    );
    return '$_temp0';
  }

  @override
  String get plusBuy => 'Continua';

  @override
  String get plusRestore => 'Ripristina acquisti';

  @override
  String get plusTerms => 'Gli abbonamenti si rinnovano finché non li annulli.';

  @override
  String get plusPreviewNote => 'Anteprima: nessun addebito.';

  @override
  String get plusDodoNote =>
      'I pagamenti sono gestiti da Dodo Payments, nostro rivenditore e venditore ufficiale (merchant of record).';

  @override
  String get plusManageEmailed =>
      'Ti abbiamo inviato un\'email con il link per gestire l\'abbonamento.';

  @override
  String get plusManageFromReceipt =>
      'Apri il link nell\'email con la ricevuta di Dodo Payments per gestire l\'abbonamento, oppure scrivi all\'assistenza.';

  @override
  String get plusUnavailable =>
      'Lo store non è raggiungibile in questo momento. Riprova tra poco.';

  @override
  String get plusOpenCheckout => 'Apri la pagina di pagamento';

  @override
  String get plusRetry => 'Riprova';

  @override
  String get plusFailed => 'Impossibile completare l’acquisto.';

  @override
  String get plusNothingToRestore =>
      'Non ci sono acquisti precedenti su questo account.';

  @override
  String plusActiveTitle(String plan) {
    return '$plan è attivo';
  }

  @override
  String get plusActiveBody =>
      'Grazie. Su questo dispositivo è tutto sbloccato.';

  @override
  String get plusDone => 'Fine';

  @override
  String get settingsPlanFree => 'Piano gratuito';

  @override
  String settingsPlanSee(String plan) {
    return 'Scopri $plan';
  }

  @override
  String get audioTitle => 'Registrazioni';

  @override
  String get audioRecord => 'Registra';

  @override
  String get audioStop => 'Interrompi registrazione';

  @override
  String get audioHint => 'L’audio viene salvato con questa pagina.';

  @override
  String get audioEmpty => 'Ancora nessuna registrazione in questa pagina.';

  @override
  String get audioPlay => 'Riproduci';

  @override
  String get audioPause => 'Pausa';

  @override
  String get audioDelete => 'Elimina registrazione';

  @override
  String get audioPosition => 'Posizione nella registrazione';

  @override
  String get audioDenied =>
      'Per registrare, consenti l’uso del microfono nelle impostazioni di sistema.';

  @override
  String get audioUnavailable => 'Questo dispositivo non può registrare audio.';

  @override
  String get audioSaved => 'Registrazione salvata in questa pagina';

  @override
  String get pageTextTitle => 'Testo di questa pagina';

  @override
  String get pageTextReading => 'Lettura della pagina…';

  @override
  String get pageTextEmpty => 'Nessun testo trovato in questa pagina.';

  @override
  String get pageTextFailed => 'Impossibile leggere la pagina.';

  @override
  String get pageTextRetry => 'Riprova';

  @override
  String get pageTextHint =>
      'Letto su questo dispositivo. Controllalo prima di usarlo.';

  @override
  String get pageTextCopy => 'Copia testo';

  @override
  String get pageTextCopied => 'Testo copiato';

  @override
  String get cmdAiCreate => 'Crea con l’IA…';

  @override
  String get cmdAiOrganize => 'Organizza con l’IA…';

  @override
  String get cmdAiComplete => 'Completa con l’IA…';

  @override
  String plusReasonAi(String plan) {
    return 'L’IA nei tuoi documenti fa parte di $plan';
  }

  @override
  String get aiDoneCreate => 'Aggiunto. Con un Annulla lo rimuovi.';

  @override
  String get aiDoneOrganize =>
      'Pagina organizzata. Con un Annulla torna com’era.';

  @override
  String get aiDoneComplete => 'Testo completato. Con un Annulla lo rimuovi.';

  @override
  String get aiDoneShape => 'Aggiunta a Le mie forme.';

  @override
  String get aiShapeTitle => 'Crea forma con l’IA';

  @override
  String get aiShapeAction => 'Crea forma';

  @override
  String get aiShapePromptLabel => 'Descrivi la forma';

  @override
  String get aiShapePromptHint =>
      'Una pompa centrifuga, una valvola a sfera, un server rack, un semplice logo a forma di fulmine…';

  @override
  String get aiShapeNameLabel => 'Nome';

  @override
  String get aiShapeAdd => 'Aggiungi a Le mie forme';

  @override
  String get aiShapeAddInsert => 'Aggiungi e inserisci';

  @override
  String get aiShapeAgain => 'Provane un’altra';

  @override
  String get aiShapePreviewNote =>
      'Segue i colori del documento e si collega come ogni altra forma.';

  @override
  String shapesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count forme aggiunte a Le mie forme.',
      one: '1 forma aggiunta a Le mie forme.',
    );
    return '$_temp0';
  }

  @override
  String get shapesPartsLeftOut =>
      'I testi e le immagini nei file sono stati esclusi.';

  @override
  String shapeUploadNoDrawing(String name) {
    return '“$name” non contiene un disegno utilizzabile: solo le linee e le aree piene diventano una forma.';
  }

  @override
  String shapeUploadTooLarge(String name) {
    return '“$name” è troppo dettagliato per essere una forma.';
  }

  @override
  String shapeUploadUnreadable(String name) {
    return '“$name” non è un disegno SVG.';
  }

  @override
  String get shapeUploadFailed => 'Impossibile salvare Le mie forme.';

  @override
  String get myShapesTitle => 'Le mie forme';

  @override
  String get myShapesRename => 'Rinomina';

  @override
  String get myShapesRemove => 'Rimuovi';

  @override
  String myShapesRemoveTitle(String name) {
    return 'Rimuovere “$name”?';
  }

  @override
  String get myShapesRemoveBody =>
      'Non sarà più in Le mie forme. I documenti che la usano la mantengono.';

  @override
  String get myShapesNone => 'Ancora nessuna forma.';

  @override
  String aiRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count azioni IA rimaste questo mese.',
      one: '1 azione IA rimasta questo mese.',
      zero: 'Nessuna azione IA rimasta questo mese.',
    );
    return '$_temp0';
  }

  @override
  String get aiSignedOut => 'Accedi di nuovo per usare l’IA.';

  @override
  String aiNeedsPlus(String plan) {
    return 'Per usare l’IA serve $plan.';
  }

  @override
  String get aiLimitReached =>
      'Hai usato tutte le azioni IA di questo mese. Si rinnovano il mese prossimo.';

  @override
  String get aiDeclined =>
      'L’IA ha rifiutato questa richiesta. Prova a formularla in un altro modo.';

  @override
  String get aiIncomplete =>
      'La risposta è arrivata incompleta. Prova con una richiesta più breve.';

  @override
  String get aiTooLarge =>
      'C’è troppo testo da inviare. Prova con uno più breve.';

  @override
  String get aiSlowDown =>
      'Troppe richieste in un minuto. Aspetta un momento e riprova.';

  @override
  String get aiBusy =>
      'L’IA è molto richiesta in questo momento. Riprova tra qualche minuto.';

  @override
  String get aiUnavailable =>
      'L’IA non è disponibile in questo momento. Riprova più tardi.';

  @override
  String get aiNetwork =>
      'Nessuna connessione al server. Controlla internet e riprova.';

  @override
  String get aiBadAnswer => 'Impossibile usare la risposta dell’IA. Riprova.';

  @override
  String aiPlanPending(String plan) {
    return 'Il tuo acquisto di $plan non è ancora arrivato sul tuo account. Riprova tra un minuto.';
  }

  @override
  String get aiNothingToOrganize =>
      'In questa pagina non ci sono note con testo da organizzare.';

  @override
  String get aiNothingToComplete => 'Seleziona un testo da completare.';

  @override
  String get aiCreateTitle => 'Crea con l’IA';

  @override
  String get aiCreateAction => 'Crea';

  @override
  String get aiOrganizeTitle => 'Organizza con l’IA';

  @override
  String get aiOrganizeAction => 'Organizza';

  @override
  String get aiCompleteTitle => 'Completa con l’IA';

  @override
  String get aiCompleteAction => 'Continua a scrivere';

  @override
  String get aiCreatePromptLabel => 'Descrivi cosa disegnare';

  @override
  String get aiCreatePromptHint =>
      'Un cuore, una casa con un albero o un’app web con login e database';

  @override
  String get aiPreparing => 'Lettura della pagina…';

  @override
  String aiOrganizeSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count note di questa pagina verranno messe in ordine con titoli di sezione. Non viene eliminato nulla.',
      one:
          '1 nota di questa pagina verrà messa in ordine con titoli di sezione. Non viene eliminato nulla.',
    );
    return '$_temp0';
  }

  @override
  String get aiCompleteSummary =>
      'Il testo selezionato continuerà da dove si interrompe.';

  @override
  String get aiWorking => 'L’IA ci sta lavorando…';

  @override
  String aiPrivacyNote(String app) {
    return 'Ciò che invii va al servizio di IA di $app per ottenere una risposta. Controlla quello che scrive.';
  }

  @override
  String get aiTryAgain => 'Riprova';

  @override
  String get accountProblemNetwork =>
      'Nessuna connessione al server. Controlla internet e riprova.';

  @override
  String get accountProblemCredentials =>
      'L’email o la password non sono corrette.';

  @override
  String get accountProblemEmailTaken =>
      'Esiste già un account con questa email. Accedi.';

  @override
  String get accountProblemEmail => 'Questa email non sembra corretta.';

  @override
  String accountPasswordHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Almeno $count caratteri.',
    );
    return '$_temp0';
  }

  @override
  String get accountProblemSlowDown =>
      'Troppi tentativi. Aspetta un momento e riprova.';

  @override
  String get accountProblemSignedOut =>
      'La sessione è scaduta. Accedi di nuovo.';

  @override
  String get accountProblemUnavailable =>
      'Il server non è riuscito a completare l’operazione. Riprova più tardi.';

  @override
  String get accountSignedInNotice => 'Hai effettuato l’accesso.';

  @override
  String get accountName => 'Nome';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountPassword => 'Password';

  @override
  String get accountShowPassword => 'Mostra password';

  @override
  String get accountHidePassword => 'Nascondi password';

  @override
  String accountIntro(String plan) {
    return 'Con un account puoi usare l’IA di $plan. I tuoi documenti restano su questo dispositivo.';
  }

  @override
  String get accountSignInTab => 'Accedi';

  @override
  String get accountCreateTab => 'Crea account';

  @override
  String get accountSignInTitle => 'Accedi';

  @override
  String get accountCreateTitle => 'Crea un account';

  @override
  String get accountSignInAction => 'Accedi';

  @override
  String get accountCreateAction => 'Crea account';

  @override
  String get accountDeletedNotice => 'Il tuo account è stato eliminato.';

  @override
  String get accountDeleteTitle => 'Elimina account';

  @override
  String accountDeleteBody(String email) {
    return 'L’account $email, i tuoi progetti nel cloud, i loro file e la tua partecipazione ai progetti condivisi con te vengono eliminati per sempre. I documenti su questo dispositivo non vengono toccati.';
  }

  @override
  String accountDeleteStore(String plan) {
    return 'Eliminare l’account non annulla un abbonamento a $plan acquistato su App Store o Google Play. Annullalo nelle impostazioni degli abbonamenti dello store:';
  }

  @override
  String get accountStoreApple => 'Abbonamenti di App Store';

  @override
  String get accountStoreGoogle => 'Abbonamenti di Google Play';

  @override
  String get accountDeleteAction => 'Elimina il mio account';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String settingsAccountFooter(String plan) {
    return 'Per l’IA di $plan serve un account. I tuoi documenti restano su questo dispositivo.';
  }

  @override
  String get settingsAccountSignIn => 'Accedi o crea un account';

  @override
  String get settingsAccountSignOut => 'Esci';

  @override
  String get settingsAccountDelete => 'Elimina account…';

  @override
  String get plusBenefitAi => 'L’IA che disegna e organizza per te';

  @override
  String get plusBenefitAiDetail =>
      'Disegni e diagrammi da una descrizione, note divise in sezioni, testi continuati';

  @override
  String get cloudSection => 'Copia nel cloud';

  @override
  String get cloudStatusSynced => 'Aggiornata';

  @override
  String get cloudStatusSyncing => 'Sincronizzazione…';

  @override
  String get cloudStatusOffline => 'Offline';

  @override
  String cloudStatusNeedsPlus(String plan) {
    return 'Serve $plan';
  }

  @override
  String cloudStatusTooltip(String state) {
    return 'Copia nel cloud: $state';
  }

  @override
  String get cloudFooterOn =>
      'I tuoi documenti vengono copiati nel cloud e compaiono sugli altri dispositivi collegati a questo account. Restano anche su questo dispositivo e puoi continuare a lavorare offline.';

  @override
  String get cloudFooterOffline =>
      'Le modifiche restano su questo dispositivo e vanno nel cloud quando torni online.';

  @override
  String cloudFooterNeedsPlus(String plan) {
    return 'Con $plan i tuoi documenti vengono copiati nel cloud e compaiono sugli altri tuoi dispositivi. I progetti che altri condividono con te restano aggiornati anche senza.';
  }

  @override
  String get cloudJoin => 'Entra in un progetto condiviso…';

  @override
  String cloudNoticeRefused(String title) {
    return 'Una modifica a “$title” non è stata salvata nel cloud ed è stata annullata.';
  }

  @override
  String cloudNoticeRemoved(String title) {
    return '“$title” non è più condiviso con te. Resta su questo dispositivo.';
  }

  @override
  String cloudNoticeOwnerNeedsPlus(String title, String plan) {
    return 'Le modifiche a “$title” restano in attesa finché il proprietario non ha di nuovo $plan.';
  }

  @override
  String get shareMenu => 'Condividi link…';

  @override
  String get sendPdf => 'Invia come PDF…';

  @override
  String get savePdf => 'Salva come PDF…';

  @override
  String get sendCopy => 'Invia una copia…';

  @override
  String get sendCopyDetail =>
      'Tutto il documento in un file .formea, da modificare in Formea. Senza account.';

  @override
  String get shareIntro =>
      'Invia un link e lavorate insieme sullo stesso documento. Tutti vedono le modifiche.';

  @override
  String get shareSendLink => 'Condividi link';

  @override
  String get shareHaveAccount => 'Ho già un account';

  @override
  String get shareMe => 'Tu';

  @override
  String shareProblemPlanPending(String plan) {
    return 'Stiamo confermando il tuo $plan con lo store. Riprova tra un minuto: non ci saranno altri addebiti.';
  }

  @override
  String get joinInvitedIntro =>
      'Hai ricevuto un invito a un documento condiviso. Entra per aprirlo e vedere le modifiche in tempo reale.';

  @override
  String get shareUnnamed => 'Qualcuno';

  @override
  String get shareTitle => 'Condividi';

  @override
  String shareNeedsPlus(String plan) {
    return 'Per condividere i tuoi documenti serve $plan. Entrare nei progetti che altri condividono con te è gratis.';
  }

  @override
  String get shareRoleEdit => 'Può modificare';

  @override
  String get shareRoleView => 'Può visualizzare';

  @override
  String get shareRoleOwner => 'Proprietario';

  @override
  String get shareCopyLink => 'Copia link';

  @override
  String get shareLinkCopied => 'Link copiato.';

  @override
  String get shareLinkFooter =>
      'Chiunque abbia il link può entrare, gratis. Vale 7 giorni e per 10 persone al massimo.';

  @override
  String get shareRevoke => 'Disattiva i link';

  @override
  String get shareRevoked => 'Link disattivati. Chi è già dentro resta.';

  @override
  String get sharePeopleSection => 'Persone';

  @override
  String shareYou(String name) {
    return '$name (tu)';
  }

  @override
  String shareRemoveTitle(String name) {
    return 'Rimuovere $name?';
  }

  @override
  String get shareRemoveBody =>
      'Conserva la copia sul suo dispositivo, ma non vedrà più le modifiche.';

  @override
  String get shareRemoveAction => 'Rimuovi';

  @override
  String get shareViewOnly =>
      'Puoi visualizzare questo progetto. Il proprietario può darti il permesso di modificarlo.';

  @override
  String get shareLeave => 'Lascia il progetto';

  @override
  String get shareLeaveTitle => 'Lasciare questo progetto?';

  @override
  String get shareLeaveBody =>
      'Il documento resta su questo dispositivo, senza le modifiche che gli altri faranno da ora in poi.';

  @override
  String get shareDelete => 'Elimina la copia nel cloud';

  @override
  String get shareDeleteTitle => 'Eliminare la copia nel cloud?';

  @override
  String get shareDeleteBody =>
      'Il progetto e i suoi file vengono tolti dal cloud per tutti i partecipanti. Il documento resta su questo dispositivo e sui loro.';

  @override
  String get shareDeleteAction => 'Elimina';

  @override
  String get shareProblemNetwork =>
      'Impossibile raggiungere il cloud. Riprova quando sei online.';

  @override
  String shareProblemOwnerNeedsPlus(String plan) {
    return 'Per far entrare altre persone, il proprietario deve avere $plan.';
  }

  @override
  String get shareProblemNotOwner =>
      'Solo il proprietario del progetto può farlo.';

  @override
  String get shareProblemBadLink => 'Questo non è un link di invito.';

  @override
  String get shareProblemExpired => 'Il link è scaduto o è stato disattivato.';

  @override
  String get shareProblemFull => 'Questo progetto ha raggiunto il limite.';

  @override
  String get joinTitle => 'Entra in un progetto';

  @override
  String get joinIntro => 'Incolla il link di invito che hai ricevuto.';

  @override
  String get joinField => 'Link di invito';

  @override
  String get joinAction => 'Entra';

  @override
  String get joinDone =>
      'Ci sei. Il documento comparirà nella tua libreria tra un attimo.';

  @override
  String get plusBenefitCloud => 'Copia nel cloud su tutti i dispositivi';

  @override
  String get plusBenefitCloudDetail =>
      'I tuoi documenti, con PDF, immagini e registrazioni, aggiornati ovunque';

  @override
  String get plusBenefitShare => 'Condividi con un link';

  @override
  String get plusBenefitShareDetail =>
      'Invita altre persone a vedere o modificare: entrano gratis';

  @override
  String get aiBarLabel => 'IA';

  @override
  String get aiBarTooltip => 'Chiedi all’IA';

  @override
  String plusGet(String plan) {
    return 'Passa a $plan';
  }

  @override
  String get settingsHelpSection => 'Aiuto';

  @override
  String get feedbackMenu => 'Invia un feedback';

  @override
  String get feedbackTitle => 'Invia un feedback';

  @override
  String get feedbackKindLabel => 'Di cosa si tratta?';

  @override
  String get feedbackKindBug => 'Errore';

  @override
  String get feedbackKindIdea => 'Idea';

  @override
  String get feedbackKindOther => 'Altro';

  @override
  String get feedbackTextLabel => 'Il tuo messaggio';

  @override
  String get feedbackPlaceholderBug => 'Cosa è successo e cosa ti aspettavi?';

  @override
  String get feedbackPlaceholderIdea => 'Cosa ti piacerebbe poter fare?';

  @override
  String get feedbackPlaceholderOther => 'Dicci quello che vuoi.';

  @override
  String get feedbackSentAlong =>
      'Insieme al messaggio inviamo la versione dell’app, la piattaforma e la lingua. Nient’altro su di te.';

  @override
  String get feedbackSentAlongSignedIn =>
      'Insieme al messaggio inviamo la versione dell’app, la piattaforma, la lingua e il tuo account, così sappiamo che è tuo.';

  @override
  String get feedbackSend => 'Invia';

  @override
  String get feedbackRetry => 'Riprova';

  @override
  String get feedbackThanks => 'Grazie! Leggiamo ogni messaggio.';

  @override
  String get feedbackErrorSlowDown =>
      'Hai inviato diversi messaggi in poco tempo. Riprova più tardi.';

  @override
  String get feedbackErrorNetwork =>
      'Impossibile raggiungere il server. Controlla la connessione e riprova.';

  @override
  String get feedbackErrorUnavailable =>
      'Impossibile inviare il messaggio in questo momento. Riprova tra poco.';

  @override
  String get feedbackErrorText => 'Il messaggio è vuoto o troppo lungo.';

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
    return 'Risparmia il $percent%';
  }

  @override
  String plusPerMonthEquivalent(String price) {
    return 'Equivale a $price al mese';
  }

  @override
  String plusStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Prova gratis per $days giorni',
      one: 'Prova gratis per $days giorno',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenYearly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Gratis per $days giorni, poi $price all’anno. Annulla quando vuoi.',
      one: 'Gratis per $days giorno, poi $price all’anno. Annulla quando vuoi.',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenMonthly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Gratis per $days giorni, poi $price al mese. Annulla quando vuoi.',
      one: 'Gratis per $days giorno, poi $price al mese. Annulla quando vuoi.',
    );
    return '$_temp0';
  }

  @override
  String get plusLifetimeNote => 'Un solo pagamento. Tuo per sempre.';

  @override
  String get plusTermsOfUse => 'Condizioni d’uso';

  @override
  String get plusPrivacyPolicy => 'Informativa sulla privacy';

  @override
  String plusReasonCloud(String plan) {
    return 'Il backup nel cloud fa parte di $plan';
  }

  @override
  String get welcomeSkip => 'Salta';

  @override
  String get welcomeNext => 'Avanti';

  @override
  String get welcomeStart => 'Inizia';

  @override
  String welcomePageOf(int page, int count) {
    return 'Pagina $page di $count';
  }

  @override
  String get welcomeToolsTitle =>
      'Appunti, lavagna e diagrammi in un unico posto';

  @override
  String get welcomeToolsBody =>
      'Quaderni scritti a mano, una lavagna libera e diagrammi tecnici, nella stessa app.';

  @override
  String get welcomeYoursTitle => 'I tuoi documenti sono tuoi';

  @override
  String get welcomeYoursUnlimited =>
      'Illimitati e gratis su questo dispositivo';

  @override
  String get welcomeYoursExport => 'PDF e tutte le esportazioni inclusi';

  @override
  String get welcomeYoursNoAccount => 'Non serve un account';

  @override
  String welcomePlusTitleTrial(String plan) {
    return 'Prova $plan gratis';
  }

  @override
  String welcomePlusTitle(String plan) {
    return 'C’è di più con $plan';
  }

  @override
  String get welcomePlusTemplates => 'Modelli, carte e copertine';

  @override
  String get welcomePlusNote => 'È facoltativo. Tutto il resto resta gratis.';

  @override
  String get welcomeSeePlan => 'Vedi il piano';

  @override
  String get welcomeContinueFree => 'Continua gratis';

  @override
  String backupNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hai $count documenti salvati solo su questo dispositivo',
      one: 'Hai $count documento salvato solo su questo dispositivo',
    );
    return '$_temp0';
  }

  @override
  String get backupNudgeBody =>
      'Salvane gratis una copia in un unico file, senza account.';

  @override
  String backupNudgeCloud(String plan) {
    return 'Copia nel cloud con $plan';
  }

  @override
  String get backupNudgeDismiss => 'Non mostrare più';

  @override
  String get cmdExportVideo => 'Video…';

  @override
  String get videoTitle => 'Esporta video';

  @override
  String get videoFormat => 'Formato';

  @override
  String get videoFormatVertical => 'Verticale';

  @override
  String get videoFormatHorizontal => 'Orizzontale';

  @override
  String get videoFormatSquare => 'Quadrato';

  @override
  String get videoLength => 'Durata';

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
  String get videoHandPen => 'Solo penna';

  @override
  String get videoHandNone => 'Nessuna';

  @override
  String videoWatermark(String app) {
    return 'Creato con $app';
  }

  @override
  String videoFreeNote(int seconds, String mark, String plan) {
    return 'Video gratis: fino a $seconds s in 720p, sulla lavagna bianca, con un piccolo “$mark”. Prova tutto nell’anteprima; con $plan il video è in 1080p e senza filigrana.';
  }

  @override
  String get videoEmpty =>
      'Questa pagina è vuota: non c’è ancora nulla da disegnare.';

  @override
  String get videoMake => 'Crea video';

  @override
  String videoWorking(int percent) {
    return 'Creazione del video… $percent %';
  }

  @override
  String get videoDone => 'Il tuo video è pronto.';

  @override
  String get videoShare => 'Condividi';

  @override
  String get videoSave => 'Salva…';

  @override
  String get videoSaveToPhotos => 'Salva in Foto';

  @override
  String get videoSavedToPhotos => 'Salvato in Foto.';

  @override
  String get videoPhotosFailed =>
      'Impossibile salvare il video in Foto. Controlla nelle Impostazioni che l’app possa aggiungere foto.';

  @override
  String get videoFailed =>
      'Impossibile creare il video su questo dispositivo.';

  @override
  String get videoRetry => 'Riprova';

  @override
  String get videoBoard => 'Sfondo';

  @override
  String get videoBoardWhite => 'Lavagna bianca';

  @override
  String get videoBoardChalk => 'Lavagna nera';

  @override
  String get videoBoardGlass => 'Vetro';

  @override
  String get videoBoardGreen => 'Green screen';

  @override
  String get videoBoardGreenHint =>
      'Uno sfondo verde uniforme, per sovrapporre il disegno ad altre riprese nel tuo editor.';

  @override
  String get videoTool => 'Strumento';

  @override
  String get videoToolPen => 'Penna';

  @override
  String get videoToolMarker => 'Pennarello';

  @override
  String get videoToolChalk => 'Gesso';

  @override
  String get videoToolPencil => 'Matita';

  @override
  String get videoSkin => 'Carnagione';

  @override
  String videoSkinTone(int number) {
    return 'Carnagione $number';
  }

  @override
  String get videoSleeve => 'Manica';

  @override
  String videoSleeveColor(int number) {
    return 'Manica $number';
  }

  @override
  String get videoSleeveNone => 'Senza manica';

  @override
  String get videoLeftHanded => 'Mano sinistra';

  @override
  String get videoPages => 'Pagine';

  @override
  String get videoPagesCurrent => 'Questa pagina';

  @override
  String get videoPagesAll => 'Tutte le pagine';

  @override
  String get videoClean => 'Rimuovi filigrana';

  @override
  String get videoPlanChalk =>
      'Il tuo video con la lavagna nera e senza filigrana';

  @override
  String get videoPlanGlass =>
      'Il tuo video con la lavagna di vetro e senza filigrana';

  @override
  String get videoPlanGreen =>
      'Il tuo video con il green screen e senza filigrana';

  @override
  String get videoPlanHand =>
      'Il tuo video con la mano che hai scelto e senza filigrana';

  @override
  String get videoPlanPages =>
      'Il tuo video con tutte le pagine e senza filigrana';

  @override
  String videoPlanLength(String length) {
    return 'Il tuo video di $length senza filigrana';
  }

  @override
  String get videoPlanClean => 'Il tuo video in 1080p senza filigrana';

  @override
  String get videoPlanFree => 'Crealo con le opzioni gratuite';

  @override
  String get videoKeepEditing =>
      'Continua a modificarlo in CapCut o in un altro editor';

  @override
  String get videoAgain => 'Cambia le opzioni';

  @override
  String plusReasonVideo(String plan) {
    return 'Tutti gli sfondi e le mani, i video più lunghi e senza filigrana fanno parte di $plan';
  }

  @override
  String get plusBenefitVideo => 'Video come vuoi tu, senza filigrana';

  @override
  String get plusBenefitVideoDetail =>
      'Lavagna nera, vetro e green screen, tutte le mani, tutte le pagine, fino a 3 min in 1080p';

  @override
  String get settingsDeviceAccount => 'Account su questo dispositivo';

  @override
  String settingsDeviceAccountDetail(String plan) {
    return 'Aggiungi la tua email per usare $plan sugli altri tuoi dispositivi';
  }

  @override
  String get settingsDeviceAccountAddEmail => 'Aggiungi la tua email';

  @override
  String settingsDeviceAccountFooter(String plan) {
    return 'Se accedi a un account che hai già, tocca lì Ripristina acquisti per portare con te $plan.';
  }

  @override
  String get accountDeleteBodyDevice =>
      'L’account su questo dispositivo, i tuoi progetti nel cloud, i loro file e la tua partecipazione ai progetti condivisi con te vengono eliminati per sempre. I documenti su questo dispositivo non vengono toccati.';

  @override
  String get settingsPlusDetailAi =>
      'L’IA che disegna, tutte le carte e i modelli, e altro';

  @override
  String get settingsPlusDetail =>
      'Tutte le carte, le copertine e i modelli, e altro';

  @override
  String plusWelcomeTitle(String plan) {
    return 'Ti diamo il benvenuto in $plan';
  }

  @override
  String get plusWelcomeBody => 'Ora hai a disposizione tutto questo.';

  @override
  String get plusWelcomeStart => 'Inizia';

  @override
  String get plusTryIt => 'Prova';

  @override
  String plusOwnedTitle(String plan) {
    return 'Il tuo $plan';
  }

  @override
  String get plusOwnedManage => 'Gestisci abbonamento';

  @override
  String get plusOwnedOpenPage => 'Apri la pagina dell’abbonamento';

  @override
  String get plusOwnedRenews =>
      'L’abbonamento si rinnova automaticamente. Puoi modificarlo o annullarlo quando vuoi.';

  @override
  String get plusOwnedLifetime => 'Tuo per sempre, senza rinnovi.';

  @override
  String get settingsPlusOwnedDetail => 'È tutto sbloccato';

  @override
  String packDownloadUsageBy(String owner) {
    return 'Cosa dice $owner su queste icone';
  }

  @override
  String packDownloadOwnerPage(String owner) {
    return 'Apri la pagina di $owner';
  }

  @override
  String get packDownloadAdd => 'Scarica e aggiungi';

  @override
  String get packDownloadUpdate => 'Scarica e aggiorna';

  @override
  String packDownloadFrom(String owner) {
    return 'Lo zip arriva direttamente da $owner a questo dispositivo e viene eliminato una volta creata la libreria.';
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

    return 'Download in corso… $doneString di $totalString MB';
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

    return 'Download dello zip $file di $files… $doneString di $totalString MB';
  }

  @override
  String packDownloadProgressNoSize(double done) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);

    return 'Download in corso… $doneString MB';
  }

  @override
  String get packDownloadCancel => 'Annulla';

  @override
  String get packDownloadCancelled =>
      'Download interrotto. Non è stato aggiunto nulla.';

  @override
  String packDownloadFailed(String owner) {
    return 'Impossibile scaricare da $owner, oppure il download si è interrotto. Controlla la connessione e riprova.';
  }

  @override
  String packDownloadUnexpected(String owner) {
    return 'Il file arrivato da $owner non è il pacchetto delle icone: forse è stato spostato. Apri la pagina, scarica lo zip e usa “Ho già lo zip”.';
  }

  @override
  String get packDownloadHaveZip => 'Ho già lo zip';

  @override
  String get accountContinueApple => 'Continua con Apple';

  @override
  String get accountContinueGoogle => 'Continua con Google';

  @override
  String get accountContinueEmail => 'Continua con l’email';

  @override
  String get accountSocialEmailTaken =>
      'Questa email ha già un account. Continua con l’email e accedi con la sua password.';

  @override
  String accountSocialFailed(String provider) {
    return 'Impossibile accedere con $provider. Riprova.';
  }

  @override
  String plusWebBody(String plan, String app) {
    return '$plan si acquista nell’app $app per telefono, tablet o computer. Accedi qui con l’account che usi lì e funzionerà anche nel browser.';
  }

  @override
  String get plusWebSignIn => 'Hai già l’abbonamento? Accedi';

  @override
  String get plusWebCheck => 'Controlla di nuovo il mio piano';

  @override
  String plusWebNotYet(String plan) {
    return 'Questo account non ha ancora $plan.';
  }

  @override
  String get plusWebPricing => 'Piani e prezzi';

  @override
  String get plusWebDownload => 'Scarica l’app';

  @override
  String get accountStaySignedIn => 'Mantieni l’accesso in questo browser';

  @override
  String get accountStaySignedInHint =>
      'Disattivalo su un computer condiviso: chiudendo la scheda esci dall’account.';

  @override
  String tabElsewhereTitle(String app) {
    return '$app è aperta in un’altra scheda';
  }

  @override
  String get tabElsewhereBody =>
      'I tuoi documenti sono conservati in questo browser e ci lavora una sola scheda alla volta, così nulla viene sovrascritto.';

  @override
  String tabElsewhereUseHere(String app) {
    return 'Usa $app qui';
  }

  @override
  String get cmdInsertMermaid => 'Diagramma da Mermaid…';

  @override
  String get mermaidTitle => 'Diagramma da Mermaid';

  @override
  String get mermaidFieldLabel => 'Testo Mermaid';

  @override
  String get mermaidFieldHint =>
      'flowchart TD\n  A[Inizio] --> B(Verifica)\n  B -->|OK| C[Fine]';

  @override
  String get mermaidPaste => 'Incolla';

  @override
  String get mermaidInsert => 'Inserisci diagramma';

  @override
  String mermaidElements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String mermaidLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count collegamenti',
      one: '1 collegamento',
      zero: 'nessun collegamento',
    );
    return '$_temp0';
  }

  @override
  String mermaidReady(String elements, String links) {
    return '$elements, $links. Diventano forme che puoi spostare e modificare.';
  }

  @override
  String mermaidNotDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Queste $count righe non saranno nel disegno:',
      one: 'Questa riga non sarà nel disegno:',
    );
    return '$_temp0';
  }

  @override
  String mermaidNotDrawnLine(int line, String text) {
    return 'Riga $line: $text';
  }

  @override
  String mermaidNotDrawnMore(int count) {
    return 'e altre $count';
  }

  @override
  String get mermaidNote =>
      'Letto su questo dispositivo: senza account, abbonamento o internet. Diagrammi di flusso, di stato, di sequenza, delle classi e delle entità.';

  @override
  String mermaidTooLong(int max) {
    return 'Il testo è troppo lungo: il limite è di $max caratteri.';
  }

  @override
  String mermaidUnsupportedKind(String kind) {
    return 'I diagrammi “$kind” non sono ancora supportati. Lo sono quelli di flusso, di stato, di sequenza, delle classi e delle entità.';
  }

  @override
  String get mermaidNoHeader =>
      'Inizia con il tipo di diagramma: “flowchart TD”, “stateDiagram-v2”, “sequenceDiagram”, “classDiagram” o “erDiagram”.';

  @override
  String mermaidSyntax(int line, String part) {
    return 'Riga $line: non è chiaro “$part”.';
  }

  @override
  String mermaidUnsupported(int line) {
    return 'Riga $line: questa parte di Mermaid non è ancora supportata.';
  }

  @override
  String mermaidGroupLink(int line, String name) {
    return 'Riga $line: un collegamento all’intero gruppo “$name” non è supportato. Collega uno degli elementi al suo interno.';
  }

  @override
  String mermaidUnclosed(int line, String name) {
    return 'Riga $line: “$name” non viene mai chiuso.';
  }

  @override
  String mermaidTooMany(int nodes, int links) {
    return 'Troppo grande: al massimo $nodes elementi e $links collegamenti.';
  }

  @override
  String get mermaidNoNodes => 'Non c’è ancora nulla da disegnare.';
}
