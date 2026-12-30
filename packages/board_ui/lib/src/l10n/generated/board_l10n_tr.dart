// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'board_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class BoardL10nTr extends BoardL10n {
  BoardL10nTr([String locale = 'tr']) : super(locale);

  @override
  String get toolsLabel => 'Araçlar';

  @override
  String get allShapes => 'Tüm şekiller…';

  @override
  String get searchShapesHint => 'Şekil ara';

  @override
  String get clearSearch => 'Aramayı temizle';

  @override
  String noShapesFound(String query) {
    return '“$query” ile eşleşen şekil yok';
  }

  @override
  String librarySectionShow(String library) {
    return 'Göster: $library';
  }

  @override
  String librarySectionHide(String library) {
    return 'Gizle: $library';
  }

  @override
  String get brushPen => 'Kalem';

  @override
  String get brushMarker => 'Keçeli kalem';

  @override
  String get brushHighlighter => 'Fosforlu kalem';

  @override
  String get brushPencil => 'Kurşun kalem';

  @override
  String penSizeLabel(String size) {
    return 'Kalınlık $size';
  }

  @override
  String colorLabel(String hex) {
    return 'Renk $hex';
  }

  @override
  String get noColorLabel => 'Yok';

  @override
  String get mixedValue => 'Karışık';

  @override
  String get fillLabel => 'Dolgu';

  @override
  String get fillTintsLabel => 'Açık tonlar';

  @override
  String get strokeLabel => 'Çizgi';

  @override
  String get strokeStyleLabel => 'Çizgi stili';

  @override
  String get strokeNoneLabel => 'Çizgi yok';

  @override
  String get dashSolid => 'Düz';

  @override
  String get dashDashed => 'Kesikli';

  @override
  String get dashDotted => 'Noktalı';

  @override
  String get dashDashDot => 'Kesik noktalı';

  @override
  String get strokeWidthLabel => 'Kalınlık';

  @override
  String get strokeColorLabel => 'Çizgi rengi';

  @override
  String get textLabel => 'Metin';

  @override
  String get textColorLabel => 'Metin rengi';

  @override
  String get fontSizeLabel => 'Yazı boyutu';

  @override
  String get textAlignLabel => 'Hizalama';

  @override
  String get moreLabel => 'Diğer';

  @override
  String get routeLabel => 'Yol';

  @override
  String get startMarkerLabel => 'Başlangıç';

  @override
  String get endMarkerLabel => 'Bitiş';

  @override
  String get inkColorLabel => 'Mürekkep rengi';

  @override
  String get inkSizeLabel => 'Kalınlık';

  @override
  String get opacityLabel => 'Opaklık';

  @override
  String get shadowLabel => 'Gölge';

  @override
  String get markerNone => 'Yok';

  @override
  String get markerArrow => 'Ok';

  @override
  String get markerArrowOpen => 'Açık ok';

  @override
  String get markerTriangle => 'Üçgen';

  @override
  String get markerTriangleOpen => 'İçi boş üçgen';

  @override
  String get markerDiamond => 'Elmas';

  @override
  String get markerDiamondOpen => 'İçi boş elmas';

  @override
  String get markerCircle => 'Daire';

  @override
  String get markerCircleOpen => 'İçi boş daire';

  @override
  String get markerBar => 'Çubuk';

  @override
  String get markerCrowOne => 'Yalnızca bir';

  @override
  String get markerCrowMany => 'Çok';

  @override
  String get markerCrowOneOrMany => 'Bir veya çok';

  @override
  String get markerCrowZeroOrOne => 'Sıfır veya bir';

  @override
  String get markerCrowZeroOrMany => 'Sıfır veya çok';

  @override
  String get markerSlash => 'Varsayılan akış';

  @override
  String get inspectorTitle => 'Denetçi';

  @override
  String get tabStyle => 'Stil';

  @override
  String get tabText => 'Metin';

  @override
  String get tabArrange => 'Yerleştir';

  @override
  String get pageSettingsTitle => 'Sayfa';

  @override
  String get pageBackgroundLabel => 'Arka plan';

  @override
  String get pageBackgroundPaper => 'Kağıt';

  @override
  String get gridStyleLabel => 'Izgara';

  @override
  String get gridDots => 'Noktalar';

  @override
  String get gridLines => 'Çizgiler';

  @override
  String get gridNone => 'Yok';

  @override
  String get gridSizeLabel => 'Izgara boyutu';

  @override
  String get showGridLabel => 'Izgarayı göster';

  @override
  String get snapLabel => 'Izgaraya yapıştır';

  @override
  String get fontLabel => 'Yazı tipi';

  @override
  String get textStyleLabel => 'Stil';

  @override
  String get vAlignLabel => 'Dikey konum';

  @override
  String get vAlignTop => 'Üst';

  @override
  String get vAlignMiddle => 'Orta';

  @override
  String get vAlignBottom => 'Alt';

  @override
  String get paddingLabel => 'İç boşluk';

  @override
  String get textFitLabel => 'Sığdırma';

  @override
  String get fitNone => 'Sabit';

  @override
  String get fitGrow => 'Büyüt';

  @override
  String get fitShrink => 'Metni küçült';

  @override
  String get fitFill => 'Kısa metin notu doldurur';

  @override
  String get positionLabel => 'Konum';

  @override
  String get sizeLabel => 'Boyut';

  @override
  String get fieldX => 'X';

  @override
  String get fieldY => 'Y';

  @override
  String get fieldWidth => 'W';

  @override
  String get fieldHeight => 'H';

  @override
  String get rotationLabel => 'Döndürme';

  @override
  String get alignLabel => 'Hizala';

  @override
  String get distributeLabel => 'Dağıt';

  @override
  String get orderLabel => 'Sıra';

  @override
  String get transformLabel => 'Çevir ve döndür';

  @override
  String get groupingLabel => 'Grupla ve kilitle';

  @override
  String get editSectionLabel => 'Düzenle';

  @override
  String get lockedSelectionHint =>
      'Seçim kilitli. Stilini değiştirmek için kilidini açın.';

  @override
  String get zoomMenuLabel => 'Yakınlaştırma';

  @override
  String get backToContent => 'İçeriğe dön';

  @override
  String get profileLabel => 'Çalışma profili';

  @override
  String get profileBoard => 'Pano';

  @override
  String get profileDiagram => 'Diyagram';

  @override
  String get profileSketch => 'Eskiz';

  @override
  String get profileNotebook => 'Defter';

  @override
  String get librariesToggle => 'Şekil kitaplıkları';

  @override
  String get inspectorToggle => 'Denetçi';

  @override
  String get menuLabel => 'Menü';

  @override
  String get closeLabel => 'Kapat';

  @override
  String get keyDelete => 'Delete';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keySpace => 'Boşluk';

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
  String get cmd_edit_undo => 'Geri al';

  @override
  String get cmd_edit_redo => 'Yinele';

  @override
  String get cmd_edit_cut => 'Kes';

  @override
  String get cmd_edit_copy => 'Kopyala';

  @override
  String get cmd_edit_paste => 'Yapıştır';

  @override
  String get cmd_edit_duplicate => 'Çoğalt';

  @override
  String get cmd_edit_delete => 'Sil';

  @override
  String get cmd_edit_selectAll => 'Tümünü seç';

  @override
  String get cmd_edit_deselect => 'Seçimi kaldır';

  @override
  String get cmd_edit_selectParent => 'Grubu seç';

  @override
  String get cmd_edit_editText => 'Metni düzenle';

  @override
  String get cmd_insert_shape => 'Şekiller';

  @override
  String get cmd_insert_sticky => 'Yapışkan not';

  @override
  String get cmd_insert_text => 'Metin kutusu';

  @override
  String get cmd_insert_line => 'Çizgi';

  @override
  String get cmd_insert_arrow => 'Ok';

  @override
  String get cmd_insert_connector => 'Bağlayıcı';

  @override
  String get cmd_insert_image => 'Görsel';

  @override
  String get cmd_arrange_bringForward => 'Öne getir';

  @override
  String get cmd_arrange_bringToFront => 'En öne getir';

  @override
  String get cmd_arrange_sendBackward => 'Arkaya gönder';

  @override
  String get cmd_arrange_sendToBack => 'En arkaya gönder';

  @override
  String get cmd_arrange_group => 'Grupla';

  @override
  String get cmd_arrange_ungroup => 'Grubu çöz';

  @override
  String get cmd_arrange_lock => 'Kilitle';

  @override
  String get cmd_arrange_unlockAll => 'Tüm kilitleri aç';

  @override
  String get cmd_arrange_alignLeft => 'Sol kenarları hizala';

  @override
  String get cmd_arrange_alignCenter => 'Merkezleri yatay hizala';

  @override
  String get cmd_arrange_alignRight => 'Sağ kenarları hizala';

  @override
  String get cmd_arrange_alignTop => 'Üst kenarları hizala';

  @override
  String get cmd_arrange_alignMiddle => 'Merkezleri dikey hizala';

  @override
  String get cmd_arrange_alignBottom => 'Alt kenarları hizala';

  @override
  String get cmd_arrange_distributeH => 'Yatay dağıt';

  @override
  String get cmd_arrange_distributeV => 'Dikey dağıt';

  @override
  String get cmd_arrange_flipH => 'Yatay çevir';

  @override
  String get cmd_arrange_flipV => 'Dikey çevir';

  @override
  String get cmd_arrange_rotateCW => 'Sağa döndür';

  @override
  String get cmd_arrange_rotateCCW => 'Sola döndür';

  @override
  String get cmd_format_bold => 'Kalın';

  @override
  String get cmd_format_italic => 'İtalik';

  @override
  String get cmd_format_underline => 'Altı çizili';

  @override
  String get cmd_format_strike => 'Üstü çizili';

  @override
  String get cmd_format_bigger => 'Metni büyüt';

  @override
  String get cmd_format_smaller => 'Metni küçült';

  @override
  String get cmd_format_alignLeft => 'Metni sola hizala';

  @override
  String get cmd_format_alignCenter => 'Metni ortala';

  @override
  String get cmd_format_alignRight => 'Metni sağa hizala';

  @override
  String get cmd_format_copyStyle => 'Stili kopyala';

  @override
  String get cmd_format_pasteStyle => 'Stili yapıştır';

  @override
  String get cmd_connector_straight => 'Düz';

  @override
  String get cmd_connector_elbow => 'Köşeli';

  @override
  String get cmd_connector_curve => 'Eğri';

  @override
  String get cmd_connector_cycleRoute => 'Yolu değiştir';

  @override
  String get cmd_connector_reverse => 'Yönü ters çevir';

  @override
  String get cmd_connector_clearWaypoints => 'Ara noktaları kaldır';

  @override
  String get cmd_view_zoomIn => 'Yakınlaştır';

  @override
  String get cmd_view_zoomOut => 'Uzaklaştır';

  @override
  String get cmd_view_actualSize => 'Gerçek boyut';

  @override
  String get cmd_view_zoomToFit => 'Ekrana sığdır';

  @override
  String get cmd_view_zoomToSelection => 'Seçime yakınlaştır';

  @override
  String get cmd_view_lockZoom => 'Yakınlaştırmayı kilitle';

  @override
  String get cmd_view_toggleGrid => 'Izgarayı göster';

  @override
  String get cmd_view_toggleSnap => 'Izgaraya yapıştır';

  @override
  String get cmd_view_toggleGuides => 'Hizalama kılavuzları';

  @override
  String get cmd_view_toggleConnectorMode => 'Hızlı bağla';

  @override
  String get cmd_tool_select => 'Seç';

  @override
  String get cmd_tool_hand => 'El';

  @override
  String get cmd_tool_connector => 'Bağlayıcı';

  @override
  String get cmd_tool_text => 'Metin';

  @override
  String get cmd_tool_pen => 'Kalem';

  @override
  String get cmd_tool_eraser => 'Silgi';

  @override
  String get cmd_tool_shape => 'Şekil';

  @override
  String get cmd_page_add => 'Sayfa ekle';

  @override
  String get cmd_page_addFromPdf => 'Bir PDF’den sayfalar…';

  @override
  String get cmd_page_addFromPictures => 'Resimlerden sayfalar…';

  @override
  String get cmd_page_delete => 'Sayfayı sil';

  @override
  String get cmd_page_clear => 'Sayfayı temizle';

  @override
  String get clearPageConfirmTitle => 'Bu sayfadaki her şey silinsin mi?';

  @override
  String get clearPageConfirmMessage =>
      'Geri al ile hepsini geri getirebilirsiniz.';

  @override
  String get pageClearedNotice => 'Sayfa temizlendi';

  @override
  String elementsDeletedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe silindi',
    );
    return '$_temp0';
  }

  @override
  String get cmd_page_goToLinked => 'Bağlı sayfaya git';

  @override
  String get cmd_page_next => 'Sonraki sayfa';

  @override
  String get cmd_page_previous => 'Önceki sayfa';

  @override
  String get cmd_layer_add => 'Katman ekle';

  @override
  String get cmd_page_setBackground => 'Sayfa arka planı';

  @override
  String get cmd_page_setGrid => 'Izgara stili';

  @override
  String get cmd_page_setGridSize => 'Izgara boyutu';

  @override
  String get cmd_page_duplicate => 'Sayfayı çoğalt';

  @override
  String get cmd_page_move => 'Sayfayı taşı';

  @override
  String get cmd_page_rename => 'Sayfayı yeniden adlandır';

  @override
  String get cmd_page_setTitle => 'Sayfa başlığı';

  @override
  String get pageDeletedNotice => 'Sayfa silindi';

  @override
  String get findHint => 'Bu belgede bul';

  @override
  String get findPrevious => 'Önceki sonuç';

  @override
  String get findNext => 'Sonraki sonuç';

  @override
  String get findClose => 'Aramayı kapat';

  @override
  String get findNone => 'Sonuç yok';

  @override
  String get findSkipsHandwriting => 'El yazısı aranmaz.';

  @override
  String get findMayMissHandwriting =>
      'El yazısının bir kısmı tanınmamış olabilir.';

  @override
  String findInPageTitle(int number) {
    return '$number. sayfanın başlığında';
  }

  @override
  String get findReading => 'Sayfalarda aranıyor…';

  @override
  String findMatchOf(int current, int count) {
    return '$count sonuçtan $current.';
  }

  @override
  String get cmd_page_setPaper => 'Kağıdı değiştir';

  @override
  String get cmd_page_goTo => 'Sayfaya git';

  @override
  String get cmd_view_fitWidth => 'Genişliğe sığdır';

  @override
  String get cmd_view_fitPage => 'Tüm sayfayı göster';

  @override
  String get library_basic => 'Temel şekiller';

  @override
  String get library_note => 'Yapışkan notlar';

  @override
  String get library_flow => 'Akış şeması';

  @override
  String get library_uml => 'UML';

  @override
  String get library_er => 'Varlık ilişki';

  @override
  String get library_net => 'Ağ ve altyapı';

  @override
  String get library_c4 => 'C4 modeli';

  @override
  String get shape_basic_rect => 'Dikdörtgen';

  @override
  String get shape_basic_roundRect => 'Yuvarlatılmış dikdörtgen';

  @override
  String get shape_basic_ellipse => 'Elips';

  @override
  String get shape_basic_triangle => 'Üçgen';

  @override
  String get shape_basic_rightTriangle => 'Dik üçgen';

  @override
  String get shape_basic_diamond => 'Eşkenar dörtgen';

  @override
  String get shape_basic_parallelogram => 'Paralelkenar';

  @override
  String get shape_basic_trapezoid => 'Yamuk';

  @override
  String get shape_basic_pentagon => 'Beşgen';

  @override
  String get shape_basic_hexagon => 'Altıgen';

  @override
  String get shape_basic_octagon => 'Sekizgen';

  @override
  String get shape_basic_star => 'Yıldız';

  @override
  String get shape_basic_arrow => 'Blok ok';

  @override
  String get shape_basic_doubleArrow => 'Çift yönlü ok';

  @override
  String get shape_basic_chevron => 'Köşeli ok';

  @override
  String get shape_basic_cross => 'Artı';

  @override
  String get shape_basic_callout => 'Konuşma balonu';

  @override
  String get shape_basic_cloud => 'Bulut';

  @override
  String get shape_basic_cylinder => 'Silindir';

  @override
  String get shape_basic_cube => 'Küp';

  @override
  String get shape_basic_bracketLeft => 'Sol köşeli parantez';

  @override
  String get shape_basic_bracketRight => 'Sağ köşeli parantez';

  @override
  String get shape_basic_braceLeft => 'Sol süslü parantez';

  @override
  String get shape_basic_braceRight => 'Sağ süslü parantez';

  @override
  String get shape_basic_text => 'Metin';

  @override
  String get shape_note_sticky => 'Yapışkan not';

  @override
  String get shape_flow_process => 'İşlem';

  @override
  String get shape_flow_decision => 'Karar';

  @override
  String get shape_flow_terminator => 'Başlangıç / bitiş';

  @override
  String get shape_flow_data => 'Veri';

  @override
  String get shape_flow_document => 'Belge';

  @override
  String get shape_flow_multiDocument => 'Çoklu belge';

  @override
  String get shape_flow_predefinedProcess => 'Önceden tanımlı işlem';

  @override
  String get shape_flow_manualInput => 'Elle giriş';

  @override
  String get shape_flow_preparation => 'Hazırlık';

  @override
  String get shape_flow_database => 'Veritabanı';

  @override
  String get shape_flow_storedData => 'Saklanan veri';

  @override
  String get shape_flow_internalStorage => 'Dahili depolama';

  @override
  String get shape_flow_display => 'Ekran';

  @override
  String get shape_flow_delay => 'Gecikme';

  @override
  String get shape_flow_manualOperation => 'Elle işlem';

  @override
  String get shape_flow_connector => 'Bağlayıcı';

  @override
  String get shape_flow_offPage => 'Sayfa dışı bağlantı';

  @override
  String get shape_flow_merge => 'Birleştirme';

  @override
  String get shape_flow_or => 'Veya';

  @override
  String get shape_flow_summing => 'Toplama noktası';

  @override
  String get shape_flow_card => 'Kart';

  @override
  String get shape_flow_annotation => 'Açıklama';

  @override
  String get shape_uml_class => 'Sınıf';

  @override
  String get shape_uml_interface => 'Arayüz';

  @override
  String get shape_uml_package => 'Paket';

  @override
  String get shape_uml_note => 'Not';

  @override
  String get shape_uml_actor => 'Aktör';

  @override
  String get shape_uml_useCase => 'Kullanım durumu';

  @override
  String get shape_uml_component => 'Bileşen';

  @override
  String get shape_uml_node => 'Düğüm';

  @override
  String get shape_uml_artifact => 'Yapıt';

  @override
  String get shape_uml_object => 'Nesne';

  @override
  String get shape_uml_lifeline => 'Yaşam çizgisi';

  @override
  String get shape_uml_activation => 'Aktivasyon';

  @override
  String get shape_uml_state => 'Durum';

  @override
  String get shape_uml_initial => 'Başlangıç durumu';

  @override
  String get shape_uml_final => 'Bitiş durumu';

  @override
  String get shape_uml_choice => 'Seçim';

  @override
  String get shape_uml_fork => 'Çatallanma / birleşme';

  @override
  String get shape_uml_frame => 'Çerçeve';

  @override
  String get shape_uml_boundary => 'Sınır';

  @override
  String get shape_uml_control => 'Kontrol';

  @override
  String get shape_uml_entity => 'Varlık';

  @override
  String get shape_uml_providedInterface => 'Sağlanan arayüz';

  @override
  String get shape_uml_requiredInterface => 'Gerekli arayüz';

  @override
  String get shape_er_entity => 'Varlık';

  @override
  String get shape_er_weakEntity => 'Zayıf varlık';

  @override
  String get shape_er_attribute => 'Nitelik';

  @override
  String get shape_er_keyAttribute => 'Anahtar nitelik';

  @override
  String get shape_er_relationship => 'İlişki';

  @override
  String get shape_er_weakRelationship => 'Zayıf ilişki';

  @override
  String get shape_er_associativeEntity => 'İlişkisel varlık';

  @override
  String get shape_er_multivaluedAttribute => 'Çok değerli nitelik';

  @override
  String get shape_er_derivedAttribute => 'Türetilmiş nitelik';

  @override
  String get shape_er_specialization => 'Özelleşme';

  @override
  String get shape_er_constraint => 'Ayrık veya örtüşen';

  @override
  String get shape_net_server => 'Sunucu';

  @override
  String get shape_net_database => 'Veritabanı';

  @override
  String get shape_net_client => 'Masaüstü';

  @override
  String get shape_net_laptop => 'Dizüstü';

  @override
  String get shape_net_mobile => 'Cep telefonu';

  @override
  String get shape_net_tablet => 'Tablet';

  @override
  String get shape_net_browser => 'Tarayıcı';

  @override
  String get shape_net_user => 'Kullanıcı';

  @override
  String get shape_net_users => 'Kullanıcılar';

  @override
  String get shape_net_cloud => 'Bulut';

  @override
  String get shape_net_internet => 'İnternet';

  @override
  String get shape_net_router => 'Yönlendirici';

  @override
  String get shape_net_switch => 'Ağ anahtarı';

  @override
  String get shape_net_firewall => 'Güvenlik duvarı';

  @override
  String get shape_net_loadBalancer => 'Yük dengeleyici';

  @override
  String get shape_net_gateway => 'API ağ geçidi';

  @override
  String get shape_net_queue => 'Kuyruk';

  @override
  String get shape_net_storage => 'Depolama alanı';

  @override
  String get shape_net_cache => 'Önbellek';

  @override
  String get shape_net_function => 'Fonksiyon';

  @override
  String get shape_net_container => 'Konteyner';

  @override
  String get shape_net_service => 'Servis';

  @override
  String get shape_net_cdn => 'CDN';

  @override
  String get shape_net_dns => 'DNS';

  @override
  String get shape_net_vm => 'Sanal makine';

  @override
  String get shape_net_zone => 'Bölge';

  @override
  String get shape_c4_person => 'Kişi';

  @override
  String get shape_c4_system => 'Yazılım sistemi';

  @override
  String get shape_c4_externalSystem => 'Harici sistem';

  @override
  String get shape_c4_container => 'Konteyner';

  @override
  String get shape_c4_component => 'Bileşen';

  @override
  String get shape_c4_database => 'Veritabanı';

  @override
  String get shape_c4_boundary => 'Sınır';

  @override
  String get sheetHandleLabel =>
      'Boyutlandırmak için sürükleyin, kapatmak için aşağı çekin';

  @override
  String get insertLabel => 'Ekle';

  @override
  String get insertShapeLabel => 'Şekil…';

  @override
  String get insertPhotosLabel => 'Fotoğraflar';

  @override
  String get insertPictureFileLabel => 'Dosyalardan resim…';

  @override
  String get insertCameraLabel => 'Fotoğraf çek';

  @override
  String get backLabel => 'Geri';

  @override
  String get formatTitle => 'Biçim';

  @override
  String get styleClipboardLabel => 'Stili kopyala ve yapıştır';

  @override
  String get doneLabel => 'Bitti';

  @override
  String get pagesAndLayersLabel => 'Sayfalar ve katmanlar';

  @override
  String get drawWithFingerLabel => 'Parmakla çiz';

  @override
  String get restHandLabel => 'Elini dayama';

  @override
  String get restHandDetail => 'Sayfayı kaydırmak için önce Seç aracını seçin.';

  @override
  String get cmd_edit_pasteHere => 'Buraya yapıştır';

  @override
  String get cmd_view_zoomTo50 => '%50 yakınlaştır';

  @override
  String get cmd_view_zoomTo200 => '%200 yakınlaştır';

  @override
  String get cmd_edit_selectSameKind => 'Bu türün tümünü seç';

  @override
  String get cmd_edit_addLink => 'Bağlantı ekle…';

  @override
  String get cmd_edit_openLink => 'Bağlantıyı aç…';

  @override
  String get cmd_tool_lasso => 'Kement';

  @override
  String get moreShapes => 'Daha fazla şekil…';

  @override
  String get moreShapesTooltip =>
      'Simge kitaplıkları ekle ve tüm kitaplıkları gör';

  @override
  String addIconsOf(String name) {
    return '$name simgelerini ekle';
  }

  @override
  String get library_custom => 'Şekillerim';

  @override
  String get myShapesEmpty =>
      'Yapay zekânın çizdiği veya yüklediğiniz kendi şekilleriniz burada görünür.';

  @override
  String get myShapesCreateWithAi => 'Yapay zekâ ile şekil oluştur';

  @override
  String get myShapesUpload => 'Şekil yükle…';

  @override
  String get myShapesManage => 'Adını değiştir veya kaldır…';

  @override
  String get libraryGroupGeneral => 'Genel';

  @override
  String get libraryGroupSoftware => 'Yazılım';

  @override
  String get libraryGroupNetwork => 'Ağ';

  @override
  String get libraryGroupCloud => 'Bulut';

  @override
  String get paper_blank => 'Boş';

  @override
  String get paper_dots => 'Noktalı';

  @override
  String get paper_grid_small => 'Küçük kareli';

  @override
  String get paper_grid_large => 'Büyük kareli';

  @override
  String get paper_ruled_narrow => 'Dar çizgili';

  @override
  String get paper_ruled_wide => 'Geniş çizgili';

  @override
  String get paper_cornell => 'Cornell notları';

  @override
  String get paper_legal => 'Bloknot';

  @override
  String get paper_column_one => 'Kenar boşluklu çizgili';

  @override
  String get paper_column_two => 'İki sütun';

  @override
  String get paper_todo => 'Yapılacaklar';

  @override
  String get paper_day => 'Gün';

  @override
  String get paper_week => 'Hafta';

  @override
  String get paper_month => 'Ay';

  @override
  String get paper_engineering => 'Milimetrik';

  @override
  String get paper_isometric => 'İzometrik';

  @override
  String get paper_hex => 'Altıgenler';

  @override
  String get paper_music_staff => 'Porte';

  @override
  String get paper_music_tab => 'Tablatür';

  @override
  String get paper_music_staffTab => 'Porte ve tablatür';

  @override
  String get paperGroup_basic => 'Temel';

  @override
  String get paperGroup_writing => 'Yazı';

  @override
  String get paperGroup_planner => 'Ajandalar';

  @override
  String get paperGroup_technical => 'Teknik';

  @override
  String get paperGroup_music => 'Müzik';

  @override
  String get paperColor_white => 'Beyaz';

  @override
  String get paperColor_cream => 'Krem';

  @override
  String get paperColor_yellow => 'Sarı';

  @override
  String get paperColor_dark => 'Koyu';

  @override
  String get paperSize_a4 => 'A4';

  @override
  String get paperSize_letter => 'Letter';

  @override
  String get paperSize_a5 => 'A5';

  @override
  String get paperSize_pocket => 'Telefon';

  @override
  String get cover_plain => 'Düz';

  @override
  String get cover_linen => 'Keten';

  @override
  String get cover_ribbon => 'Kurdele';

  @override
  String get cover_marble => 'Ebru';

  @override
  String get cover_bands => 'Şeritler';

  @override
  String get cover_circles => 'Daireler';

  @override
  String get cover_sunrise => 'Gün doğumu';

  @override
  String get cover_mountains => 'Dağlar';

  @override
  String get cover_tiles => 'Karolar';

  @override
  String get cover_terrazzo => 'Terrazzo';

  @override
  String get cover_waves => 'Dalgalar';

  @override
  String get cover_constellation => 'Takımyıldız';

  @override
  String get cover_halftone => 'Noktalar';

  @override
  String get cover_chevron => 'Zikzak';

  @override
  String get coverGroup_plain => 'Düz';

  @override
  String get coverGroup_geometric => 'Geometrik';

  @override
  String get coverGroup_pattern => 'Desenler';

  @override
  String get notebookNewTitle => 'Yeni defter';

  @override
  String get notebookNameLabel => 'Ad';

  @override
  String get notebookCoverTab => 'Kapak';

  @override
  String get notebookPaperTab => 'Kağıt';

  @override
  String get notebookCreate => 'Oluştur';

  @override
  String get notebookNoCover => 'Kapaksız';

  @override
  String get notebookColorLabel => 'Renk';

  @override
  String get notebookSizeLabel => 'Boyut';

  @override
  String get notebookOrientationLabel => 'Yön';

  @override
  String get notebookPortrait => 'Dikey';

  @override
  String get notebookLandscape => 'Yatay';

  @override
  String get notebookPaperColorLabel => 'Kağıt rengi';

  @override
  String get notebookPreviewLabel => 'Kapağın ve ilk sayfanın önizlemesi';

  @override
  String get notebookLikeThisPage => 'Bu sayfa gibi';

  @override
  String get addPageFromPdf => 'PDF’den';

  @override
  String get addPageFromPhotos => 'Fotoğraflardan';

  @override
  String get notebookPagesTitle => 'Sayfalar';

  @override
  String get notebookContentsTab => 'İçindekiler';

  @override
  String notebookPageCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String notebookPageOf(int index, int count) {
    return 'Sayfa $index / $count';
  }

  @override
  String notebookPageNumber(int number) {
    return 'Sayfa $number';
  }

  @override
  String get notebookCurrentPage => 'Geçerli sayfa';

  @override
  String get notebookPageMenuLabel => 'Sayfa seçenekleri';

  @override
  String get notebookPageTitleHint =>
      'Sayfa listesinde görünür ve aramada bulunur. Kaldırmak için boş bırakın.';

  @override
  String get notebookMoveEarlier => 'Öne taşı';

  @override
  String get notebookMoveLater => 'Sonraya taşı';

  @override
  String get notebookReorderHint => 'Sıralamak için sürükleyin';

  @override
  String get cancelLabel => 'Vazgeç';

  @override
  String get okLabel => 'Tamam';

  @override
  String get searchHint => 'Ara';

  @override
  String get clearTextLabel => 'Metni temizle';

  @override
  String get dismissNoticeLabel => 'Kapat';

  @override
  String get libraryFilterAll => 'Tümü';

  @override
  String get libraryGroupBusiness => 'İş';

  @override
  String get libraryGroupEngineering => 'Mühendislik';

  @override
  String get libraryGroupDesign => 'Tasarım';

  @override
  String get library_bpmn => 'BPMN';

  @override
  String get library_ui => 'Wireframe';

  @override
  String get library_elec => 'Elektrik';

  @override
  String get library_logic => 'Mantık kapıları';

  @override
  String get library_pid => 'Proses (P&ID)';

  @override
  String get library_plan => 'Kat planı';

  @override
  String get shape_bpmn_startEvent => 'Başlangıç olayı';

  @override
  String get shape_bpmn_startMessage => 'Mesajla başlangıç olayı';

  @override
  String get shape_bpmn_startTimer => 'Zamanlı başlangıç olayı';

  @override
  String get shape_bpmn_startError => 'Hatayla başlangıç olayı';

  @override
  String get shape_bpmn_intermediateEvent => 'Ara olay';

  @override
  String get shape_bpmn_intermediateMessageCatch => 'Mesaj alma olayı';

  @override
  String get shape_bpmn_intermediateMessageThrow => 'Mesaj gönderme olayı';

  @override
  String get shape_bpmn_intermediateTimer => 'Zamanlayıcı olayı';

  @override
  String get shape_bpmn_intermediateError => 'Hata sınır olayı';

  @override
  String get shape_bpmn_endEvent => 'Bitiş olayı';

  @override
  String get shape_bpmn_endMessage => 'Mesajla bitiş olayı';

  @override
  String get shape_bpmn_endError => 'Hatayla bitiş olayı';

  @override
  String get shape_bpmn_task => 'Görev';

  @override
  String get shape_bpmn_userTask => 'Kullanıcı görevi';

  @override
  String get shape_bpmn_serviceTask => 'Servis görevi';

  @override
  String get shape_bpmn_subProcess => 'Alt süreç';

  @override
  String get shape_bpmn_exclusiveGateway => 'Dışlayıcı geçit';

  @override
  String get shape_bpmn_parallelGateway => 'Paralel geçit';

  @override
  String get shape_bpmn_inclusiveGateway => 'Kapsayıcı geçit';

  @override
  String get shape_bpmn_eventGateway => 'Olay tabanlı geçit';

  @override
  String get shape_bpmn_dataObject => 'Veri nesnesi';

  @override
  String get shape_bpmn_dataStore => 'Veri deposu';

  @override
  String get shape_bpmn_pool => 'Havuz';

  @override
  String get shape_bpmn_lane => 'Kulvar';

  @override
  String get shape_bpmn_annotation => 'Metin açıklaması';

  @override
  String get shape_ui_phone => 'Telefon';

  @override
  String get shape_ui_browser => 'Tarayıcı penceresi';

  @override
  String get shape_ui_card => 'Kart';

  @override
  String get shape_ui_modal => 'İletişim kutusu';

  @override
  String get shape_ui_button => 'Düğme';

  @override
  String get shape_ui_textField => 'Metin alanı';

  @override
  String get shape_ui_dropdown => 'Açılır liste';

  @override
  String get shape_ui_checkbox => 'Onay kutusu';

  @override
  String get shape_ui_radio => 'Radyo düğmesi';

  @override
  String get shape_ui_toggle => 'Anahtar';

  @override
  String get shape_ui_slider => 'Kaydırıcı';

  @override
  String get shape_ui_image => 'Görsel';

  @override
  String get shape_ui_icon => 'Simge';

  @override
  String get shape_ui_navBar => 'Gezinme çubuğu';

  @override
  String get shape_ui_tabBar => 'Sekme çubuğu';

  @override
  String get shape_ui_listItem => 'Liste öğesi';

  @override
  String get shape_elec_resistor => 'Direnç';

  @override
  String get shape_elec_resistorAnsi => 'Direnç (ANSI)';

  @override
  String get shape_elec_variableResistor => 'Ayarlı direnç';

  @override
  String get shape_elec_capacitor => 'Kondansatör';

  @override
  String get shape_elec_capacitorPolarized => 'Kutuplu kondansatör';

  @override
  String get shape_elec_inductor => 'Bobin';

  @override
  String get shape_elec_diode => 'Diyot';

  @override
  String get shape_elec_led => 'LED';

  @override
  String get shape_elec_zener => 'Zener diyot';

  @override
  String get shape_elec_npn => 'NPN transistör';

  @override
  String get shape_elec_pnp => 'PNP transistör';

  @override
  String get shape_elec_nmos => 'N kanallı MOSFET';

  @override
  String get shape_elec_pmos => 'P kanallı MOSFET';

  @override
  String get shape_elec_opAmp => 'İşlemsel yükselteç';

  @override
  String get shape_elec_ground => 'Toprak';

  @override
  String get shape_elec_chassisGround => 'Şasi';

  @override
  String get shape_elec_battery => 'Pil';

  @override
  String get shape_elec_dcSource => 'DC gerilim kaynağı';

  @override
  String get shape_elec_acSource => 'AC kaynağı';

  @override
  String get shape_elec_currentSource => 'Akım kaynağı';

  @override
  String get shape_elec_dependentVoltage => 'Bağımlı gerilim kaynağı';

  @override
  String get shape_elec_dependentCurrent => 'Bağımlı akım kaynağı';

  @override
  String get shape_elec_voltmeter => 'Voltmetre';

  @override
  String get shape_elec_ammeter => 'Ampermetre';

  @override
  String get shape_elec_switch => 'Anahtar (SPST)';

  @override
  String get shape_elec_pushButton => 'Buton';

  @override
  String get shape_elec_fuse => 'Sigorta';

  @override
  String get shape_elec_lamp => 'Lamba';

  @override
  String get shape_elec_motor => 'Motor';

  @override
  String get shape_elec_transformer => 'Transformatör';

  @override
  String get shape_elec_speaker => 'Hoparlör';

  @override
  String get shape_elec_microphone => 'Mikrofon';

  @override
  String get shape_elec_antenna => 'Anten';

  @override
  String get shape_elec_junction => 'Bağlantı noktası';

  @override
  String get shape_elec_terminal => 'Terminal';

  @override
  String get shape_logic_and => 'VE (AND) kapısı';

  @override
  String get shape_logic_or => 'VEYA (OR) kapısı';

  @override
  String get shape_logic_not => 'DEĞİL (NOT) kapısı';

  @override
  String get shape_logic_nand => 'NAND kapısı';

  @override
  String get shape_logic_nor => 'NOR kapısı';

  @override
  String get shape_logic_xor => 'XOR kapısı';

  @override
  String get shape_logic_xnor => 'XNOR kapısı';

  @override
  String get shape_logic_buffer => 'Tampon';

  @override
  String get shape_logic_dFlipFlop => 'D flip-flop';

  @override
  String get shape_logic_jkFlipFlop => 'JK flip-flop';

  @override
  String get shape_logic_mux2 => 'Çoklayıcı 2:1';

  @override
  String get shape_logic_decoder => 'Kod çözücü';

  @override
  String get shape_logic_clock => 'Saat kaynağı';

  @override
  String get shape_logic_inputPin => 'Giriş pini';

  @override
  String get shape_logic_outputPin => 'Çıkış pini';

  @override
  String get shape_pid_tank => 'Tank';

  @override
  String get shape_pid_verticalDrum => 'Dikey tambur';

  @override
  String get shape_pid_horizontalDrum => 'Yatay tambur';

  @override
  String get shape_pid_column => 'Kolon';

  @override
  String get shape_pid_centrifugalPump => 'Santrifüj pompa';

  @override
  String get shape_pid_compressor => 'Kompresör';

  @override
  String get shape_pid_heatExchanger => 'Gövde borulu ısı eşanjörü';

  @override
  String get shape_pid_filter => 'Filtre';

  @override
  String get shape_pid_agitator => 'Karıştırıcı';

  @override
  String get shape_pid_gateValve => 'Sürgülü vana';

  @override
  String get shape_pid_globeValve => 'Glob vana';

  @override
  String get shape_pid_checkValve => 'Çek valf';

  @override
  String get shape_pid_ballValve => 'Küresel vana';

  @override
  String get shape_pid_controlValve => 'Kontrol vanası';

  @override
  String get shape_pid_reliefValve => 'Emniyet valfi';

  @override
  String get shape_pid_instrumentField => 'Saha enstrümanı';

  @override
  String get shape_pid_instrumentPanel => 'Pano enstrümanı';

  @override
  String get shape_pid_instrumentDcs => 'DCS fonksiyonu';

  @override
  String get shape_plan_wall => 'Duvar';

  @override
  String get shape_plan_column => 'Kolon';

  @override
  String get shape_plan_door => 'Kapı';

  @override
  String get shape_plan_doubleDoor => 'Çift kanatlı kapı';

  @override
  String get shape_plan_slidingDoor => 'Sürgülü kapı';

  @override
  String get shape_plan_window => 'Pencere';

  @override
  String get shape_plan_stairs => 'Merdiven';

  @override
  String get shape_plan_table => 'Masa';

  @override
  String get shape_plan_chair => 'Sandalye';

  @override
  String get shape_plan_bed => 'Yatak';

  @override
  String get shape_plan_sofa => 'Kanepe';

  @override
  String get shape_plan_toilet => 'Klozet';

  @override
  String get shape_plan_sink => 'Lavabo';

  @override
  String get shape_plan_bathtub => 'Küvet';

  @override
  String get shape_plan_counter => 'Mutfak tezgahı';

  @override
  String get shape_plan_dimension => 'Ölçü çizgisi';

  @override
  String notebookPageAdded(int number) {
    return 'Sayfa $number eklendi';
  }

  @override
  String get allInkColorsLabel => 'Tüm renkler';

  @override
  String get presentLeaveLabel => 'Çık';

  @override
  String get presentLeaveTooltip => 'Sunumu bitir';

  @override
  String get presentShowAll => 'Tümünü göster';

  @override
  String get presentPointerLabel => 'İşaretçi';

  @override
  String get savedPensLabel => 'Kayıtlı kalemler';

  @override
  String get savePenLabel => 'Bu kalemi kaydet';

  @override
  String get savedPensFullLabel => 'Başka birini kaydetmek için birini kaldır.';

  @override
  String savedPenName(String brush, String size) {
    return '$brush $size';
  }

  @override
  String removeSavedPenLabel(String pen) {
    return 'Kaldır: $pen';
  }

  @override
  String get customColorLabel => 'Özel renk';

  @override
  String get colorHueLabel => 'Ton';

  @override
  String get colorShadeLabel => 'Doygunluk ve parlaklık';

  @override
  String get colorCodeLabel => 'Renk kodu';

  @override
  String get useColorLabel => 'Kullan';

  @override
  String get eraserSmallLabel => 'Küçük silgi';

  @override
  String get eraserMediumLabel => 'Orta silgi';

  @override
  String get eraserLargeLabel => 'Büyük silgi';

  @override
  String get eraserModeLabel => 'Neyi siler';

  @override
  String get eraserPartLabel => 'Yalnızca dokunduğunu';

  @override
  String get eraserWholeLabel => 'Çizginin tamamını';

  @override
  String get eraserHighlighterLabel => 'Yalnızca fosforlu kalem';

  @override
  String get cmd_tool_wire => 'Kablo';

  @override
  String get writingBoxLabel => 'Yazma kutusu';

  @override
  String get writingBoxDetail => 'Büyük yaz, sayfada küçük dursun';

  @override
  String get writingBoxCloseLabel => 'Yazma kutusunu kapat';

  @override
  String get writingBackLabel => 'Sola taşı';

  @override
  String get writingForwardLabel => 'Sağa taşı';

  @override
  String get writingPreviousLineLabel => 'Önceki satır';

  @override
  String get writingNextLineLabel => 'Sonraki satır';

  @override
  String get writingMoveLabel => 'Yazma kutusunu taşı';
}
