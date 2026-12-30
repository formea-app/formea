// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppL10nNl extends AppL10n {
  AppL10nNl([String locale = 'nl']) : super(locale);

  @override
  String get homeBoardHint => 'Plaknotities';

  @override
  String get homeDiagramHint => 'Stroomdiagram, UML';

  @override
  String get homeSketchHint => 'Vrij tekenen';

  @override
  String get homeNotebookHint => 'Handgeschreven';

  @override
  String get homeTemplates => 'Begin met een sjabloon';

  @override
  String get homeRecent => 'Recent';

  @override
  String get homeFavorites => 'Favorieten';

  @override
  String get homeTrash => 'Prullenmand';

  @override
  String get homeEmpty =>
      'Kies hierboven een kaart om je eerste document te maken.';

  @override
  String get homeSearch => 'Documenten zoeken';

  @override
  String homeNoMatch(String query) {
    return 'Geen resultaten voor “$query”.';
  }

  @override
  String get homeInside => 'In je documenten';

  @override
  String get homeInsideReading => 'Je documenten worden doorzocht…';

  @override
  String get homeInsideHandwriting => 'Je handschrift wordt nog gelezen…';

  @override
  String homeInsideMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count pagina\'s',
      one: 'Nog 1 pagina',
    );
    return '$_temp0';
  }

  @override
  String homeTrashNote(int days) {
    return 'Documenten in de prullenmand worden na $days dagen verwijderd.';
  }

  @override
  String get homeTrashEmpty => 'De prullenmand is leeg.';

  @override
  String get homeBack => 'Terug naar de documenten';

  @override
  String get homeQuickPage => 'Snelle notitie';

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
    return 'Maak nu iets en het komt in $name.';
  }

  @override
  String get homeSubjects => 'Vakken';

  @override
  String get homeAllDocuments => 'Alle';

  @override
  String get subjectAdd => 'Vak toevoegen';

  @override
  String get subjectNewTitle => 'Nieuw vak';

  @override
  String get subjectEditTitle => 'Vak bewerken';

  @override
  String get subjectNameLabel => 'Naam';

  @override
  String get subjectNameHint => 'Wiskunde, Geschiedenis, Scheikunde…';

  @override
  String get subjectColorLabel => 'Kleur';

  @override
  String get subjectIconLabel => 'Symbool';

  @override
  String get subjectCreate => 'Toevoegen';

  @override
  String get subjectSave => 'Opslaan';

  @override
  String get subjectRename => 'Naam wijzigen…';

  @override
  String get subjectRecolor => 'Kleur wijzigen…';

  @override
  String get subjectChangeIcon => 'Symbool wijzigen…';

  @override
  String get subjectDelete => 'Vak verwijderen…';

  @override
  String subjectDeleteTitle(String name) {
    return '“$name” verwijderen?';
  }

  @override
  String get subjectDeleteBody =>
      'De documenten blijven bewaard en staan nog bij Alle.';

  @override
  String get subjectDeleteAction => 'Verwijderen';

  @override
  String get subjectIconBook => 'Lezen';

  @override
  String get subjectIconCalculator => 'Wiskunde';

  @override
  String get subjectIconFlask => 'Scheikunde';

  @override
  String get subjectIconAtom => 'Natuurkunde';

  @override
  String get subjectIconLeaf => 'Biologie';

  @override
  String get subjectIconGlobe => 'Aardrijkskunde';

  @override
  String get subjectIconLandmark => 'Geschiedenis';

  @override
  String get subjectIconLanguages => 'Talen';

  @override
  String get subjectIconPalette => 'Kunst';

  @override
  String get subjectIconMusic => 'Muziek';

  @override
  String get subjectIconCode => 'Informatica';

  @override
  String get subjectIconDumbbell => 'Sport';

  @override
  String get entryMoveToSubject => 'Verplaatsen naar vak';

  @override
  String get entryNoSubject => 'Geen vak';

  @override
  String get entryNewSubject => 'Nieuw vak…';

  @override
  String get entryOpen => 'Openen';

  @override
  String get entryRename => 'Naam wijzigen…';

  @override
  String get entryDuplicate => 'Dupliceren';

  @override
  String get entryFavorite => 'Aan favorieten toevoegen';

  @override
  String get entryUnfavorite => 'Uit favorieten verwijderen';

  @override
  String get entryTrash => 'Naar prullenmand';

  @override
  String get entryRestore => 'Terugzetten';

  @override
  String get entryDelete => 'Definitief verwijderen';

  @override
  String get entryActions => 'Meer acties';

  @override
  String get editedJustNow => 'Zojuist bewerkt';

  @override
  String editedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuten',
      one: '1 minuut',
    );
    return '$_temp0 geleden bewerkt';
  }

  @override
  String editedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uur',
      one: '1 uur',
    );
    return '$_temp0 geleden bewerkt';
  }

  @override
  String get editedYesterday => 'Gisteren bewerkt';

  @override
  String editedOn(String date) {
    return 'Bewerkt op $date';
  }

  @override
  String get untitled => 'Naamloos';

  @override
  String copyOf(String title) {
    return '$title kopie';
  }

  @override
  String get defaultPageName => 'Pagina 1';

  @override
  String get defaultLayerName => 'Laag 1';

  @override
  String get cmdNew => 'Nieuw';

  @override
  String get cmdOpen => 'Openen…';

  @override
  String get cmdSave => 'Opslaan';

  @override
  String get cmdSaveAs => 'Opslaan als…';

  @override
  String get cmdClose => 'Sluiten';

  @override
  String get cmdImportDrawio => 'draw.io importeren…';

  @override
  String get cmdImportPdf => 'PDF importeren…';

  @override
  String get cmdVersions => 'Eerdere versies';

  @override
  String get versionsEmpty =>
      'Eerdere versies van dit document verschijnen hier terwijl je werkt.';

  @override
  String get versionsFooter =>
      'Alleen op dit apparaat bewaard. Als er te weinig ruimte is, gaan de oudste eerst weg.';

  @override
  String versionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagina’s',
      one: '1 pagina',
    );
    return '$_temp0';
  }

  @override
  String get versionRestoreMessage =>
      'Als je teruggaat, blijft het document van nu in deze lijst.';

  @override
  String get versionRestore => 'Terug naar deze versie';

  @override
  String get versionOpenCopy => 'Openen als kopie';

  @override
  String get versionFailed =>
      'Die versie kon niet worden geopend. Het document is niet veranderd.';

  @override
  String get cmdFind => 'Zoeken…';

  @override
  String get cmdPresent => 'Presenteren';

  @override
  String importedPageName(int number) {
    return 'Pagina $number';
  }

  @override
  String get cmdInsertImage => 'Afbeelding…';

  @override
  String get cmdHome => 'Start';

  @override
  String get cmdSettings => 'Instellingen…';

  @override
  String cmdAbout(String appName) {
    return 'Over $appName';
  }

  @override
  String get menuFile => 'Bestand';

  @override
  String get menuEdit => 'Bewerken';

  @override
  String get menuInsert => 'Invoegen';

  @override
  String get menuArrange => 'Schikken';

  @override
  String get menuView => 'Weergave';

  @override
  String get menuWindow => 'Venster';

  @override
  String get menuHelp => 'Help';

  @override
  String get menuOpenRecent => 'Recent geopend';

  @override
  String get menuNoRecent => 'Geen recente bestanden';

  @override
  String get menuExport => 'Exporteren';

  @override
  String get exportEditable => 'Bewerkbaar in Formea';

  @override
  String get exportEditableDetail =>
      'Bewaart ook het document in de afbeelding, zelfs wat bedekt is.';

  @override
  String get exportDrawioDetail =>
      'Alle pagina’s, om daar verder te bewerken. Handschrift gaat mee als afbeelding.';

  @override
  String get menuButton => 'Menu';

  @override
  String tabClose(String title) {
    return '$title sluiten';
  }

  @override
  String get tabUnsaved => 'Nog niet opgeslagen';

  @override
  String get statusSaving => 'Opslaan…';

  @override
  String bannerSaveFailed(String title) {
    return '“$title” kon niet worden opgeslagen. Je wijzigingen zijn er nog.';
  }

  @override
  String get bannerRetry => 'Opnieuw proberen';

  @override
  String get bannerSaveCopy => 'Kopie opslaan…';

  @override
  String get renameTitle => 'Naam wijzigen';

  @override
  String get renameLabel => 'Titel';

  @override
  String get renameConfirm => 'Naam wijzigen';

  @override
  String get dialogCancel => 'Annuleren';

  @override
  String get deleteForeverTitle => 'Definitief verwijderen?';

  @override
  String deleteForeverBody(String name) {
    return '“$name” wordt verwijderd en kan niet worden teruggehaald.';
  }

  @override
  String get deleteForeverAction => 'Verwijderen';

  @override
  String get importTitle => 'draw.io-bestand importeren?';

  @override
  String importBody(String name) {
    return '“$name” is een draw.io-diagram. Importeren als nieuw document?';
  }

  @override
  String get importAction => 'Importeren';

  @override
  String get importWarningsTitle => 'Geïmporteerd met verschillen';

  @override
  String get importKeptNote =>
      'Wat je niet wijzigt, gaat terug naar draw.io zoals het was, ook wat hier niet te zien is.';

  @override
  String get importWarningsIntro =>
      'Sommige dingen zien er anders uit dan in het origineel:';

  @override
  String get importWarningsOk => 'OK';

  @override
  String importSummaryTitle(int imported, int total) {
    return '$imported van $total bestanden geïmporteerd';
  }

  @override
  String get importSummaryWhere =>
      'Wat is geïmporteerd staat in je bibliotheek.';

  @override
  String get warnUnknownShape =>
      'Vormen zonder equivalent, getekend als rechthoeken';

  @override
  String get warnApproximatedShape => 'Vormen, vervangen door de best passende';

  @override
  String get warnUnsupportedStyle => 'Vereenvoudigde stijlinstellingen';

  @override
  String get warnUnsupportedArrow =>
      'Pijlpunten, vervangen door de best passende';

  @override
  String get warnUnresolvedEndpoint => 'Verbindingen met een los uiteinde';

  @override
  String get warnDroppedLink =>
      'Links die geen webadres zijn en hier niet opengaan';

  @override
  String get warnExternalImage =>
      'Afbeeldingen van het web, bewaard als plaatsaanduiding';

  @override
  String get warnUnreadableImage => 'Onleesbare afbeeldingen';

  @override
  String get warnMisplacedCell => 'Elementen verplaatst naar de eerste laag';

  @override
  String get warnDroppedContent => 'Inhoud die hier niet wordt getoond';

  @override
  String get warnHiddenContent =>
      'Verborgen in het origineel: blijft verborgen, maar zit in de kopieën die je verstuurt';

  @override
  String get warnUnreadablePage => 'Onleesbare pagina’s, leeg geïmporteerd';

  @override
  String openLinkTitle(String site) {
    return '$site openen in de browser?';
  }

  @override
  String get openLinkAction => 'Openen';

  @override
  String get warnMissingIcons =>
      'Symbolen die als vakken verschijnen tot je hun bibliotheek toevoegt';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String get settingsAppearance => 'Weergave';

  @override
  String get themeSystem => 'Zoals het systeem';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get settingsLanguage => 'Taal';

  @override
  String get languageSystem => 'Zoals het systeem';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get settingsNewDocuments => 'Nieuwe documenten beginnen als';

  @override
  String get settingsPen => 'Alleen met de pen tekenen';

  @override
  String get settingsPenHint =>
      'Als je een pen gebruikt, verplaatsen en selecteren je vingers in plaats van te tekenen.';

  @override
  String get settingsRest => 'Je hand laten rusten tijdens het schrijven';

  @override
  String get settingsRestHint =>
      'Voor een vinger of een pen zonder batterij. Met de pen of de gum in de hand telt maar één aanraking, dus je hand kan op het scherm liggen. Kies eerst Selecteren om de pagina te verplaatsen.';

  @override
  String get settingsHold => 'Tekenen en vasthouden';

  @override
  String get settingsHoldHint =>
      'Stop even aan het einde van een streek en een ruwe lijn of vorm wordt netjes.';

  @override
  String get settingsScribble => 'Doorkrassen om te wissen';

  @override
  String get settingsScribbleHint =>
      'Ga met de pen heen en weer over wat je schreef en het is weg. Het potlood en de markeerstift wissen nooit.';

  @override
  String get backupSection => 'Back-up';

  @override
  String get backupAll => 'Back-up van alles maken…';

  @override
  String get backupRestore => 'Back-up terugzetten…';

  @override
  String get backupHint =>
      'Al je documenten in één bestand, dat je bewaart waar je wilt. Gratis en zonder account. Terugzetten voegt alleen toe: niets van wat je hier hebt, wordt vervangen of verwijderd. Eerdere versies zitten er niet in.';

  @override
  String get backupBusy => 'Bezig…';

  @override
  String get backupDone => 'Back-up bewaard';

  @override
  String backupCount(int count) {
    return 'Documenten in de back-up: $count';
  }

  @override
  String backupLeftOut(int count) {
    return 'Niet leesbaar en dus niet opgenomen: $count';
  }

  @override
  String get restoreDone => 'Back-up teruggezet';

  @override
  String restoreAdded(int count) {
    return 'Toegevoegde documenten: $count';
  }

  @override
  String restoreAlready(int count) {
    return 'Stonden er al, ongewijzigd: $count';
  }

  @override
  String restoreLeftOut(int count) {
    return 'Konden niet worden toegevoegd: $count';
  }

  @override
  String restoreNotABackup(String name) {
    return 'Er staan geen Formea-documenten in ‘$name’.';
  }

  @override
  String get backupFailed =>
      'Dat is niet gelukt. Kijk of er genoeg vrije ruimte is en probeer het opnieuw.';

  @override
  String get settingsDone => 'Gereed';

  @override
  String get aboutBody =>
      'Whiteboards en diagrammen op een eindeloos canvas. Geen account nodig: je documenten blijven op dit apparaat.';

  @override
  String noticeSaveFailed(String title) {
    return '“$title” kon niet worden opgeslagen.';
  }

  @override
  String noticeNotABoardFile(String name) {
    return '“$name” is geen document dat deze app kan openen.';
  }

  @override
  String noticeCorruptFile(String name) {
    return '“$name” is beschadigd en kon niet worden geopend.';
  }

  @override
  String noticeNeedsNewerApp(String name) {
    return '“$name” is gemaakt met een nieuwere versie. Werk de app bij om het te openen.';
  }

  @override
  String noticeUnreadableFile(String name) {
    return '“$name” kon niet worden gelezen. Misschien is het verplaatst of verwijderd.';
  }

  @override
  String noticeNotDrawio(String name) {
    return '“$name” is geen draw.io-diagram.';
  }

  @override
  String noticePictureOnly(String name) {
    return '“$name” is alleen een afbeelding: het document is er niet in opgeslagen.';
  }

  @override
  String noticeMalformedDrawio(String name) {
    return '“$name” is beschadigd en kon niet worden geïmporteerd.';
  }

  @override
  String noticeDrawioTooLarge(String name) {
    return '“$name” is te groot om te importeren.';
  }

  @override
  String noticePdfUnreadable(String name) {
    return 'De PDF “$name” kon niet worden geopend.';
  }

  @override
  String noticePdfPassword(String name) {
    return 'De PDF “$name” heeft een wachtwoord. Verwijder het en importeer de PDF opnieuw.';
  }

  @override
  String noticePdfTooLarge(String name) {
    return 'De PDF “$name” is te groot om te importeren.';
  }

  @override
  String get noticeExported => 'Geëxporteerd.';

  @override
  String get noticeExportFailed => 'Het exporteren is mislukt.';

  @override
  String get noticeUndoPartial =>
      'Sommige wijzigingen konden niet ongedaan worden gemaakt.';

  @override
  String get noticeRedoPartial =>
      'Sommige wijzigingen konden niet opnieuw worden uitgevoerd.';

  @override
  String get noticeRestHand => 'Je hand mag rusten terwijl je schrijft.';

  @override
  String get noticeRestHandAction => 'Aanzetten';

  @override
  String get presentKeepTitle => 'Bewaren wat je hebt geschreven?';

  @override
  String get presentKeepVersions =>
      'Als je het weggooit, blijft het bij “Eerdere versies” staan.';

  @override
  String get presentKeepUndo =>
      'Als je het weggooit, haalt Ongedaan maken het terug.';

  @override
  String get presentKeep => 'Bewaren';

  @override
  String get presentDiscard => 'Weggooien wat ik schreef';

  @override
  String outsideUnsupported(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count onderdelen konden niet worden overgenomen.',
      one: '1 onderdeel kon niet worden overgenomen.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnreadableImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count afbeeldingen konden niet worden gelezen.',
      one: '1 afbeelding kon niet worden gelezen.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnconvertedImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count afbeeldingen hebben een indeling die dit apparaat niet kan omzetten.',
      one:
          '1 afbeelding heeft een indeling die dit apparaat niet kan omzetten.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideImageTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count afbeeldingen zijn te groot.',
      one: '1 afbeelding is te groot.',
    );
    return '$_temp0';
  }

  @override
  String get outsidePasteTooLarge =>
      'Dat was te veel in één keer. Een deel is weggelaten.';

  @override
  String outsideTooManyPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count afbeeldingen zijn weggelaten: te veel in één keer.',
      one: '1 afbeelding is weggelaten: te veel in één keer.',
    );
    return '$_temp0';
  }

  @override
  String get outsideTextTruncated => 'De tekst was te lang en is ingekort.';

  @override
  String get outsideNewerClipboard =>
      'Dit is gekopieerd uit een nieuwere versie en kan hier niet worden geplakt.';

  @override
  String outsideFailed(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count onderdelen konden door een probleem in de app niet worden overgenomen.',
      one:
          '1 onderdeel kon door een probleem in de app niet worden overgenomen.',
    );
    return '$_temp0 $detail';
  }

  @override
  String get tplClassDiagram => 'Klassendiagram';

  @override
  String get tplSequence => 'Sequentie';

  @override
  String get tplFlowchart => 'Stroomdiagram';

  @override
  String get tplClientServer => 'Client en server';

  @override
  String get tplErModel => 'Datamodel';

  @override
  String get tplNetwork => 'Netwerk';

  @override
  String get tplCircuit => 'Schakeling';

  @override
  String get tplBrainstorm => 'Brainstorm';

  @override
  String get tplKanban => 'Takenbord';

  @override
  String get tplRetrospective => 'Retrospective';

  @override
  String get tplClassEntity => 'Entiteit';

  @override
  String get tplClassEntityBody => '+ id: Id\n+ gemaakt: Datum';

  @override
  String get tplClassUser => 'Gebruiker';

  @override
  String get tplClassUserBody =>
      '+ naam: Tekst\n+ email: Tekst\n---\n+ bestellen()';

  @override
  String get tplClassOrder => 'Bestelling';

  @override
  String get tplClassOrderBody =>
      '+ totaal: Getal\n+ status: Tekst\n---\n+ betalen()';

  @override
  String get tplClassPlaces => 'plaatst';

  @override
  String get tplSeqUser => 'Gebruiker';

  @override
  String get tplSeqApp => 'App';

  @override
  String get tplSeqServer => 'Server';

  @override
  String get tplSeqRequest => 'Lijst openen';

  @override
  String get tplSeqQuery => 'Items ophalen';

  @override
  String get tplSeqResult => 'Items';

  @override
  String get tplSeqResponse => 'Lijst tonen';

  @override
  String get tplFlowStart => 'Start';

  @override
  String get tplFlowStep => 'Werk uitvoeren';

  @override
  String get tplFlowCheck => 'Klopt het?';

  @override
  String get tplFlowFix => 'Aanpassen';

  @override
  String get tplFlowEnd => 'Klaar';

  @override
  String get tplYes => 'Ja';

  @override
  String get tplNo => 'Nee';

  @override
  String get tplCsClient => 'Client';

  @override
  String get tplCsBalancer => 'Load balancer';

  @override
  String get tplCsServer => 'Server';

  @override
  String get tplCsCache => 'Cache';

  @override
  String get tplCsDatabase => 'Database';

  @override
  String get tplErCustomer => 'Klant';

  @override
  String get tplErCustomerBody => 'PK id\nnaam\nemail';

  @override
  String get tplErOrder => 'Bestelling';

  @override
  String get tplErOrderBody => 'PK id\nFK klant_id\ntotaal';

  @override
  String get tplErPlaces => 'plaatst';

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
  String get tplBrainTopic => 'Hoofdonderwerp';

  @override
  String tplBrainIdea(int n) {
    return 'Idee $n';
  }

  @override
  String get tplKanbanTodo => 'Te doen';

  @override
  String get tplKanbanDoing => 'Mee bezig';

  @override
  String get tplKanbanDone => 'Klaar';

  @override
  String tplKanbanTask(int n) {
    return 'Taak $n';
  }

  @override
  String get tplRetroWell => 'Ging goed';

  @override
  String get tplRetroImprove => 'Kan beter';

  @override
  String get tplRetroActions => 'Acties';

  @override
  String get tplRetroNote => 'Notitie toevoegen';

  @override
  String get libManagerTitle => 'Vormenbibliotheken';

  @override
  String libManagerShapes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString vormen',
      one: '1 vorm',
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
      other: '$countString symbolen',
      one: '1 symbool',
    );
    return '$_temp0';
  }

  @override
  String libManagerRelease(String release) {
    return 'Versie $release';
  }

  @override
  String get libManagerAddHeading =>
      'Bibliotheek uit de officiële download toevoegen';

  @override
  String get libManagerAddIntro =>
      'Deze symbolensets worden op dit apparaat gemaakt uit het zipbestand van de eigenaar.';

  @override
  String get libManagerAdd => 'Toevoegen…';

  @override
  String get libManagerUpdate => 'Bijwerken…';

  @override
  String get libManagerRemove => 'Verwijderen';

  @override
  String libManagerRemoveTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String get libManagerRemoveBody =>
      'De symbolen verdwijnen uit het vormenpaneel. Documenten die ze gebruiken, tonen plaatsaanduidingen tot je de bibliotheek weer toevoegt.';

  @override
  String libManagerRemoveFailed(String name) {
    return '$name kon niet worden verwijderd.';
  }

  @override
  String packImportTitle(String name) {
    return '$name toevoegen';
  }

  @override
  String packUpdateTitle(String name) {
    return '$name bijwerken';
  }

  @override
  String get packImportStepDownload =>
      'Download het symbolenpakket van de website van de eigenaar.';

  @override
  String get packImportOpenPage => 'Downloadpagina openen';

  @override
  String get packImportCopyAddress => 'Adres kopiëren';

  @override
  String get packImportCopied => 'Adres gekopieerd';

  @override
  String get packImportOpenFailed =>
      'De browser kon niet worden geopend. Kopieer het adres en open het zelf.';

  @override
  String get packImportStepChoose =>
      'Kies het gedownloade zipbestand. Bestaat het pakket uit meer zipbestanden, kies ze dan allemaal tegelijk.';

  @override
  String get packImportChoose => 'Zipbestanden kiezen…';

  @override
  String get packImportBuilding => 'Bibliotheek wordt gemaakt…';

  @override
  String packImportAdded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString symbolen toegevoegd aan het vormenpaneel.',
      one: '1 symbool toegevoegd aan het vormenpaneel.',
    );
    return '$_temp0';
  }

  @override
  String packImportNotThisDownload(String name) {
    return 'Deze bestanden zijn niet de symbolendownload van $name. Kies het zipbestand van de pagina van de eigenaar.';
  }

  @override
  String packImportUnreadable(String file) {
    return '“$file” is geen leesbaar zipbestand.';
  }

  @override
  String get packImportFailed =>
      'De bibliotheek kon niet worden gemaakt of opgeslagen.';

  @override
  String get packImportLocal =>
      'De bibliotheek wordt op dit apparaat gemaakt. Er wordt niets geüpload.';

  @override
  String get packImportDone => 'Gereed';

  @override
  String get packImportLocalWeb =>
      'De bibliotheek wordt in deze browser gemaakt en blijft daar. Er wordt niets geüpload.';

  @override
  String get homeTitle => 'Documenten';

  @override
  String get homeMore => 'Meer';

  @override
  String get homeNewTooltip => 'Nieuw document';

  @override
  String get homeAllTemplates => 'Alle sjablonen';

  @override
  String get menuOpenDocuments => 'Geopende documenten';

  @override
  String get menuLibraries => 'Vormenbibliotheken…';

  @override
  String get docActions => 'Documentacties';

  @override
  String get dialogOk => 'OK';

  @override
  String get aboutLicenses => 'Licenties';

  @override
  String get licensesTitle => 'Licenties';

  @override
  String get settingsPenSection => 'Pen';

  @override
  String plusTitle(String plan) {
    return '$plan';
  }

  @override
  String get plusHeadline => 'Alles, zonder limieten';

  @override
  String plusReasonPapers(String plan) {
    return 'Dit papier hoort bij $plan';
  }

  @override
  String plusReasonCovers(String plan) {
    return 'Deze omslag hoort bij $plan';
  }

  @override
  String plusReasonTemplates(String plan) {
    return 'Kant-en-klare sjablonen horen bij $plan';
  }

  @override
  String plusReasonLibraries(String plan) {
    return 'Bibliotheken importeren hoort bij $plan';
  }

  @override
  String plusReasonShapes(String plan) {
    return 'Eigen vormen horen bij $plan';
  }

  @override
  String get plusBenefitPapers => 'Alle papiersoorten en omslagen';

  @override
  String get plusBenefitPapersDetail =>
      'Cornell, planners, muziek, millimeterpapier en meer';

  @override
  String get plusBenefitTemplates => 'Kant-en-klare sjablonen';

  @override
  String get plusBenefitTemplatesDetail =>
      'Klassendiagrammen, stroomdiagrammen, netwerken, kanban en meer';

  @override
  String get plusBenefitLibraries => 'Vormenbibliotheken importeren';

  @override
  String get plusBenefitLibrariesDetail =>
      'Haal bibliotheken van anderen binnen of maak je eigen vormen';

  @override
  String get plusOfferYearly => 'Jaarlijks';

  @override
  String get plusOfferMonthly => 'Maandelijks';

  @override
  String get plusOfferLifetime => 'Voor altijd';

  @override
  String plusPriceYearly(String price) {
    return '$price per jaar';
  }

  @override
  String plusPriceMonthly(String price) {
    return '$price per maand';
  }

  @override
  String plusPriceLifetime(String price) {
    return '$price, eenmalig';
  }

  @override
  String plusTrialBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen gratis',
      one: '$days dag gratis',
    );
    return '$_temp0';
  }

  @override
  String get plusBuy => 'Ga door';

  @override
  String get plusRestore => 'Aankopen herstellen';

  @override
  String get plusTerms => 'Abonnementen worden verlengd tot je ze opzegt.';

  @override
  String get plusPreviewNote =>
      'Voorbeeld: er wordt niets in rekening gebracht.';

  @override
  String get plusDodoNote =>
      'Betalingen worden verwerkt door Dodo Payments, onze wederverkoper en merchant of record.';

  @override
  String get plusManageEmailed =>
      'We hebben je een e-mail gestuurd met de link om je abonnement te beheren.';

  @override
  String get plusManageFromReceipt =>
      'Open de link in de bon die Dodo Payments je mailde om je abonnement te beheren, of schrijf naar support.';

  @override
  String get plusUnavailable =>
      'De store is nu niet bereikbaar. Probeer het zo weer.';

  @override
  String get plusOpenCheckout => 'Betaalpagina openen';

  @override
  String get plusRetry => 'Opnieuw proberen';

  @override
  String get plusFailed => 'De aankoop kon niet worden voltooid.';

  @override
  String get plusNothingToRestore =>
      'Er zijn geen eerdere aankopen met dit account.';

  @override
  String plusActiveTitle(String plan) {
    return '$plan is actief';
  }

  @override
  String get plusActiveBody => 'Bedankt. Alles is ontgrendeld op dit apparaat.';

  @override
  String get plusDone => 'Gereed';

  @override
  String get settingsPlanFree => 'Gratis versie';

  @override
  String settingsPlanSee(String plan) {
    return '$plan bekijken';
  }

  @override
  String get audioTitle => 'Opnamen';

  @override
  String get audioRecord => 'Opnemen';

  @override
  String get audioStop => 'Opname stoppen';

  @override
  String get audioHint => 'Het geluid wordt bij deze pagina bewaard.';

  @override
  String get audioEmpty => 'Er is nog niets opgenomen op deze pagina.';

  @override
  String get audioPlay => 'Afspelen';

  @override
  String get audioPause => 'Pauze';

  @override
  String get audioDelete => 'Opname verwijderen';

  @override
  String get audioPosition => 'Positie in de opname';

  @override
  String get audioDenied =>
      'Sta de microfoon toe in de systeeminstellingen om op te nemen.';

  @override
  String get audioUnavailable => 'Dit apparaat kan geen geluid opnemen.';

  @override
  String get audioSaved => 'Opname bewaard op deze pagina';

  @override
  String get pageTextTitle => 'Tekst van deze pagina';

  @override
  String get pageTextReading => 'Pagina wordt gelezen…';

  @override
  String get pageTextEmpty => 'Er is geen tekst gevonden op deze pagina.';

  @override
  String get pageTextFailed => 'De pagina kon niet worden gelezen.';

  @override
  String get pageTextRetry => 'Opnieuw proberen';

  @override
  String get pageTextHint =>
      'Gelezen op dit apparaat. Controleer de tekst voor je hem gebruikt.';

  @override
  String get pageTextCopy => 'Tekst kopiëren';

  @override
  String get pageTextCopied => 'Tekst gekopieerd';

  @override
  String get cmdAiCreate => 'Maken met AI…';

  @override
  String get cmdAiOrganize => 'Ordenen met AI…';

  @override
  String get cmdAiComplete => 'Aanvullen met AI…';

  @override
  String plusReasonAi(String plan) {
    return 'AI in je documenten hoort bij $plan';
  }

  @override
  String get aiDoneCreate =>
      'Toegevoegd. Eén keer “Ongedaan maken” haalt het weg.';

  @override
  String get aiDoneOrganize =>
      'Pagina geordend. Eén keer “Ongedaan maken” zet alles terug.';

  @override
  String get aiDoneComplete =>
      'Tekst aangevuld. Eén keer “Ongedaan maken” haalt het weg.';

  @override
  String get aiDoneShape => 'Toegevoegd aan Mijn vormen.';

  @override
  String get aiShapeTitle => 'Vorm maken met AI';

  @override
  String get aiShapeAction => 'Vorm maken';

  @override
  String get aiShapePromptLabel => 'Beschrijf de vorm';

  @override
  String get aiShapePromptHint =>
      'Een centrifugaalpomp, een kogelkraan, een rackserver, een simpel bliksemlogo…';

  @override
  String get aiShapeNameLabel => 'Naam';

  @override
  String get aiShapeAdd => 'Naar Mijn vormen';

  @override
  String get aiShapeAddInsert => 'Toevoegen en invoegen';

  @override
  String get aiShapeAgain => 'Nog een proberen';

  @override
  String get aiShapePreviewNote =>
      'Hij volgt de kleuren van je document en is te verbinden zoals elke vorm.';

  @override
  String shapesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vormen toegevoegd aan Mijn vormen.',
      one: '1 vorm toegevoegd aan Mijn vormen.',
    );
    return '$_temp0';
  }

  @override
  String get shapesPartsLeftOut =>
      'Tekst en afbeeldingen in de bestanden zijn weggelaten.';

  @override
  String shapeUploadNoDrawing(String name) {
    return '“$name” bevat geen bruikbare tekening: alleen lijnen en gevulde vlakken worden een vorm.';
  }

  @override
  String shapeUploadTooLarge(String name) {
    return '“$name” is te gedetailleerd voor een vorm.';
  }

  @override
  String shapeUploadUnreadable(String name) {
    return '“$name” is geen SVG-tekening.';
  }

  @override
  String get shapeUploadFailed => 'Mijn vormen kon niet worden opgeslagen.';

  @override
  String get myShapesTitle => 'Mijn vormen';

  @override
  String get myShapesRename => 'Naam wijzigen';

  @override
  String get myShapesRemove => 'Verwijderen';

  @override
  String myShapesRemoveTitle(String name) {
    return '“$name” verwijderen?';
  }

  @override
  String get myShapesRemoveBody =>
      'De vorm verdwijnt uit Mijn vormen. Documenten die hem gebruiken, houden hem.';

  @override
  String get myShapesNone => 'Nog geen vormen.';

  @override
  String aiRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count AI-acties over deze maand.',
      one: 'Nog 1 AI-actie over deze maand.',
      zero: 'Geen AI-acties meer over deze maand.',
    );
    return '$_temp0';
  }

  @override
  String get aiSignedOut => 'Log opnieuw in om de AI te gebruiken.';

  @override
  String aiNeedsPlus(String plan) {
    return 'Voor de AI heb je $plan nodig.';
  }

  @override
  String get aiLimitReached =>
      'Je hebt alle AI-acties van deze maand gebruikt. Volgende maand krijg je nieuwe.';

  @override
  String get aiDeclined =>
      'De AI heeft dit verzoek geweigerd. Probeer het anders te formuleren.';

  @override
  String get aiIncomplete =>
      'Het antwoord kwam onvolledig terug. Probeer een kleiner verzoek.';

  @override
  String get aiTooLarge => 'Dit is te veel tekst. Probeer het met minder.';

  @override
  String get aiSlowDown =>
      'Te veel verzoeken in een minuut. Wacht even en probeer het opnieuw.';

  @override
  String get aiBusy =>
      'De AI is nu druk. Probeer het over een paar minuten opnieuw.';

  @override
  String get aiUnavailable =>
      'De AI is nu niet beschikbaar. Probeer het later opnieuw.';

  @override
  String get aiNetwork =>
      'Geen verbinding met de server. Controleer je internet en probeer het opnieuw.';

  @override
  String get aiBadAnswer =>
      'Het antwoord van de AI was niet bruikbaar. Probeer het opnieuw.';

  @override
  String aiPlanPending(String plan) {
    return 'Je aankoop van $plan is nog onderweg naar je account. Probeer het over een minuut opnieuw.';
  }

  @override
  String get aiNothingToOrganize =>
      'Op deze pagina staan geen notities met tekst om te ordenen.';

  @override
  String get aiNothingToComplete => 'Selecteer één tekst om aan te vullen.';

  @override
  String get aiCreateTitle => 'Maken met AI';

  @override
  String get aiCreateAction => 'Maken';

  @override
  String get aiOrganizeTitle => 'Ordenen met AI';

  @override
  String get aiOrganizeAction => 'Ordenen';

  @override
  String get aiCompleteTitle => 'Aanvullen met AI';

  @override
  String get aiCompleteAction => 'Verder schrijven';

  @override
  String get aiCreatePromptLabel => 'Beschrijf wat je wilt tekenen';

  @override
  String get aiCreatePromptHint =>
      'Een hart, een huis met een boom of een webapp met login en database';

  @override
  String get aiPreparing => 'Pagina wordt gelezen…';

  @override
  String aiOrganizeSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count notities van deze pagina worden geordend met tussenkoppen. Er wordt niets verwijderd.',
      one:
          '1 notitie van deze pagina wordt geordend met tussenkoppen. Er wordt niets verwijderd.',
    );
    return '$_temp0';
  }

  @override
  String get aiCompleteSummary =>
      'De geselecteerde tekst gaat verder na wat er al staat.';

  @override
  String get aiWorking => 'De AI is ermee bezig…';

  @override
  String aiPrivacyNote(String app) {
    return 'Wat je verstuurt, gaat naar de AI-dienst van $app om te worden beantwoord. Controleer wat de AI schrijft.';
  }

  @override
  String get aiTryAgain => 'Opnieuw proberen';

  @override
  String get accountProblemNetwork =>
      'Geen verbinding met de server. Controleer je internet en probeer het opnieuw.';

  @override
  String get accountProblemCredentials =>
      'Het e-mailadres of wachtwoord klopt niet.';

  @override
  String get accountProblemEmailTaken =>
      'Er is al een account met dit e-mailadres. Log daarmee in.';

  @override
  String get accountProblemEmail => 'Dit e-mailadres lijkt niet te kloppen.';

  @override
  String accountPasswordHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Minstens $count tekens.',
    );
    return '$_temp0';
  }

  @override
  String get accountProblemSlowDown =>
      'Te veel pogingen. Wacht even en probeer het opnieuw.';

  @override
  String get accountProblemSignedOut =>
      'Je sessie is verlopen. Log opnieuw in.';

  @override
  String get accountProblemUnavailable =>
      'Dit lukte nu niet op de server. Probeer het later opnieuw.';

  @override
  String get accountSignedInNotice => 'Je bent ingelogd.';

  @override
  String get accountName => 'Naam';

  @override
  String get accountEmail => 'E-mail';

  @override
  String get accountPassword => 'Wachtwoord';

  @override
  String get accountShowPassword => 'Wachtwoord tonen';

  @override
  String get accountHidePassword => 'Wachtwoord verbergen';

  @override
  String accountIntro(String plan) {
    return 'Met een account kun je de AI van $plan gebruiken. Je documenten blijven op dit apparaat.';
  }

  @override
  String get accountSignInTab => 'Inloggen';

  @override
  String get accountCreateTab => 'Account maken';

  @override
  String get accountSignInTitle => 'Inloggen';

  @override
  String get accountCreateTitle => 'Account maken';

  @override
  String get accountSignInAction => 'Inloggen';

  @override
  String get accountCreateAction => 'Account maken';

  @override
  String get accountDeletedNotice => 'Je account is verwijderd.';

  @override
  String get accountDeleteTitle => 'Account verwijderen';

  @override
  String accountDeleteBody(String email) {
    return 'Het account $email, je projecten in de cloud met hun bestanden en je plek in projecten die met je zijn gedeeld, worden definitief verwijderd. Documenten op dit apparaat blijven staan.';
  }

  @override
  String accountDeleteStore(String plan) {
    return 'Als je het account verwijdert, wordt een abonnement op $plan uit de App Store of Google Play niet opgezegd. Zeg het op in de abonnementsinstellingen van de store:';
  }

  @override
  String get accountStoreApple => 'Abonnementen in de App Store';

  @override
  String get accountStoreGoogle => 'Abonnementen in Google Play';

  @override
  String get accountDeleteAction => 'Mijn account verwijderen';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String settingsAccountFooter(String plan) {
    return 'Voor de AI van $plan is een account nodig. Je documenten blijven op dit apparaat.';
  }

  @override
  String get settingsAccountSignIn => 'Inloggen of account maken';

  @override
  String get settingsAccountSignOut => 'Uitloggen';

  @override
  String get settingsAccountDelete => 'Account verwijderen…';

  @override
  String get plusBenefitAi => 'AI die voor je tekent en ordent';

  @override
  String get plusBenefitAiDetail =>
      'Tekeningen en diagrammen vanuit een beschrijving, notities in secties, teksten aangevuld';

  @override
  String get cloudSection => 'Cloudkopie';

  @override
  String get cloudStatusSynced => 'Bijgewerkt';

  @override
  String get cloudStatusSyncing => 'Synchroniseren…';

  @override
  String get cloudStatusOffline => 'Offline';

  @override
  String cloudStatusNeedsPlus(String plan) {
    return '$plan nodig';
  }

  @override
  String cloudStatusTooltip(String state) {
    return 'Cloudkopie: $state';
  }

  @override
  String get cloudFooterOn =>
      'Je documenten worden naar de cloud gekopieerd en verschijnen op je andere apparaten met dit account. Ze blijven ook op dit apparaat staan en je kunt offline verder werken.';

  @override
  String get cloudFooterOffline =>
      'Wijzigingen blijven op dit apparaat en gaan naar de cloud zodra je weer online bent.';

  @override
  String cloudFooterNeedsPlus(String plan) {
    return 'Met $plan worden je documenten naar de cloud gekopieerd en verschijnen ze op je andere apparaten. Projecten die anderen met je delen, blijven ook zonder $plan bijgewerkt.';
  }

  @override
  String get cloudJoin => 'Deelnemen aan gedeeld project…';

  @override
  String cloudNoticeRefused(String title) {
    return 'Een wijziging in “$title” kon niet in de cloud worden opgeslagen en is ongedaan gemaakt.';
  }

  @override
  String cloudNoticeRemoved(String title) {
    return '“$title” wordt niet meer met je gedeeld. Het blijft op dit apparaat.';
  }

  @override
  String cloudNoticeOwnerNeedsPlus(String title, String plan) {
    return 'Wijzigingen in “$title” wachten tot de eigenaar weer $plan heeft.';
  }

  @override
  String get shareMenu => 'Link delen…';

  @override
  String get sendPdf => 'Versturen als pdf…';

  @override
  String get savePdf => 'Opslaan als pdf…';

  @override
  String get sendCopy => 'Kopie versturen…';

  @override
  String get sendCopyDetail =>
      'Het hele document als .formea-bestand, te bewerken in Formea. Zonder account.';

  @override
  String get shareIntro =>
      'Stuur een link en werk samen aan hetzelfde document. Iedereen ziet de wijzigingen.';

  @override
  String get shareSendLink => 'Link delen';

  @override
  String get shareHaveAccount => 'Ik heb al een account';

  @override
  String get shareMe => 'Jij';

  @override
  String shareProblemPlanPending(String plan) {
    return 'We bevestigen je $plan bij de store. Probeer het over een minuut opnieuw: je betaalt niet nog een keer.';
  }

  @override
  String get joinInvitedIntro =>
      'Je bent uitgenodigd voor een gedeeld document. Doe mee om het te openen en wijzigingen meteen te zien.';

  @override
  String get shareUnnamed => 'Iemand';

  @override
  String get shareTitle => 'Delen';

  @override
  String shareNeedsPlus(String plan) {
    return 'Om je documenten te delen heb je $plan nodig. Aan projecten die anderen met je delen, doe je gratis mee.';
  }

  @override
  String get shareRoleEdit => 'Kan bewerken';

  @override
  String get shareRoleView => 'Kan bekijken';

  @override
  String get shareRoleOwner => 'Eigenaar';

  @override
  String get shareCopyLink => 'Link kopiëren';

  @override
  String get shareLinkCopied => 'Link gekopieerd.';

  @override
  String get shareLinkFooter =>
      'Iedereen met de link kan gratis meedoen. Hij werkt 7 dagen en voor maximaal 10 personen.';

  @override
  String get shareRevoke => 'Links uitschakelen';

  @override
  String get shareRevoked =>
      'Links uitgeschakeld. Wie al meedoet, blijft meedoen.';

  @override
  String get sharePeopleSection => 'Personen';

  @override
  String shareYou(String name) {
    return '$name (jij)';
  }

  @override
  String shareRemoveTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String get shareRemoveBody =>
      'Deze persoon houdt de kopie op het eigen apparaat, maar ziet geen wijzigingen meer.';

  @override
  String get shareRemoveAction => 'Verwijderen';

  @override
  String get shareViewOnly =>
      'Je kunt dit project bekijken. De eigenaar kan je laten bewerken.';

  @override
  String get shareLeave => 'Project verlaten';

  @override
  String get shareLeaveTitle => 'Dit project verlaten?';

  @override
  String get shareLeaveBody =>
      'Het document blijft op dit apparaat, zonder de wijzigingen die anderen vanaf nu maken.';

  @override
  String get shareDelete => 'Cloudkopie verwijderen';

  @override
  String get shareDeleteTitle => 'De cloudkopie verwijderen?';

  @override
  String get shareDeleteBody =>
      'Het project en de bestanden verdwijnen voor alle deelnemers uit de cloud. Het document blijft op dit apparaat en op dat van hen.';

  @override
  String get shareDeleteAction => 'Verwijderen';

  @override
  String get shareProblemNetwork =>
      'De cloud is niet bereikbaar. Probeer het opnieuw als je online bent.';

  @override
  String shareProblemOwnerNeedsPlus(String plan) {
    return 'De eigenaar heeft $plan nodig om anderen te laten meedoen.';
  }

  @override
  String get shareProblemNotOwner =>
      'Alleen de eigenaar van het project kan dat doen.';

  @override
  String get shareProblemBadLink => 'Dat is geen uitnodigingslink.';

  @override
  String get shareProblemExpired => 'Die link is verlopen of uitgeschakeld.';

  @override
  String get shareProblemFull => 'Dit project heeft de limiet bereikt.';

  @override
  String get joinTitle => 'Deelnemen aan project';

  @override
  String get joinIntro => 'Plak de uitnodigingslink die je hebt gekregen.';

  @override
  String get joinField => 'Uitnodigingslink';

  @override
  String get joinAction => 'Meedoen';

  @override
  String get joinDone =>
      'Je doet mee. Het document verschijnt zo in je bibliotheek.';

  @override
  String get plusBenefitCloud => 'Cloudkopie op al je apparaten';

  @override
  String get plusBenefitCloudDetail =>
      'Je documenten met PDF’s, afbeeldingen en opnamen, overal bijgewerkt';

  @override
  String get plusBenefitShare => 'Delen met een link';

  @override
  String get plusBenefitShareDetail =>
      'Laat anderen meekijken of bewerken, zij doen gratis mee';

  @override
  String get aiBarLabel => 'AI';

  @override
  String get aiBarTooltip => 'Vraag het de AI';

  @override
  String plusGet(String plan) {
    return '$plan nemen';
  }

  @override
  String get settingsHelpSection => 'Help';

  @override
  String get feedbackMenu => 'Feedback sturen';

  @override
  String get feedbackTitle => 'Feedback sturen';

  @override
  String get feedbackKindLabel => 'Waar gaat het over?';

  @override
  String get feedbackKindBug => 'Fout';

  @override
  String get feedbackKindIdea => 'Idee';

  @override
  String get feedbackKindOther => 'Anders';

  @override
  String get feedbackTextLabel => 'Je bericht';

  @override
  String get feedbackPlaceholderBug =>
      'Wat gebeurde er en wat had je verwacht?';

  @override
  String get feedbackPlaceholderIdea => 'Wat zou je graag willen kunnen doen?';

  @override
  String get feedbackPlaceholderOther => 'Vertel ons wat je wilt.';

  @override
  String get feedbackSentAlong =>
      'Met je bericht gaan de appversie, het platform en de taal mee. Verder niets over jou.';

  @override
  String get feedbackSentAlongSignedIn =>
      'Met je bericht gaan de appversie, het platform, de taal en je account mee, zodat we weten dat het van jou is.';

  @override
  String get feedbackSend => 'Versturen';

  @override
  String get feedbackRetry => 'Opnieuw';

  @override
  String get feedbackThanks => 'Bedankt! We lezen elk bericht.';

  @override
  String get feedbackErrorSlowDown =>
      'Je hebt in korte tijd meerdere berichten gestuurd. Probeer het later opnieuw.';

  @override
  String get feedbackErrorNetwork =>
      'De server is niet bereikbaar. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get feedbackErrorUnavailable =>
      'Het bericht kon nu niet worden verstuurd. Probeer het zo opnieuw.';

  @override
  String get feedbackErrorText => 'Het bericht is leeg of te lang.';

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
    return 'Bespaar $percent%';
  }

  @override
  String plusPerMonthEquivalent(String price) {
    return 'Komt neer op $price per maand';
  }

  @override
  String plusStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Probeer $days dagen gratis',
      one: 'Probeer $days dag gratis',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenYearly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen gratis, daarna $price per jaar. Altijd opzegbaar.',
      one: '$days dag gratis, daarna $price per jaar. Altijd opzegbaar.',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenMonthly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen gratis, daarna $price per maand. Altijd opzegbaar.',
      one: '$days dag gratis, daarna $price per maand. Altijd opzegbaar.',
    );
    return '$_temp0';
  }

  @override
  String get plusLifetimeNote => 'Eén keer betalen. Voor altijd van jou.';

  @override
  String get plusTermsOfUse => 'Gebruiksvoorwaarden';

  @override
  String get plusPrivacyPolicy => 'Privacybeleid';

  @override
  String plusReasonCloud(String plan) {
    return 'De cloudkopie hoort bij $plan';
  }

  @override
  String get welcomeSkip => 'Overslaan';

  @override
  String get welcomeNext => 'Volgende';

  @override
  String get welcomeStart => 'Beginnen';

  @override
  String welcomePageOf(int page, int count) {
    return 'Pagina $page van $count';
  }

  @override
  String get welcomeToolsTitle =>
      'Notities, whiteboard en diagrammen op één plek';

  @override
  String get welcomeToolsBody =>
      'Handgeschreven notitieboeken, een vrij whiteboard en technische diagrammen in dezelfde app.';

  @override
  String get welcomeYoursTitle => 'Je documenten zijn van jou';

  @override
  String get welcomeYoursUnlimited => 'Onbeperkt en gratis op dit apparaat';

  @override
  String get welcomeYoursExport => 'PDF en elke export inbegrepen';

  @override
  String get welcomeYoursNoAccount => 'Geen account nodig';

  @override
  String welcomePlusTitleTrial(String plan) {
    return 'Probeer $plan gratis';
  }

  @override
  String welcomePlusTitle(String plan) {
    return 'Met $plan kan er meer';
  }

  @override
  String get welcomePlusTemplates => 'Sjablonen, papiersoorten en omslagen';

  @override
  String get welcomePlusNote =>
      'Het is optioneel. Al het andere blijft gratis.';

  @override
  String get welcomeSeePlan => 'Aanbod bekijken';

  @override
  String get welcomeContinueFree => 'Gratis verder';

  @override
  String backupNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Je $count documenten staan alleen op dit apparaat',
      one: 'Je $count document staat alleen op dit apparaat',
    );
    return '$_temp0';
  }

  @override
  String get backupNudgeBody =>
      'Bewaar gratis een back-up van alles in één bestand, zonder account.';

  @override
  String backupNudgeCloud(String plan) {
    return 'Cloudkopie met $plan';
  }

  @override
  String get backupNudgeDismiss => 'Niet meer tonen';

  @override
  String get cmdExportVideo => 'Video…';

  @override
  String get videoTitle => 'Video exporteren';

  @override
  String get videoFormat => 'Formaat';

  @override
  String get videoFormatVertical => 'Staand';

  @override
  String get videoFormatHorizontal => 'Liggend';

  @override
  String get videoFormatSquare => 'Vierkant';

  @override
  String get videoLength => 'Lengte';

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
  String get videoHandPen => 'Alleen pen';

  @override
  String get videoHandNone => 'Geen';

  @override
  String videoWatermark(String app) {
    return 'Gemaakt met $app';
  }

  @override
  String videoFreeNote(int seconds, String mark, String plan) {
    return 'Gratis video’s: tot $seconds s in 720p, op het whiteboard, met een klein “$mark”. Probeer alles uit in de voorvertoning. $plan maakt de video in 1080p zonder watermerk.';
  }

  @override
  String get videoEmpty => 'Deze pagina is leeg, er is nog niets te tekenen.';

  @override
  String get videoMake => 'Video maken';

  @override
  String videoWorking(int percent) {
    return 'Video wordt gemaakt… $percent%';
  }

  @override
  String get videoDone => 'Je video is klaar.';

  @override
  String get videoShare => 'Delen';

  @override
  String get videoSave => 'Opslaan…';

  @override
  String get videoSaveToPhotos => 'Opslaan in Foto’s';

  @override
  String get videoSavedToPhotos => 'Opgeslagen in Foto’s.';

  @override
  String get videoPhotosFailed =>
      'De video kon niet in Foto’s worden opgeslagen. Controleer in Instellingen of de app foto’s mag toevoegen.';

  @override
  String get videoFailed => 'De video kon op dit apparaat niet worden gemaakt.';

  @override
  String get videoRetry => 'Opnieuw proberen';

  @override
  String get videoBoard => 'Bord';

  @override
  String get videoBoardWhite => 'Whiteboard';

  @override
  String get videoBoardChalk => 'Krijtbord';

  @override
  String get videoBoardGlass => 'Glas';

  @override
  String get videoBoardGreen => 'Greenscreen';

  @override
  String get videoBoardGreenHint =>
      'Een egaal groene achtergrond, om de tekening in je video-editor over andere beelden te zetten.';

  @override
  String get videoTool => 'Gereedschap';

  @override
  String get videoToolPen => 'Pen';

  @override
  String get videoToolMarker => 'Stift';

  @override
  String get videoToolChalk => 'Krijt';

  @override
  String get videoToolPencil => 'Potlood';

  @override
  String get videoSkin => 'Huidskleur';

  @override
  String videoSkinTone(int number) {
    return 'Huidskleur $number';
  }

  @override
  String get videoSleeve => 'Mouw';

  @override
  String videoSleeveColor(int number) {
    return 'Mouw $number';
  }

  @override
  String get videoSleeveNone => 'Geen mouw';

  @override
  String get videoLeftHanded => 'Linkerhand';

  @override
  String get videoPages => 'Pagina’s';

  @override
  String get videoPagesCurrent => 'Deze pagina';

  @override
  String get videoPagesAll => 'Alle pagina’s';

  @override
  String get videoClean => 'Zonder watermerk';

  @override
  String get videoPlanChalk => 'Je video met het krijtbord en zonder watermerk';

  @override
  String get videoPlanGlass =>
      'Je video met het glazen bord en zonder watermerk';

  @override
  String get videoPlanGreen => 'Je video met greenscreen en zonder watermerk';

  @override
  String get videoPlanHand =>
      'Je video met de gekozen hand en zonder watermerk';

  @override
  String get videoPlanPages => 'Je video met alle pagina’s en zonder watermerk';

  @override
  String videoPlanLength(String length) {
    return 'Je video van $length zonder watermerk';
  }

  @override
  String get videoPlanClean => 'Je video in 1080p zonder watermerk';

  @override
  String get videoPlanFree => 'Maken met de gratis opties';

  @override
  String get videoKeepEditing => 'Bewerk verder in CapCut of een andere editor';

  @override
  String get videoAgain => 'Opties wijzigen';

  @override
  String plusReasonVideo(String plan) {
    return 'Alle borden en handen, langere video’s en geen watermerk horen bij $plan';
  }

  @override
  String get plusBenefitVideo => 'Video’s zoals jij wilt, zonder watermerk';

  @override
  String get plusBenefitVideoDetail =>
      'Krijtbord, glas en greenscreen, elke hand, alle pagina’s, tot 3 min in 1080p';

  @override
  String get settingsDeviceAccount => 'Account op dit apparaat';

  @override
  String settingsDeviceAccountDetail(String plan) {
    return 'Voeg je e-mailadres toe om $plan op je andere apparaten te gebruiken';
  }

  @override
  String get settingsDeviceAccountAddEmail => 'E-mail toevoegen';

  @override
  String settingsDeviceAccountFooter(String plan) {
    return 'Log je in met een account dat je al hebt, tik daar dan op Aankopen herstellen om $plan mee te nemen.';
  }

  @override
  String get accountDeleteBodyDevice =>
      'Het account op dit apparaat, je projecten in de cloud met hun bestanden en je plek in projecten die met je zijn gedeeld, worden definitief verwijderd. Documenten op dit apparaat blijven staan.';

  @override
  String get settingsPlusDetailAi =>
      'AI die tekent, alle papiersoorten en sjablonen, en meer';

  @override
  String get settingsPlusDetail =>
      'Alle papiersoorten, omslagen en sjablonen, en meer';

  @override
  String plusWelcomeTitle(String plan) {
    return 'Welkom bij $plan';
  }

  @override
  String get plusWelcomeBody => 'Dit alles staat nu voor je open.';

  @override
  String get plusWelcomeStart => 'Beginnen';

  @override
  String get plusTryIt => 'Proberen';

  @override
  String plusOwnedTitle(String plan) {
    return 'Jouw $plan';
  }

  @override
  String get plusOwnedManage => 'Abonnement beheren';

  @override
  String get plusOwnedOpenPage => 'Abonnementspagina openen';

  @override
  String get plusOwnedRenews =>
      'Je abonnement wordt automatisch verlengd. Je kunt het altijd wijzigen of opzeggen.';

  @override
  String get plusOwnedLifetime => 'Voor altijd van jou, zonder verlenging.';

  @override
  String get settingsPlusOwnedDetail => 'Alles is ontgrendeld';

  @override
  String packDownloadUsageBy(String owner) {
    return 'Wat $owner over deze symbolen zegt';
  }

  @override
  String packDownloadOwnerPage(String owner) {
    return 'Pagina van $owner openen';
  }

  @override
  String get packDownloadAdd => 'Downloaden en toevoegen';

  @override
  String get packDownloadUpdate => 'Downloaden en bijwerken';

  @override
  String packDownloadFrom(String owner) {
    return 'Het zipbestand komt rechtstreeks van $owner op dit apparaat en wordt verwijderd zodra de bibliotheek is gemaakt.';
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

    return 'Downloaden… $doneString van $totalString MB';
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

    return 'Zip $file van $files downloaden… $doneString van $totalString MB';
  }

  @override
  String packDownloadProgressNoSize(double done) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);

    return 'Downloaden… $doneString MB';
  }

  @override
  String get packDownloadCancel => 'Annuleren';

  @override
  String get packDownloadCancelled =>
      'Download gestopt. Er is niets toegevoegd.';

  @override
  String packDownloadFailed(String owner) {
    return 'Downloaden van $owner is niet gelukt of werd afgebroken. Controleer de verbinding en probeer het opnieuw.';
  }

  @override
  String packDownloadUnexpected(String owner) {
    return 'Wat van $owner kwam, is niet de symbolendownload. Misschien is die verplaatst. Open de pagina, download het zipbestand en gebruik “Ik heb het zipbestand al”.';
  }

  @override
  String get packDownloadHaveZip => 'Ik heb het zipbestand al';

  @override
  String get accountContinueApple => 'Doorgaan met Apple';

  @override
  String get accountContinueGoogle => 'Doorgaan met Google';

  @override
  String get accountContinueEmail => 'Doorgaan met e-mail';

  @override
  String get accountSocialEmailTaken =>
      'Dit e-mailadres heeft al een account. Ga door met e-mail en log in met het wachtwoord.';

  @override
  String accountSocialFailed(String provider) {
    return 'Inloggen met $provider is niet gelukt. Probeer het opnieuw.';
  }

  @override
  String plusWebBody(String plan, String app) {
    return 'Je koopt $plan in de $app-app voor telefoon, tablet of computer. Log hier in met hetzelfde account en het werkt ook in je browser.';
  }

  @override
  String get plusWebSignIn => 'Al een abonnement? Inloggen';

  @override
  String get plusWebCheck => 'Mijn abonnement opnieuw controleren';

  @override
  String plusWebNotYet(String plan) {
    return 'Dit account heeft nog geen $plan.';
  }

  @override
  String get plusWebPricing => 'Abonnementen en prijzen';

  @override
  String get plusWebDownload => 'App downloaden';

  @override
  String get accountStaySignedIn => 'Ingelogd blijven in deze browser';

  @override
  String get accountStaySignedInHint =>
      'Zet dit uit op een gedeelde computer: als je het tabblad sluit, word je uitgelogd.';

  @override
  String tabElsewhereTitle(String app) {
    return '$app is geopend in een ander tabblad';
  }

  @override
  String get tabElsewhereBody =>
      'Je documenten worden in deze browser bewaard. Er werkt maar één tabblad tegelijk mee, zodat er niets wordt overschreven.';

  @override
  String tabElsewhereUseHere(String app) {
    return '$app hier gebruiken';
  }

  @override
  String get cmdInsertMermaid => 'Diagram uit Mermaid…';

  @override
  String get mermaidTitle => 'Diagram uit Mermaid';

  @override
  String get mermaidFieldLabel => 'Mermaid-tekst';

  @override
  String get mermaidFieldHint =>
      'flowchart TD\n  A[Start] --> B(Controle)\n  B -->|OK| C[Klaar]';

  @override
  String get mermaidPaste => 'Plakken';

  @override
  String get mermaidInsert => 'Diagram invoegen';

  @override
  String mermaidElements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementen',
      one: '1 element',
    );
    return '$_temp0';
  }

  @override
  String mermaidLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verbindingen',
      one: '1 verbinding',
      zero: 'geen verbindingen',
    );
    return '$_temp0';
  }

  @override
  String mermaidReady(String elements, String links) {
    return '$elements, $links. Het worden vormen die je kunt verplaatsen en bewerken.';
  }

  @override
  String mermaidNotDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deze $count regels komen niet in de tekening:',
      one: 'Deze regel komt niet in de tekening:',
    );
    return '$_temp0';
  }

  @override
  String mermaidNotDrawnLine(int line, String text) {
    return 'Regel $line: $text';
  }

  @override
  String mermaidNotDrawnMore(int count) {
    return 'en nog $count';
  }

  @override
  String get mermaidNote =>
      'Gelezen op dit apparaat: geen account, geen abonnement, geen internet. Stroom-, toestands-, sequentie-, klassen- en entiteitendiagrammen.';

  @override
  String mermaidTooLong(int max) {
    return 'De tekst is te lang: de limiet is $max tekens.';
  }

  @override
  String mermaidUnsupportedKind(String kind) {
    return 'Diagrammen van het type “$kind” worden nog niet ondersteund. Stroom-, toestands-, sequentie-, klassen- en entiteitendiagrammen wel.';
  }

  @override
  String get mermaidNoHeader =>
      'Begin met het type diagram: “flowchart TD”, “stateDiagram-v2”, “sequenceDiagram”, “classDiagram” of “erDiagram”.';

  @override
  String mermaidSyntax(int line, String part) {
    return 'Regel $line: niet begrepen: “$part”.';
  }

  @override
  String mermaidUnsupported(int line) {
    return 'Regel $line: dit deel van Mermaid wordt nog niet ondersteund.';
  }

  @override
  String mermaidGroupLink(int line, String name) {
    return 'Regel $line: een verbinding met “$name” als geheel wordt niet ondersteund. Verbind met een element erin.';
  }

  @override
  String mermaidUnclosed(int line, String name) {
    return 'Regel $line: “$name” wordt nergens afgesloten.';
  }

  @override
  String mermaidTooMany(int nodes, int links) {
    return 'Te groot: maximaal $nodes elementen en $links verbindingen.';
  }

  @override
  String get mermaidNoNodes => 'Er is nog niets te tekenen.';
}
