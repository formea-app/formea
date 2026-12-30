// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppL10nDe extends AppL10n {
  AppL10nDe([String locale = 'de']) : super(locale);

  @override
  String get homeBoardHint => 'Haftnotizen';

  @override
  String get homeDiagramHint => 'Flussdiagramme, UML';

  @override
  String get homeSketchHint => 'Frei zeichnen';

  @override
  String get homeNotebookHint => 'Handschriftlich';

  @override
  String get homeTemplates => 'Mit einer Vorlage starten';

  @override
  String get homeRecent => 'Zuletzt';

  @override
  String get homeFavorites => 'Favoriten';

  @override
  String get homeTrash => 'Papierkorb';

  @override
  String get homeEmpty =>
      'Tippe oben auf eine Karte, um dein erstes Dokument zu erstellen.';

  @override
  String get homeSearch => 'Dokumente suchen';

  @override
  String homeNoMatch(String query) {
    return 'Keine Treffer für „$query“.';
  }

  @override
  String get homeInside => 'In deinen Dokumenten';

  @override
  String get homeInsideReading => 'Deine Dokumente werden durchsucht …';

  @override
  String get homeInsideHandwriting => 'Deine Handschrift wird noch gelesen …';

  @override
  String homeInsideMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Seiten',
      one: '1 weitere Seite',
    );
    return '$_temp0';
  }

  @override
  String homeTrashNote(int days) {
    return 'Dokumente im Papierkorb werden nach $days Tagen gelöscht.';
  }

  @override
  String get homeTrashEmpty => 'Der Papierkorb ist leer.';

  @override
  String get homeBack => 'Zurück zu den Dokumenten';

  @override
  String get homeQuickPage => 'Schnellnotiz';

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
    return 'Erstelle jetzt etwas, es landet in $name.';
  }

  @override
  String get homeSubjects => 'Fächer';

  @override
  String get homeAllDocuments => 'Alle';

  @override
  String get subjectAdd => 'Fach hinzufügen';

  @override
  String get subjectNewTitle => 'Neues Fach';

  @override
  String get subjectEditTitle => 'Fach bearbeiten';

  @override
  String get subjectNameLabel => 'Name';

  @override
  String get subjectNameHint => 'Mathe, Geschichte, Chemie …';

  @override
  String get subjectColorLabel => 'Farbe';

  @override
  String get subjectIconLabel => 'Symbol';

  @override
  String get subjectCreate => 'Hinzufügen';

  @override
  String get subjectSave => 'Speichern';

  @override
  String get subjectRename => 'Umbenennen …';

  @override
  String get subjectRecolor => 'Farbe ändern …';

  @override
  String get subjectChangeIcon => 'Symbol ändern …';

  @override
  String get subjectDelete => 'Fach löschen …';

  @override
  String subjectDeleteTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get subjectDeleteBody =>
      'Die Dokumente bleiben erhalten und stehen weiter unter „Alle“.';

  @override
  String get subjectDeleteAction => 'Löschen';

  @override
  String get subjectIconBook => 'Lesen';

  @override
  String get subjectIconCalculator => 'Mathe';

  @override
  String get subjectIconFlask => 'Chemie';

  @override
  String get subjectIconAtom => 'Physik';

  @override
  String get subjectIconLeaf => 'Biologie';

  @override
  String get subjectIconGlobe => 'Erdkunde';

  @override
  String get subjectIconLandmark => 'Geschichte';

  @override
  String get subjectIconLanguages => 'Sprachen';

  @override
  String get subjectIconPalette => 'Kunst';

  @override
  String get subjectIconMusic => 'Musik';

  @override
  String get subjectIconCode => 'Informatik';

  @override
  String get subjectIconDumbbell => 'Sport';

  @override
  String get entryMoveToSubject => 'In Fach verschieben';

  @override
  String get entryNoSubject => 'Kein Fach';

  @override
  String get entryNewSubject => 'Neues Fach …';

  @override
  String get entryOpen => 'Öffnen';

  @override
  String get entryRename => 'Umbenennen …';

  @override
  String get entryDuplicate => 'Duplizieren';

  @override
  String get entryFavorite => 'Zu Favoriten';

  @override
  String get entryUnfavorite => 'Aus Favoriten entfernen';

  @override
  String get entryTrash => 'In den Papierkorb';

  @override
  String get entryRestore => 'Wiederherstellen';

  @override
  String get entryDelete => 'Endgültig löschen';

  @override
  String get entryActions => 'Weitere Aktionen';

  @override
  String get editedJustNow => 'Gerade bearbeitet';

  @override
  String editedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '1 Minute',
    );
    return 'Vor $_temp0 bearbeitet';
  }

  @override
  String editedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunden',
      one: '1 Stunde',
    );
    return 'Vor $_temp0 bearbeitet';
  }

  @override
  String get editedYesterday => 'Gestern bearbeitet';

  @override
  String editedOn(String date) {
    return 'Bearbeitet: $date';
  }

  @override
  String get untitled => 'Ohne Titel';

  @override
  String copyOf(String title) {
    return '$title Kopie';
  }

  @override
  String get defaultPageName => 'Seite 1';

  @override
  String get defaultLayerName => 'Ebene 1';

  @override
  String get cmdNew => 'Neu';

  @override
  String get cmdOpen => 'Öffnen …';

  @override
  String get cmdSave => 'Speichern';

  @override
  String get cmdSaveAs => 'Speichern unter …';

  @override
  String get cmdClose => 'Schließen';

  @override
  String get cmdImportDrawio => 'draw.io importieren …';

  @override
  String get cmdImportPdf => 'PDF importieren …';

  @override
  String get cmdVersions => 'Frühere Versionen';

  @override
  String get versionsEmpty =>
      'Frühere Versionen dieses Dokuments erscheinen hier, während du arbeitest.';

  @override
  String get versionsFooter =>
      'Nur auf diesem Gerät gespeichert. Wird der Platz knapp, gehen die ältesten zuerst.';

  @override
  String versionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Seiten',
      one: '1 Seite',
    );
    return '$_temp0';
  }

  @override
  String get versionRestoreMessage =>
      'Beim Zurückgehen bleibt das jetzige Dokument in dieser Liste.';

  @override
  String get versionRestore => 'Zu dieser Version zurück';

  @override
  String get versionOpenCopy => 'Als Kopie öffnen';

  @override
  String get versionFailed =>
      'Diese Version ließ sich nicht öffnen. Das Dokument ist unverändert.';

  @override
  String get cmdFind => 'Suchen …';

  @override
  String get cmdPresent => 'Präsentieren';

  @override
  String importedPageName(int number) {
    return 'Seite $number';
  }

  @override
  String get cmdInsertImage => 'Bild …';

  @override
  String get cmdHome => 'Start';

  @override
  String get cmdSettings => 'Einstellungen …';

  @override
  String cmdAbout(String appName) {
    return 'Über $appName';
  }

  @override
  String get menuFile => 'Datei';

  @override
  String get menuEdit => 'Bearbeiten';

  @override
  String get menuInsert => 'Einfügen';

  @override
  String get menuArrange => 'Anordnen';

  @override
  String get menuView => 'Ansicht';

  @override
  String get menuWindow => 'Fenster';

  @override
  String get menuHelp => 'Hilfe';

  @override
  String get menuOpenRecent => 'Zuletzt benutzt';

  @override
  String get menuNoRecent => 'Keine Dateien';

  @override
  String get menuExport => 'Exportieren';

  @override
  String get exportEditable => 'In Formea bearbeitbar';

  @override
  String get exportEditableDetail =>
      'Speichert auch das Dokument im Bild, selbst Verdecktes.';

  @override
  String get exportDrawioDetail =>
      'Alle Seiten, dort weiter bearbeitbar. Handschrift kommt als Bild mit.';

  @override
  String get menuButton => 'Menü';

  @override
  String tabClose(String title) {
    return '$title schließen';
  }

  @override
  String get tabUnsaved => 'Noch nicht gespeichert';

  @override
  String get statusSaving => 'Wird gespeichert …';

  @override
  String bannerSaveFailed(String title) {
    return '„$title“ konnte nicht gespeichert werden. Deine Änderungen sind noch hier.';
  }

  @override
  String get bannerRetry => 'Erneut versuchen';

  @override
  String get bannerSaveCopy => 'Kopie speichern …';

  @override
  String get renameTitle => 'Umbenennen';

  @override
  String get renameLabel => 'Titel';

  @override
  String get renameConfirm => 'Umbenennen';

  @override
  String get dialogCancel => 'Abbrechen';

  @override
  String get deleteForeverTitle => 'Endgültig löschen?';

  @override
  String deleteForeverBody(String name) {
    return '„$name“ wird gelöscht und kann nicht wiederhergestellt werden.';
  }

  @override
  String get deleteForeverAction => 'Löschen';

  @override
  String get importTitle => 'draw.io-Datei importieren?';

  @override
  String importBody(String name) {
    return '„$name“ ist ein draw.io-Diagramm. Als neues Dokument importieren?';
  }

  @override
  String get importAction => 'Importieren';

  @override
  String get importWarningsTitle => 'Mit Abweichungen importiert';

  @override
  String get importKeptNote =>
      'Was du nicht änderst, geht unverändert an draw.io zurück, auch was hier nicht angezeigt wird.';

  @override
  String get importWarningsIntro => 'Einiges sieht anders aus als im Original:';

  @override
  String get importWarningsOk => 'OK';

  @override
  String importSummaryTitle(int imported, int total) {
    return '$imported von $total Dateien importiert';
  }

  @override
  String get importSummaryWhere =>
      'Alles Importierte liegt in deiner Bibliothek.';

  @override
  String get warnUnknownShape =>
      'Formen ohne Entsprechung, als Rechtecke gezeichnet';

  @override
  String get warnApproximatedShape => 'Formen, durch die ähnlichste ersetzt';

  @override
  String get warnUnsupportedStyle => 'Vereinfachte Stileinstellungen';

  @override
  String get warnUnsupportedArrow =>
      'Pfeilspitzen, durch die ähnlichste ersetzt';

  @override
  String get warnUnresolvedEndpoint => 'Verbinder mit losem Ende';

  @override
  String get warnDroppedLink =>
      'Links, die keine Webadressen sind und sich hier nicht öffnen';

  @override
  String get warnExternalImage =>
      'Bilder aus dem Web, als Platzhalter behalten';

  @override
  String get warnUnreadableImage => 'Nicht lesbare Bilder';

  @override
  String get warnMisplacedCell => 'Auf die erste Ebene verschobene Elemente';

  @override
  String get warnDroppedContent => 'Inhalte, die hier nicht angezeigt werden';

  @override
  String get warnHiddenContent =>
      'Im Original ausgeblendet: bleibt ausgeblendet, ist aber in den Kopien enthalten, die du sendest';

  @override
  String get warnUnreadablePage => 'Nicht lesbare Seiten, leer importiert';

  @override
  String openLinkTitle(String site) {
    return '$site im Browser öffnen?';
  }

  @override
  String get openLinkAction => 'Öffnen';

  @override
  String get warnMissingIcons =>
      'Symbole, die als Kästen erscheinen, bis du ihre Bibliothek hinzufügst';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsAppearance => 'Darstellung';

  @override
  String get themeSystem => 'Wie im System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get languageSystem => 'Wie im System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get settingsNewDocuments => 'Neue Dokumente beginnen als';

  @override
  String get settingsPen => 'Nur mit dem Stift zeichnen';

  @override
  String get settingsPenHint =>
      'Wenn du einen Stift benutzt, bewegen deine Finger die Fläche und wählen aus, statt zu zeichnen.';

  @override
  String get settingsRest => 'Hand beim Schreiben auflegen';

  @override
  String get settingsRestHint =>
      'Für den Finger oder einen Stift ohne Batterie. Mit Stift oder Radierer zählt nur eine Berührung, deine Hand kann also auf dem Bildschirm liegen. Zum Verschieben der Seite wähle zuerst „Auswählen“.';

  @override
  String get settingsHold => 'Zeichnen und halten';

  @override
  String get settingsHoldHint =>
      'Wenn du am Ende eines Strichs kurz innehältst, wird aus einer krummen Linie oder Form eine saubere.';

  @override
  String get settingsScribble => 'Durchkritzeln zum Löschen';

  @override
  String get settingsScribbleHint =>
      'Fahre mit dem Stift hin und her über das Geschriebene und es ist weg. Bleistift und Textmarker löschen nie.';

  @override
  String get backupSection => 'Sicherung';

  @override
  String get backupAll => 'Alles sichern…';

  @override
  String get backupRestore => 'Sicherung wiederherstellen…';

  @override
  String get backupHint =>
      'Alle Dokumente in einer Datei, die du aufbewahrst, wo du möchtest. Kostenlos und ohne Konto. Beim Wiederherstellen kommt nur etwas hinzu: Nichts, was du hier hast, wird ersetzt oder gelöscht. Frühere Versionen sind nicht enthalten.';

  @override
  String get backupBusy => 'Läuft…';

  @override
  String get backupDone => 'Sicherung gespeichert';

  @override
  String backupCount(int count) {
    return 'Dokumente in der Sicherung: $count';
  }

  @override
  String backupLeftOut(int count) {
    return 'Nicht lesbar und deshalb nicht enthalten: $count';
  }

  @override
  String get restoreDone => 'Sicherung wiederhergestellt';

  @override
  String restoreAdded(int count) {
    return 'Hinzugefügte Dokumente: $count';
  }

  @override
  String restoreAlready(int count) {
    return 'Schon vorhanden, unverändert: $count';
  }

  @override
  String restoreLeftOut(int count) {
    return 'Konnten nicht hinzugefügt werden: $count';
  }

  @override
  String restoreNotABackup(String name) {
    return 'In „$name“ sind keine Formea-Dokumente.';
  }

  @override
  String get backupFailed =>
      'Das hat nicht geklappt. Prüfe, ob genug Speicher frei ist, und versuche es noch einmal.';

  @override
  String get settingsDone => 'Fertig';

  @override
  String get aboutBody =>
      'Whiteboards und Diagramme auf endloser Fläche. Du brauchst kein Konto: Deine Dokumente bleiben auf diesem Gerät.';

  @override
  String noticeSaveFailed(String title) {
    return '„$title“ konnte nicht gespeichert werden.';
  }

  @override
  String noticeNotABoardFile(String name) {
    return '„$name“ ist kein Dokument, das diese App öffnen kann.';
  }

  @override
  String noticeCorruptFile(String name) {
    return '„$name“ ist beschädigt und konnte nicht geöffnet werden.';
  }

  @override
  String noticeNeedsNewerApp(String name) {
    return '„$name“ wurde mit einer neueren Version erstellt. Aktualisiere die App, um es zu öffnen.';
  }

  @override
  String noticeUnreadableFile(String name) {
    return '„$name“ konnte nicht gelesen werden. Vielleicht wurde die Datei verschoben oder gelöscht.';
  }

  @override
  String noticeNotDrawio(String name) {
    return '„$name“ ist kein draw.io-Diagramm.';
  }

  @override
  String noticePictureOnly(String name) {
    return '„$name“ ist nur ein Bild: Es wurde ohne das Dokument gespeichert.';
  }

  @override
  String noticeMalformedDrawio(String name) {
    return '„$name“ ist beschädigt und konnte nicht importiert werden.';
  }

  @override
  String noticeDrawioTooLarge(String name) {
    return '„$name“ ist zu groß für den Import.';
  }

  @override
  String noticePdfUnreadable(String name) {
    return 'Das PDF „$name“ konnte nicht geöffnet werden.';
  }

  @override
  String noticePdfPassword(String name) {
    return 'Das PDF „$name“ hat ein Passwort. Entferne es und importiere das PDF noch einmal.';
  }

  @override
  String noticePdfTooLarge(String name) {
    return 'Das PDF „$name“ ist zu groß für den Import.';
  }

  @override
  String get noticeExported => 'Exportiert.';

  @override
  String get noticeExportFailed => 'Der Export ist fehlgeschlagen.';

  @override
  String get noticeUndoPartial =>
      'Einige Änderungen konnten nicht rückgängig gemacht werden.';

  @override
  String get noticeRedoPartial =>
      'Einige Änderungen konnten nicht wiederholt werden.';

  @override
  String get noticeRestHand => 'Deine Hand darf beim Schreiben aufliegen.';

  @override
  String get noticeRestHandAction => 'Einschalten';

  @override
  String get presentKeepTitle =>
      'Möchtest du behalten, was du geschrieben hast?';

  @override
  String get presentKeepVersions =>
      'Wenn du es verwirfst, bleibt es unter „Frühere Versionen“.';

  @override
  String get presentKeepUndo =>
      'Wenn du es verwirfst, holt „Rückgängig“ es zurück.';

  @override
  String get presentKeep => 'Behalten';

  @override
  String get presentDiscard => 'Geschriebenes verwerfen';

  @override
  String outsideUnsupported(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente konnten nicht übernommen werden.',
      one: '1 Element konnte nicht übernommen werden.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnreadableImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bilder konnten nicht gelesen werden.',
      one: '1 Bild konnte nicht gelesen werden.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnconvertedImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Bilder haben ein Format, das dieses Gerät nicht umwandeln kann.',
      one: '1 Bild hat ein Format, das dieses Gerät nicht umwandeln kann.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideImageTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bilder sind zu groß.',
      one: '1 Bild ist zu groß.',
    );
    return '$_temp0';
  }

  @override
  String get outsidePasteTooLarge =>
      'Das war zu viel auf einmal, ein Teil wurde ausgelassen.';

  @override
  String outsideTooManyPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bilder wurden ausgelassen: zu viele auf einmal.',
      one: '1 Bild wurde ausgelassen: zu viele auf einmal.',
    );
    return '$_temp0';
  }

  @override
  String get outsideTextTruncated => 'Der Text war zu lang und wurde gekürzt.';

  @override
  String get outsideNewerClipboard =>
      'Das wurde aus einer neueren Version kopiert und kann hier nicht eingesetzt werden.';

  @override
  String outsideFailed(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Elemente konnten wegen eines Problems in der App nicht übernommen werden.',
      one:
          '1 Element konnte wegen eines Problems in der App nicht übernommen werden.',
    );
    return '$_temp0 $detail';
  }

  @override
  String get tplClassDiagram => 'Klassendiagramm';

  @override
  String get tplSequence => 'Sequenz';

  @override
  String get tplFlowchart => 'Flussdiagramm';

  @override
  String get tplClientServer => 'Client und Server';

  @override
  String get tplErModel => 'Datenmodell';

  @override
  String get tplNetwork => 'Netzwerk';

  @override
  String get tplCircuit => 'Stromkreis';

  @override
  String get tplBrainstorm => 'Brainstorming';

  @override
  String get tplKanban => 'Aufgabenboard';

  @override
  String get tplRetrospective => 'Retrospektive';

  @override
  String get tplClassEntity => 'Entität';

  @override
  String get tplClassEntityBody => '+ id: Id\n+ erstellt: Datum';

  @override
  String get tplClassUser => 'Benutzer';

  @override
  String get tplClassUserBody =>
      '+ name: Text\n+ email: Text\n---\n+ bestellen()';

  @override
  String get tplClassOrder => 'Bestellung';

  @override
  String get tplClassOrderBody =>
      '+ summe: Zahl\n+ status: Text\n---\n+ bezahlen()';

  @override
  String get tplClassPlaces => 'gibt auf';

  @override
  String get tplSeqUser => 'Benutzer';

  @override
  String get tplSeqApp => 'App';

  @override
  String get tplSeqServer => 'Server';

  @override
  String get tplSeqRequest => 'Liste öffnen';

  @override
  String get tplSeqQuery => 'Einträge abrufen';

  @override
  String get tplSeqResult => 'Einträge';

  @override
  String get tplSeqResponse => 'Liste anzeigen';

  @override
  String get tplFlowStart => 'Start';

  @override
  String get tplFlowStep => 'Aufgabe erledigen';

  @override
  String get tplFlowCheck => 'Stimmt es?';

  @override
  String get tplFlowFix => 'Korrigieren';

  @override
  String get tplFlowEnd => 'Fertig';

  @override
  String get tplYes => 'Ja';

  @override
  String get tplNo => 'Nein';

  @override
  String get tplCsClient => 'Client';

  @override
  String get tplCsBalancer => 'Load Balancer';

  @override
  String get tplCsServer => 'Server';

  @override
  String get tplCsCache => 'Cache';

  @override
  String get tplCsDatabase => 'Datenbank';

  @override
  String get tplErCustomer => 'Kunde';

  @override
  String get tplErCustomerBody => 'PK id\nname\nemail';

  @override
  String get tplErOrder => 'Bestellung';

  @override
  String get tplErOrderBody => 'PK id\nFK kunde_id\nsumme';

  @override
  String get tplErPlaces => 'gibt auf';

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
  String get tplNetLaptop => 'Laptop';

  @override
  String get tplBrainTopic => 'Hauptthema';

  @override
  String tplBrainIdea(int n) {
    return 'Idee $n';
  }

  @override
  String get tplKanbanTodo => 'Offen';

  @override
  String get tplKanbanDoing => 'In Arbeit';

  @override
  String get tplKanbanDone => 'Erledigt';

  @override
  String tplKanbanTask(int n) {
    return 'Aufgabe $n';
  }

  @override
  String get tplRetroWell => 'Lief gut';

  @override
  String get tplRetroImprove => 'Verbessern';

  @override
  String get tplRetroActions => 'Maßnahmen';

  @override
  String get tplRetroNote => 'Notiz hinzufügen';

  @override
  String get libManagerTitle => 'Formbibliotheken';

  @override
  String libManagerShapes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Formen',
      one: '1 Form',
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
      other: '$countString Symbole',
      one: '1 Symbol',
    );
    return '$_temp0';
  }

  @override
  String libManagerRelease(String release) {
    return 'Version $release';
  }

  @override
  String get libManagerAddHeading =>
      'Bibliothek aus dem offiziellen Download hinzufügen';

  @override
  String get libManagerAddIntro =>
      'Diese Symbolsets werden auf diesem Gerät aus der ZIP-Datei des Anbieters erstellt.';

  @override
  String get libManagerAdd => 'Hinzufügen …';

  @override
  String get libManagerUpdate => 'Aktualisieren …';

  @override
  String get libManagerRemove => 'Entfernen';

  @override
  String libManagerRemoveTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get libManagerRemoveBody =>
      'Die Symbole verschwinden aus der Formenleiste. Dokumente, die sie verwenden, zeigen Platzhalter, bis du die Bibliothek wieder hinzufügst.';

  @override
  String libManagerRemoveFailed(String name) {
    return '$name konnte nicht entfernt werden.';
  }

  @override
  String packImportTitle(String name) {
    return '$name hinzufügen';
  }

  @override
  String packUpdateTitle(String name) {
    return '$name aktualisieren';
  }

  @override
  String get packImportStepDownload =>
      'Lade das Symbolpaket von der Website des Anbieters.';

  @override
  String get packImportOpenPage => 'Downloadseite öffnen';

  @override
  String get packImportCopyAddress => 'Adresse kopieren';

  @override
  String get packImportCopied => 'Adresse kopiert';

  @override
  String get packImportOpenFailed =>
      'Der Browser konnte nicht geöffnet werden. Kopiere die Adresse und öffne sie selbst.';

  @override
  String get packImportStepChoose =>
      'Wähle die geladene ZIP-Datei. Besteht das Paket aus mehreren ZIP-Dateien, wähle alle auf einmal.';

  @override
  String get packImportChoose => 'ZIP-Dateien wählen …';

  @override
  String get packImportBuilding => 'Bibliothek wird erstellt …';

  @override
  String packImportAdded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Symbole zur Formenleiste hinzugefügt.',
      one: '1 Symbol zur Formenleiste hinzugefügt.',
    );
    return '$_temp0';
  }

  @override
  String packImportNotThisDownload(String name) {
    return 'Diese Dateien sind nicht der Symbol-Download von $name. Wähle die ZIP-Datei von der Seite des Anbieters.';
  }

  @override
  String packImportUnreadable(String file) {
    return '„$file“ ist keine lesbare ZIP-Datei.';
  }

  @override
  String get packImportFailed =>
      'Die Bibliothek konnte nicht erstellt oder gespeichert werden.';

  @override
  String get packImportLocal =>
      'Die Bibliothek wird auf diesem Gerät erstellt. Nichts wird hochgeladen.';

  @override
  String get packImportDone => 'Fertig';

  @override
  String get packImportLocalWeb =>
      'Die Bibliothek wird in diesem Browser erstellt und bleibt dort. Nichts wird hochgeladen.';

  @override
  String get homeTitle => 'Dokumente';

  @override
  String get homeMore => 'Mehr';

  @override
  String get homeNewTooltip => 'Neues Dokument';

  @override
  String get homeAllTemplates => 'Alle Vorlagen';

  @override
  String get menuOpenDocuments => 'Offene Dokumente';

  @override
  String get menuLibraries => 'Formbibliotheken …';

  @override
  String get docActions => 'Dokumentaktionen';

  @override
  String get dialogOk => 'OK';

  @override
  String get aboutLicenses => 'Lizenzen';

  @override
  String get licensesTitle => 'Lizenzen';

  @override
  String get settingsPenSection => 'Stift';

  @override
  String plusTitle(String plan) {
    return '$plan';
  }

  @override
  String get plusHeadline => 'Alles, ohne Grenzen';

  @override
  String plusReasonPapers(String plan) {
    return 'Dieses Papier gehört zu $plan';
  }

  @override
  String plusReasonCovers(String plan) {
    return 'Dieses Cover gehört zu $plan';
  }

  @override
  String plusReasonTemplates(String plan) {
    return 'Fertige Vorlagen gehören zu $plan';
  }

  @override
  String plusReasonLibraries(String plan) {
    return 'Der Import von Bibliotheken gehört zu $plan';
  }

  @override
  String plusReasonShapes(String plan) {
    return 'Eigene Formen gehören zu $plan';
  }

  @override
  String get plusBenefitPapers => 'Alle Papiere und Cover';

  @override
  String get plusBenefitPapersDetail =>
      'Cornell, Planer, Noten, Millimeterpapier und mehr';

  @override
  String get plusBenefitTemplates => 'Fertige Vorlagen';

  @override
  String get plusBenefitTemplatesDetail =>
      'Klassendiagramme, Flussdiagramme, Netzwerke, Kanban und mehr';

  @override
  String get plusBenefitLibraries => 'Formbibliotheken importieren';

  @override
  String get plusBenefitLibrariesDetail =>
      'Hol dir Bibliotheken von anderen oder erstelle eigene Formen';

  @override
  String get plusOfferYearly => 'Jährlich';

  @override
  String get plusOfferMonthly => 'Monatlich';

  @override
  String get plusOfferLifetime => 'Für immer';

  @override
  String plusPriceYearly(String price) {
    return '$price pro Jahr';
  }

  @override
  String plusPriceMonthly(String price) {
    return '$price pro Monat';
  }

  @override
  String plusPriceLifetime(String price) {
    return '$price, einmalig';
  }

  @override
  String plusTrialBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage gratis',
      one: '$days Tag gratis',
    );
    return '$_temp0';
  }

  @override
  String get plusBuy => 'Weiter';

  @override
  String get plusRestore => 'Käufe wiederherstellen';

  @override
  String get plusTerms => 'Abos verlängern sich, bis du kündigst.';

  @override
  String get plusPreviewNote => 'Vorschau: Es wird nichts berechnet.';

  @override
  String get plusDodoNote =>
      'Zahlungen werden von Dodo Payments abgewickelt, unserem Wiederverkäufer und Merchant of Record.';

  @override
  String get plusManageEmailed =>
      'Wir haben dir eine E-Mail mit dem Link zur Verwaltung deines Abos geschickt.';

  @override
  String get plusManageFromReceipt =>
      'Öffne den Link in der Beleg-E-Mail von Dodo Payments, um dein Abo zu verwalten, oder schreib dem Support.';

  @override
  String get plusUnavailable =>
      'Der Store ist gerade nicht erreichbar. Versuche es gleich noch einmal.';

  @override
  String get plusOpenCheckout => 'Zahlungsseite öffnen';

  @override
  String get plusRetry => 'Erneut versuchen';

  @override
  String get plusFailed => 'Der Kauf konnte nicht abgeschlossen werden.';

  @override
  String get plusNothingToRestore =>
      'Zu diesem Konto gibt es keine früheren Käufe.';

  @override
  String plusActiveTitle(String plan) {
    return '$plan ist aktiv';
  }

  @override
  String get plusActiveBody =>
      'Danke. Auf diesem Gerät ist alles freigeschaltet.';

  @override
  String get plusDone => 'Fertig';

  @override
  String get settingsPlanFree => 'Gratis-Version';

  @override
  String settingsPlanSee(String plan) {
    return '$plan ansehen';
  }

  @override
  String get audioTitle => 'Aufnahmen';

  @override
  String get audioRecord => 'Aufnehmen';

  @override
  String get audioStop => 'Aufnahme beenden';

  @override
  String get audioHint => 'Der Ton wird mit dieser Seite gespeichert.';

  @override
  String get audioEmpty => 'Auf dieser Seite gibt es noch keine Aufnahme.';

  @override
  String get audioPlay => 'Abspielen';

  @override
  String get audioPause => 'Pause';

  @override
  String get audioDelete => 'Aufnahme löschen';

  @override
  String get audioPosition => 'Position in der Aufnahme';

  @override
  String get audioDenied =>
      'Erlaube das Mikrofon in den Systemeinstellungen, um aufzunehmen.';

  @override
  String get audioUnavailable => 'Dieses Gerät kann keinen Ton aufnehmen.';

  @override
  String get audioSaved => 'Aufnahme auf dieser Seite gespeichert';

  @override
  String get pageTextTitle => 'Text dieser Seite';

  @override
  String get pageTextReading => 'Seite wird gelesen …';

  @override
  String get pageTextEmpty => 'Auf dieser Seite wurde kein Text gefunden.';

  @override
  String get pageTextFailed => 'Die Seite konnte nicht gelesen werden.';

  @override
  String get pageTextRetry => 'Erneut versuchen';

  @override
  String get pageTextHint =>
      'Auf diesem Gerät gelesen. Prüfe den Text, bevor du ihn verwendest.';

  @override
  String get pageTextCopy => 'Text kopieren';

  @override
  String get pageTextCopied => 'Text kopiert';

  @override
  String get cmdAiCreate => 'Mit KI erstellen …';

  @override
  String get cmdAiOrganize => 'Mit KI ordnen …';

  @override
  String get cmdAiComplete => 'Mit KI ergänzen …';

  @override
  String plusReasonAi(String plan) {
    return 'KI in deinen Dokumenten gehört zu $plan';
  }

  @override
  String get aiDoneCreate =>
      'Hinzugefügt. Einmal „Rückgängig“ entfernt es wieder.';

  @override
  String get aiDoneOrganize =>
      'Seite geordnet. Einmal „Rückgängig“ stellt sie wieder her.';

  @override
  String get aiDoneComplete =>
      'Text ergänzt. Einmal „Rückgängig“ entfernt die Ergänzung.';

  @override
  String get aiDoneShape => 'Zu „Meine Formen“ hinzugefügt.';

  @override
  String get aiShapeTitle => 'Form mit KI erstellen';

  @override
  String get aiShapeAction => 'Form erstellen';

  @override
  String get aiShapePromptLabel => 'Beschreibe die Form';

  @override
  String get aiShapePromptHint =>
      'Eine Kreiselpumpe, ein Kugelhahn, ein Rack-Server, ein einfaches Blitz-Logo …';

  @override
  String get aiShapeNameLabel => 'Name';

  @override
  String get aiShapeAdd => 'In „Meine Formen“';

  @override
  String get aiShapeAddInsert => 'Speichern und einfügen';

  @override
  String get aiShapeAgain => 'Neuer Versuch';

  @override
  String get aiShapePreviewNote =>
      'Sie übernimmt die Farben deines Dokuments und lässt sich wie jede Form verbinden.';

  @override
  String shapesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Formen zu „Meine Formen“ hinzugefügt.',
      one: '1 Form zu „Meine Formen“ hinzugefügt.',
    );
    return '$_temp0';
  }

  @override
  String get shapesPartsLeftOut =>
      'Text und Bilder in den Dateien wurden ausgelassen.';

  @override
  String shapeUploadNoDrawing(String name) {
    return '„$name“ enthält keine Zeichnung: Nur Linien und gefüllte Flächen werden zur Form.';
  }

  @override
  String shapeUploadTooLarge(String name) {
    return '„$name“ hat zu viele Details für eine Form.';
  }

  @override
  String shapeUploadUnreadable(String name) {
    return '„$name“ ist keine SVG-Zeichnung.';
  }

  @override
  String get shapeUploadFailed =>
      '„Meine Formen“ konnte nicht gespeichert werden.';

  @override
  String get myShapesTitle => 'Meine Formen';

  @override
  String get myShapesRename => 'Umbenennen';

  @override
  String get myShapesRemove => 'Entfernen';

  @override
  String myShapesRemoveTitle(String name) {
    return '„$name“ entfernen?';
  }

  @override
  String get myShapesRemoveBody =>
      'Sie verschwindet aus „Meine Formen“. Dokumente, die sie verwenden, behalten sie.';

  @override
  String get myShapesNone => 'Noch keine Formen.';

  @override
  String aiRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diesen Monat sind noch $count KI-Aktionen übrig.',
      one: 'Diesen Monat ist noch 1 KI-Aktion übrig.',
      zero: 'Diesen Monat sind keine KI-Aktionen mehr übrig.',
    );
    return '$_temp0';
  }

  @override
  String get aiSignedOut => 'Melde dich wieder an, um die KI zu nutzen.';

  @override
  String aiNeedsPlus(String plan) {
    return 'Für die KI brauchst du $plan.';
  }

  @override
  String get aiLimitReached =>
      'Du hast alle KI-Aktionen dieses Monats verbraucht. Nächsten Monat gibt es neue.';

  @override
  String get aiDeclined =>
      'Die KI hat diese Anfrage abgelehnt. Formuliere sie anders.';

  @override
  String get aiIncomplete =>
      'Die Antwort kam unvollständig an. Versuche es mit einer kleineren Anfrage.';

  @override
  String get aiTooLarge => 'Das ist zu viel Text. Versuche es mit weniger.';

  @override
  String get aiSlowDown =>
      'Zu viele Anfragen in einer Minute. Warte kurz und versuche es erneut.';

  @override
  String get aiBusy =>
      'Die KI ist gerade ausgelastet. Versuche es in ein paar Minuten erneut.';

  @override
  String get aiUnavailable =>
      'Die KI ist gerade nicht verfügbar. Versuche es später erneut.';

  @override
  String get aiNetwork =>
      'Keine Verbindung zum Server. Prüfe dein Internet und versuche es erneut.';

  @override
  String get aiBadAnswer =>
      'Die Antwort der KI war nicht brauchbar. Versuche es erneut.';

  @override
  String aiPlanPending(String plan) {
    return 'Dein Kauf von $plan ist noch nicht in deinem Konto angekommen. Versuche es in einer Minute erneut.';
  }

  @override
  String get aiNothingToOrganize =>
      'Auf dieser Seite gibt es keine Notizen mit Text zum Ordnen.';

  @override
  String get aiNothingToComplete =>
      'Wähle einen Text aus, der ergänzt werden soll.';

  @override
  String get aiCreateTitle => 'Mit KI erstellen';

  @override
  String get aiCreateAction => 'Erstellen';

  @override
  String get aiOrganizeTitle => 'Mit KI ordnen';

  @override
  String get aiOrganizeAction => 'Ordnen';

  @override
  String get aiCompleteTitle => 'Mit KI ergänzen';

  @override
  String get aiCompleteAction => 'Weiterschreiben';

  @override
  String get aiCreatePromptLabel => 'Beschreibe, was gezeichnet werden soll';

  @override
  String get aiCreatePromptHint =>
      'Ein Herz, ein Haus mit Baum oder eine Web-App mit Login und Datenbank';

  @override
  String get aiPreparing => 'Seite wird gelesen …';

  @override
  String aiOrganizeSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Notizen dieser Seite werden mit Zwischentiteln geordnet. Nichts wird gelöscht.',
      one:
          '1 Notiz dieser Seite wird mit Zwischentiteln geordnet. Nichts wird gelöscht.',
    );
    return '$_temp0';
  }

  @override
  String get aiCompleteSummary =>
      'Der ausgewählte Text wird an seinem Ende fortgesetzt.';

  @override
  String get aiWorking => 'Die KI arbeitet daran …';

  @override
  String aiPrivacyNote(String app) {
    return 'Was du sendest, geht zur Beantwortung an den KI-Dienst von $app. Prüfe, was die KI schreibt.';
  }

  @override
  String get aiTryAgain => 'Erneut versuchen';

  @override
  String get accountProblemNetwork =>
      'Keine Verbindung zum Server. Prüfe dein Internet und versuche es erneut.';

  @override
  String get accountProblemCredentials => 'E-Mail oder Passwort stimmt nicht.';

  @override
  String get accountProblemEmailTaken =>
      'Mit dieser E-Mail gibt es schon ein Konto. Melde dich damit an.';

  @override
  String get accountProblemEmail => 'Diese E-Mail sieht nicht richtig aus.';

  @override
  String accountPasswordHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mindestens $count Zeichen.',
    );
    return '$_temp0';
  }

  @override
  String get accountProblemSlowDown =>
      'Zu viele Versuche. Warte kurz und versuche es erneut.';

  @override
  String get accountProblemSignedOut =>
      'Deine Sitzung ist abgelaufen. Melde dich wieder an.';

  @override
  String get accountProblemUnavailable =>
      'Das hat auf dem Server gerade nicht geklappt. Versuche es später erneut.';

  @override
  String get accountSignedInNotice => 'Du bist angemeldet.';

  @override
  String get accountName => 'Name';

  @override
  String get accountEmail => 'E-Mail';

  @override
  String get accountPassword => 'Passwort';

  @override
  String get accountShowPassword => 'Passwort anzeigen';

  @override
  String get accountHidePassword => 'Passwort verbergen';

  @override
  String accountIntro(String plan) {
    return 'Mit einem Konto kannst du die KI von $plan nutzen. Deine Dokumente bleiben auf diesem Gerät.';
  }

  @override
  String get accountSignInTab => 'Anmelden';

  @override
  String get accountCreateTab => 'Konto erstellen';

  @override
  String get accountSignInTitle => 'Anmelden';

  @override
  String get accountCreateTitle => 'Konto erstellen';

  @override
  String get accountSignInAction => 'Anmelden';

  @override
  String get accountCreateAction => 'Konto erstellen';

  @override
  String get accountDeletedNotice => 'Dein Konto wurde gelöscht.';

  @override
  String get accountDeleteTitle => 'Konto löschen';

  @override
  String accountDeleteBody(String email) {
    return 'Das Konto $email, deine Projekte in der Cloud samt Dateien und dein Zugang zu geteilten Projekten werden endgültig gelöscht. Dokumente auf diesem Gerät bleiben unberührt.';
  }

  @override
  String accountDeleteStore(String plan) {
    return 'Wenn du das Konto löschst, wird ein im App Store oder bei Google Play gekauftes Abo von $plan nicht gekündigt. Kündige es in den Aboeinstellungen des Stores:';
  }

  @override
  String get accountStoreApple => 'Abos im App Store';

  @override
  String get accountStoreGoogle => 'Abos bei Google Play';

  @override
  String get accountDeleteAction => 'Mein Konto löschen';

  @override
  String get settingsAccountSection => 'Konto';

  @override
  String settingsAccountFooter(String plan) {
    return 'Für die KI von $plan brauchst du ein Konto. Deine Dokumente bleiben auf diesem Gerät.';
  }

  @override
  String get settingsAccountSignIn => 'Anmelden oder Konto erstellen';

  @override
  String get settingsAccountSignOut => 'Abmelden';

  @override
  String get settingsAccountDelete => 'Konto löschen …';

  @override
  String get plusBenefitAi => 'KI, die für dich zeichnet und ordnet';

  @override
  String get plusBenefitAiDetail =>
      'Zeichnungen und Diagramme nach Beschreibung, Notizen in Abschnitten, fortgesetzte Texte';

  @override
  String get cloudSection => 'Cloud-Kopie';

  @override
  String get cloudStatusSynced => 'Aktuell';

  @override
  String get cloudStatusSyncing => 'Synchronisiert …';

  @override
  String get cloudStatusOffline => 'Offline';

  @override
  String cloudStatusNeedsPlus(String plan) {
    return '$plan nötig';
  }

  @override
  String cloudStatusTooltip(String state) {
    return 'Cloud-Kopie: $state';
  }

  @override
  String get cloudFooterOn =>
      'Deine Dokumente werden in die Cloud kopiert und erscheinen auf deinen anderen Geräten mit diesem Konto. Sie bleiben auch auf diesem Gerät, und du kannst offline weiterarbeiten.';

  @override
  String get cloudFooterOffline =>
      'Änderungen bleiben auf diesem Gerät und gehen in die Cloud, sobald du wieder online bist.';

  @override
  String cloudFooterNeedsPlus(String plan) {
    return 'Mit $plan werden deine Dokumente in die Cloud kopiert und erscheinen auf deinen anderen Geräten. Projekte, die andere mit dir teilen, bleiben auch ohne $plan aktuell.';
  }

  @override
  String get cloudJoin => 'Geteiltem Projekt beitreten …';

  @override
  String cloudNoticeRefused(String title) {
    return 'Eine Änderung an „$title“ konnte nicht in der Cloud gespeichert werden und wurde rückgängig gemacht.';
  }

  @override
  String cloudNoticeRemoved(String title) {
    return '„$title“ wird nicht mehr mit dir geteilt. Es bleibt auf diesem Gerät.';
  }

  @override
  String cloudNoticeOwnerNeedsPlus(String title, String plan) {
    return 'Änderungen an „$title“ warten, bis der Eigentümer wieder $plan hat.';
  }

  @override
  String get shareMenu => 'Link teilen …';

  @override
  String get sendPdf => 'Als PDF senden …';

  @override
  String get savePdf => 'Als PDF speichern …';

  @override
  String get sendCopy => 'Kopie senden …';

  @override
  String get sendCopyDetail =>
      'Das ganze Dokument als .formea-Datei, in Formea bearbeitbar. Ohne Konto.';

  @override
  String get shareIntro =>
      'Sende einen Link und arbeitet gemeinsam am selben Dokument. Alle sehen die Änderungen.';

  @override
  String get shareSendLink => 'Link teilen';

  @override
  String get shareHaveAccount => 'Ich habe schon ein Konto';

  @override
  String get shareMe => 'Du';

  @override
  String shareProblemPlanPending(String plan) {
    return 'Wir bestätigen dein $plan gerade mit dem Store. Versuche es in einer Minute erneut: Es wird dir nichts noch einmal berechnet.';
  }

  @override
  String get joinInvitedIntro =>
      'Du wurdest zu einem geteilten Dokument eingeladen. Tritt bei, um es zu öffnen und Änderungen sofort zu sehen.';

  @override
  String get shareUnnamed => 'Jemand';

  @override
  String get shareTitle => 'Teilen';

  @override
  String shareNeedsPlus(String plan) {
    return 'Zum Teilen deiner Dokumente brauchst du $plan. Projekten, die andere mit dir teilen, trittst du kostenlos bei.';
  }

  @override
  String get shareRoleEdit => 'Kann bearbeiten';

  @override
  String get shareRoleView => 'Kann ansehen';

  @override
  String get shareRoleOwner => 'Eigentümer';

  @override
  String get shareCopyLink => 'Link kopieren';

  @override
  String get shareLinkCopied => 'Link kopiert.';

  @override
  String get shareLinkFooter =>
      'Wer den Link hat, kann kostenlos beitreten. Er gilt 7 Tage und für bis zu 10 Personen.';

  @override
  String get shareRevoke => 'Links deaktivieren';

  @override
  String get shareRevoked =>
      'Links deaktiviert. Wer schon dabei ist, bleibt dabei.';

  @override
  String get sharePeopleSection => 'Personen';

  @override
  String shareYou(String name) {
    return '$name (du)';
  }

  @override
  String shareRemoveTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get shareRemoveBody =>
      'Die Person behält die Kopie auf ihrem Gerät, sieht aber keine Änderungen mehr.';

  @override
  String get shareRemoveAction => 'Entfernen';

  @override
  String get shareViewOnly =>
      'Du kannst dieses Projekt ansehen. Bearbeiten kann dir der Eigentümer erlauben.';

  @override
  String get shareLeave => 'Projekt verlassen';

  @override
  String get shareLeaveTitle => 'Dieses Projekt verlassen?';

  @override
  String get shareLeaveBody =>
      'Das Dokument bleibt auf diesem Gerät, ohne die Änderungen, die andere ab jetzt machen.';

  @override
  String get shareDelete => 'Cloud-Kopie löschen';

  @override
  String get shareDeleteTitle => 'Cloud-Kopie löschen?';

  @override
  String get shareDeleteBody =>
      'Das Projekt und seine Dateien verschwinden für alle Beteiligten aus der Cloud. Das Dokument bleibt auf diesem Gerät und auf ihren Geräten.';

  @override
  String get shareDeleteAction => 'Löschen';

  @override
  String get shareProblemNetwork =>
      'Die Cloud ist nicht erreichbar. Versuche es erneut, wenn du online bist.';

  @override
  String shareProblemOwnerNeedsPlus(String plan) {
    return 'Beitreten geht nur, wenn der Eigentümer $plan hat.';
  }

  @override
  String get shareProblemNotOwner =>
      'Das kann nur der Eigentümer des Projekts.';

  @override
  String get shareProblemBadLink => 'Das ist kein Einladungslink.';

  @override
  String get shareProblemExpired =>
      'Dieser Link ist abgelaufen oder wurde deaktiviert.';

  @override
  String get shareProblemFull => 'Dieses Projekt hat sein Limit erreicht.';

  @override
  String get joinTitle => 'Projekt beitreten';

  @override
  String get joinIntro => 'Füge den Einladungslink ein, den du bekommen hast.';

  @override
  String get joinField => 'Einladungslink';

  @override
  String get joinAction => 'Beitreten';

  @override
  String get joinDone =>
      'Du bist dabei. Das Dokument erscheint gleich in deiner Bibliothek.';

  @override
  String get plusBenefitCloud => 'Cloud-Kopie auf allen Geräten';

  @override
  String get plusBenefitCloudDetail =>
      'Deine Dokumente mit PDFs, Bildern und Aufnahmen, überall auf demselben Stand';

  @override
  String get plusBenefitShare => 'Per Link teilen';

  @override
  String get plusBenefitShareDetail =>
      'Lade andere zum Ansehen oder Bearbeiten ein, für sie ist es kostenlos';

  @override
  String get aiBarLabel => 'KI';

  @override
  String get aiBarTooltip => 'KI fragen';

  @override
  String plusGet(String plan) {
    return '$plan holen';
  }

  @override
  String get settingsHelpSection => 'Hilfe';

  @override
  String get feedbackMenu => 'Feedback senden';

  @override
  String get feedbackTitle => 'Feedback senden';

  @override
  String get feedbackKindLabel => 'Worum geht es?';

  @override
  String get feedbackKindBug => 'Fehler';

  @override
  String get feedbackKindIdea => 'Idee';

  @override
  String get feedbackKindOther => 'Sonstiges';

  @override
  String get feedbackTextLabel => 'Deine Nachricht';

  @override
  String get feedbackPlaceholderBug =>
      'Was ist passiert, und was hast du erwartet?';

  @override
  String get feedbackPlaceholderIdea => 'Was würdest du gern tun können?';

  @override
  String get feedbackPlaceholderOther => 'Schreib uns, was du möchtest.';

  @override
  String get feedbackSentAlong =>
      'Mitgesendet werden App-Version, Plattform und Sprache. Sonst nichts über dich.';

  @override
  String get feedbackSentAlongSignedIn =>
      'Mitgesendet werden App-Version, Plattform, Sprache und dein Konto, damit wir dich zuordnen können.';

  @override
  String get feedbackSend => 'Senden';

  @override
  String get feedbackRetry => 'Wiederholen';

  @override
  String get feedbackThanks => 'Danke! Wir lesen jede Nachricht.';

  @override
  String get feedbackErrorSlowDown =>
      'Du hast in kurzer Zeit mehrere Nachrichten gesendet. Versuche es später erneut.';

  @override
  String get feedbackErrorNetwork =>
      'Der Server ist nicht erreichbar. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get feedbackErrorUnavailable =>
      'Die Nachricht konnte gerade nicht gesendet werden. Versuche es gleich noch einmal.';

  @override
  String get feedbackErrorText => 'Die Nachricht ist leer oder zu lang.';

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
    return '$percent % sparen';
  }

  @override
  String plusPerMonthEquivalent(String price) {
    return 'Entspricht $price pro Monat';
  }

  @override
  String plusStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage gratis testen',
      one: '$days Tag gratis testen',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenYearly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage gratis, danach $price pro Jahr. Jederzeit kündbar.',
      one: '$days Tag gratis, danach $price pro Jahr. Jederzeit kündbar.',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenMonthly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage gratis, danach $price pro Monat. Jederzeit kündbar.',
      one: '$days Tag gratis, danach $price pro Monat. Jederzeit kündbar.',
    );
    return '$_temp0';
  }

  @override
  String get plusLifetimeNote => 'Einmal zahlen. Für immer deins.';

  @override
  String get plusTermsOfUse => 'Nutzungsbedingungen';

  @override
  String get plusPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String plusReasonCloud(String plan) {
    return 'Die Cloud-Sicherung gehört zu $plan';
  }

  @override
  String get welcomeSkip => 'Überspringen';

  @override
  String get welcomeNext => 'Weiter';

  @override
  String get welcomeStart => 'Los geht’s';

  @override
  String welcomePageOf(int page, int count) {
    return 'Seite $page von $count';
  }

  @override
  String get welcomeToolsTitle =>
      'Notizen, Whiteboard und Diagramme an einem Ort';

  @override
  String get welcomeToolsBody =>
      'Handschriftliche Notizbücher, ein freies Whiteboard und technische Diagramme in einer App.';

  @override
  String get welcomeYoursTitle => 'Deine Dokumente gehören dir';

  @override
  String get welcomeYoursUnlimited => 'Unbegrenzt und gratis auf diesem Gerät';

  @override
  String get welcomeYoursExport => 'PDF und jeder Export inklusive';

  @override
  String get welcomeYoursNoAccount => 'Kein Konto nötig';

  @override
  String welcomePlusTitleTrial(String plan) {
    return '$plan gratis testen';
  }

  @override
  String welcomePlusTitle(String plan) {
    return 'Mit $plan geht noch mehr';
  }

  @override
  String get welcomePlusTemplates => 'Vorlagen, Papiere und Cover';

  @override
  String get welcomePlusNote => 'Das ist optional. Alles andere bleibt gratis.';

  @override
  String get welcomeSeePlan => 'Angebot ansehen';

  @override
  String get welcomeContinueFree => 'Gratis weiter';

  @override
  String backupNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deine $count Dokumente gibt es nur auf diesem Gerät',
      one: 'Dein $count Dokument gibt es nur auf diesem Gerät',
    );
    return '$_temp0';
  }

  @override
  String get backupNudgeBody =>
      'Sichere alle kostenlos in einer Datei, ganz ohne Konto.';

  @override
  String backupNudgeCloud(String plan) {
    return 'Cloud-Kopie mit $plan';
  }

  @override
  String get backupNudgeDismiss => 'Nicht mehr anzeigen';

  @override
  String get cmdExportVideo => 'Video …';

  @override
  String get videoTitle => 'Video exportieren';

  @override
  String get videoFormat => 'Format';

  @override
  String get videoFormatVertical => 'Hochformat';

  @override
  String get videoFormatHorizontal => 'Querformat';

  @override
  String get videoFormatSquare => 'Quadrat';

  @override
  String get videoLength => 'Dauer';

  @override
  String videoSeconds(int count) {
    return '$count s';
  }

  @override
  String videoMinutes(int count) {
    return '$count min';
  }

  @override
  String get videoHand => 'Hand';

  @override
  String get videoHandHand => 'Hand';

  @override
  String get videoHandPen => 'Nur Stift';

  @override
  String get videoHandNone => 'Ohne';

  @override
  String videoWatermark(String app) {
    return 'Erstellt mit $app';
  }

  @override
  String videoFreeNote(int seconds, String mark, String plan) {
    return 'Gratis-Videos: bis zu $seconds s in 720p, auf dem Whiteboard, mit einem kleinen „$mark“. Probiere in der Vorschau alles aus. $plan erstellt das Video in 1080p ohne Wasserzeichen.';
  }

  @override
  String get videoEmpty =>
      'Diese Seite ist leer, es gibt noch nichts zu zeichnen.';

  @override
  String get videoMake => 'Video erstellen';

  @override
  String videoWorking(int percent) {
    return 'Video wird erstellt … $percent %';
  }

  @override
  String get videoDone => 'Dein Video ist fertig.';

  @override
  String get videoShare => 'Teilen';

  @override
  String get videoSave => 'Speichern …';

  @override
  String get videoSaveToPhotos => 'In Fotos speichern';

  @override
  String get videoSavedToPhotos => 'In Fotos gespeichert.';

  @override
  String get videoPhotosFailed =>
      'Das Video konnte nicht in Fotos gespeichert werden. Prüfe in den Einstellungen, ob die App Fotos hinzufügen darf.';

  @override
  String get videoFailed =>
      'Das Video konnte auf diesem Gerät nicht erstellt werden.';

  @override
  String get videoRetry => 'Erneut versuchen';

  @override
  String get videoBoard => 'Tafel';

  @override
  String get videoBoardWhite => 'Whiteboard';

  @override
  String get videoBoardChalk => 'Kreidetafel';

  @override
  String get videoBoardGlass => 'Glas';

  @override
  String get videoBoardGreen => 'Greenscreen';

  @override
  String get videoBoardGreenHint =>
      'Ein einfarbig grüner Hintergrund, um die Zeichnung in deinem Videoeditor über andere Aufnahmen zu legen.';

  @override
  String get videoTool => 'Werkzeug';

  @override
  String get videoToolPen => 'Stift';

  @override
  String get videoToolMarker => 'Marker';

  @override
  String get videoToolChalk => 'Kreide';

  @override
  String get videoToolPencil => 'Bleistift';

  @override
  String get videoSkin => 'Hautton';

  @override
  String videoSkinTone(int number) {
    return 'Hautton $number';
  }

  @override
  String get videoSleeve => 'Ärmel';

  @override
  String videoSleeveColor(int number) {
    return 'Ärmel $number';
  }

  @override
  String get videoSleeveNone => 'Kein Ärmel';

  @override
  String get videoLeftHanded => 'Linke Hand';

  @override
  String get videoPages => 'Seiten';

  @override
  String get videoPagesCurrent => 'Diese Seite';

  @override
  String get videoPagesAll => 'Alle Seiten';

  @override
  String get videoClean => 'Ohne Wasserzeichen';

  @override
  String get videoPlanChalk =>
      'Dein Video mit Kreidetafel und ohne Wasserzeichen';

  @override
  String get videoPlanGlass =>
      'Dein Video mit Glastafel und ohne Wasserzeichen';

  @override
  String get videoPlanGreen =>
      'Dein Video mit Greenscreen und ohne Wasserzeichen';

  @override
  String get videoPlanHand =>
      'Dein Video mit der gewählten Hand und ohne Wasserzeichen';

  @override
  String get videoPlanPages =>
      'Dein Video mit allen Seiten und ohne Wasserzeichen';

  @override
  String videoPlanLength(String length) {
    return 'Dein Video ($length) ohne Wasserzeichen';
  }

  @override
  String get videoPlanClean => 'Dein Video in 1080p ohne Wasserzeichen';

  @override
  String get videoPlanFree => 'Mit Gratis-Optionen erstellen';

  @override
  String get videoKeepEditing =>
      'Bearbeite es in CapCut oder einem anderen Editor weiter';

  @override
  String get videoAgain => 'Optionen ändern';

  @override
  String plusReasonVideo(String plan) {
    return 'Alle Tafeln und Hände, längere Videos und kein Wasserzeichen gehören zu $plan';
  }

  @override
  String get plusBenefitVideo =>
      'Videos, wie du sie willst, ohne Wasserzeichen';

  @override
  String get plusBenefitVideoDetail =>
      'Kreidetafel, Glas und Greenscreen, jede Hand, alle Seiten, bis zu 3 min in 1080p';

  @override
  String get settingsDeviceAccount => 'Konto auf diesem Gerät';

  @override
  String settingsDeviceAccountDetail(String plan) {
    return 'Füge deine E-Mail hinzu, um $plan auf deinen anderen Geräten zu nutzen';
  }

  @override
  String get settingsDeviceAccountAddEmail => 'E-Mail hinzufügen';

  @override
  String settingsDeviceAccountFooter(String plan) {
    return 'Wenn du dich mit einem bestehenden Konto anmeldest, tippe dort auf „Käufe wiederherstellen“, um $plan mitzunehmen.';
  }

  @override
  String get accountDeleteBodyDevice =>
      'Das Konto auf diesem Gerät, deine Projekte in der Cloud samt Dateien und dein Zugang zu geteilten Projekten werden endgültig gelöscht. Dokumente auf diesem Gerät bleiben unberührt.';

  @override
  String get settingsPlusDetailAi =>
      'KI, die zeichnet, alle Papiere, alle Vorlagen und mehr';

  @override
  String get settingsPlusDetail => 'Alle Papiere, Cover, Vorlagen und mehr';

  @override
  String plusWelcomeTitle(String plan) {
    return 'Willkommen bei $plan';
  }

  @override
  String get plusWelcomeBody => 'Das alles steht dir jetzt offen.';

  @override
  String get plusWelcomeStart => 'Los geht’s';

  @override
  String get plusTryIt => 'Testen';

  @override
  String plusOwnedTitle(String plan) {
    return 'Dein $plan';
  }

  @override
  String get plusOwnedManage => 'Abo verwalten';

  @override
  String get plusOwnedOpenPage => 'Abo-Seite öffnen';

  @override
  String get plusOwnedRenews =>
      'Dein Abo verlängert sich automatisch. Du kannst es jederzeit ändern oder kündigen.';

  @override
  String get plusOwnedLifetime => 'Für immer deins, ohne Verlängerung.';

  @override
  String get settingsPlusOwnedDetail => 'Alles ist freigeschaltet';

  @override
  String packDownloadUsageBy(String owner) {
    return 'Was $owner zu diesen Symbolen sagt';
  }

  @override
  String packDownloadOwnerPage(String owner) {
    return 'Seite von $owner öffnen';
  }

  @override
  String get packDownloadAdd => 'Laden und hinzufügen';

  @override
  String get packDownloadUpdate => 'Laden und aktualisieren';

  @override
  String packDownloadFrom(String owner) {
    return 'Die ZIP-Datei kommt direkt von $owner auf dieses Gerät und wird gelöscht, sobald die Bibliothek erstellt ist.';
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

    return 'Wird geladen … $doneString von $totalString MB';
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

    return 'ZIP $file von $files wird geladen … $doneString von $totalString MB';
  }

  @override
  String packDownloadProgressNoSize(double done) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);

    return 'Wird geladen … $doneString MB';
  }

  @override
  String get packDownloadCancel => 'Abbrechen';

  @override
  String get packDownloadCancelled =>
      'Download gestoppt. Es wurde nichts hinzugefügt.';

  @override
  String packDownloadFailed(String owner) {
    return 'Der Download von $owner hat nicht geklappt oder wurde unterbrochen. Prüfe die Verbindung und versuche es erneut.';
  }

  @override
  String packDownloadUnexpected(String owner) {
    return 'Von $owner kam nicht der Symbol-Download, vielleicht wurde er verschoben. Öffne die Seite, lade die ZIP-Datei und nutze „Ich habe die ZIP-Datei schon“.';
  }

  @override
  String get packDownloadHaveZip => 'Ich habe die ZIP-Datei schon';

  @override
  String get accountContinueApple => 'Mit Apple fortfahren';

  @override
  String get accountContinueGoogle => 'Mit Google fortfahren';

  @override
  String get accountContinueEmail => 'Mit E-Mail fortfahren';

  @override
  String get accountSocialEmailTaken =>
      'Zu dieser E-Mail gibt es schon ein Konto. Fahre mit E-Mail fort und melde dich mit dem Passwort an.';

  @override
  String accountSocialFailed(String provider) {
    return 'Die Anmeldung mit $provider hat nicht geklappt. Versuche es erneut.';
  }

  @override
  String plusWebBody(String plan, String app) {
    return '$plan kaufst du in der App $app auf Handy, Tablet oder Computer. Melde dich hier mit demselben Konto an, dann funktioniert es auch im Browser.';
  }

  @override
  String get plusWebSignIn => 'Schon abonniert? Anmelden';

  @override
  String get plusWebCheck => 'Mein Abo erneut prüfen';

  @override
  String plusWebNotYet(String plan) {
    return 'Dieses Konto hat $plan noch nicht.';
  }

  @override
  String get plusWebPricing => 'Abos und Preise';

  @override
  String get plusWebDownload => 'App laden';

  @override
  String get accountStaySignedIn => 'In diesem Browser angemeldet bleiben';

  @override
  String get accountStaySignedInHint =>
      'An einem gemeinsam genutzten Computer ausschalten: Dann meldet dich das Schließen des Tabs ab.';

  @override
  String tabElsewhereTitle(String app) {
    return '$app ist in einem anderen Tab geöffnet';
  }

  @override
  String get tabElsewhereBody =>
      'Deine Dokumente liegen in diesem Browser. Damit nichts überschrieben wird, arbeitet immer nur ein Tab daran.';

  @override
  String tabElsewhereUseHere(String app) {
    return '$app hier verwenden';
  }

  @override
  String get cmdInsertMermaid => 'Diagramm aus Mermaid …';

  @override
  String get mermaidTitle => 'Diagramm aus Mermaid';

  @override
  String get mermaidFieldLabel => 'Mermaid-Text';

  @override
  String get mermaidFieldHint =>
      'flowchart TD\n  A[Start] --> B(Prüfen)\n  B -->|OK| C[Fertig]';

  @override
  String get mermaidPaste => 'Einsetzen';

  @override
  String get mermaidInsert => 'Diagramm einfügen';

  @override
  String mermaidElements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente',
      one: '1 Element',
    );
    return '$_temp0';
  }

  @override
  String mermaidLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Verbindungen',
      one: '1 Verbindung',
      zero: 'keine Verbindungen',
    );
    return '$_temp0';
  }

  @override
  String mermaidReady(String elements, String links) {
    return '$elements, $links. Daraus werden Formen, die du bewegen und bearbeiten kannst.';
  }

  @override
  String mermaidNotDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diese $count Zeilen kommen nicht in die Zeichnung:',
      one: 'Diese Zeile kommt nicht in die Zeichnung:',
    );
    return '$_temp0';
  }

  @override
  String mermaidNotDrawnLine(int line, String text) {
    return 'Zeile $line: $text';
  }

  @override
  String mermaidNotDrawnMore(int count) {
    return 'und $count weitere';
  }

  @override
  String get mermaidNote =>
      'Auf diesem Gerät gelesen: ohne Konto, ohne Abo, ohne Internet. Fluss-, Zustands-, Sequenz-, Klassen- und ER-Diagramme.';

  @override
  String mermaidTooLong(int max) {
    return 'Der Text ist zu lang: Das Limit liegt bei $max Zeichen.';
  }

  @override
  String mermaidUnsupportedKind(String kind) {
    return 'Diagramme vom Typ „$kind“ werden noch nicht unterstützt. Fluss-, Zustands-, Sequenz-, Klassen- und ER-Diagramme schon.';
  }

  @override
  String get mermaidNoHeader =>
      'Beginne mit dem Diagrammtyp: „flowchart TD“, „stateDiagram-v2“, „sequenceDiagram“, „classDiagram“ oder „erDiagram“.';

  @override
  String mermaidSyntax(int line, String part) {
    return 'Zeile $line: nicht verstanden: „$part“.';
  }

  @override
  String mermaidUnsupported(int line) {
    return 'Zeile $line: Dieser Teil von Mermaid wird noch nicht unterstützt.';
  }

  @override
  String mermaidGroupLink(int line, String name) {
    return 'Zeile $line: Eine Verbindung zu „$name“ als Ganzem wird nicht unterstützt. Verbinde mit einem Element darin.';
  }

  @override
  String mermaidUnclosed(int line, String name) {
    return 'Zeile $line: „$name“ wird nie geschlossen.';
  }

  @override
  String mermaidTooMany(int nodes, int links) {
    return 'Zu groß: höchstens $nodes Elemente und $links Verbindungen.';
  }

  @override
  String get mermaidNoNodes => 'Es gibt noch nichts zu zeichnen.';
}
