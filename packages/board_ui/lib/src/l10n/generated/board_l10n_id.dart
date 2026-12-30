// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'board_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class BoardL10nId extends BoardL10n {
  BoardL10nId([String locale = 'id']) : super(locale);

  @override
  String get toolsLabel => 'Alat';

  @override
  String get allShapes => 'Semua bentuk…';

  @override
  String get searchShapesHint => 'Cari bentuk';

  @override
  String get clearSearch => 'Hapus pencarian';

  @override
  String noShapesFound(String query) {
    return 'Tidak ada bentuk yang cocok dengan “$query”';
  }

  @override
  String librarySectionShow(String library) {
    return 'Tampilkan $library';
  }

  @override
  String librarySectionHide(String library) {
    return 'Sembunyikan $library';
  }

  @override
  String get brushPen => 'Pena';

  @override
  String get brushMarker => 'Spidol';

  @override
  String get brushHighlighter => 'Penyorot';

  @override
  String get brushPencil => 'Pensil';

  @override
  String penSizeLabel(String size) {
    return 'Ukuran $size';
  }

  @override
  String colorLabel(String hex) {
    return 'Warna $hex';
  }

  @override
  String get noColorLabel => 'Tidak ada';

  @override
  String get mixedValue => 'Campuran';

  @override
  String get fillLabel => 'Isian';

  @override
  String get fillTintsLabel => 'Warna muda';

  @override
  String get strokeLabel => 'Garis';

  @override
  String get strokeStyleLabel => 'Gaya garis';

  @override
  String get strokeNoneLabel => 'Tanpa garis';

  @override
  String get dashSolid => 'Utuh';

  @override
  String get dashDashed => 'Putus-putus';

  @override
  String get dashDotted => 'Titik-titik';

  @override
  String get dashDashDot => 'Garis-titik';

  @override
  String get strokeWidthLabel => 'Tebal';

  @override
  String get strokeColorLabel => 'Warna garis';

  @override
  String get textLabel => 'Teks';

  @override
  String get textColorLabel => 'Warna teks';

  @override
  String get fontSizeLabel => 'Ukuran font';

  @override
  String get textAlignLabel => 'Perataan';

  @override
  String get moreLabel => 'Lainnya';

  @override
  String get routeLabel => 'Rute';

  @override
  String get startMarkerLabel => 'Awal';

  @override
  String get endMarkerLabel => 'Akhir';

  @override
  String get inkColorLabel => 'Warna tinta';

  @override
  String get inkSizeLabel => 'Ketebalan';

  @override
  String get opacityLabel => 'Opasitas';

  @override
  String get shadowLabel => 'Bayangan';

  @override
  String get markerNone => 'Tidak ada';

  @override
  String get markerArrow => 'Panah';

  @override
  String get markerArrowOpen => 'Panah terbuka';

  @override
  String get markerTriangle => 'Segitiga';

  @override
  String get markerTriangleOpen => 'Segitiga kosong';

  @override
  String get markerDiamond => 'Belah ketupat';

  @override
  String get markerDiamondOpen => 'Belah ketupat kosong';

  @override
  String get markerCircle => 'Lingkaran';

  @override
  String get markerCircleOpen => 'Lingkaran kosong';

  @override
  String get markerBar => 'Batang';

  @override
  String get markerCrowOne => 'Tepat satu';

  @override
  String get markerCrowMany => 'Banyak';

  @override
  String get markerCrowOneOrMany => 'Satu atau banyak';

  @override
  String get markerCrowZeroOrOne => 'Nol atau satu';

  @override
  String get markerCrowZeroOrMany => 'Nol atau banyak';

  @override
  String get markerSlash => 'Alur default';

  @override
  String get inspectorTitle => 'Inspektur';

  @override
  String get tabStyle => 'Gaya';

  @override
  String get tabText => 'Teks';

  @override
  String get tabArrange => 'Atur';

  @override
  String get pageSettingsTitle => 'Halaman';

  @override
  String get pageBackgroundLabel => 'Latar belakang';

  @override
  String get pageBackgroundPaper => 'Kertas';

  @override
  String get gridStyleLabel => 'Kisi';

  @override
  String get gridDots => 'Titik';

  @override
  String get gridLines => 'Garis';

  @override
  String get gridNone => 'Tidak ada';

  @override
  String get gridSizeLabel => 'Ukuran kisi';

  @override
  String get showGridLabel => 'Tampilkan kisi';

  @override
  String get snapLabel => 'Tempel ke kisi';

  @override
  String get fontLabel => 'Font';

  @override
  String get textStyleLabel => 'Gaya';

  @override
  String get vAlignLabel => 'Posisi vertikal';

  @override
  String get vAlignTop => 'Atas';

  @override
  String get vAlignMiddle => 'Tengah';

  @override
  String get vAlignBottom => 'Bawah';

  @override
  String get paddingLabel => 'Jarak dalam';

  @override
  String get textFitLabel => 'Penyesuaian';

  @override
  String get fitNone => 'Tetap';

  @override
  String get fitGrow => 'Membesar';

  @override
  String get fitShrink => 'Kecilkan teks';

  @override
  String get fitFill => 'Teks pendek memenuhi catatan';

  @override
  String get positionLabel => 'Posisi';

  @override
  String get sizeLabel => 'Ukuran';

  @override
  String get fieldX => 'X';

  @override
  String get fieldY => 'Y';

  @override
  String get fieldWidth => 'L';

  @override
  String get fieldHeight => 'T';

  @override
  String get rotationLabel => 'Rotasi';

  @override
  String get alignLabel => 'Ratakan';

  @override
  String get distributeLabel => 'Distribusikan';

  @override
  String get orderLabel => 'Urutan';

  @override
  String get transformLabel => 'Balik dan putar';

  @override
  String get groupingLabel => 'Grup dan kunci';

  @override
  String get editSectionLabel => 'Edit';

  @override
  String get lockedSelectionHint =>
      'Pilihan ini terkunci. Buka kuncinya untuk mengubah gayanya.';

  @override
  String get zoomMenuLabel => 'Zoom';

  @override
  String get backToContent => 'Kembali ke konten';

  @override
  String get profileLabel => 'Profil kerja';

  @override
  String get profileBoard => 'Papan';

  @override
  String get profileDiagram => 'Diagram';

  @override
  String get profileSketch => 'Sketsa';

  @override
  String get profileNotebook => 'Buku catatan';

  @override
  String get librariesToggle => 'Pustaka bentuk';

  @override
  String get inspectorToggle => 'Inspektur';

  @override
  String get menuLabel => 'Menu';

  @override
  String get closeLabel => 'Tutup';

  @override
  String get keyDelete => 'Delete';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keySpace => 'Spasi';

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
  String get cmd_edit_undo => 'Urungkan';

  @override
  String get cmd_edit_redo => 'Ulangi';

  @override
  String get cmd_edit_cut => 'Potong';

  @override
  String get cmd_edit_copy => 'Salin';

  @override
  String get cmd_edit_paste => 'Tempel';

  @override
  String get cmd_edit_duplicate => 'Duplikatkan';

  @override
  String get cmd_edit_delete => 'Hapus';

  @override
  String get cmd_edit_selectAll => 'Pilih semua';

  @override
  String get cmd_edit_deselect => 'Batalkan pilihan';

  @override
  String get cmd_edit_selectParent => 'Pilih grup';

  @override
  String get cmd_edit_editText => 'Edit teks';

  @override
  String get cmd_insert_shape => 'Bentuk';

  @override
  String get cmd_insert_sticky => 'Catatan tempel';

  @override
  String get cmd_insert_text => 'Kotak teks';

  @override
  String get cmd_insert_line => 'Garis';

  @override
  String get cmd_insert_arrow => 'Panah';

  @override
  String get cmd_insert_connector => 'Konektor';

  @override
  String get cmd_insert_image => 'Gambar';

  @override
  String get cmd_arrange_bringForward => 'Majukan';

  @override
  String get cmd_arrange_bringToFront => 'Bawa ke depan';

  @override
  String get cmd_arrange_sendBackward => 'Mundurkan';

  @override
  String get cmd_arrange_sendToBack => 'Kirim ke belakang';

  @override
  String get cmd_arrange_group => 'Kelompokkan';

  @override
  String get cmd_arrange_ungroup => 'Pisahkan grup';

  @override
  String get cmd_arrange_lock => 'Kunci';

  @override
  String get cmd_arrange_unlockAll => 'Buka semua kunci';

  @override
  String get cmd_arrange_alignLeft => 'Ratakan tepi kiri';

  @override
  String get cmd_arrange_alignCenter => 'Ratakan tengah horizontal';

  @override
  String get cmd_arrange_alignRight => 'Ratakan tepi kanan';

  @override
  String get cmd_arrange_alignTop => 'Ratakan tepi atas';

  @override
  String get cmd_arrange_alignMiddle => 'Ratakan tengah vertikal';

  @override
  String get cmd_arrange_alignBottom => 'Ratakan tepi bawah';

  @override
  String get cmd_arrange_distributeH => 'Distribusikan horizontal';

  @override
  String get cmd_arrange_distributeV => 'Distribusikan vertikal';

  @override
  String get cmd_arrange_flipH => 'Balik horizontal';

  @override
  String get cmd_arrange_flipV => 'Balik vertikal';

  @override
  String get cmd_arrange_rotateCW => 'Putar ke kanan';

  @override
  String get cmd_arrange_rotateCCW => 'Putar ke kiri';

  @override
  String get cmd_format_bold => 'Tebal';

  @override
  String get cmd_format_italic => 'Miring';

  @override
  String get cmd_format_underline => 'Garis bawah';

  @override
  String get cmd_format_strike => 'Coret';

  @override
  String get cmd_format_bigger => 'Perbesar teks';

  @override
  String get cmd_format_smaller => 'Perkecil teks';

  @override
  String get cmd_format_alignLeft => 'Teks rata kiri';

  @override
  String get cmd_format_alignCenter => 'Teks rata tengah';

  @override
  String get cmd_format_alignRight => 'Teks rata kanan';

  @override
  String get cmd_format_copyStyle => 'Salin gaya';

  @override
  String get cmd_format_pasteStyle => 'Tempel gaya';

  @override
  String get cmd_connector_straight => 'Lurus';

  @override
  String get cmd_connector_elbow => 'Siku';

  @override
  String get cmd_connector_curve => 'Melengkung';

  @override
  String get cmd_connector_cycleRoute => 'Ubah rute';

  @override
  String get cmd_connector_reverse => 'Balik arah';

  @override
  String get cmd_connector_clearWaypoints => 'Hapus titik antara';

  @override
  String get cmd_view_zoomIn => 'Perbesar';

  @override
  String get cmd_view_zoomOut => 'Perkecil';

  @override
  String get cmd_view_actualSize => 'Ukuran sebenarnya';

  @override
  String get cmd_view_zoomToFit => 'Paskan ke layar';

  @override
  String get cmd_view_zoomToSelection => 'Zoom ke pilihan';

  @override
  String get cmd_view_lockZoom => 'Kunci zoom';

  @override
  String get cmd_view_toggleGrid => 'Tampilkan kisi';

  @override
  String get cmd_view_toggleSnap => 'Tempel ke kisi';

  @override
  String get cmd_view_toggleGuides => 'Panduan perataan';

  @override
  String get cmd_view_toggleConnectorMode => 'Hubungkan cepat';

  @override
  String get cmd_tool_select => 'Pilih';

  @override
  String get cmd_tool_hand => 'Tangan';

  @override
  String get cmd_tool_connector => 'Konektor';

  @override
  String get cmd_tool_text => 'Teks';

  @override
  String get cmd_tool_pen => 'Pena';

  @override
  String get cmd_tool_eraser => 'Penghapus';

  @override
  String get cmd_tool_shape => 'Bentuk';

  @override
  String get cmd_page_add => 'Tambah halaman';

  @override
  String get cmd_page_addFromPdf => 'Halaman dari PDF…';

  @override
  String get cmd_page_addFromPictures => 'Halaman dari gambar…';

  @override
  String get cmd_page_delete => 'Hapus halaman';

  @override
  String get cmd_page_clear => 'Kosongkan halaman';

  @override
  String get clearPageConfirmTitle => 'Kosongkan semua di halaman ini?';

  @override
  String get clearPageConfirmMessage =>
      'Kamu bisa mengembalikan semuanya dengan Urungkan.';

  @override
  String get pageClearedNotice => 'Halaman dikosongkan';

  @override
  String elementsDeletedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elemen dihapus',
    );
    return '$_temp0';
  }

  @override
  String get cmd_page_goToLinked => 'Buka halaman tertaut';

  @override
  String get cmd_page_next => 'Halaman berikutnya';

  @override
  String get cmd_page_previous => 'Halaman sebelumnya';

  @override
  String get cmd_layer_add => 'Tambah lapisan';

  @override
  String get cmd_page_setBackground => 'Latar halaman';

  @override
  String get cmd_page_setGrid => 'Gaya kisi';

  @override
  String get cmd_page_setGridSize => 'Ukuran kisi';

  @override
  String get cmd_page_duplicate => 'Duplikatkan halaman';

  @override
  String get cmd_page_move => 'Pindahkan halaman';

  @override
  String get cmd_page_rename => 'Ganti nama halaman';

  @override
  String get cmd_page_setTitle => 'Judul halaman';

  @override
  String get pageDeletedNotice => 'Halaman dihapus';

  @override
  String get findHint => 'Cari di dokumen ini';

  @override
  String get findPrevious => 'Hasil sebelumnya';

  @override
  String get findNext => 'Hasil berikutnya';

  @override
  String get findClose => 'Tutup pencarian';

  @override
  String get findNone => 'Tidak ada hasil';

  @override
  String get findSkipsHandwriting => 'Tulisan tangan tidak ikut dicari.';

  @override
  String get findMayMissHandwriting =>
      'Sebagian tulisan tangan mungkin tidak dikenali.';

  @override
  String findInPageTitle(int number) {
    return 'Di judul halaman $number';
  }

  @override
  String get findReading => 'Mencari di halaman…';

  @override
  String findMatchOf(int current, int count) {
    return 'Hasil $current dari $count';
  }

  @override
  String get cmd_page_setPaper => 'Ganti kertas';

  @override
  String get cmd_page_goTo => 'Buka halaman';

  @override
  String get cmd_view_fitWidth => 'Paskan ke lebar';

  @override
  String get cmd_view_fitPage => 'Tampilkan seluruh lembar';

  @override
  String get library_basic => 'Bentuk dasar';

  @override
  String get library_note => 'Catatan tempel';

  @override
  String get library_flow => 'Flowchart';

  @override
  String get library_uml => 'UML';

  @override
  String get library_er => 'Relasi entitas';

  @override
  String get library_net => 'Jaringan dan infrastruktur';

  @override
  String get library_c4 => 'Model C4';

  @override
  String get shape_basic_rect => 'Persegi panjang';

  @override
  String get shape_basic_roundRect => 'Persegi panjang membulat';

  @override
  String get shape_basic_ellipse => 'Elips';

  @override
  String get shape_basic_triangle => 'Segitiga';

  @override
  String get shape_basic_rightTriangle => 'Segitiga siku-siku';

  @override
  String get shape_basic_diamond => 'Belah ketupat';

  @override
  String get shape_basic_parallelogram => 'Jajar genjang';

  @override
  String get shape_basic_trapezoid => 'Trapesium';

  @override
  String get shape_basic_pentagon => 'Segi lima';

  @override
  String get shape_basic_hexagon => 'Segi enam';

  @override
  String get shape_basic_octagon => 'Segi delapan';

  @override
  String get shape_basic_star => 'Bintang';

  @override
  String get shape_basic_arrow => 'Panah blok';

  @override
  String get shape_basic_doubleArrow => 'Panah ganda';

  @override
  String get shape_basic_chevron => 'Chevron';

  @override
  String get shape_basic_cross => 'Palang';

  @override
  String get shape_basic_callout => 'Balon ucapan';

  @override
  String get shape_basic_cloud => 'Awan';

  @override
  String get shape_basic_cylinder => 'Tabung';

  @override
  String get shape_basic_cube => 'Kubus';

  @override
  String get shape_basic_bracketLeft => 'Kurung siku kiri';

  @override
  String get shape_basic_bracketRight => 'Kurung siku kanan';

  @override
  String get shape_basic_braceLeft => 'Kurung kurawal kiri';

  @override
  String get shape_basic_braceRight => 'Kurung kurawal kanan';

  @override
  String get shape_basic_text => 'Teks';

  @override
  String get shape_note_sticky => 'Catatan tempel';

  @override
  String get shape_flow_process => 'Proses';

  @override
  String get shape_flow_decision => 'Keputusan';

  @override
  String get shape_flow_terminator => 'Terminator';

  @override
  String get shape_flow_data => 'Data';

  @override
  String get shape_flow_document => 'Dokumen';

  @override
  String get shape_flow_multiDocument => 'Multidokumen';

  @override
  String get shape_flow_predefinedProcess => 'Proses terdefinisi';

  @override
  String get shape_flow_manualInput => 'Input manual';

  @override
  String get shape_flow_preparation => 'Persiapan';

  @override
  String get shape_flow_database => 'Database';

  @override
  String get shape_flow_storedData => 'Data tersimpan';

  @override
  String get shape_flow_internalStorage => 'Penyimpanan internal';

  @override
  String get shape_flow_display => 'Tampilan';

  @override
  String get shape_flow_delay => 'Jeda';

  @override
  String get shape_flow_manualOperation => 'Operasi manual';

  @override
  String get shape_flow_connector => 'Konektor';

  @override
  String get shape_flow_offPage => 'Konektor beda halaman';

  @override
  String get shape_flow_merge => 'Gabung';

  @override
  String get shape_flow_or => 'Atau';

  @override
  String get shape_flow_summing => 'Titik penjumlahan';

  @override
  String get shape_flow_card => 'Kartu';

  @override
  String get shape_flow_annotation => 'Anotasi';

  @override
  String get shape_uml_class => 'Kelas';

  @override
  String get shape_uml_interface => 'Antarmuka';

  @override
  String get shape_uml_package => 'Paket';

  @override
  String get shape_uml_note => 'Catatan';

  @override
  String get shape_uml_actor => 'Aktor';

  @override
  String get shape_uml_useCase => 'Use case';

  @override
  String get shape_uml_component => 'Komponen';

  @override
  String get shape_uml_node => 'Node';

  @override
  String get shape_uml_artifact => 'Artefak';

  @override
  String get shape_uml_object => 'Objek';

  @override
  String get shape_uml_lifeline => 'Lifeline';

  @override
  String get shape_uml_activation => 'Aktivasi';

  @override
  String get shape_uml_state => 'Status';

  @override
  String get shape_uml_initial => 'Status awal';

  @override
  String get shape_uml_final => 'Status akhir';

  @override
  String get shape_uml_choice => 'Pilihan';

  @override
  String get shape_uml_fork => 'Fork / join';

  @override
  String get shape_uml_frame => 'Bingkai';

  @override
  String get shape_uml_boundary => 'Batas';

  @override
  String get shape_uml_control => 'Kontrol';

  @override
  String get shape_uml_entity => 'Entitas';

  @override
  String get shape_uml_providedInterface => 'Antarmuka disediakan';

  @override
  String get shape_uml_requiredInterface => 'Antarmuka dibutuhkan';

  @override
  String get shape_er_entity => 'Entitas';

  @override
  String get shape_er_weakEntity => 'Entitas lemah';

  @override
  String get shape_er_attribute => 'Atribut';

  @override
  String get shape_er_keyAttribute => 'Atribut kunci';

  @override
  String get shape_er_relationship => 'Relasi';

  @override
  String get shape_er_weakRelationship => 'Relasi lemah';

  @override
  String get shape_er_associativeEntity => 'Entitas asosiatif';

  @override
  String get shape_er_multivaluedAttribute => 'Atribut multinilai';

  @override
  String get shape_er_derivedAttribute => 'Atribut turunan';

  @override
  String get shape_er_specialization => 'Spesialisasi';

  @override
  String get shape_er_constraint => 'Disjoint atau overlap';

  @override
  String get shape_net_server => 'Server';

  @override
  String get shape_net_database => 'Database';

  @override
  String get shape_net_client => 'Komputer desktop';

  @override
  String get shape_net_laptop => 'Laptop';

  @override
  String get shape_net_mobile => 'Ponsel';

  @override
  String get shape_net_tablet => 'Tablet';

  @override
  String get shape_net_browser => 'Browser';

  @override
  String get shape_net_user => 'Pengguna';

  @override
  String get shape_net_users => 'Para pengguna';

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
  String get shape_net_loadBalancer => 'Load balancer';

  @override
  String get shape_net_gateway => 'API gateway';

  @override
  String get shape_net_queue => 'Antrean';

  @override
  String get shape_net_storage => 'Bucket penyimpanan';

  @override
  String get shape_net_cache => 'Cache';

  @override
  String get shape_net_function => 'Fungsi';

  @override
  String get shape_net_container => 'Kontainer';

  @override
  String get shape_net_service => 'Layanan';

  @override
  String get shape_net_cdn => 'CDN';

  @override
  String get shape_net_dns => 'DNS';

  @override
  String get shape_net_vm => 'Mesin virtual';

  @override
  String get shape_net_zone => 'Zona';

  @override
  String get shape_c4_person => 'Orang';

  @override
  String get shape_c4_system => 'Sistem perangkat lunak';

  @override
  String get shape_c4_externalSystem => 'Sistem eksternal';

  @override
  String get shape_c4_container => 'Kontainer';

  @override
  String get shape_c4_component => 'Komponen';

  @override
  String get shape_c4_database => 'Database';

  @override
  String get shape_c4_boundary => 'Batas';

  @override
  String get sheetHandleLabel =>
      'Seret untuk mengubah ukuran, atau ke bawah untuk menutup';

  @override
  String get insertLabel => 'Sisipkan';

  @override
  String get insertShapeLabel => 'Bentuk…';

  @override
  String get insertPhotosLabel => 'Foto';

  @override
  String get insertPictureFileLabel => 'Gambar dari file…';

  @override
  String get insertCameraLabel => 'Ambil foto';

  @override
  String get backLabel => 'Kembali';

  @override
  String get formatTitle => 'Format';

  @override
  String get styleClipboardLabel => 'Salin dan tempel gaya';

  @override
  String get doneLabel => 'Selesai';

  @override
  String get pagesAndLayersLabel => 'Halaman dan lapisan';

  @override
  String get drawWithFingerLabel => 'Gambar dengan jari';

  @override
  String get restHandLabel => 'Sandarkan tangan';

  @override
  String get restHandDetail => 'Untuk menggeser halaman, pilih Pilih dulu.';

  @override
  String get cmd_edit_pasteHere => 'Tempel di sini';

  @override
  String get cmd_view_zoomTo50 => 'Zoom ke 50%';

  @override
  String get cmd_view_zoomTo200 => 'Zoom ke 200%';

  @override
  String get cmd_edit_selectSameKind => 'Pilih semua yang sejenis';

  @override
  String get cmd_edit_addLink => 'Tambah tautan…';

  @override
  String get cmd_edit_openLink => 'Buka tautan…';

  @override
  String get cmd_tool_lasso => 'Laso';

  @override
  String get moreShapes => 'Bentuk lainnya…';

  @override
  String get moreShapesTooltip => 'Tambah pustaka ikon dan lihat semua pustaka';

  @override
  String addIconsOf(String name) {
    return 'Tambah ikon $name';
  }

  @override
  String get library_custom => 'Bentuk saya';

  @override
  String get myShapesEmpty =>
      'Bentuk milikmu, digambar AI atau diunggah, muncul di sini.';

  @override
  String get myShapesCreateWithAi => 'Buat bentuk dengan AI';

  @override
  String get myShapesUpload => 'Unggah bentuk…';

  @override
  String get myShapesManage => 'Ganti nama atau hapus…';

  @override
  String get libraryGroupGeneral => 'Umum';

  @override
  String get libraryGroupSoftware => 'Perangkat lunak';

  @override
  String get libraryGroupNetwork => 'Jaringan';

  @override
  String get libraryGroupCloud => 'Cloud';

  @override
  String get paper_blank => 'Polos';

  @override
  String get paper_dots => 'Titik';

  @override
  String get paper_grid_small => 'Kotak kecil';

  @override
  String get paper_grid_large => 'Kotak besar';

  @override
  String get paper_ruled_narrow => 'Garis rapat';

  @override
  String get paper_ruled_wide => 'Garis lebar';

  @override
  String get paper_cornell => 'Catatan Cornell';

  @override
  String get paper_legal => 'Legal pad';

  @override
  String get paper_column_one => 'Garis dengan margin';

  @override
  String get paper_column_two => 'Dua kolom';

  @override
  String get paper_todo => 'Daftar tugas';

  @override
  String get paper_day => 'Hari';

  @override
  String get paper_week => 'Minggu';

  @override
  String get paper_month => 'Bulan';

  @override
  String get paper_engineering => 'Milimeter blok';

  @override
  String get paper_isometric => 'Isometrik';

  @override
  String get paper_hex => 'Segi enam';

  @override
  String get paper_music_staff => 'Paranada';

  @override
  String get paper_music_tab => 'Tablatur';

  @override
  String get paper_music_staffTab => 'Paranada dan tab';

  @override
  String get paperGroup_basic => 'Dasar';

  @override
  String get paperGroup_writing => 'Menulis';

  @override
  String get paperGroup_planner => 'Planner';

  @override
  String get paperGroup_technical => 'Teknik';

  @override
  String get paperGroup_music => 'Musik';

  @override
  String get paperColor_white => 'Putih';

  @override
  String get paperColor_cream => 'Krem';

  @override
  String get paperColor_yellow => 'Kuning';

  @override
  String get paperColor_dark => 'Gelap';

  @override
  String get paperSize_a4 => 'A4';

  @override
  String get paperSize_letter => 'Letter';

  @override
  String get paperSize_a5 => 'A5';

  @override
  String get paperSize_pocket => 'Ponsel';

  @override
  String get cover_plain => 'Polos';

  @override
  String get cover_linen => 'Linen';

  @override
  String get cover_ribbon => 'Pita';

  @override
  String get cover_marble => 'Marmer';

  @override
  String get cover_bands => 'Garis-garis';

  @override
  String get cover_circles => 'Lingkaran';

  @override
  String get cover_sunrise => 'Matahari terbit';

  @override
  String get cover_mountains => 'Pegunungan';

  @override
  String get cover_tiles => 'Ubin';

  @override
  String get cover_terrazzo => 'Teraso';

  @override
  String get cover_waves => 'Ombak';

  @override
  String get cover_constellation => 'Rasi bintang';

  @override
  String get cover_halftone => 'Titik';

  @override
  String get cover_chevron => 'Zigzag';

  @override
  String get coverGroup_plain => 'Polos';

  @override
  String get coverGroup_geometric => 'Geometris';

  @override
  String get coverGroup_pattern => 'Pola';

  @override
  String get notebookNewTitle => 'Buku catatan baru';

  @override
  String get notebookNameLabel => 'Nama';

  @override
  String get notebookCoverTab => 'Sampul';

  @override
  String get notebookPaperTab => 'Kertas';

  @override
  String get notebookCreate => 'Buat';

  @override
  String get notebookNoCover => 'Tanpa sampul';

  @override
  String get notebookColorLabel => 'Warna';

  @override
  String get notebookSizeLabel => 'Ukuran';

  @override
  String get notebookOrientationLabel => 'Orientasi';

  @override
  String get notebookPortrait => 'Potret';

  @override
  String get notebookLandscape => 'Lanskap';

  @override
  String get notebookPaperColorLabel => 'Warna kertas';

  @override
  String get notebookPreviewLabel => 'Pratinjau sampul dan halaman pertama';

  @override
  String get notebookLikeThisPage => 'Seperti halaman ini';

  @override
  String get addPageFromPdf => 'Dari PDF';

  @override
  String get addPageFromPhotos => 'Dari foto';

  @override
  String get notebookPagesTitle => 'Halaman';

  @override
  String get notebookContentsTab => 'Daftar isi';

  @override
  String notebookPageCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String notebookPageOf(int index, int count) {
    return 'Halaman $index dari $count';
  }

  @override
  String notebookPageNumber(int number) {
    return 'Halaman $number';
  }

  @override
  String get notebookCurrentPage => 'Halaman saat ini';

  @override
  String get notebookPageMenuLabel => 'Opsi halaman';

  @override
  String get notebookPageTitleHint =>
      'Tampil di daftar halaman dan ditemukan oleh pencarian. Kosongkan untuk menghapusnya.';

  @override
  String get notebookMoveEarlier => 'Pindahkan ke depan';

  @override
  String get notebookMoveLater => 'Pindahkan ke belakang';

  @override
  String get notebookReorderHint => 'Seret untuk mengurutkan';

  @override
  String get cancelLabel => 'Batal';

  @override
  String get okLabel => 'OK';

  @override
  String get searchHint => 'Cari';

  @override
  String get clearTextLabel => 'Hapus teks';

  @override
  String get dismissNoticeLabel => 'Tutup';

  @override
  String get libraryFilterAll => 'Semua';

  @override
  String get libraryGroupBusiness => 'Bisnis';

  @override
  String get libraryGroupEngineering => 'Teknik';

  @override
  String get libraryGroupDesign => 'Desain';

  @override
  String get library_bpmn => 'BPMN';

  @override
  String get library_ui => 'Wireframe';

  @override
  String get library_elec => 'Elektronika';

  @override
  String get library_logic => 'Gerbang logika';

  @override
  String get library_pid => 'Proses (P&ID)';

  @override
  String get library_plan => 'Denah';

  @override
  String get shape_bpmn_startEvent => 'Event awal';

  @override
  String get shape_bpmn_startMessage => 'Event awal pesan';

  @override
  String get shape_bpmn_startTimer => 'Event awal timer';

  @override
  String get shape_bpmn_startError => 'Event awal error';

  @override
  String get shape_bpmn_intermediateEvent => 'Event antara';

  @override
  String get shape_bpmn_intermediateMessageCatch => 'Event terima pesan';

  @override
  String get shape_bpmn_intermediateMessageThrow => 'Event kirim pesan';

  @override
  String get shape_bpmn_intermediateTimer => 'Event timer';

  @override
  String get shape_bpmn_intermediateError => 'Event batas error';

  @override
  String get shape_bpmn_endEvent => 'Event akhir';

  @override
  String get shape_bpmn_endMessage => 'Event akhir pesan';

  @override
  String get shape_bpmn_endError => 'Event akhir error';

  @override
  String get shape_bpmn_task => 'Tugas';

  @override
  String get shape_bpmn_userTask => 'Tugas pengguna';

  @override
  String get shape_bpmn_serviceTask => 'Tugas layanan';

  @override
  String get shape_bpmn_subProcess => 'Subproses';

  @override
  String get shape_bpmn_exclusiveGateway => 'Gateway eksklusif';

  @override
  String get shape_bpmn_parallelGateway => 'Gateway paralel';

  @override
  String get shape_bpmn_inclusiveGateway => 'Gateway inklusif';

  @override
  String get shape_bpmn_eventGateway => 'Gateway berbasis event';

  @override
  String get shape_bpmn_dataObject => 'Objek data';

  @override
  String get shape_bpmn_dataStore => 'Penyimpanan data';

  @override
  String get shape_bpmn_pool => 'Pool';

  @override
  String get shape_bpmn_lane => 'Lane';

  @override
  String get shape_bpmn_annotation => 'Anotasi teks';

  @override
  String get shape_ui_phone => 'Ponsel';

  @override
  String get shape_ui_browser => 'Jendela browser';

  @override
  String get shape_ui_card => 'Kartu';

  @override
  String get shape_ui_modal => 'Dialog modal';

  @override
  String get shape_ui_button => 'Tombol';

  @override
  String get shape_ui_textField => 'Kolom teks';

  @override
  String get shape_ui_dropdown => 'Menu dropdown';

  @override
  String get shape_ui_checkbox => 'Kotak centang';

  @override
  String get shape_ui_radio => 'Tombol radio';

  @override
  String get shape_ui_toggle => 'Tombol alih';

  @override
  String get shape_ui_slider => 'Penggeser';

  @override
  String get shape_ui_image => 'Gambar';

  @override
  String get shape_ui_icon => 'Ikon';

  @override
  String get shape_ui_navBar => 'Bar navigasi';

  @override
  String get shape_ui_tabBar => 'Bar tab';

  @override
  String get shape_ui_listItem => 'Item daftar';

  @override
  String get shape_elec_resistor => 'Resistor';

  @override
  String get shape_elec_resistorAnsi => 'Resistor (ANSI)';

  @override
  String get shape_elec_variableResistor => 'Resistor variabel';

  @override
  String get shape_elec_capacitor => 'Kapasitor';

  @override
  String get shape_elec_capacitorPolarized => 'Kapasitor polar';

  @override
  String get shape_elec_inductor => 'Induktor';

  @override
  String get shape_elec_diode => 'Dioda';

  @override
  String get shape_elec_led => 'LED';

  @override
  String get shape_elec_zener => 'Dioda Zener';

  @override
  String get shape_elec_npn => 'Transistor NPN';

  @override
  String get shape_elec_pnp => 'Transistor PNP';

  @override
  String get shape_elec_nmos => 'MOSFET kanal N';

  @override
  String get shape_elec_pmos => 'MOSFET kanal P';

  @override
  String get shape_elec_opAmp => 'Penguat operasional';

  @override
  String get shape_elec_ground => 'Ground';

  @override
  String get shape_elec_chassisGround => 'Ground sasis';

  @override
  String get shape_elec_battery => 'Baterai';

  @override
  String get shape_elec_dcSource => 'Sumber tegangan DC';

  @override
  String get shape_elec_acSource => 'Sumber AC';

  @override
  String get shape_elec_currentSource => 'Sumber arus';

  @override
  String get shape_elec_dependentVoltage => 'Sumber tegangan dependen';

  @override
  String get shape_elec_dependentCurrent => 'Sumber arus dependen';

  @override
  String get shape_elec_voltmeter => 'Voltmeter';

  @override
  String get shape_elec_ammeter => 'Amperemeter';

  @override
  String get shape_elec_switch => 'Sakelar (SPST)';

  @override
  String get shape_elec_pushButton => 'Tombol tekan';

  @override
  String get shape_elec_fuse => 'Sekring';

  @override
  String get shape_elec_lamp => 'Lampu';

  @override
  String get shape_elec_motor => 'Motor';

  @override
  String get shape_elec_transformer => 'Transformator';

  @override
  String get shape_elec_speaker => 'Pengeras suara';

  @override
  String get shape_elec_microphone => 'Mikrofon';

  @override
  String get shape_elec_antenna => 'Antena';

  @override
  String get shape_elec_junction => 'Titik sambungan';

  @override
  String get shape_elec_terminal => 'Terminal';

  @override
  String get shape_logic_and => 'Gerbang AND';

  @override
  String get shape_logic_or => 'Gerbang OR';

  @override
  String get shape_logic_not => 'Gerbang NOT';

  @override
  String get shape_logic_nand => 'Gerbang NAND';

  @override
  String get shape_logic_nor => 'Gerbang NOR';

  @override
  String get shape_logic_xor => 'Gerbang XOR';

  @override
  String get shape_logic_xnor => 'Gerbang XNOR';

  @override
  String get shape_logic_buffer => 'Buffer';

  @override
  String get shape_logic_dFlipFlop => 'D flip-flop';

  @override
  String get shape_logic_jkFlipFlop => 'JK flip-flop';

  @override
  String get shape_logic_mux2 => 'Multiplekser 2:1';

  @override
  String get shape_logic_decoder => 'Dekoder';

  @override
  String get shape_logic_clock => 'Sumber clock';

  @override
  String get shape_logic_inputPin => 'Pin input';

  @override
  String get shape_logic_outputPin => 'Pin output';

  @override
  String get shape_pid_tank => 'Tangki';

  @override
  String get shape_pid_verticalDrum => 'Drum vertikal';

  @override
  String get shape_pid_horizontalDrum => 'Drum horizontal';

  @override
  String get shape_pid_column => 'Kolom';

  @override
  String get shape_pid_centrifugalPump => 'Pompa sentrifugal';

  @override
  String get shape_pid_compressor => 'Kompresor';

  @override
  String get shape_pid_heatExchanger => 'Penukar panas shell and tube';

  @override
  String get shape_pid_filter => 'Filter';

  @override
  String get shape_pid_agitator => 'Pengaduk';

  @override
  String get shape_pid_gateValve => 'Katup gerbang';

  @override
  String get shape_pid_globeValve => 'Katup globe';

  @override
  String get shape_pid_checkValve => 'Katup searah';

  @override
  String get shape_pid_ballValve => 'Katup bola';

  @override
  String get shape_pid_controlValve => 'Katup kontrol';

  @override
  String get shape_pid_reliefValve => 'Katup pelepas tekanan';

  @override
  String get shape_pid_instrumentField => 'Instrumen lapangan';

  @override
  String get shape_pid_instrumentPanel => 'Instrumen panel';

  @override
  String get shape_pid_instrumentDcs => 'Fungsi DCS';

  @override
  String get shape_plan_wall => 'Dinding';

  @override
  String get shape_plan_column => 'Kolom';

  @override
  String get shape_plan_door => 'Pintu';

  @override
  String get shape_plan_doubleDoor => 'Pintu ganda';

  @override
  String get shape_plan_slidingDoor => 'Pintu geser';

  @override
  String get shape_plan_window => 'Jendela';

  @override
  String get shape_plan_stairs => 'Tangga';

  @override
  String get shape_plan_table => 'Meja';

  @override
  String get shape_plan_chair => 'Kursi';

  @override
  String get shape_plan_bed => 'Tempat tidur';

  @override
  String get shape_plan_sofa => 'Sofa';

  @override
  String get shape_plan_toilet => 'Kloset';

  @override
  String get shape_plan_sink => 'Wastafel';

  @override
  String get shape_plan_bathtub => 'Bak mandi';

  @override
  String get shape_plan_counter => 'Meja dapur';

  @override
  String get shape_plan_dimension => 'Garis dimensi';

  @override
  String notebookPageAdded(int number) {
    return 'Halaman $number ditambahkan';
  }

  @override
  String get allInkColorsLabel => 'Semua warna';

  @override
  String get presentLeaveLabel => 'Keluar';

  @override
  String get presentLeaveTooltip => 'Berhenti menyajikan';

  @override
  String get presentShowAll => 'Tampilkan semua';

  @override
  String get presentPointerLabel => 'Penunjuk';

  @override
  String get savedPensLabel => 'Pena tersimpan';

  @override
  String get savePenLabel => 'Simpan pena ini';

  @override
  String get savedPensFullLabel => 'Hapus satu untuk menyimpan yang lain.';

  @override
  String savedPenName(String brush, String size) {
    return '$brush $size';
  }

  @override
  String removeSavedPenLabel(String pen) {
    return 'Hapus $pen';
  }

  @override
  String get customColorLabel => 'Warna khusus';

  @override
  String get colorHueLabel => 'Rona';

  @override
  String get colorShadeLabel => 'Saturasi dan kecerahan';

  @override
  String get colorCodeLabel => 'Kode warna';

  @override
  String get useColorLabel => 'Pakai';

  @override
  String get eraserSmallLabel => 'Penghapus kecil';

  @override
  String get eraserMediumLabel => 'Penghapus sedang';

  @override
  String get eraserLargeLabel => 'Penghapus besar';

  @override
  String get eraserModeLabel => 'Yang dihapus';

  @override
  String get eraserPartLabel => 'Hanya yang disentuh';

  @override
  String get eraserWholeLabel => 'Goresan utuh';

  @override
  String get eraserHighlighterLabel => 'Hanya penyorot';

  @override
  String get cmd_tool_wire => 'Kabel';

  @override
  String get writingBoxLabel => 'Kotak tulis';

  @override
  String get writingBoxDetail => 'Tulis besar, hasilnya kecil';

  @override
  String get writingBoxCloseLabel => 'Tutup kotak tulis';

  @override
  String get writingBackLabel => 'Geser ke kiri';

  @override
  String get writingForwardLabel => 'Geser ke kanan';

  @override
  String get writingPreviousLineLabel => 'Baris sebelumnya';

  @override
  String get writingNextLineLabel => 'Baris berikutnya';

  @override
  String get writingMoveLabel => 'Pindahkan kotak tulis';
}
