// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppL10nPl extends AppL10n {
  AppL10nPl([String locale = 'pl']) : super(locale);

  @override
  String get homeBoardHint => 'Karteczki';

  @override
  String get homeDiagramHint => 'Schematy, UML';

  @override
  String get homeSketchHint => 'Rysuj swobodnie';

  @override
  String get homeNotebookHint => 'Notatki odręczne';

  @override
  String get homeTemplates => 'Zacznij od szablonu';

  @override
  String get homeRecent => 'Ostatnie';

  @override
  String get homeFavorites => 'Ulubione';

  @override
  String get homeTrash => 'Kosz';

  @override
  String get homeEmpty =>
      'Wybierz kartę powyżej, aby utworzyć pierwszy dokument.';

  @override
  String get homeSearch => 'Szukaj dokumentów';

  @override
  String homeNoMatch(String query) {
    return 'Brak wyników dla „$query”.';
  }

  @override
  String get homeInside => 'W twoich dokumentach';

  @override
  String get homeInsideReading => 'Przeszukiwanie twoich dokumentów…';

  @override
  String get homeInsideHandwriting => 'Trwa odczytywanie pisma odręcznego…';

  @override
  String homeInsideMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jeszcze $count strony',
      many: 'Jeszcze $count stron',
      few: 'Jeszcze $count strony',
      one: 'Jeszcze 1 strona',
    );
    return '$_temp0';
  }

  @override
  String homeTrashNote(int days) {
    return 'Dokumenty w koszu są usuwane po upływie $days dni.';
  }

  @override
  String get homeTrashEmpty => 'Kosz jest pusty.';

  @override
  String get homeBack => 'Wróć do dokumentów';

  @override
  String get homeQuickPage => 'Szybka strona';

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
    return 'Utwórz coś teraz, a trafi tutaj: $name.';
  }

  @override
  String get homeSubjects => 'Przedmioty';

  @override
  String get homeAllDocuments => 'Wszystkie';

  @override
  String get subjectAdd => 'Dodaj przedmiot';

  @override
  String get subjectNewTitle => 'Nowy przedmiot';

  @override
  String get subjectEditTitle => 'Edytuj przedmiot';

  @override
  String get subjectNameLabel => 'Nazwa';

  @override
  String get subjectNameHint => 'Matematyka, historia, chemia…';

  @override
  String get subjectColorLabel => 'Kolor';

  @override
  String get subjectIconLabel => 'Ikona';

  @override
  String get subjectCreate => 'Dodaj';

  @override
  String get subjectSave => 'Zapisz';

  @override
  String get subjectRename => 'Zmień nazwę…';

  @override
  String get subjectRecolor => 'Zmień kolor…';

  @override
  String get subjectChangeIcon => 'Zmień ikonę…';

  @override
  String get subjectDelete => 'Usuń przedmiot…';

  @override
  String subjectDeleteTitle(String name) {
    return 'Usunąć „$name”?';
  }

  @override
  String get subjectDeleteBody =>
      'Dokumenty nie znikną: zostaną w widoku Wszystkie.';

  @override
  String get subjectDeleteAction => 'Usuń';

  @override
  String get subjectIconBook => 'Czytanie';

  @override
  String get subjectIconCalculator => 'Matematyka';

  @override
  String get subjectIconFlask => 'Chemia';

  @override
  String get subjectIconAtom => 'Fizyka';

  @override
  String get subjectIconLeaf => 'Biologia';

  @override
  String get subjectIconGlobe => 'Geografia';

  @override
  String get subjectIconLandmark => 'Historia';

  @override
  String get subjectIconLanguages => 'Języki';

  @override
  String get subjectIconPalette => 'Plastyka';

  @override
  String get subjectIconMusic => 'Muzyka';

  @override
  String get subjectIconCode => 'Informatyka';

  @override
  String get subjectIconDumbbell => 'Sport';

  @override
  String get entryMoveToSubject => 'Przenieś do przedmiotu';

  @override
  String get entryNoSubject => 'Bez przedmiotu';

  @override
  String get entryNewSubject => 'Nowy przedmiot…';

  @override
  String get entryOpen => 'Otwórz';

  @override
  String get entryRename => 'Zmień nazwę…';

  @override
  String get entryDuplicate => 'Powiel';

  @override
  String get entryFavorite => 'Dodaj do ulubionych';

  @override
  String get entryUnfavorite => 'Usuń z ulubionych';

  @override
  String get entryTrash => 'Przenieś do kosza';

  @override
  String get entryRestore => 'Przywróć';

  @override
  String get entryDelete => 'Usuń na zawsze';

  @override
  String get entryActions => 'Więcej działań';

  @override
  String get editedJustNow => 'Edytowano przed chwilą';

  @override
  String editedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuty temu',
      many: '$count minut temu',
      few: '$count minuty temu',
      one: '1 minutę temu',
    );
    return 'Edytowano $_temp0';
  }

  @override
  String editedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count godziny temu',
      many: '$count godzin temu',
      few: '$count godziny temu',
      one: '1 godzinę temu',
    );
    return 'Edytowano $_temp0';
  }

  @override
  String get editedYesterday => 'Edytowano wczoraj';

  @override
  String editedOn(String date) {
    return 'Edytowano: $date';
  }

  @override
  String get untitled => 'Bez tytułu';

  @override
  String copyOf(String title) {
    return '$title (kopia)';
  }

  @override
  String get defaultPageName => 'Strona 1';

  @override
  String get defaultLayerName => 'Warstwa 1';

  @override
  String get cmdNew => 'Nowy';

  @override
  String get cmdOpen => 'Otwórz…';

  @override
  String get cmdSave => 'Zapisz';

  @override
  String get cmdSaveAs => 'Zapisz jako…';

  @override
  String get cmdClose => 'Zamknij';

  @override
  String get cmdImportDrawio => 'Importuj draw.io…';

  @override
  String get cmdImportPdf => 'Importuj PDF…';

  @override
  String get cmdVersions => 'Wcześniejsze wersje';

  @override
  String get versionsEmpty =>
      'Wcześniejsze wersje tego dokumentu pojawiają się tutaj w trakcie pracy.';

  @override
  String get versionsFooter =>
      'Przechowywane tylko na tym urządzeniu. Gdy brakuje miejsca, najpierw znikają najstarsze.';

  @override
  String versionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count strony',
      many: '$count stron',
      few: '$count strony',
      one: '1 strona',
    );
    return '$_temp0';
  }

  @override
  String get versionRestoreMessage =>
      'Po powrocie obecny dokument zostanie na tej liście.';

  @override
  String get versionRestore => 'Wróć do tej wersji';

  @override
  String get versionOpenCopy => 'Otwórz jako kopię';

  @override
  String get versionFailed =>
      'Nie udało się otworzyć tej wersji. Dokument się nie zmienił.';

  @override
  String get cmdFind => 'Szukaj…';

  @override
  String get cmdPresent => 'Prezentuj';

  @override
  String importedPageName(int number) {
    return 'Strona $number';
  }

  @override
  String get cmdInsertImage => 'Obraz…';

  @override
  String get cmdHome => 'Start';

  @override
  String get cmdSettings => 'Ustawienia…';

  @override
  String cmdAbout(String appName) {
    return '$appName: informacje';
  }

  @override
  String get menuFile => 'Plik';

  @override
  String get menuEdit => 'Edycja';

  @override
  String get menuInsert => 'Wstaw';

  @override
  String get menuArrange => 'Układ';

  @override
  String get menuView => 'Widok';

  @override
  String get menuWindow => 'Okno';

  @override
  String get menuHelp => 'Pomoc';

  @override
  String get menuOpenRecent => 'Otwórz ostatnie';

  @override
  String get menuNoRecent => 'Brak ostatnich plików';

  @override
  String get menuExport => 'Eksportuj';

  @override
  String get exportEditable => 'Do edycji w Formea';

  @override
  String get exportEditableDetail =>
      'Zapisuje w obrazie także dokument, nawet to, co zakryte.';

  @override
  String get exportDrawioDetail =>
      'Wszystkie strony, do dalszej edycji. Pismo odręczne trafia jako obraz.';

  @override
  String get menuButton => 'Menu';

  @override
  String tabClose(String title) {
    return 'Zamknij $title';
  }

  @override
  String get tabUnsaved => 'Jeszcze niezapisane';

  @override
  String get statusSaving => 'Zapisywanie…';

  @override
  String bannerSaveFailed(String title) {
    return 'Nie udało się zapisać „$title”. Twoje zmiany nadal tu są.';
  }

  @override
  String get bannerRetry => 'Spróbuj ponownie';

  @override
  String get bannerSaveCopy => 'Zapisz kopię…';

  @override
  String get renameTitle => 'Zmień nazwę';

  @override
  String get renameLabel => 'Tytuł';

  @override
  String get renameConfirm => 'Zmień nazwę';

  @override
  String get dialogCancel => 'Anuluj';

  @override
  String get deleteForeverTitle => 'Usunąć na zawsze?';

  @override
  String deleteForeverBody(String name) {
    return '„$name” zostanie usunięty i nie będzie można go odzyskać.';
  }

  @override
  String get deleteForeverAction => 'Usuń';

  @override
  String get importTitle => 'Zaimportować plik draw.io?';

  @override
  String importBody(String name) {
    return '„$name” to diagram draw.io. Zaimportować go jako nowy dokument?';
  }

  @override
  String get importAction => 'Importuj';

  @override
  String get importWarningsTitle => 'Zaimportowano z różnicami';

  @override
  String get importKeptNote =>
      'To, czego nie zmienisz, wróci do draw.io bez zmian, także to, czego tu nie widać.';

  @override
  String get importWarningsIntro =>
      'Niektóre elementy różnią się od oryginału:';

  @override
  String get importWarningsOk => 'OK';

  @override
  String importSummaryTitle(int imported, int total) {
    return 'Zaimportowane pliki: $imported z $total';
  }

  @override
  String get importSummaryWhere =>
      'Zaimportowane pliki są w Twojej bibliotece.';

  @override
  String get warnUnknownShape =>
      'Kształty bez odpowiednika, narysowane jako prostokąty';

  @override
  String get warnApproximatedShape =>
      'Kształty zastąpione najbliższym odpowiednikiem';

  @override
  String get warnUnsupportedStyle => 'Uproszczone ustawienia stylu';

  @override
  String get warnUnsupportedArrow =>
      'Groty strzałek zastąpione najbliższym odpowiednikiem';

  @override
  String get warnUnresolvedEndpoint => 'Niepodłączone końce łączników';

  @override
  String get warnDroppedLink =>
      'Linki, które nie są adresami WWW i tutaj się nie otwierają';

  @override
  String get warnExternalImage =>
      'Obrazy z sieci zastąpione symbolami zastępczymi';

  @override
  String get warnUnreadableImage => 'Obrazy, których nie udało się odczytać';

  @override
  String get warnMisplacedCell => 'Elementy przeniesione na pierwszą warstwę';

  @override
  String get warnDroppedContent => 'Zawartość, która nie jest tu pokazywana';

  @override
  String get warnHiddenContent =>
      'Ukryte w oryginale: nadal ukryte, ale trafiają do kopii, które wysyłasz';

  @override
  String get warnUnreadablePage =>
      'Nieczytelne strony, zaimportowane jako puste';

  @override
  String openLinkTitle(String site) {
    return 'Otworzyć $site w przeglądarce?';
  }

  @override
  String get openLinkAction => 'Otwórz';

  @override
  String get warnMissingIcons =>
      'Ikony widoczne jako ramki, dopóki nie dodasz ich biblioteki';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsAppearance => 'Wygląd';

  @override
  String get themeSystem => 'Jak w systemie';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get languageSystem => 'Jak w systemie';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get settingsNewDocuments => 'Rodzaj nowych dokumentów';

  @override
  String get settingsPen => 'Rysuj tylko piórem';

  @override
  String get settingsPenHint =>
      'Gdy używasz pióra, palce przesuwają tablicę i zaznaczają, zamiast rysować.';

  @override
  String get settingsRest => 'Opieranie dłoni podczas pisania';

  @override
  String get settingsRestHint =>
      'Dla palca lub pióra bez baterii. Z piórem lub gumką w ręku liczy się tylko jeden dotyk, więc dłoń może leżeć na ekranie. Aby przesunąć stronę, najpierw wybierz Zaznacz.';

  @override
  String get settingsHold => 'Narysuj i przytrzymaj';

  @override
  String get settingsHoldHint =>
      'Zatrzymaj się na chwilę na końcu kreski, a krzywa linia lub kształt stanie się równy.';

  @override
  String get settingsScribble => 'Zamaż, aby usunąć';

  @override
  String get settingsScribbleHint =>
      'Przesuń pióro tam i z powrotem po tym, co napisano, a zniknie. Ołówek i zakreślacz nigdy nie usuwają.';

  @override
  String get backupSection => 'Kopia zapasowa';

  @override
  String get backupAll => 'Utwórz kopię wszystkiego…';

  @override
  String get backupRestore => 'Przywróć kopię…';

  @override
  String get backupHint =>
      'Wszystkie dokumenty w jednym pliku, który przechowujesz, gdzie chcesz. Za darmo i bez konta. Przywracanie tylko dodaje: nic, co tu masz, nie zostanie zastąpione ani usunięte. Nie zawiera wcześniejszych wersji.';

  @override
  String get backupBusy => 'Trwa…';

  @override
  String get backupDone => 'Kopia zapisana';

  @override
  String backupCount(int count) {
    return 'Dokumenty w kopii: $count';
  }

  @override
  String backupLeftOut(int count) {
    return 'Nie udało się odczytać i nie ma ich w kopii: $count';
  }

  @override
  String get restoreDone => 'Kopia przywrócona';

  @override
  String restoreAdded(int count) {
    return 'Dodane dokumenty: $count';
  }

  @override
  String restoreAlready(int count) {
    return 'Były już tutaj, takie same: $count';
  }

  @override
  String restoreLeftOut(int count) {
    return 'Nie udało się dodać: $count';
  }

  @override
  String restoreNotABackup(String name) {
    return 'W pliku „$name” nie ma dokumentów Formea.';
  }

  @override
  String get backupFailed =>
      'Nie udało się. Sprawdź, czy jest wolne miejsce, i spróbuj ponownie.';

  @override
  String get settingsDone => 'Gotowe';

  @override
  String get aboutBody =>
      'Tablice i diagramy na płótnie bez granic. Konto nie jest potrzebne: dokumenty zostają na tym urządzeniu.';

  @override
  String noticeSaveFailed(String title) {
    return 'Nie udało się zapisać „$title”.';
  }

  @override
  String noticeNotABoardFile(String name) {
    return '„$name” to nie jest dokument, który ta aplikacja może otworzyć.';
  }

  @override
  String noticeCorruptFile(String name) {
    return 'Plik „$name” jest uszkodzony i nie można go otworzyć.';
  }

  @override
  String noticeNeedsNewerApp(String name) {
    return '„$name” pochodzi z nowszej wersji. Zaktualizuj aplikację, aby go otworzyć.';
  }

  @override
  String noticeUnreadableFile(String name) {
    return 'Nie udało się odczytać pliku „$name”. Mógł zostać przeniesiony lub usunięty.';
  }

  @override
  String noticeNotDrawio(String name) {
    return '„$name” to nie jest diagram draw.io.';
  }

  @override
  String noticePictureOnly(String name) {
    return '„$name” to tylko obraz: zapisano go bez dokumentu w środku.';
  }

  @override
  String noticeMalformedDrawio(String name) {
    return 'Plik „$name” jest uszkodzony i nie można go zaimportować.';
  }

  @override
  String noticeDrawioTooLarge(String name) {
    return 'Plik „$name” jest za duży, aby go zaimportować.';
  }

  @override
  String noticePdfUnreadable(String name) {
    return 'Nie udało się otworzyć pliku PDF „$name”.';
  }

  @override
  String noticePdfPassword(String name) {
    return 'Plik PDF „$name” jest chroniony hasłem. Usuń hasło i zaimportuj go ponownie.';
  }

  @override
  String noticePdfTooLarge(String name) {
    return 'Plik PDF „$name” jest za duży, aby go zaimportować.';
  }

  @override
  String get noticeExported => 'Wyeksportowano.';

  @override
  String get noticeExportFailed => 'Eksport się nie powiódł.';

  @override
  String get noticeUndoPartial => 'Niektórych zmian nie udało się cofnąć.';

  @override
  String get noticeRedoPartial => 'Niektórych zmian nie udało się ponowić.';

  @override
  String get noticeRestHand => 'Podczas pisania możesz oprzeć dłoń na ekranie.';

  @override
  String get noticeRestHandAction => 'Włącz';

  @override
  String get presentKeepTitle => 'Zachować to, co napisano?';

  @override
  String get presentKeepVersions =>
      'Jeśli odrzucisz, zostanie w sekcji „Wcześniejsze wersje”.';

  @override
  String get presentKeepUndo => 'Jeśli odrzucisz, „Cofnij” to przywróci.';

  @override
  String get presentKeep => 'Zachowaj';

  @override
  String get presentDiscard => 'Odrzuć to, co napisano';

  @override
  String outsideUnsupported(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się dodać $count elementu.',
      many: 'Nie udało się dodać $count elementów.',
      few: 'Nie udało się dodać $count elementów.',
      one: 'Nie udało się dodać 1 elementu.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnreadableImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się odczytać $count obrazu.',
      many: 'Nie udało się odczytać $count obrazów.',
      few: 'Nie udało się odczytać $count obrazów.',
      one: 'Nie udało się odczytać 1 obrazu.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnconvertedImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count obrazu ma format, którego to urządzenie nie potrafi przekonwertować.',
      many:
          '$count obrazów ma format, którego to urządzenie nie potrafi przekonwertować.',
      few:
          '$count obrazy mają format, którego to urządzenie nie potrafi przekonwertować.',
      one:
          '1 obraz ma format, którego to urządzenie nie potrafi przekonwertować.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideImageTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obrazu jest za duże.',
      many: '$count obrazów jest za dużych.',
      few: '$count obrazy są za duże.',
      one: '1 obraz jest za duży.',
    );
    return '$_temp0';
  }

  @override
  String get outsidePasteTooLarge =>
      'Za dużo naraz: część zawartości pominięto.';

  @override
  String outsideTooManyPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pominięto $count obrazu: za dużo naraz.',
      many: 'Pominięto $count obrazów: za dużo naraz.',
      few: 'Pominięto $count obrazy: za dużo naraz.',
      one: 'Pominięto 1 obraz: za dużo naraz.',
    );
    return '$_temp0';
  }

  @override
  String get outsideTextTruncated => 'Tekst był za długi i został skrócony.';

  @override
  String get outsideNewerClipboard =>
      'Skopiowano to z nowszej wersji i nie można tego tutaj wkleić.';

  @override
  String outsideFailed(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się dodać $count elementu z powodu błędu aplikacji.',
      many: 'Nie udało się dodać $count elementów z powodu błędu aplikacji.',
      few: 'Nie udało się dodać $count elementów z powodu błędu aplikacji.',
      one: 'Nie udało się dodać 1 elementu z powodu błędu aplikacji.',
    );
    return '$_temp0 $detail';
  }

  @override
  String get tplClassDiagram => 'Diagram klas';

  @override
  String get tplSequence => 'Sekwencja';

  @override
  String get tplFlowchart => 'Schemat blokowy';

  @override
  String get tplClientServer => 'Klient i serwer';

  @override
  String get tplErModel => 'Model danych';

  @override
  String get tplNetwork => 'Sieć';

  @override
  String get tplCircuit => 'Obwód';

  @override
  String get tplBrainstorm => 'Burza mózgów';

  @override
  String get tplKanban => 'Tablica zadań';

  @override
  String get tplRetrospective => 'Retrospektywa';

  @override
  String get tplClassEntity => 'Encja';

  @override
  String get tplClassEntityBody => '+ id: Id\n+ utworzono: Data';

  @override
  String get tplClassUser => 'Użytkownik';

  @override
  String get tplClassUserBody =>
      '+ nazwa: Tekst\n+ email: Tekst\n---\n+ złóżZamówienie()';

  @override
  String get tplClassOrder => 'Zamówienie';

  @override
  String get tplClassOrderBody =>
      '+ suma: Liczba\n+ status: Tekst\n---\n+ zapłać()';

  @override
  String get tplClassPlaces => 'składa';

  @override
  String get tplSeqUser => 'Użytkownik';

  @override
  String get tplSeqApp => 'Aplikacja';

  @override
  String get tplSeqServer => 'Serwer';

  @override
  String get tplSeqRequest => 'Otwórz listę';

  @override
  String get tplSeqQuery => 'Pobierz elementy';

  @override
  String get tplSeqResult => 'Elementy';

  @override
  String get tplSeqResponse => 'Pokaż listę';

  @override
  String get tplFlowStart => 'Start';

  @override
  String get tplFlowStep => 'Wykonaj pracę';

  @override
  String get tplFlowCheck => 'Czy jest dobrze?';

  @override
  String get tplFlowFix => 'Popraw';

  @override
  String get tplFlowEnd => 'Koniec';

  @override
  String get tplYes => 'Tak';

  @override
  String get tplNo => 'Nie';

  @override
  String get tplCsClient => 'Klient';

  @override
  String get tplCsBalancer => 'Load balancer';

  @override
  String get tplCsServer => 'Serwer';

  @override
  String get tplCsCache => 'Cache';

  @override
  String get tplCsDatabase => 'Baza danych';

  @override
  String get tplErCustomer => 'Klient';

  @override
  String get tplErCustomerBody => 'PK id\nnazwa\nemail';

  @override
  String get tplErOrder => 'Zamówienie';

  @override
  String get tplErOrderBody => 'PK id\nFK klient_id\nsuma';

  @override
  String get tplErPlaces => 'składa';

  @override
  String get tplNetInternet => 'Internet';

  @override
  String get tplNetFirewall => 'Zapora';

  @override
  String get tplNetRouter => 'Router';

  @override
  String get tplNetSwitch => 'Przełącznik';

  @override
  String get tplNetServer => 'Serwer';

  @override
  String get tplNetLaptop => 'Laptop';

  @override
  String get tplBrainTopic => 'Główny temat';

  @override
  String tplBrainIdea(int n) {
    return 'Pomysł $n';
  }

  @override
  String get tplKanbanTodo => 'Do zrobienia';

  @override
  String get tplKanbanDoing => 'W toku';

  @override
  String get tplKanbanDone => 'Gotowe';

  @override
  String tplKanbanTask(int n) {
    return 'Zadanie $n';
  }

  @override
  String get tplRetroWell => 'Poszło dobrze';

  @override
  String get tplRetroImprove => 'Do poprawy';

  @override
  String get tplRetroActions => 'Działania';

  @override
  String get tplRetroNote => 'Dodaj notatkę';

  @override
  String get libManagerTitle => 'Biblioteki kształtów';

  @override
  String libManagerShapes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString kształtu',
      many: '$countString kształtów',
      few: '$countString kształty',
      one: '1 kształt',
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
      other: '$countString ikony',
      many: '$countString ikon',
      few: '$countString ikony',
      one: '1 ikona',
    );
    return '$_temp0';
  }

  @override
  String libManagerRelease(String release) {
    return 'Wydanie $release';
  }

  @override
  String get libManagerAddHeading => 'Dodaj bibliotekę z oficjalnego źródła';

  @override
  String get libManagerAddIntro =>
      'Te zestawy ikon powstają na tym urządzeniu z pliku zip publikowanego przez właściciela.';

  @override
  String get libManagerAdd => 'Dodaj…';

  @override
  String get libManagerUpdate => 'Aktualizuj…';

  @override
  String get libManagerRemove => 'Usuń';

  @override
  String libManagerRemoveTitle(String name) {
    return 'Usunąć $name?';
  }

  @override
  String get libManagerRemoveBody =>
      'Ikony znikną z panelu kształtów, a dokumenty, które ich używają, pokażą symbole zastępcze, dopóki nie dodasz biblioteki ponownie.';

  @override
  String libManagerRemoveFailed(String name) {
    return 'Nie udało się usunąć: $name.';
  }

  @override
  String packImportTitle(String name) {
    return 'Dodaj $name';
  }

  @override
  String packUpdateTitle(String name) {
    return 'Aktualizuj $name';
  }

  @override
  String get packImportStepDownload =>
      'Pobierz pakiet ikon ze strony właściciela.';

  @override
  String get packImportOpenPage => 'Otwórz stronę pobierania';

  @override
  String get packImportCopyAddress => 'Kopiuj adres';

  @override
  String get packImportCopied => 'Skopiowano adres';

  @override
  String get packImportOpenFailed =>
      'Nie udało się otworzyć przeglądarki. Skopiuj adres i otwórz go samodzielnie.';

  @override
  String get packImportStepChoose =>
      'Wybierz pobrany plik zip. Jeśli ikony są w kilku plikach zip, wybierz je wszystkie naraz.';

  @override
  String get packImportChoose => 'Wybierz pliki zip…';

  @override
  String get packImportBuilding => 'Tworzenie biblioteki…';

  @override
  String packImportAdded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodano $countString ikony do panelu kształtów.',
      many: 'Dodano $countString ikon do panelu kształtów.',
      few: 'Dodano $countString ikony do panelu kształtów.',
      one: 'Dodano 1 ikonę do panelu kształtów.',
    );
    return '$_temp0';
  }

  @override
  String packImportNotThisDownload(String name) {
    return 'To nie są pliki z ikonami $name. Wybierz plik zip ze strony właściciela.';
  }

  @override
  String packImportUnreadable(String file) {
    return '„$file” nie jest plikiem zip, który da się odczytać.';
  }

  @override
  String get packImportFailed =>
      'Nie udało się utworzyć lub zapisać biblioteki.';

  @override
  String get packImportLocal =>
      'Biblioteka powstaje na tym urządzeniu. Nic nie jest wysyłane.';

  @override
  String get packImportDone => 'Gotowe';

  @override
  String get packImportLocalWeb =>
      'Biblioteka powstaje w tej przeglądarce i w niej zostaje. Nic nie jest wysyłane.';

  @override
  String get homeTitle => 'Dokumenty';

  @override
  String get homeMore => 'Więcej';

  @override
  String get homeNewTooltip => 'Nowy dokument';

  @override
  String get homeAllTemplates => 'Wszystkie szablony';

  @override
  String get menuOpenDocuments => 'Otwarte dokumenty';

  @override
  String get menuLibraries => 'Biblioteki kształtów…';

  @override
  String get docActions => 'Działania na dokumencie';

  @override
  String get dialogOk => 'OK';

  @override
  String get aboutLicenses => 'Licencje';

  @override
  String get licensesTitle => 'Licencje';

  @override
  String get settingsPenSection => 'Pióro';

  @override
  String plusTitle(String plan) {
    return '$plan';
  }

  @override
  String get plusHeadline => 'Wszystko, bez ograniczeń';

  @override
  String plusReasonPapers(String plan) {
    return 'Ten papier jest częścią $plan';
  }

  @override
  String plusReasonCovers(String plan) {
    return 'Ta okładka jest częścią $plan';
  }

  @override
  String plusReasonTemplates(String plan) {
    return 'Gotowe szablony są częścią $plan';
  }

  @override
  String plusReasonLibraries(String plan) {
    return 'Import bibliotek jest częścią $plan';
  }

  @override
  String plusReasonShapes(String plan) {
    return 'Własne kształty są częścią $plan';
  }

  @override
  String get plusBenefitPapers => 'Wszystkie papiery i okładki';

  @override
  String get plusBenefitPapersDetail =>
      'Cornell, planery, nuty, papier techniczny i inne';

  @override
  String get plusBenefitTemplates => 'Gotowe szablony';

  @override
  String get plusBenefitTemplatesDetail =>
      'Diagramy klas, schematy blokowe, sieci, kanban i inne';

  @override
  String get plusBenefitLibraries => 'Import bibliotek kształtów';

  @override
  String get plusBenefitLibrariesDetail =>
      'Korzystaj z bibliotek innych osób albo twórz własne kształty';

  @override
  String get plusOfferYearly => 'Rocznie';

  @override
  String get plusOfferMonthly => 'Miesięcznie';

  @override
  String get plusOfferLifetime => 'Na zawsze';

  @override
  String plusPriceYearly(String price) {
    return '$price rocznie';
  }

  @override
  String plusPriceMonthly(String price) {
    return '$price miesięcznie';
  }

  @override
  String plusPriceLifetime(String price) {
    return '$price, jednorazowo';
  }

  @override
  String plusTrialBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia za darmo',
      many: '$days dni za darmo',
      few: '$days dni za darmo',
      one: '$days dzień za darmo',
    );
    return '$_temp0';
  }

  @override
  String get plusBuy => 'Kontynuuj';

  @override
  String get plusRestore => 'Przywróć zakupy';

  @override
  String get plusTerms =>
      'Subskrypcje odnawiają się, dopóki ich nie anulujesz.';

  @override
  String get plusPreviewNote => 'Podgląd: bez żadnych opłat.';

  @override
  String get plusDodoNote =>
      'Płatności obsługuje Dodo Payments, nasz sprzedawca i merchant of record.';

  @override
  String get plusManageEmailed =>
      'Wysłaliśmy Ci e-mail z linkiem do zarządzania subskrypcją.';

  @override
  String get plusManageFromReceipt =>
      'Otwórz link w e-mailu z potwierdzeniem od Dodo Payments, aby zarządzać subskrypcją, lub napisz do pomocy.';

  @override
  String get plusUnavailable =>
      'Nie można teraz połączyć się ze sklepem. Spróbuj ponownie za chwilę.';

  @override
  String get plusOpenCheckout => 'Otwórz stronę płatności';

  @override
  String get plusRetry => 'Spróbuj ponownie';

  @override
  String get plusFailed => 'Nie udało się sfinalizować zakupu.';

  @override
  String get plusNothingToRestore =>
      'Na tym koncie nie ma wcześniejszych zakupów.';

  @override
  String plusActiveTitle(String plan) {
    return '$plan jest aktywny';
  }

  @override
  String get plusActiveBody =>
      'Dziękujemy. Na tym urządzeniu wszystko jest odblokowane.';

  @override
  String get plusDone => 'Gotowe';

  @override
  String get settingsPlanFree => 'Plan bezpłatny';

  @override
  String settingsPlanSee(String plan) {
    return 'Zobacz $plan';
  }

  @override
  String get audioTitle => 'Nagrania';

  @override
  String get audioRecord => 'Nagraj';

  @override
  String get audioStop => 'Zatrzymaj nagrywanie';

  @override
  String get audioHint => 'Dźwięk zapisuje się razem z tą stroną.';

  @override
  String get audioEmpty => 'Na tej stronie nie ma jeszcze nagrań.';

  @override
  String get audioPlay => 'Odtwórz';

  @override
  String get audioPause => 'Wstrzymaj';

  @override
  String get audioDelete => 'Usuń nagranie';

  @override
  String get audioPosition => 'Pozycja w nagraniu';

  @override
  String get audioDenied =>
      'Aby nagrywać, zezwól na dostęp do mikrofonu w ustawieniach systemu.';

  @override
  String get audioUnavailable => 'To urządzenie nie może nagrywać dźwięku.';

  @override
  String get audioSaved => 'Nagranie zapisano na tej stronie';

  @override
  String get pageTextTitle => 'Tekst tej strony';

  @override
  String get pageTextReading => 'Odczytywanie strony…';

  @override
  String get pageTextEmpty => 'Nie znaleziono tekstu na tej stronie.';

  @override
  String get pageTextFailed => 'Nie udało się odczytać strony.';

  @override
  String get pageTextRetry => 'Spróbuj ponownie';

  @override
  String get pageTextHint =>
      'Odczytano na tym urządzeniu. Sprawdź tekst, zanim go użyjesz.';

  @override
  String get pageTextCopy => 'Kopiuj tekst';

  @override
  String get pageTextCopied => 'Skopiowano tekst';

  @override
  String get cmdAiCreate => 'Utwórz z AI…';

  @override
  String get cmdAiOrganize => 'Uporządkuj z AI…';

  @override
  String get cmdAiComplete => 'Uzupełnij z AI…';

  @override
  String plusReasonAi(String plan) {
    return 'AI w dokumentach jest częścią $plan';
  }

  @override
  String get aiDoneCreate => 'Dodano. Jedno Cofnij to usunie.';

  @override
  String get aiDoneOrganize =>
      'Uporządkowano stronę. Jedno Cofnij przywróci poprzedni układ.';

  @override
  String get aiDoneComplete => 'Uzupełniono tekst. Jedno Cofnij to usunie.';

  @override
  String get aiDoneShape => 'Dodano do Moich kształtów.';

  @override
  String get aiShapeTitle => 'Utwórz kształt z AI';

  @override
  String get aiShapeAction => 'Utwórz kształt';

  @override
  String get aiShapePromptLabel => 'Opisz kształt';

  @override
  String get aiShapePromptHint =>
      'Pompa odśrodkowa, zawór kulowy, serwer rack, proste logo z błyskawicą…';

  @override
  String get aiShapeNameLabel => 'Nazwa';

  @override
  String get aiShapeAdd => 'Dodaj do Moich kształtów';

  @override
  String get aiShapeAddInsert => 'Dodaj i wstaw';

  @override
  String get aiShapeAgain => 'Narysuj inny';

  @override
  String get aiShapePreviewNote =>
      'Przyjmuje kolory dokumentu i łączy się jak każdy kształt.';

  @override
  String shapesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodano $count kształtu do Moich kształtów.',
      many: 'Dodano $count kształtów do Moich kształtów.',
      few: 'Dodano $count kształty do Moich kształtów.',
      one: 'Dodano 1 kształt do Moich kształtów.',
    );
    return '$_temp0';
  }

  @override
  String get shapesPartsLeftOut => 'Pominięto tekst i obrazy z plików.';

  @override
  String shapeUploadNoDrawing(String name) {
    return '„$name” nie zawiera rysunku, który da się wykorzystać: kształtem stają się tylko linie i wypełnione obszary.';
  }

  @override
  String shapeUploadTooLarge(String name) {
    return '„$name” ma za dużo szczegółów, aby stać się kształtem.';
  }

  @override
  String shapeUploadUnreadable(String name) {
    return '„$name” nie jest rysunkiem SVG.';
  }

  @override
  String get shapeUploadFailed => 'Nie udało się zapisać Moich kształtów.';

  @override
  String get myShapesTitle => 'Moje kształty';

  @override
  String get myShapesRename => 'Zmień nazwę';

  @override
  String get myShapesRemove => 'Usuń';

  @override
  String myShapesRemoveTitle(String name) {
    return 'Usunąć „$name”?';
  }

  @override
  String get myShapesRemoveBody =>
      'Zniknie z Moich kształtów. Zostanie w dokumentach, które go używają.';

  @override
  String get myShapesNone => 'Nie ma jeszcze kształtów.';

  @override
  String aiRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'W tym miesiącu zostało $count działania AI.',
      many: 'W tym miesiącu zostało $count działań AI.',
      few: 'W tym miesiącu zostały $count działania AI.',
      one: 'W tym miesiącu zostało 1 działanie AI.',
      zero: 'W tym miesiącu nie ma już działań AI.',
    );
    return '$_temp0';
  }

  @override
  String get aiSignedOut => 'Zaloguj się ponownie, aby korzystać z AI.';

  @override
  String aiNeedsPlus(String plan) {
    return 'AI wymaga $plan.';
  }

  @override
  String get aiLimitReached =>
      'Wszystkie działania AI w tym miesiącu zostały wykorzystane. Odnowią się w przyszłym miesiącu.';

  @override
  String get aiDeclined =>
      'AI odrzuciła tę prośbę. Spróbuj sformułować ją inaczej.';

  @override
  String get aiIncomplete =>
      'Odpowiedź jest niepełna. Spróbuj z krótszą prośbą.';

  @override
  String get aiTooLarge =>
      'Tekst do wysłania jest za długi. Spróbuj z krótszym.';

  @override
  String get aiSlowDown =>
      'Za dużo próśb w ciągu minuty. Odczekaj chwilę i spróbuj ponownie.';

  @override
  String get aiBusy => 'AI jest teraz zajęta. Spróbuj ponownie za kilka minut.';

  @override
  String get aiUnavailable =>
      'AI jest teraz niedostępna. Spróbuj ponownie później.';

  @override
  String get aiNetwork =>
      'Brak połączenia z serwerem. Sprawdź internet i spróbuj ponownie.';

  @override
  String get aiBadAnswer =>
      'Nie udało się użyć odpowiedzi AI. Spróbuj ponownie.';

  @override
  String aiPlanPending(String plan) {
    return 'Zakup $plan jeszcze nie dotarł na Twoje konto. Spróbuj ponownie za minutę.';
  }

  @override
  String get aiNothingToOrganize =>
      'Na tej stronie nie ma notatek z tekstem do uporządkowania.';

  @override
  String get aiNothingToComplete => 'Zaznacz jeden tekst do uzupełnienia.';

  @override
  String get aiCreateTitle => 'Utwórz z AI';

  @override
  String get aiCreateAction => 'Utwórz';

  @override
  String get aiOrganizeTitle => 'Uporządkuj z AI';

  @override
  String get aiOrganizeAction => 'Uporządkuj';

  @override
  String get aiCompleteTitle => 'Uzupełnij z AI';

  @override
  String get aiCompleteAction => 'Pisz dalej';

  @override
  String get aiCreatePromptLabel => 'Opisz, co narysować';

  @override
  String get aiCreatePromptHint =>
      'Serce, dom z drzewem albo aplikacja webowa z logowaniem i bazą danych';

  @override
  String get aiPreparing => 'Odczytywanie strony…';

  @override
  String aiOrganizeSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count notatki z tej strony zostanie uporządkowane i dostanie tytuły sekcji. Nic nie zostanie usunięte.',
      many:
          '$count notatek z tej strony zostanie uporządkowanych i dostanie tytuły sekcji. Nic nie zostanie usunięte.',
      few:
          '$count notatki z tej strony zostaną uporządkowane i dostaną tytuły sekcji. Nic nie zostanie usunięte.',
      one:
          '1 notatka z tej strony zostanie uporządkowana i dostanie tytuły sekcji. Nic nie zostanie usunięte.',
    );
    return '$_temp0';
  }

  @override
  String get aiCompleteSummary =>
      'Zaznaczony tekst zostanie dopisany od miejsca, w którym się kończy.';

  @override
  String get aiWorking => 'AI nad tym pracuje…';

  @override
  String aiPrivacyNote(String app) {
    return 'To, co wysyłasz, trafia do usługi AI aplikacji $app, która przygotowuje odpowiedź. Sprawdź, co napisze.';
  }

  @override
  String get aiTryAgain => 'Spróbuj ponownie';

  @override
  String get accountProblemNetwork =>
      'Brak połączenia z serwerem. Sprawdź internet i spróbuj ponownie.';

  @override
  String get accountProblemCredentials =>
      'Nieprawidłowy adres e-mail lub hasło.';

  @override
  String get accountProblemEmailTaken =>
      'Istnieje już konto z tym adresem e-mail. Zaloguj się.';

  @override
  String get accountProblemEmail =>
      'Ten adres e-mail wygląda na nieprawidłowy.';

  @override
  String accountPasswordHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Co najmniej $count znaku.',
      many: 'Co najmniej $count znaków.',
      few: 'Co najmniej $count znaki.',
      one: 'Co najmniej $count znak.',
    );
    return '$_temp0';
  }

  @override
  String get accountProblemSlowDown =>
      'Za dużo prób. Odczekaj chwilę i spróbuj ponownie.';

  @override
  String get accountProblemSignedOut => 'Sesja wygasła. Zaloguj się ponownie.';

  @override
  String get accountProblemUnavailable =>
      'Serwer nie mógł teraz tego zrobić. Spróbuj ponownie później.';

  @override
  String get accountSignedInNotice => 'Zalogowano.';

  @override
  String get accountName => 'Imię';

  @override
  String get accountEmail => 'E-mail';

  @override
  String get accountPassword => 'Hasło';

  @override
  String get accountShowPassword => 'Pokaż hasło';

  @override
  String get accountHidePassword => 'Ukryj hasło';

  @override
  String accountIntro(String plan) {
    return 'Konto pozwala korzystać z AI w $plan. Dokumenty zostają na tym urządzeniu.';
  }

  @override
  String get accountSignInTab => 'Logowanie';

  @override
  String get accountCreateTab => 'Nowe konto';

  @override
  String get accountSignInTitle => 'Zaloguj się';

  @override
  String get accountCreateTitle => 'Utwórz konto';

  @override
  String get accountSignInAction => 'Zaloguj się';

  @override
  String get accountCreateAction => 'Utwórz konto';

  @override
  String get accountDeletedNotice => 'Twoje konto zostało usunięte.';

  @override
  String get accountDeleteTitle => 'Usuń konto';

  @override
  String accountDeleteBody(String email) {
    return 'Konto $email, Twoje projekty w chmurze, ich pliki i Twój udział w projektach udostępnionych Tobie zostaną trwale usunięte. Dokumenty na tym urządzeniu pozostaną bez zmian.';
  }

  @override
  String accountDeleteStore(String plan) {
    return 'Usunięcie konta nie anuluje subskrypcji $plan kupionej w App Store lub Google Play. Anuluj ją w ustawieniach subskrypcji sklepu:';
  }

  @override
  String get accountStoreApple => 'Subskrypcje App Store';

  @override
  String get accountStoreGoogle => 'Subskrypcje Google Play';

  @override
  String get accountDeleteAction => 'Usuń moje konto';

  @override
  String get settingsAccountSection => 'Konto';

  @override
  String settingsAccountFooter(String plan) {
    return 'Do AI w $plan potrzebne jest konto. Dokumenty zostają na tym urządzeniu.';
  }

  @override
  String get settingsAccountSignIn => 'Zaloguj się lub utwórz konto';

  @override
  String get settingsAccountSignOut => 'Wyloguj się';

  @override
  String get settingsAccountDelete => 'Usuń konto…';

  @override
  String get plusBenefitAi => 'AI, która rysuje i porządkuje za Ciebie';

  @override
  String get plusBenefitAiDetail =>
      'Rysunki i diagramy z opisu, notatki w sekcjach, dopisany dalszy ciąg tekstu';

  @override
  String get cloudSection => 'Kopia w chmurze';

  @override
  String get cloudStatusSynced => 'Aktualna';

  @override
  String get cloudStatusSyncing => 'Synchronizacja…';

  @override
  String get cloudStatusOffline => 'Offline';

  @override
  String cloudStatusNeedsPlus(String plan) {
    return 'Wymaga $plan';
  }

  @override
  String cloudStatusTooltip(String state) {
    return 'Kopia w chmurze: $state';
  }

  @override
  String get cloudFooterOn =>
      'Dokumenty są kopiowane do chmury i pojawiają się na innych urządzeniach zalogowanych na to konto. Zostają też na tym urządzeniu, a pracować możesz dalej offline.';

  @override
  String get cloudFooterOffline =>
      'Zmiany zostają na tym urządzeniu i trafią do chmury, gdy wrócisz do sieci.';

  @override
  String cloudFooterNeedsPlus(String plan) {
    return 'Z $plan dokumenty są kopiowane do chmury i pojawiają się na innych Twoich urządzeniach. Projekty, które udostępnią Ci inni, są aktualne także bez tego.';
  }

  @override
  String get cloudJoin => 'Dołącz do wspólnego projektu…';

  @override
  String cloudNoticeRefused(String title) {
    return 'Zmiana w „$title” nie zapisała się w chmurze i została cofnięta.';
  }

  @override
  String cloudNoticeRemoved(String title) {
    return '„$title” nie jest już Ci udostępniany. Zostaje na tym urządzeniu.';
  }

  @override
  String cloudNoticeOwnerNeedsPlus(String title, String plan) {
    return 'Zmiany w „$title” poczekają, aż właściciel znów będzie mieć $plan.';
  }

  @override
  String get shareMenu => 'Udostępnij link…';

  @override
  String get sendPdf => 'Wyślij jako PDF…';

  @override
  String get savePdf => 'Zapisz jako PDF…';

  @override
  String get sendCopy => 'Wyślij kopię…';

  @override
  String get sendCopyDetail =>
      'Cały dokument w pliku .formea, do edycji w Formea. Bez konta.';

  @override
  String get shareIntro =>
      'Wyślij link i pracujcie razem nad jednym dokumentem. Każdy widzi zmiany.';

  @override
  String get shareSendLink => 'Udostępnij link';

  @override
  String get shareHaveAccount => 'Mam już konto';

  @override
  String get shareMe => 'Ty';

  @override
  String shareProblemPlanPending(String plan) {
    return 'Potwierdzamy $plan w sklepie. Spróbuj ponownie za minutę: nie zapłacisz drugi raz.';
  }

  @override
  String get joinInvitedIntro =>
      'Masz zaproszenie do wspólnego dokumentu. Dołącz, aby go otworzyć i widzieć zmiany na bieżąco.';

  @override
  String get shareUnnamed => 'Ktoś';

  @override
  String get shareTitle => 'Udostępnij';

  @override
  String shareNeedsPlus(String plan) {
    return 'Udostępnianie dokumentów wymaga $plan. Do projektów innych osób dołączasz za darmo.';
  }

  @override
  String get shareRoleEdit => 'Może edytować';

  @override
  String get shareRoleView => 'Może wyświetlać';

  @override
  String get shareRoleOwner => 'Właściciel';

  @override
  String get shareCopyLink => 'Kopiuj link';

  @override
  String get shareLinkCopied => 'Skopiowano link.';

  @override
  String get shareLinkFooter =>
      'Każdy, kto ma link, może dołączyć za darmo. Link działa przez 7 dni i dla maksymalnie 10 osób.';

  @override
  String get shareRevoke => 'Wyłącz linki';

  @override
  String get shareRevoked =>
      'Linki wyłączone. Osoby, które już dołączyły, zostają.';

  @override
  String get sharePeopleSection => 'Osoby';

  @override
  String shareYou(String name) {
    return '$name (Ty)';
  }

  @override
  String shareRemoveTitle(String name) {
    return 'Usunąć osobę $name?';
  }

  @override
  String get shareRemoveBody =>
      'Zachowa kopię na swoim urządzeniu, ale nie zobaczy już zmian.';

  @override
  String get shareRemoveAction => 'Usuń';

  @override
  String get shareViewOnly =>
      'Możesz wyświetlać ten projekt. Właściciel może pozwolić Ci go edytować.';

  @override
  String get shareLeave => 'Opuść projekt';

  @override
  String get shareLeaveTitle => 'Opuścić ten projekt?';

  @override
  String get shareLeaveBody =>
      'Dokument zostanie na tym urządzeniu, ale bez zmian, które inni wprowadzą od teraz.';

  @override
  String get shareDelete => 'Usuń kopię w chmurze';

  @override
  String get shareDeleteTitle => 'Usunąć kopię w chmurze?';

  @override
  String get shareDeleteBody =>
      'Projekt i jego pliki znikną z chmury dla wszystkich uczestników. Dokument zostanie na tym urządzeniu i na ich urządzeniach.';

  @override
  String get shareDeleteAction => 'Usuń';

  @override
  String get shareProblemNetwork =>
      'Brak połączenia z chmurą. Spróbuj ponownie, gdy będziesz online.';

  @override
  String shareProblemOwnerNeedsPlus(String plan) {
    return 'Aby inni mogli dołączyć, właściciel musi mieć $plan.';
  }

  @override
  String get shareProblemNotOwner =>
      'Może to zrobić tylko właściciel projektu.';

  @override
  String get shareProblemBadLink => 'To nie jest link z zaproszeniem.';

  @override
  String get shareProblemExpired => 'Ten link wygasł lub został wyłączony.';

  @override
  String get shareProblemFull => 'Ten projekt osiągnął limit.';

  @override
  String get joinTitle => 'Dołącz do projektu';

  @override
  String get joinIntro => 'Wklej otrzymany link z zaproszeniem.';

  @override
  String get joinField => 'Link z zaproszeniem';

  @override
  String get joinAction => 'Dołącz';

  @override
  String get joinDone =>
      'Udało się dołączyć. Dokument za chwilę pojawi się w Twojej bibliotece.';

  @override
  String get plusBenefitCloud => 'Kopia w chmurze na wszystkich urządzeniach';

  @override
  String get plusBenefitCloudDetail =>
      'Twoje dokumenty z plikami PDF, obrazami i nagraniami, wszędzie aktualne';

  @override
  String get plusBenefitShare => 'Udostępnianie linkiem';

  @override
  String get plusBenefitShareDetail =>
      'Zapraszaj do oglądania lub edycji; inni dołączają za darmo';

  @override
  String get aiBarLabel => 'AI';

  @override
  String get aiBarTooltip => 'Zapytaj AI';

  @override
  String plusGet(String plan) {
    return 'Kup $plan';
  }

  @override
  String get settingsHelpSection => 'Pomoc';

  @override
  String get feedbackMenu => 'Wyślij opinię';

  @override
  String get feedbackTitle => 'Wyślij opinię';

  @override
  String get feedbackKindLabel => 'Czego dotyczy?';

  @override
  String get feedbackKindBug => 'Błąd';

  @override
  String get feedbackKindIdea => 'Pomysł';

  @override
  String get feedbackKindOther => 'Inne';

  @override
  String get feedbackTextLabel => 'Twoja wiadomość';

  @override
  String get feedbackPlaceholderBug => 'Co się stało, a co miało się stać?';

  @override
  String get feedbackPlaceholderIdea => 'Co chcesz móc robić w aplikacji?';

  @override
  String get feedbackPlaceholderOther => 'Napisz, co tylko chcesz.';

  @override
  String get feedbackSentAlong =>
      'Razem z wiadomością wysyłamy wersję aplikacji, platformę i język. Nic więcej o Tobie.';

  @override
  String get feedbackSentAlongSignedIn =>
      'Razem z wiadomością wysyłamy wersję aplikacji, platformę, język i Twoje konto, aby było wiadomo, że to od Ciebie.';

  @override
  String get feedbackSend => 'Wyślij';

  @override
  String get feedbackRetry => 'Ponów';

  @override
  String get feedbackThanks => 'Dziękujemy! Czytamy każdą wiadomość.';

  @override
  String get feedbackErrorSlowDown =>
      'Wysłano kilka wiadomości w krótkim czasie. Spróbuj ponownie później.';

  @override
  String get feedbackErrorNetwork =>
      'Nie udało się połączyć z serwerem. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get feedbackErrorUnavailable =>
      'Nie można teraz wysłać wiadomości. Spróbuj ponownie za chwilę.';

  @override
  String get feedbackErrorText => 'Wiadomość jest pusta lub za długa.';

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
    return 'Oszczędzasz $percent%';
  }

  @override
  String plusPerMonthEquivalent(String price) {
    return 'To $price miesięcznie';
  }

  @override
  String plusStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Wypróbuj $days dnia za darmo',
      many: 'Wypróbuj $days dni za darmo',
      few: 'Wypróbuj $days dni za darmo',
      one: 'Wypróbuj $days dzień za darmo',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenYearly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          '$days dnia za darmo, potem $price rocznie. Anulujesz w każdej chwili.',
      many:
          '$days dni za darmo, potem $price rocznie. Anulujesz w każdej chwili.',
      few:
          '$days dni za darmo, potem $price rocznie. Anulujesz w każdej chwili.',
      one:
          '$days dzień za darmo, potem $price rocznie. Anulujesz w każdej chwili.',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenMonthly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          '$days dnia za darmo, potem $price miesięcznie. Anulujesz w każdej chwili.',
      many:
          '$days dni za darmo, potem $price miesięcznie. Anulujesz w każdej chwili.',
      few:
          '$days dni za darmo, potem $price miesięcznie. Anulujesz w każdej chwili.',
      one:
          '$days dzień za darmo, potem $price miesięcznie. Anulujesz w każdej chwili.',
    );
    return '$_temp0';
  }

  @override
  String get plusLifetimeNote => 'Jedna płatność. Twoje na zawsze.';

  @override
  String get plusTermsOfUse => 'Warunki użytkowania';

  @override
  String get plusPrivacyPolicy => 'Polityka prywatności';

  @override
  String plusReasonCloud(String plan) {
    return 'Kopia zapasowa w chmurze jest częścią $plan';
  }

  @override
  String get welcomeSkip => 'Pomiń';

  @override
  String get welcomeNext => 'Dalej';

  @override
  String get welcomeStart => 'Zacznij';

  @override
  String welcomePageOf(int page, int count) {
    return 'Strona $page z $count';
  }

  @override
  String get welcomeToolsTitle =>
      'Notatki, tablica i diagramy w jednym miejscu';

  @override
  String get welcomeToolsBody =>
      'Zeszyty z odręcznymi notatkami, swobodna tablica i schematy techniczne w tej samej aplikacji.';

  @override
  String get welcomeYoursTitle => 'Twoje dokumenty należą do Ciebie';

  @override
  String get welcomeYoursUnlimited => 'Bez limitu i za darmo na tym urządzeniu';

  @override
  String get welcomeYoursExport => 'PDF i każdy eksport bez opłat';

  @override
  String get welcomeYoursNoAccount => 'Konto nie jest potrzebne';

  @override
  String welcomePlusTitleTrial(String plan) {
    return 'Wypróbuj $plan za darmo';
  }

  @override
  String welcomePlusTitle(String plan) {
    return '$plan daje jeszcze więcej';
  }

  @override
  String get welcomePlusTemplates => 'Szablony, papiery i okładki';

  @override
  String get welcomePlusNote => 'To opcja. Cała reszta pozostaje darmowa.';

  @override
  String get welcomeSeePlan => 'Zobacz plan';

  @override
  String get welcomeContinueFree => 'Korzystaj za darmo';

  @override
  String backupNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dokumentu jest tylko na tym urządzeniu',
      many: '$count dokumentów jest tylko na tym urządzeniu',
      few: '$count dokumenty są tylko na tym urządzeniu',
      one: '$count dokument jest tylko na tym urządzeniu',
    );
    return '$_temp0';
  }

  @override
  String get backupNudgeBody =>
      'Zapisz za darmo kopię wszystkich w jednym pliku, bez konta.';

  @override
  String backupNudgeCloud(String plan) {
    return 'Kopia w chmurze z $plan';
  }

  @override
  String get backupNudgeDismiss => 'Nie pokazuj więcej';

  @override
  String get cmdExportVideo => 'Wideo…';

  @override
  String get videoTitle => 'Eksportuj wideo';

  @override
  String get videoFormat => 'Format';

  @override
  String get videoFormatVertical => 'Pionowy';

  @override
  String get videoFormatHorizontal => 'Poziomy';

  @override
  String get videoFormatSquare => 'Kwadratowy';

  @override
  String get videoLength => 'Długość';

  @override
  String videoSeconds(int count) {
    return '$count s';
  }

  @override
  String videoMinutes(int count) {
    return '$count min';
  }

  @override
  String get videoHand => 'Dłoń';

  @override
  String get videoHandHand => 'Dłoń';

  @override
  String get videoHandPen => 'Tylko pióro';

  @override
  String get videoHandNone => 'Brak';

  @override
  String videoWatermark(String app) {
    return 'Utworzono w $app';
  }

  @override
  String videoFreeNote(int seconds, String mark, String plan) {
    return 'Darmowe filmy: do $seconds s w 720p, na białej tablicy, z małym napisem „$mark”. W podglądzie wypróbujesz wszystko; $plan tworzy film w 1080p i bez znaku.';
  }

  @override
  String get videoEmpty =>
      'Ta strona jest pusta, więc nie ma jeszcze czego rysować.';

  @override
  String get videoMake => 'Utwórz wideo';

  @override
  String videoWorking(int percent) {
    return 'Tworzenie wideo… $percent %';
  }

  @override
  String get videoDone => 'Twoje wideo jest gotowe.';

  @override
  String get videoShare => 'Udostępnij';

  @override
  String get videoSave => 'Zapisz…';

  @override
  String get videoSaveToPhotos => 'Zapisz w Zdjęciach';

  @override
  String get videoSavedToPhotos => 'Zapisano w Zdjęciach.';

  @override
  String get videoPhotosFailed =>
      'Nie udało się zapisać wideo w Zdjęciach. Sprawdź w Ustawieniach, czy aplikacja może dodawać zdjęcia.';

  @override
  String get videoFailed => 'Nie udało się utworzyć wideo na tym urządzeniu.';

  @override
  String get videoRetry => 'Spróbuj ponownie';

  @override
  String get videoBoard => 'Tablica';

  @override
  String get videoBoardWhite => 'Biała tablica';

  @override
  String get videoBoardChalk => 'Tablica kredowa';

  @override
  String get videoBoardGlass => 'Szkło';

  @override
  String get videoBoardGreen => 'Green screen';

  @override
  String get videoBoardGreenHint =>
      'Jednolite zielone tło, aby nałożyć rysunek na inne nagranie w edytorze.';

  @override
  String get videoTool => 'Narzędzie';

  @override
  String get videoToolPen => 'Pióro';

  @override
  String get videoToolMarker => 'Marker';

  @override
  String get videoToolChalk => 'Kreda';

  @override
  String get videoToolPencil => 'Ołówek';

  @override
  String get videoSkin => 'Odcień skóry';

  @override
  String videoSkinTone(int number) {
    return 'Odcień skóry $number';
  }

  @override
  String get videoSleeve => 'Rękaw';

  @override
  String videoSleeveColor(int number) {
    return 'Rękaw $number';
  }

  @override
  String get videoSleeveNone => 'Bez rękawa';

  @override
  String get videoLeftHanded => 'Lewa dłoń';

  @override
  String get videoPages => 'Strony';

  @override
  String get videoPagesCurrent => 'Ta strona';

  @override
  String get videoPagesAll => 'Wszystkie strony';

  @override
  String get videoClean => 'Usuń znak wodny';

  @override
  String get videoPlanChalk =>
      'Twoje wideo z tablicą kredową, bez znaku wodnego';

  @override
  String get videoPlanGlass =>
      'Twoje wideo ze szklaną tablicą, bez znaku wodnego';

  @override
  String get videoPlanGreen =>
      'Twoje wideo z green screenem, bez znaku wodnego';

  @override
  String get videoPlanHand => 'Twoje wideo z wybraną dłonią, bez znaku wodnego';

  @override
  String get videoPlanPages =>
      'Twoje wideo ze wszystkimi stronami, bez znaku wodnego';

  @override
  String videoPlanLength(String length) {
    return 'Twoje wideo ($length) bez znaku wodnego';
  }

  @override
  String get videoPlanClean => 'Twoje wideo w 1080p, bez znaku wodnego';

  @override
  String get videoPlanFree => 'Utwórz z darmowymi opcjami';

  @override
  String get videoKeepEditing => 'Edytuj dalej w CapCut lub innym edytorze';

  @override
  String get videoAgain => 'Zmień opcje';

  @override
  String plusReasonVideo(String plan) {
    return 'Wszystkie tablice i dłonie, dłuższe filmy i brak znaku wodnego są częścią $plan';
  }

  @override
  String get plusBenefitVideo => 'Filmy po Twojemu, bez znaku wodnego';

  @override
  String get plusBenefitVideoDetail =>
      'Tablica kredowa, szkło i green screen, każda dłoń, wszystkie strony, do 3 min w 1080p';

  @override
  String get settingsDeviceAccount => 'Konto na tym urządzeniu';

  @override
  String settingsDeviceAccountDetail(String plan) {
    return 'Dodaj e-mail, aby korzystać z $plan na innych urządzeniach';
  }

  @override
  String get settingsDeviceAccountAddEmail => 'Dodaj e-mail';

  @override
  String settingsDeviceAccountFooter(String plan) {
    return 'Jeśli zalogujesz się na istniejące konto, stuknij tam Przywróć zakupy, aby przenieść $plan.';
  }

  @override
  String get accountDeleteBodyDevice =>
      'Konto na tym urządzeniu, Twoje projekty w chmurze, ich pliki i Twój udział w projektach udostępnionych Tobie zostaną trwale usunięte. Dokumenty na tym urządzeniu pozostaną bez zmian.';

  @override
  String get settingsPlusDetailAi =>
      'AI, która rysuje, wszystkie papiery i szablony oraz więcej';

  @override
  String get settingsPlusDetail =>
      'Wszystkie papiery, okładki i szablony oraz więcej';

  @override
  String plusWelcomeTitle(String plan) {
    return 'Witamy w $plan';
  }

  @override
  String get plusWelcomeBody => 'Wszystko to jest już dla Ciebie dostępne.';

  @override
  String get plusWelcomeStart => 'Zacznij';

  @override
  String get plusTryIt => 'Wypróbuj';

  @override
  String plusOwnedTitle(String plan) {
    return 'Twój plan $plan';
  }

  @override
  String get plusOwnedManage => 'Zarządzaj subskrypcją';

  @override
  String get plusOwnedOpenPage => 'Otwórz stronę subskrypcji';

  @override
  String get plusOwnedRenews =>
      'Subskrypcja odnawia się automatycznie. Możesz ją zmienić lub anulować w każdej chwili.';

  @override
  String get plusOwnedLifetime => 'Twój na zawsze, bez odnawiania.';

  @override
  String get settingsPlusOwnedDetail => 'Wszystko jest odblokowane';

  @override
  String packDownloadUsageBy(String owner) {
    return 'Co $owner mówi o tych ikonach';
  }

  @override
  String packDownloadOwnerPage(String owner) {
    return 'Otwórz stronę $owner';
  }

  @override
  String get packDownloadAdd => 'Pobierz i dodaj';

  @override
  String get packDownloadUpdate => 'Pobierz i zaktualizuj';

  @override
  String packDownloadFrom(String owner) {
    return 'Plik zip trafia na to urządzenie bezpośrednio od właściciela ($owner) i jest usuwany po utworzeniu biblioteki.';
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

    return 'Pobieranie… $doneString z $totalString MB';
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

    return 'Pobieranie pliku zip $file z $files… $doneString z $totalString MB';
  }

  @override
  String packDownloadProgressNoSize(double done) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);

    return 'Pobieranie… $doneString MB';
  }

  @override
  String get packDownloadCancel => 'Anuluj';

  @override
  String get packDownloadCancelled => 'Pobieranie zatrzymane. Nic nie dodano.';

  @override
  String packDownloadFailed(String owner) {
    return 'Nie udało się pobrać pliku ($owner) albo pobieranie zostało przerwane. Sprawdź połączenie i spróbuj ponownie.';
  }

  @override
  String packDownloadUnexpected(String owner) {
    return 'Pobrany plik ($owner) to nie jest pakiet ikon; możliwe, że został przeniesiony. Otwórz stronę właściciela, pobierz zip i wybierz „Mam już plik zip”.';
  }

  @override
  String get packDownloadHaveZip => 'Mam już plik zip';

  @override
  String get accountContinueApple => 'Kontynuuj z Apple';

  @override
  String get accountContinueGoogle => 'Kontynuuj z Google';

  @override
  String get accountContinueEmail => 'Kontynuuj z e-mailem';

  @override
  String get accountSocialEmailTaken =>
      'Ten adres e-mail ma już konto. Kontynuuj z e-mailem i zaloguj się hasłem.';

  @override
  String accountSocialFailed(String provider) {
    return 'Nie udało się zalogować przez $provider. Spróbuj ponownie.';
  }

  @override
  String plusWebBody(String plan, String app) {
    return '$plan kupisz w aplikacji $app na telefon, tablet lub komputer. Zaloguj się tutaj na to samo konto, a będzie działać także w przeglądarce.';
  }

  @override
  String get plusWebSignIn => 'Masz już subskrypcję? Zaloguj się';

  @override
  String get plusWebCheck => 'Sprawdź mój plan ponownie';

  @override
  String plusWebNotYet(String plan) {
    return 'To konto nie ma jeszcze $plan.';
  }

  @override
  String get plusWebPricing => 'Plany i ceny';

  @override
  String get plusWebDownload => 'Pobierz aplikację';

  @override
  String get accountStaySignedIn => 'Nie wylogowuj mnie w tej przeglądarce';

  @override
  String get accountStaySignedInHint =>
      'Wyłącz na wspólnym komputerze: zamknięcie karty Cię wyloguje.';

  @override
  String tabElsewhereTitle(String app) {
    return '$app jest otwarta w innej karcie';
  }

  @override
  String get tabElsewhereBody =>
      'Dokumenty są przechowywane w tej przeglądarce i pracuje na nich jedna karta naraz, aby nic nie zostało nadpisane.';

  @override
  String tabElsewhereUseHere(String app) {
    return 'Używaj $app tutaj';
  }

  @override
  String get cmdInsertMermaid => 'Diagram z Mermaid…';

  @override
  String get mermaidTitle => 'Diagram z Mermaid';

  @override
  String get mermaidFieldLabel => 'Tekst Mermaid';

  @override
  String get mermaidFieldHint =>
      'flowchart TD\n  A[Start] --> B(Sprawdź)\n  B -->|OK| C[Koniec]';

  @override
  String get mermaidPaste => 'Wklej';

  @override
  String get mermaidInsert => 'Wstaw diagram';

  @override
  String mermaidElements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementu',
      many: '$count elementów',
      few: '$count elementy',
      one: '1 element',
    );
    return '$_temp0';
  }

  @override
  String mermaidLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count połączenia',
      many: '$count połączeń',
      few: '$count połączenia',
      one: '1 połączenie',
      zero: 'brak połączeń',
    );
    return '$_temp0';
  }

  @override
  String mermaidReady(String elements, String links) {
    return '$elements, $links. Staną się kształtami, które możesz przesuwać i edytować.';
  }

  @override
  String mermaidNotDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tych $count wierszy nie będzie na rysunku:',
      many: 'Tych $count wierszy nie będzie na rysunku:',
      few: 'Te $count wiersze nie trafią na rysunek:',
      one: 'Ten wiersz nie trafi na rysunek:',
    );
    return '$_temp0';
  }

  @override
  String mermaidNotDrawnLine(int line, String text) {
    return 'Wiersz $line: $text';
  }

  @override
  String mermaidNotDrawnMore(int count) {
    return 'i jeszcze $count';
  }

  @override
  String get mermaidNote =>
      'Odczyt na tym urządzeniu: bez konta, planu i internetu. Schematy blokowe oraz diagramy stanów, sekwencji, klas i encji.';

  @override
  String mermaidTooLong(int max) {
    return 'Tekst jest za długi: limit znaków to $max.';
  }

  @override
  String mermaidUnsupportedKind(String kind) {
    return 'Diagramy „$kind” nie są jeszcze obsługiwane. Obsługiwane są schematy blokowe oraz diagramy stanów, sekwencji, klas i encji.';
  }

  @override
  String get mermaidNoHeader =>
      'Zacznij od rodzaju diagramu: „flowchart TD”, „stateDiagram-v2”, „sequenceDiagram”, „classDiagram” lub „erDiagram”.';

  @override
  String mermaidSyntax(int line, String part) {
    return 'Wiersz $line: niezrozumiały fragment „$part”.';
  }

  @override
  String mermaidUnsupported(int line) {
    return 'Wiersz $line: ta część Mermaid nie jest jeszcze obsługiwana.';
  }

  @override
  String mermaidGroupLink(int line, String name) {
    return 'Wiersz $line: połączenie z całością „$name” nie jest obsługiwane. Połącz z jednym z elementów w środku.';
  }

  @override
  String mermaidUnclosed(int line, String name) {
    return 'Wiersz $line: brak zamknięcia „$name”.';
  }

  @override
  String mermaidTooMany(int nodes, int links) {
    return 'Za duży diagram: limit elementów to $nodes, a połączeń $links.';
  }

  @override
  String get mermaidNoNodes => 'Nie ma jeszcze czego rysować.';
}
