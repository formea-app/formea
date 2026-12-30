// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'board_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class BoardL10nPl extends BoardL10n {
  BoardL10nPl([String locale = 'pl']) : super(locale);

  @override
  String get toolsLabel => 'Narzędzia';

  @override
  String get allShapes => 'Wszystkie kształty…';

  @override
  String get searchShapesHint => 'Szukaj kształtów';

  @override
  String get clearSearch => 'Wyczyść wyszukiwanie';

  @override
  String noShapesFound(String query) {
    return 'Brak kształtów dla „$query”';
  }

  @override
  String librarySectionShow(String library) {
    return 'Pokaż: $library';
  }

  @override
  String librarySectionHide(String library) {
    return 'Ukryj: $library';
  }

  @override
  String get brushPen => 'Pióro';

  @override
  String get brushMarker => 'Marker';

  @override
  String get brushHighlighter => 'Zakreślacz';

  @override
  String get brushPencil => 'Ołówek';

  @override
  String penSizeLabel(String size) {
    return 'Rozmiar $size';
  }

  @override
  String colorLabel(String hex) {
    return 'Kolor $hex';
  }

  @override
  String get noColorLabel => 'Brak';

  @override
  String get mixedValue => 'Różne';

  @override
  String get fillLabel => 'Wypełnienie';

  @override
  String get fillTintsLabel => 'Jasne odcienie';

  @override
  String get strokeLabel => 'Linia';

  @override
  String get strokeStyleLabel => 'Styl linii';

  @override
  String get strokeNoneLabel => 'Bez linii';

  @override
  String get dashSolid => 'Ciągła';

  @override
  String get dashDashed => 'Kreskowana';

  @override
  String get dashDotted => 'Kropkowana';

  @override
  String get dashDashDot => 'Kreska-kropka';

  @override
  String get strokeWidthLabel => 'Grubość';

  @override
  String get strokeColorLabel => 'Kolor linii';

  @override
  String get textLabel => 'Tekst';

  @override
  String get textColorLabel => 'Kolor tekstu';

  @override
  String get fontSizeLabel => 'Rozmiar tekstu';

  @override
  String get textAlignLabel => 'Wyrównanie';

  @override
  String get moreLabel => 'Więcej';

  @override
  String get routeLabel => 'Przebieg';

  @override
  String get startMarkerLabel => 'Początek';

  @override
  String get endMarkerLabel => 'Koniec';

  @override
  String get inkColorLabel => 'Kolor atramentu';

  @override
  String get inkSizeLabel => 'Grubość';

  @override
  String get opacityLabel => 'Krycie';

  @override
  String get shadowLabel => 'Cień';

  @override
  String get markerNone => 'Brak';

  @override
  String get markerArrow => 'Strzałka';

  @override
  String get markerArrowOpen => 'Otwarta strzałka';

  @override
  String get markerTriangle => 'Trójkąt';

  @override
  String get markerTriangleOpen => 'Pusty trójkąt';

  @override
  String get markerDiamond => 'Romb';

  @override
  String get markerDiamondOpen => 'Pusty romb';

  @override
  String get markerCircle => 'Koło';

  @override
  String get markerCircleOpen => 'Puste koło';

  @override
  String get markerBar => 'Kreska';

  @override
  String get markerCrowOne => 'Dokładnie jeden';

  @override
  String get markerCrowMany => 'Wiele';

  @override
  String get markerCrowOneOrMany => 'Jeden lub wiele';

  @override
  String get markerCrowZeroOrOne => 'Zero lub jeden';

  @override
  String get markerCrowZeroOrMany => 'Zero lub wiele';

  @override
  String get markerSlash => 'Przepływ domyślny';

  @override
  String get inspectorTitle => 'Właściwości';

  @override
  String get tabStyle => 'Styl';

  @override
  String get tabText => 'Tekst';

  @override
  String get tabArrange => 'Układ';

  @override
  String get pageSettingsTitle => 'Strona';

  @override
  String get pageBackgroundLabel => 'Tło';

  @override
  String get pageBackgroundPaper => 'Papier';

  @override
  String get gridStyleLabel => 'Siatka';

  @override
  String get gridDots => 'Kropki';

  @override
  String get gridLines => 'Linie';

  @override
  String get gridNone => 'Brak';

  @override
  String get gridSizeLabel => 'Rozmiar siatki';

  @override
  String get showGridLabel => 'Pokaż siatkę';

  @override
  String get snapLabel => 'Przyciągaj do siatki';

  @override
  String get fontLabel => 'Czcionka';

  @override
  String get textStyleLabel => 'Styl';

  @override
  String get vAlignLabel => 'Położenie w pionie';

  @override
  String get vAlignTop => 'U góry';

  @override
  String get vAlignMiddle => 'Pośrodku';

  @override
  String get vAlignBottom => 'U dołu';

  @override
  String get paddingLabel => 'Odstęp';

  @override
  String get textFitLabel => 'Dopasowanie';

  @override
  String get fitNone => 'Stałe';

  @override
  String get fitGrow => 'Powiększaj';

  @override
  String get fitShrink => 'Zmniejszaj tekst';

  @override
  String get fitFill => 'Krótki tekst wypełnia karteczkę';

  @override
  String get positionLabel => 'Położenie';

  @override
  String get sizeLabel => 'Rozmiar';

  @override
  String get fieldX => 'X';

  @override
  String get fieldY => 'Y';

  @override
  String get fieldWidth => 'S';

  @override
  String get fieldHeight => 'W';

  @override
  String get rotationLabel => 'Obrót';

  @override
  String get alignLabel => 'Wyrównaj';

  @override
  String get distributeLabel => 'Rozłóż';

  @override
  String get orderLabel => 'Kolejność';

  @override
  String get transformLabel => 'Odbij i obróć';

  @override
  String get groupingLabel => 'Grupuj i blokuj';

  @override
  String get editSectionLabel => 'Edycja';

  @override
  String get lockedSelectionHint =>
      'Zaznaczenie jest zablokowane. Odblokuj je, aby zmienić styl.';

  @override
  String get zoomMenuLabel => 'Powiększenie';

  @override
  String get backToContent => 'Wróć do treści';

  @override
  String get profileLabel => 'Profil pracy';

  @override
  String get profileBoard => 'Tablica';

  @override
  String get profileDiagram => 'Diagram';

  @override
  String get profileSketch => 'Szkic';

  @override
  String get profileNotebook => 'Zeszyt';

  @override
  String get librariesToggle => 'Biblioteki kształtów';

  @override
  String get inspectorToggle => 'Właściwości';

  @override
  String get menuLabel => 'Menu';

  @override
  String get closeLabel => 'Zamknij';

  @override
  String get keyDelete => 'Delete';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keySpace => 'Spacja';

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
  String get cmd_edit_undo => 'Cofnij';

  @override
  String get cmd_edit_redo => 'Ponów';

  @override
  String get cmd_edit_cut => 'Wytnij';

  @override
  String get cmd_edit_copy => 'Kopiuj';

  @override
  String get cmd_edit_paste => 'Wklej';

  @override
  String get cmd_edit_duplicate => 'Powiel';

  @override
  String get cmd_edit_delete => 'Usuń';

  @override
  String get cmd_edit_selectAll => 'Zaznacz wszystko';

  @override
  String get cmd_edit_deselect => 'Odznacz';

  @override
  String get cmd_edit_selectParent => 'Zaznacz grupę';

  @override
  String get cmd_edit_editText => 'Edytuj tekst';

  @override
  String get cmd_insert_shape => 'Kształty';

  @override
  String get cmd_insert_sticky => 'Karteczka';

  @override
  String get cmd_insert_text => 'Pole tekstowe';

  @override
  String get cmd_insert_line => 'Linia';

  @override
  String get cmd_insert_arrow => 'Strzałka';

  @override
  String get cmd_insert_connector => 'Łącznik';

  @override
  String get cmd_insert_image => 'Obraz';

  @override
  String get cmd_arrange_bringForward => 'Przesuń do przodu';

  @override
  String get cmd_arrange_bringToFront => 'Przenieś na wierzch';

  @override
  String get cmd_arrange_sendBackward => 'Przesuń do tyłu';

  @override
  String get cmd_arrange_sendToBack => 'Przenieś na spód';

  @override
  String get cmd_arrange_group => 'Grupuj';

  @override
  String get cmd_arrange_ungroup => 'Rozgrupuj';

  @override
  String get cmd_arrange_lock => 'Zablokuj';

  @override
  String get cmd_arrange_unlockAll => 'Odblokuj wszystko';

  @override
  String get cmd_arrange_alignLeft => 'Wyrównaj do lewej';

  @override
  String get cmd_arrange_alignCenter => 'Wyśrodkuj w poziomie';

  @override
  String get cmd_arrange_alignRight => 'Wyrównaj do prawej';

  @override
  String get cmd_arrange_alignTop => 'Wyrównaj do góry';

  @override
  String get cmd_arrange_alignMiddle => 'Wyśrodkuj w pionie';

  @override
  String get cmd_arrange_alignBottom => 'Wyrównaj do dołu';

  @override
  String get cmd_arrange_distributeH => 'Rozłóż w poziomie';

  @override
  String get cmd_arrange_distributeV => 'Rozłóż w pionie';

  @override
  String get cmd_arrange_flipH => 'Odbij w poziomie';

  @override
  String get cmd_arrange_flipV => 'Odbij w pionie';

  @override
  String get cmd_arrange_rotateCW => 'Obróć w prawo';

  @override
  String get cmd_arrange_rotateCCW => 'Obróć w lewo';

  @override
  String get cmd_format_bold => 'Pogrubienie';

  @override
  String get cmd_format_italic => 'Kursywa';

  @override
  String get cmd_format_underline => 'Podkreślenie';

  @override
  String get cmd_format_strike => 'Przekreślenie';

  @override
  String get cmd_format_bigger => 'Większy tekst';

  @override
  String get cmd_format_smaller => 'Mniejszy tekst';

  @override
  String get cmd_format_alignLeft => 'Tekst do lewej';

  @override
  String get cmd_format_alignCenter => 'Wyśrodkuj tekst';

  @override
  String get cmd_format_alignRight => 'Tekst do prawej';

  @override
  String get cmd_format_copyStyle => 'Kopiuj styl';

  @override
  String get cmd_format_pasteStyle => 'Wklej styl';

  @override
  String get cmd_connector_straight => 'Prosty';

  @override
  String get cmd_connector_elbow => 'Łamany';

  @override
  String get cmd_connector_curve => 'Zakrzywiony';

  @override
  String get cmd_connector_cycleRoute => 'Zmień przebieg';

  @override
  String get cmd_connector_reverse => 'Odwróć kierunek';

  @override
  String get cmd_connector_clearWaypoints => 'Usuń punkty pośrednie';

  @override
  String get cmd_view_zoomIn => 'Powiększ';

  @override
  String get cmd_view_zoomOut => 'Pomniejsz';

  @override
  String get cmd_view_actualSize => 'Rzeczywisty rozmiar';

  @override
  String get cmd_view_zoomToFit => 'Pokaż całość';

  @override
  String get cmd_view_zoomToSelection => 'Pokaż zaznaczenie';

  @override
  String get cmd_view_lockZoom => 'Zablokuj powiększenie';

  @override
  String get cmd_view_toggleGrid => 'Pokaż siatkę';

  @override
  String get cmd_view_toggleSnap => 'Przyciągaj do siatki';

  @override
  String get cmd_view_toggleGuides => 'Linie pomocnicze';

  @override
  String get cmd_view_toggleConnectorMode => 'Szybkie łączenie';

  @override
  String get cmd_tool_select => 'Zaznacz';

  @override
  String get cmd_tool_hand => 'Dłoń';

  @override
  String get cmd_tool_connector => 'Łącznik';

  @override
  String get cmd_tool_text => 'Tekst';

  @override
  String get cmd_tool_pen => 'Pióro';

  @override
  String get cmd_tool_eraser => 'Gumka';

  @override
  String get cmd_tool_shape => 'Kształt';

  @override
  String get cmd_page_add => 'Dodaj stronę';

  @override
  String get cmd_page_addFromPdf => 'Strony z pliku PDF…';

  @override
  String get cmd_page_addFromPictures => 'Strony z obrazów…';

  @override
  String get cmd_page_delete => 'Usuń stronę';

  @override
  String get cmd_page_clear => 'Wyczyść stronę';

  @override
  String get clearPageConfirmTitle => 'Wyczyścić całą stronę?';

  @override
  String get clearPageConfirmMessage =>
      'Wszystko przywrócisz poleceniem Cofnij.';

  @override
  String get pageClearedNotice => 'Wyczyszczono stronę';

  @override
  String elementsDeletedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunięto $count elementu',
      many: 'Usunięto $count elementów',
      few: 'Usunięto $count elementy',
      one: 'Usunięto 1 element',
    );
    return '$_temp0';
  }

  @override
  String get cmd_page_goToLinked => 'Przejdź do połączonej strony';

  @override
  String get cmd_page_next => 'Następna strona';

  @override
  String get cmd_page_previous => 'Poprzednia strona';

  @override
  String get cmd_layer_add => 'Dodaj warstwę';

  @override
  String get cmd_page_setBackground => 'Tło strony';

  @override
  String get cmd_page_setGrid => 'Styl siatki';

  @override
  String get cmd_page_setGridSize => 'Rozmiar siatki';

  @override
  String get cmd_page_duplicate => 'Powiel stronę';

  @override
  String get cmd_page_move => 'Przenieś stronę';

  @override
  String get cmd_page_rename => 'Zmień nazwę strony';

  @override
  String get cmd_page_setTitle => 'Tytuł strony';

  @override
  String get pageDeletedNotice => 'Usunięto stronę';

  @override
  String get findHint => 'Szukaj w tym dokumencie';

  @override
  String get findPrevious => 'Poprzedni wynik';

  @override
  String get findNext => 'Następny wynik';

  @override
  String get findClose => 'Zamknij wyszukiwanie';

  @override
  String get findNone => 'Brak wyników';

  @override
  String get findSkipsHandwriting => 'Pismo odręczne nie jest przeszukiwane.';

  @override
  String get findMayMissHandwriting =>
      'Część pisma odręcznego mogła nie zostać rozpoznana.';

  @override
  String findInPageTitle(int number) {
    return 'W tytule strony $number';
  }

  @override
  String get findReading => 'Przeszukiwanie stron…';

  @override
  String findMatchOf(int current, int count) {
    return 'Wynik $current z $count';
  }

  @override
  String get cmd_page_setPaper => 'Zmień papier';

  @override
  String get cmd_page_goTo => 'Przejdź do strony';

  @override
  String get cmd_view_fitWidth => 'Dopasuj do szerokości';

  @override
  String get cmd_view_fitPage => 'Pokaż całą kartkę';

  @override
  String get library_basic => 'Podstawowe kształty';

  @override
  String get library_note => 'Karteczki';

  @override
  String get library_flow => 'Schemat blokowy';

  @override
  String get library_uml => 'UML';

  @override
  String get library_er => 'Związki encji';

  @override
  String get library_net => 'Sieć i infrastruktura';

  @override
  String get library_c4 => 'Model C4';

  @override
  String get shape_basic_rect => 'Prostokąt';

  @override
  String get shape_basic_roundRect => 'Zaokrąglony prostokąt';

  @override
  String get shape_basic_ellipse => 'Elipsa';

  @override
  String get shape_basic_triangle => 'Trójkąt';

  @override
  String get shape_basic_rightTriangle => 'Trójkąt prostokątny';

  @override
  String get shape_basic_diamond => 'Romb';

  @override
  String get shape_basic_parallelogram => 'Równoległobok';

  @override
  String get shape_basic_trapezoid => 'Trapez';

  @override
  String get shape_basic_pentagon => 'Pięciokąt';

  @override
  String get shape_basic_hexagon => 'Sześciokąt';

  @override
  String get shape_basic_octagon => 'Ośmiokąt';

  @override
  String get shape_basic_star => 'Gwiazda';

  @override
  String get shape_basic_arrow => 'Strzałka blokowa';

  @override
  String get shape_basic_doubleArrow => 'Podwójna strzałka';

  @override
  String get shape_basic_chevron => 'Szewron';

  @override
  String get shape_basic_cross => 'Krzyż';

  @override
  String get shape_basic_callout => 'Dymek';

  @override
  String get shape_basic_cloud => 'Chmura';

  @override
  String get shape_basic_cylinder => 'Walec';

  @override
  String get shape_basic_cube => 'Sześcian';

  @override
  String get shape_basic_bracketLeft => 'Lewy nawias kwadratowy';

  @override
  String get shape_basic_bracketRight => 'Prawy nawias kwadratowy';

  @override
  String get shape_basic_braceLeft => 'Lewy nawias klamrowy';

  @override
  String get shape_basic_braceRight => 'Prawy nawias klamrowy';

  @override
  String get shape_basic_text => 'Tekst';

  @override
  String get shape_note_sticky => 'Karteczka';

  @override
  String get shape_flow_process => 'Proces';

  @override
  String get shape_flow_decision => 'Decyzja';

  @override
  String get shape_flow_terminator => 'Początek / koniec';

  @override
  String get shape_flow_data => 'Dane';

  @override
  String get shape_flow_document => 'Dokument';

  @override
  String get shape_flow_multiDocument => 'Wiele dokumentów';

  @override
  String get shape_flow_predefinedProcess => 'Proces zdefiniowany';

  @override
  String get shape_flow_manualInput => 'Ręczne wprowadzanie';

  @override
  String get shape_flow_preparation => 'Przygotowanie';

  @override
  String get shape_flow_database => 'Baza danych';

  @override
  String get shape_flow_storedData => 'Przechowywane dane';

  @override
  String get shape_flow_internalStorage => 'Pamięć wewnętrzna';

  @override
  String get shape_flow_display => 'Wyświetlanie';

  @override
  String get shape_flow_delay => 'Opóźnienie';

  @override
  String get shape_flow_manualOperation => 'Operacja ręczna';

  @override
  String get shape_flow_connector => 'Łącznik';

  @override
  String get shape_flow_offPage => 'Łącznik międzystronicowy';

  @override
  String get shape_flow_merge => 'Scalanie';

  @override
  String get shape_flow_or => 'Lub';

  @override
  String get shape_flow_summing => 'Węzeł sumujący';

  @override
  String get shape_flow_card => 'Karta';

  @override
  String get shape_flow_annotation => 'Adnotacja';

  @override
  String get shape_uml_class => 'Klasa';

  @override
  String get shape_uml_interface => 'Interfejs';

  @override
  String get shape_uml_package => 'Pakiet';

  @override
  String get shape_uml_note => 'Notatka';

  @override
  String get shape_uml_actor => 'Aktor';

  @override
  String get shape_uml_useCase => 'Przypadek użycia';

  @override
  String get shape_uml_component => 'Komponent';

  @override
  String get shape_uml_node => 'Węzeł';

  @override
  String get shape_uml_artifact => 'Artefakt';

  @override
  String get shape_uml_object => 'Obiekt';

  @override
  String get shape_uml_lifeline => 'Linia życia';

  @override
  String get shape_uml_activation => 'Aktywacja';

  @override
  String get shape_uml_state => 'Stan';

  @override
  String get shape_uml_initial => 'Stan początkowy';

  @override
  String get shape_uml_final => 'Stan końcowy';

  @override
  String get shape_uml_choice => 'Wybór';

  @override
  String get shape_uml_fork => 'Rozwidlenie / scalenie';

  @override
  String get shape_uml_frame => 'Ramka';

  @override
  String get shape_uml_boundary => 'Klasa graniczna';

  @override
  String get shape_uml_control => 'Klasa sterująca';

  @override
  String get shape_uml_entity => 'Klasa encji';

  @override
  String get shape_uml_providedInterface => 'Interfejs udostępniany';

  @override
  String get shape_uml_requiredInterface => 'Interfejs wymagany';

  @override
  String get shape_er_entity => 'Encja';

  @override
  String get shape_er_weakEntity => 'Encja słaba';

  @override
  String get shape_er_attribute => 'Atrybut';

  @override
  String get shape_er_keyAttribute => 'Atrybut kluczowy';

  @override
  String get shape_er_relationship => 'Związek';

  @override
  String get shape_er_weakRelationship => 'Związek słaby';

  @override
  String get shape_er_associativeEntity => 'Encja asocjacyjna';

  @override
  String get shape_er_multivaluedAttribute => 'Atrybut wielowartościowy';

  @override
  String get shape_er_derivedAttribute => 'Atrybut pochodny';

  @override
  String get shape_er_specialization => 'Specjalizacja';

  @override
  String get shape_er_constraint => 'Rozłączne lub nakładające się';

  @override
  String get shape_net_server => 'Serwer';

  @override
  String get shape_net_database => 'Baza danych';

  @override
  String get shape_net_client => 'Komputer';

  @override
  String get shape_net_laptop => 'Laptop';

  @override
  String get shape_net_mobile => 'Telefon';

  @override
  String get shape_net_tablet => 'Tablet';

  @override
  String get shape_net_browser => 'Przeglądarka';

  @override
  String get shape_net_user => 'Użytkownik';

  @override
  String get shape_net_users => 'Użytkownicy';

  @override
  String get shape_net_cloud => 'Chmura';

  @override
  String get shape_net_internet => 'Internet';

  @override
  String get shape_net_router => 'Router';

  @override
  String get shape_net_switch => 'Przełącznik';

  @override
  String get shape_net_firewall => 'Zapora';

  @override
  String get shape_net_loadBalancer => 'Load balancer';

  @override
  String get shape_net_gateway => 'Brama API';

  @override
  String get shape_net_queue => 'Kolejka';

  @override
  String get shape_net_storage => 'Zasobnik danych';

  @override
  String get shape_net_cache => 'Cache';

  @override
  String get shape_net_function => 'Funkcja';

  @override
  String get shape_net_container => 'Kontener';

  @override
  String get shape_net_service => 'Usługa';

  @override
  String get shape_net_cdn => 'CDN';

  @override
  String get shape_net_dns => 'DNS';

  @override
  String get shape_net_vm => 'Maszyna wirtualna';

  @override
  String get shape_net_zone => 'Strefa';

  @override
  String get shape_c4_person => 'Osoba';

  @override
  String get shape_c4_system => 'System informatyczny';

  @override
  String get shape_c4_externalSystem => 'System zewnętrzny';

  @override
  String get shape_c4_container => 'Kontener';

  @override
  String get shape_c4_component => 'Komponent';

  @override
  String get shape_c4_database => 'Baza danych';

  @override
  String get shape_c4_boundary => 'Granica';

  @override
  String get sheetHandleLabel =>
      'Przeciągnij, aby zmienić rozmiar, lub w dół, aby zamknąć';

  @override
  String get insertLabel => 'Wstaw';

  @override
  String get insertShapeLabel => 'Kształt…';

  @override
  String get insertPhotosLabel => 'Zdjęcia';

  @override
  String get insertPictureFileLabel => 'Obraz z plików…';

  @override
  String get insertCameraLabel => 'Zrób zdjęcie';

  @override
  String get backLabel => 'Wstecz';

  @override
  String get formatTitle => 'Format';

  @override
  String get styleClipboardLabel => 'Kopiowanie i wklejanie stylu';

  @override
  String get doneLabel => 'Gotowe';

  @override
  String get pagesAndLayersLabel => 'Strony i warstwy';

  @override
  String get drawWithFingerLabel => 'Rysuj palcem';

  @override
  String get restHandLabel => 'Opieranie dłoni';

  @override
  String get restHandDetail =>
      'Aby przesunąć stronę, najpierw wybierz Zaznacz.';

  @override
  String get cmd_edit_pasteHere => 'Wklej tutaj';

  @override
  String get cmd_view_zoomTo50 => 'Powiększenie 50%';

  @override
  String get cmd_view_zoomTo200 => 'Powiększenie 200%';

  @override
  String get cmd_edit_selectSameKind => 'Zaznacz wszystkie tego typu';

  @override
  String get cmd_edit_addLink => 'Dodaj link…';

  @override
  String get cmd_edit_openLink => 'Otwórz link…';

  @override
  String get cmd_tool_lasso => 'Lasso';

  @override
  String get moreShapes => 'Więcej kształtów…';

  @override
  String get moreShapesTooltip =>
      'Dodaj biblioteki ikon i zobacz wszystkie biblioteki';

  @override
  String addIconsOf(String name) {
    return 'Dodaj ikony $name';
  }

  @override
  String get library_custom => 'Moje kształty';

  @override
  String get myShapesEmpty =>
      'Tu pojawią się Twoje kształty: narysowane przez AI lub przesłane.';

  @override
  String get myShapesCreateWithAi => 'Utwórz kształt z AI';

  @override
  String get myShapesUpload => 'Prześlij kształt…';

  @override
  String get myShapesManage => 'Zmień nazwę lub usuń…';

  @override
  String get libraryGroupGeneral => 'Ogólne';

  @override
  String get libraryGroupSoftware => 'Oprogramowanie';

  @override
  String get libraryGroupNetwork => 'Sieć';

  @override
  String get libraryGroupCloud => 'Chmura';

  @override
  String get paper_blank => 'Gładki';

  @override
  String get paper_dots => 'W kropki';

  @override
  String get paper_grid_small => 'Mała kratka';

  @override
  String get paper_grid_large => 'Duża kratka';

  @override
  String get paper_ruled_narrow => 'Wąska linia';

  @override
  String get paper_ruled_wide => 'Szeroka linia';

  @override
  String get paper_cornell => 'Notatki Cornella';

  @override
  String get paper_legal => 'Blok prawniczy';

  @override
  String get paper_column_one => 'Linia z marginesem';

  @override
  String get paper_column_two => 'Dwie kolumny';

  @override
  String get paper_todo => 'Lista zadań';

  @override
  String get paper_day => 'Dzień';

  @override
  String get paper_week => 'Tydzień';

  @override
  String get paper_month => 'Miesiąc';

  @override
  String get paper_engineering => 'Milimetrowy';

  @override
  String get paper_isometric => 'Izometryczny';

  @override
  String get paper_hex => 'Sześciokąty';

  @override
  String get paper_music_staff => 'Pięciolinia';

  @override
  String get paper_music_tab => 'Tabulatura';

  @override
  String get paper_music_staffTab => 'Pięciolinia i tab';

  @override
  String get paperGroup_basic => 'Podstawowe';

  @override
  String get paperGroup_writing => 'Do pisania';

  @override
  String get paperGroup_planner => 'Planery';

  @override
  String get paperGroup_technical => 'Techniczne';

  @override
  String get paperGroup_music => 'Muzyka';

  @override
  String get paperColor_white => 'Biały';

  @override
  String get paperColor_cream => 'Kremowy';

  @override
  String get paperColor_yellow => 'Żółty';

  @override
  String get paperColor_dark => 'Ciemny';

  @override
  String get paperSize_a4 => 'A4';

  @override
  String get paperSize_letter => 'Letter';

  @override
  String get paperSize_a5 => 'A5';

  @override
  String get paperSize_pocket => 'Telefon';

  @override
  String get cover_plain => 'Gładka';

  @override
  String get cover_linen => 'Płótno';

  @override
  String get cover_ribbon => 'Wstążka';

  @override
  String get cover_marble => 'Marmur';

  @override
  String get cover_bands => 'Paski';

  @override
  String get cover_circles => 'Koła';

  @override
  String get cover_sunrise => 'Wschód słońca';

  @override
  String get cover_mountains => 'Góry';

  @override
  String get cover_tiles => 'Kafelki';

  @override
  String get cover_terrazzo => 'Lastryko';

  @override
  String get cover_waves => 'Fale';

  @override
  String get cover_constellation => 'Gwiazdozbiór';

  @override
  String get cover_halftone => 'Kropki';

  @override
  String get cover_chevron => 'Zygzak';

  @override
  String get coverGroup_plain => 'Gładkie';

  @override
  String get coverGroup_geometric => 'Geometryczne';

  @override
  String get coverGroup_pattern => 'Wzory';

  @override
  String get notebookNewTitle => 'Nowy zeszyt';

  @override
  String get notebookNameLabel => 'Nazwa';

  @override
  String get notebookCoverTab => 'Okładka';

  @override
  String get notebookPaperTab => 'Papier';

  @override
  String get notebookCreate => 'Utwórz';

  @override
  String get notebookNoCover => 'Bez okładki';

  @override
  String get notebookColorLabel => 'Kolor';

  @override
  String get notebookSizeLabel => 'Format';

  @override
  String get notebookOrientationLabel => 'Orientacja';

  @override
  String get notebookPortrait => 'Pionowa';

  @override
  String get notebookLandscape => 'Pozioma';

  @override
  String get notebookPaperColorLabel => 'Kolor papieru';

  @override
  String get notebookPreviewLabel => 'Podgląd okładki i pierwszej strony';

  @override
  String get notebookLikeThisPage => 'Jak ta strona';

  @override
  String get addPageFromPdf => 'Z pliku PDF';

  @override
  String get addPageFromPhotos => 'Ze zdjęć';

  @override
  String get notebookPagesTitle => 'Strony';

  @override
  String get notebookContentsTab => 'Spis treści';

  @override
  String notebookPageCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String notebookPageOf(int index, int count) {
    return 'Strona $index z $count';
  }

  @override
  String notebookPageNumber(int number) {
    return 'Strona $number';
  }

  @override
  String get notebookCurrentPage => 'Bieżąca strona';

  @override
  String get notebookPageMenuLabel => 'Opcje strony';

  @override
  String get notebookPageTitleHint =>
      'Widoczny na liście stron i znajdowany przez wyszukiwanie. Zostaw puste, aby go usunąć.';

  @override
  String get notebookMoveEarlier => 'Przenieś wcześniej';

  @override
  String get notebookMoveLater => 'Przenieś dalej';

  @override
  String get notebookReorderHint => 'Przeciągnij, aby zmienić kolejność';

  @override
  String get cancelLabel => 'Anuluj';

  @override
  String get okLabel => 'OK';

  @override
  String get searchHint => 'Szukaj';

  @override
  String get clearTextLabel => 'Wyczyść tekst';

  @override
  String get dismissNoticeLabel => 'Odrzuć';

  @override
  String get libraryFilterAll => 'Wszystkie';

  @override
  String get libraryGroupBusiness => 'Biznes';

  @override
  String get libraryGroupEngineering => 'Inżynieria';

  @override
  String get libraryGroupDesign => 'Projektowanie';

  @override
  String get library_bpmn => 'BPMN';

  @override
  String get library_ui => 'Makiety UI';

  @override
  String get library_elec => 'Elektryczne';

  @override
  String get library_logic => 'Bramki logiczne';

  @override
  String get library_pid => 'Procesowe (P&ID)';

  @override
  String get library_plan => 'Rzut mieszkania';

  @override
  String get shape_bpmn_startEvent => 'Zdarzenie początkowe';

  @override
  String get shape_bpmn_startMessage => 'Początkowe: komunikat';

  @override
  String get shape_bpmn_startTimer => 'Początkowe: czas';

  @override
  String get shape_bpmn_startError => 'Początkowe: błąd';

  @override
  String get shape_bpmn_intermediateEvent => 'Zdarzenie pośrednie';

  @override
  String get shape_bpmn_intermediateMessageCatch => 'Odbiór komunikatu';

  @override
  String get shape_bpmn_intermediateMessageThrow => 'Wysłanie komunikatu';

  @override
  String get shape_bpmn_intermediateTimer => 'Zdarzenie czasowe';

  @override
  String get shape_bpmn_intermediateError => 'Krawędziowe: błąd';

  @override
  String get shape_bpmn_endEvent => 'Zdarzenie końcowe';

  @override
  String get shape_bpmn_endMessage => 'Końcowe: komunikat';

  @override
  String get shape_bpmn_endError => 'Końcowe: błąd';

  @override
  String get shape_bpmn_task => 'Zadanie';

  @override
  String get shape_bpmn_userTask => 'Zadanie użytkownika';

  @override
  String get shape_bpmn_serviceTask => 'Zadanie usługowe';

  @override
  String get shape_bpmn_subProcess => 'Podproces';

  @override
  String get shape_bpmn_exclusiveGateway => 'Bramka wykluczająca';

  @override
  String get shape_bpmn_parallelGateway => 'Bramka równoległa';

  @override
  String get shape_bpmn_inclusiveGateway => 'Bramka niewykluczająca';

  @override
  String get shape_bpmn_eventGateway => 'Bramka oparta na zdarzeniach';

  @override
  String get shape_bpmn_dataObject => 'Obiekt danych';

  @override
  String get shape_bpmn_dataStore => 'Magazyn danych';

  @override
  String get shape_bpmn_pool => 'Basen';

  @override
  String get shape_bpmn_lane => 'Tor';

  @override
  String get shape_bpmn_annotation => 'Adnotacja tekstowa';

  @override
  String get shape_ui_phone => 'Telefon';

  @override
  String get shape_ui_browser => 'Okno przeglądarki';

  @override
  String get shape_ui_card => 'Karta';

  @override
  String get shape_ui_modal => 'Okno modalne';

  @override
  String get shape_ui_button => 'Przycisk';

  @override
  String get shape_ui_textField => 'Pole tekstowe';

  @override
  String get shape_ui_dropdown => 'Lista rozwijana';

  @override
  String get shape_ui_checkbox => 'Pole wyboru';

  @override
  String get shape_ui_radio => 'Przycisk opcji';

  @override
  String get shape_ui_toggle => 'Przełącznik';

  @override
  String get shape_ui_slider => 'Suwak';

  @override
  String get shape_ui_image => 'Obraz';

  @override
  String get shape_ui_icon => 'Ikona';

  @override
  String get shape_ui_navBar => 'Pasek nawigacji';

  @override
  String get shape_ui_tabBar => 'Pasek kart';

  @override
  String get shape_ui_listItem => 'Element listy';

  @override
  String get shape_elec_resistor => 'Rezystor';

  @override
  String get shape_elec_resistorAnsi => 'Rezystor (ANSI)';

  @override
  String get shape_elec_variableResistor => 'Rezystor nastawny';

  @override
  String get shape_elec_capacitor => 'Kondensator';

  @override
  String get shape_elec_capacitorPolarized => 'Kondensator spolaryzowany';

  @override
  String get shape_elec_inductor => 'Cewka';

  @override
  String get shape_elec_diode => 'Dioda';

  @override
  String get shape_elec_led => 'Dioda LED';

  @override
  String get shape_elec_zener => 'Dioda Zenera';

  @override
  String get shape_elec_npn => 'Tranzystor NPN';

  @override
  String get shape_elec_pnp => 'Tranzystor PNP';

  @override
  String get shape_elec_nmos => 'MOSFET z kanałem N';

  @override
  String get shape_elec_pmos => 'MOSFET z kanałem P';

  @override
  String get shape_elec_opAmp => 'Wzmacniacz operacyjny';

  @override
  String get shape_elec_ground => 'Uziemienie';

  @override
  String get shape_elec_chassisGround => 'Masa (obudowa)';

  @override
  String get shape_elec_battery => 'Bateria';

  @override
  String get shape_elec_dcSource => 'Źródło napięcia DC';

  @override
  String get shape_elec_acSource => 'Źródło AC';

  @override
  String get shape_elec_currentSource => 'Źródło prądowe';

  @override
  String get shape_elec_dependentVoltage => 'Sterowane źródło napięcia';

  @override
  String get shape_elec_dependentCurrent => 'Sterowane źródło prądu';

  @override
  String get shape_elec_voltmeter => 'Woltomierz';

  @override
  String get shape_elec_ammeter => 'Amperomierz';

  @override
  String get shape_elec_switch => 'Wyłącznik (SPST)';

  @override
  String get shape_elec_pushButton => 'Przycisk';

  @override
  String get shape_elec_fuse => 'Bezpiecznik';

  @override
  String get shape_elec_lamp => 'Żarówka';

  @override
  String get shape_elec_motor => 'Silnik';

  @override
  String get shape_elec_transformer => 'Transformator';

  @override
  String get shape_elec_speaker => 'Głośnik';

  @override
  String get shape_elec_microphone => 'Mikrofon';

  @override
  String get shape_elec_antenna => 'Antena';

  @override
  String get shape_elec_junction => 'Węzeł';

  @override
  String get shape_elec_terminal => 'Zacisk';

  @override
  String get shape_logic_and => 'Bramka AND';

  @override
  String get shape_logic_or => 'Bramka OR';

  @override
  String get shape_logic_not => 'Bramka NOT';

  @override
  String get shape_logic_nand => 'Bramka NAND';

  @override
  String get shape_logic_nor => 'Bramka NOR';

  @override
  String get shape_logic_xor => 'Bramka XOR';

  @override
  String get shape_logic_xnor => 'Bramka XNOR';

  @override
  String get shape_logic_buffer => 'Bufor';

  @override
  String get shape_logic_dFlipFlop => 'Przerzutnik D';

  @override
  String get shape_logic_jkFlipFlop => 'Przerzutnik JK';

  @override
  String get shape_logic_mux2 => 'Multiplekser 2:1';

  @override
  String get shape_logic_decoder => 'Dekoder';

  @override
  String get shape_logic_clock => 'Źródło zegara';

  @override
  String get shape_logic_inputPin => 'Pin wejściowy';

  @override
  String get shape_logic_outputPin => 'Pin wyjściowy';

  @override
  String get shape_pid_tank => 'Zbiornik';

  @override
  String get shape_pid_verticalDrum => 'Zbiornik pionowy';

  @override
  String get shape_pid_horizontalDrum => 'Zbiornik poziomy';

  @override
  String get shape_pid_column => 'Kolumna';

  @override
  String get shape_pid_centrifugalPump => 'Pompa odśrodkowa';

  @override
  String get shape_pid_compressor => 'Sprężarka';

  @override
  String get shape_pid_heatExchanger => 'Wymiennik płaszczowo-rurowy';

  @override
  String get shape_pid_filter => 'Filtr';

  @override
  String get shape_pid_agitator => 'Mieszalnik / mieszadło';

  @override
  String get shape_pid_gateValve => 'Zasuwa';

  @override
  String get shape_pid_globeValve => 'Zawór grzybkowy';

  @override
  String get shape_pid_checkValve => 'Zawór zwrotny';

  @override
  String get shape_pid_ballValve => 'Zawór kulowy';

  @override
  String get shape_pid_controlValve => 'Zawór regulacyjny';

  @override
  String get shape_pid_reliefValve => 'Zawór bezpieczeństwa';

  @override
  String get shape_pid_instrumentField => 'Przyrząd miejscowy';

  @override
  String get shape_pid_instrumentPanel => 'Przyrząd tablicowy';

  @override
  String get shape_pid_instrumentDcs => 'Funkcja DCS';

  @override
  String get shape_plan_wall => 'Ściana';

  @override
  String get shape_plan_column => 'Słup';

  @override
  String get shape_plan_door => 'Drzwi';

  @override
  String get shape_plan_doubleDoor => 'Drzwi dwuskrzydłowe';

  @override
  String get shape_plan_slidingDoor => 'Drzwi przesuwne';

  @override
  String get shape_plan_window => 'Okno';

  @override
  String get shape_plan_stairs => 'Schody';

  @override
  String get shape_plan_table => 'Stół';

  @override
  String get shape_plan_chair => 'Krzesło';

  @override
  String get shape_plan_bed => 'Łóżko';

  @override
  String get shape_plan_sofa => 'Sofa';

  @override
  String get shape_plan_toilet => 'Toaleta';

  @override
  String get shape_plan_sink => 'Umywalka';

  @override
  String get shape_plan_bathtub => 'Wanna';

  @override
  String get shape_plan_counter => 'Blat kuchenny';

  @override
  String get shape_plan_dimension => 'Linia wymiarowa';

  @override
  String notebookPageAdded(int number) {
    return 'Dodano stronę $number';
  }

  @override
  String get allInkColorsLabel => 'Wszystkie kolory';

  @override
  String get presentLeaveLabel => 'Zakończ';

  @override
  String get presentLeaveTooltip => 'Zakończ prezentację';

  @override
  String get presentShowAll => 'Pokaż wszystko';

  @override
  String get presentPointerLabel => 'Wskaźnik';

  @override
  String get savedPensLabel => 'Zapisane pióra';

  @override
  String get savePenLabel => 'Zapisz to pióro';

  @override
  String get savedPensFullLabel => 'Usuń jedno, aby zapisać inne.';

  @override
  String savedPenName(String brush, String size) {
    return '$brush $size';
  }

  @override
  String removeSavedPenLabel(String pen) {
    return 'Usuń $pen';
  }

  @override
  String get customColorLabel => 'Własny kolor';

  @override
  String get colorHueLabel => 'Odcień';

  @override
  String get colorShadeLabel => 'Nasycenie i jasność';

  @override
  String get colorCodeLabel => 'Kod koloru';

  @override
  String get useColorLabel => 'Użyj';

  @override
  String get eraserSmallLabel => 'Mała gumka';

  @override
  String get eraserMediumLabel => 'Średnia gumka';

  @override
  String get eraserLargeLabel => 'Duża gumka';

  @override
  String get eraserModeLabel => 'Co wymazuje';

  @override
  String get eraserPartLabel => 'Tylko to, czego dotknie';

  @override
  String get eraserWholeLabel => 'Całe kreski';

  @override
  String get eraserHighlighterLabel => 'Tylko zakreślacz';

  @override
  String get cmd_tool_wire => 'Przewód';

  @override
  String get writingBoxLabel => 'Pole pisania';

  @override
  String get writingBoxDetail => 'Piszesz duże, na stronie jest małe';

  @override
  String get writingBoxCloseLabel => 'Zamknij pole pisania';

  @override
  String get writingBackLabel => 'Przesuń w lewo';

  @override
  String get writingForwardLabel => 'Przesuń w prawo';

  @override
  String get writingPreviousLineLabel => 'Poprzedni wiersz';

  @override
  String get writingNextLineLabel => 'Następny wiersz';

  @override
  String get writingMoveLabel => 'Przesuń pole pisania';
}
