// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppL10nId extends AppL10n {
  AppL10nId([String locale = 'id']) : super(locale);

  @override
  String get homeBoardHint => 'Catatan tempel';

  @override
  String get homeDiagramHint => 'Flowchart, UML';

  @override
  String get homeSketchHint => 'Gambar bebas';

  @override
  String get homeNotebookHint => 'Catatan tulis tangan';

  @override
  String get homeTemplates => 'Mulai dari templat';

  @override
  String get homeRecent => 'Terbaru';

  @override
  String get homeFavorites => 'Favorit';

  @override
  String get homeTrash => 'Sampah';

  @override
  String get homeEmpty =>
      'Pilih kartu di atas untuk membuat dokumen pertamamu.';

  @override
  String get homeSearch => 'Cari dokumen';

  @override
  String homeNoMatch(String query) {
    return 'Tidak ada yang cocok dengan “$query”.';
  }

  @override
  String get homeInside => 'Di dalam dokumenmu';

  @override
  String get homeInsideReading => 'Mencari di dalam dokumenmu…';

  @override
  String get homeInsideHandwriting => 'Tulisan tangan Anda masih dibaca…';

  @override
  String homeInsideMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count halaman lagi',
    );
    return '$_temp0';
  }

  @override
  String homeTrashNote(int days) {
    return 'Dokumen di sampah dihapus setelah $days hari.';
  }

  @override
  String get homeTrashEmpty => 'Sampah kosong.';

  @override
  String get homeBack => 'Kembali ke dokumen';

  @override
  String get homeQuickPage => 'Halaman cepat';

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
    return 'Buat sesuatu sekarang dan langsung masuk ke $name.';
  }

  @override
  String get homeSubjects => 'Pelajaran';

  @override
  String get homeAllDocuments => 'Semua';

  @override
  String get subjectAdd => 'Tambah pelajaran';

  @override
  String get subjectNewTitle => 'Pelajaran baru';

  @override
  String get subjectEditTitle => 'Edit pelajaran';

  @override
  String get subjectNameLabel => 'Nama';

  @override
  String get subjectNameHint => 'Matematika, Sejarah, Kimia…';

  @override
  String get subjectColorLabel => 'Warna';

  @override
  String get subjectIconLabel => 'Ikon';

  @override
  String get subjectCreate => 'Tambah';

  @override
  String get subjectSave => 'Simpan';

  @override
  String get subjectRename => 'Ganti nama…';

  @override
  String get subjectRecolor => 'Ubah warna…';

  @override
  String get subjectChangeIcon => 'Ubah ikon…';

  @override
  String get subjectDelete => 'Hapus pelajaran…';

  @override
  String subjectDeleteTitle(String name) {
    return 'Hapus “$name”?';
  }

  @override
  String get subjectDeleteBody =>
      'Dokumennya tidak dihapus dan tetap ada di Semua.';

  @override
  String get subjectDeleteAction => 'Hapus';

  @override
  String get subjectIconBook => 'Membaca';

  @override
  String get subjectIconCalculator => 'Matematika';

  @override
  String get subjectIconFlask => 'Kimia';

  @override
  String get subjectIconAtom => 'Fisika';

  @override
  String get subjectIconLeaf => 'Biologi';

  @override
  String get subjectIconGlobe => 'Geografi';

  @override
  String get subjectIconLandmark => 'Sejarah';

  @override
  String get subjectIconLanguages => 'Bahasa';

  @override
  String get subjectIconPalette => 'Seni';

  @override
  String get subjectIconMusic => 'Musik';

  @override
  String get subjectIconCode => 'Informatika';

  @override
  String get subjectIconDumbbell => 'Olahraga';

  @override
  String get entryMoveToSubject => 'Pindahkan ke pelajaran';

  @override
  String get entryNoSubject => 'Tanpa pelajaran';

  @override
  String get entryNewSubject => 'Pelajaran baru…';

  @override
  String get entryOpen => 'Buka';

  @override
  String get entryRename => 'Ganti nama…';

  @override
  String get entryDuplicate => 'Duplikatkan';

  @override
  String get entryFavorite => 'Tambahkan ke favorit';

  @override
  String get entryUnfavorite => 'Hapus dari favorit';

  @override
  String get entryTrash => 'Pindahkan ke sampah';

  @override
  String get entryRestore => 'Pulihkan';

  @override
  String get entryDelete => 'Hapus permanen';

  @override
  String get entryActions => 'Tindakan lainnya';

  @override
  String get editedJustNow => 'Baru saja diedit';

  @override
  String editedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count menit lalu',
    );
    return 'Diedit $_temp0';
  }

  @override
  String editedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jam lalu',
    );
    return 'Diedit $_temp0';
  }

  @override
  String get editedYesterday => 'Diedit kemarin';

  @override
  String editedOn(String date) {
    return 'Diedit $date';
  }

  @override
  String get untitled => 'Tanpa judul';

  @override
  String copyOf(String title) {
    return 'Salinan $title';
  }

  @override
  String get defaultPageName => 'Halaman 1';

  @override
  String get defaultLayerName => 'Lapisan 1';

  @override
  String get cmdNew => 'Baru';

  @override
  String get cmdOpen => 'Buka…';

  @override
  String get cmdSave => 'Simpan';

  @override
  String get cmdSaveAs => 'Simpan sebagai…';

  @override
  String get cmdClose => 'Tutup';

  @override
  String get cmdImportDrawio => 'Impor draw.io…';

  @override
  String get cmdImportPdf => 'Impor PDF…';

  @override
  String get cmdVersions => 'Versi sebelumnya';

  @override
  String get versionsEmpty =>
      'Versi sebelumnya dari dokumen ini muncul di sini selama kamu bekerja.';

  @override
  String get versionsFooter =>
      'Hanya disimpan di perangkat ini. Jika ruang habis, yang terlama dihapus lebih dulu.';

  @override
  String versionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count halaman',
    );
    return '$_temp0';
  }

  @override
  String get versionRestoreMessage =>
      'Saat kembali, dokumen yang sekarang tetap ada di daftar ini.';

  @override
  String get versionRestore => 'Kembali ke versi ini';

  @override
  String get versionOpenCopy => 'Buka sebagai salinan';

  @override
  String get versionFailed =>
      'Versi itu tidak dapat dibuka. Dokumen tidak berubah.';

  @override
  String get cmdFind => 'Cari…';

  @override
  String get cmdPresent => 'Sajikan';

  @override
  String importedPageName(int number) {
    return 'Halaman $number';
  }

  @override
  String get cmdInsertImage => 'Gambar…';

  @override
  String get cmdHome => 'Beranda';

  @override
  String get cmdSettings => 'Pengaturan…';

  @override
  String cmdAbout(String appName) {
    return 'Tentang $appName';
  }

  @override
  String get menuFile => 'File';

  @override
  String get menuEdit => 'Edit';

  @override
  String get menuInsert => 'Sisipkan';

  @override
  String get menuArrange => 'Atur';

  @override
  String get menuView => 'Tampilan';

  @override
  String get menuWindow => 'Jendela';

  @override
  String get menuHelp => 'Bantuan';

  @override
  String get menuOpenRecent => 'Buka yang terbaru';

  @override
  String get menuNoRecent => 'Tidak ada file terbaru';

  @override
  String get menuExport => 'Ekspor';

  @override
  String get exportEditable => 'Bisa diedit di Formea';

  @override
  String get exportEditableDetail =>
      'Juga menyimpan dokumen di dalam gambar, termasuk yang tertutup.';

  @override
  String get exportDrawioDetail =>
      'Semua halaman, untuk dilanjutkan di sana. Tulisan tangan ikut sebagai gambar.';

  @override
  String get menuButton => 'Menu';

  @override
  String tabClose(String title) {
    return 'Tutup $title';
  }

  @override
  String get tabUnsaved => 'Belum disimpan';

  @override
  String get statusSaving => 'Menyimpan…';

  @override
  String bannerSaveFailed(String title) {
    return '“$title” tidak dapat disimpan. Perubahanmu masih ada di sini.';
  }

  @override
  String get bannerRetry => 'Coba lagi';

  @override
  String get bannerSaveCopy => 'Simpan salinan…';

  @override
  String get renameTitle => 'Ganti nama';

  @override
  String get renameLabel => 'Judul';

  @override
  String get renameConfirm => 'Ganti nama';

  @override
  String get dialogCancel => 'Batal';

  @override
  String get deleteForeverTitle => 'Hapus permanen?';

  @override
  String deleteForeverBody(String name) {
    return '“$name” akan dihapus dan tidak dapat dipulihkan.';
  }

  @override
  String get deleteForeverAction => 'Hapus';

  @override
  String get importTitle => 'Impor file draw.io?';

  @override
  String importBody(String name) {
    return '“$name” adalah diagram draw.io. Impor sebagai dokumen baru?';
  }

  @override
  String get importAction => 'Impor';

  @override
  String get importWarningsTitle => 'Diimpor dengan perbedaan';

  @override
  String get importKeptNote =>
      'Yang tidak Anda ubah kembali ke draw.io seperti semula, termasuk yang tidak ditampilkan di sini.';

  @override
  String get importWarningsIntro =>
      'Beberapa hal terlihat berbeda dari aslinya:';

  @override
  String get importWarningsOk => 'OK';

  @override
  String importSummaryTitle(int imported, int total) {
    return '$imported dari $total file diimpor';
  }

  @override
  String get importSummaryWhere => 'Yang diimpor ada di pustakamu.';

  @override
  String get warnUnknownShape =>
      'Bentuk tanpa padanan, digambar sebagai persegi panjang';

  @override
  String get warnApproximatedShape =>
      'Bentuk yang digambar dengan padanan terdekat';

  @override
  String get warnUnsupportedStyle => 'Pengaturan gaya yang disederhanakan';

  @override
  String get warnUnsupportedArrow =>
      'Ujung panah yang diganti dengan yang terdekat';

  @override
  String get warnUnresolvedEndpoint => 'Ujung konektor yang tidak terpasang';

  @override
  String get warnDroppedLink =>
      'Tautan yang bukan alamat web dan tidak bisa dibuka di sini';

  @override
  String get warnExternalImage =>
      'Gambar dari web, disimpan sebagai pengganti sementara';

  @override
  String get warnUnreadableImage => 'Gambar yang tidak dapat dibaca';

  @override
  String get warnMisplacedCell => 'Elemen yang dipindahkan ke lapisan pertama';

  @override
  String get warnDroppedContent => 'Konten yang tidak ditampilkan di sini';

  @override
  String get warnHiddenContent =>
      'Tersembunyi di file asli: tetap tersembunyi, tetapi ikut dalam salinan yang Anda kirim';

  @override
  String get warnUnreadablePage =>
      'Halaman yang tidak dapat dibaca, diimpor kosong';

  @override
  String openLinkTitle(String site) {
    return 'Buka $site di browser?';
  }

  @override
  String get openLinkAction => 'Buka';

  @override
  String get warnMissingIcons =>
      'Ikon yang tampil sebagai kotak sampai pustakanya ditambahkan';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get settingsAppearance => 'Tampilan';

  @override
  String get themeSystem => 'Ikuti sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get languageSystem => 'Ikuti sistem';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get settingsNewDocuments => 'Dokumen baru dimulai sebagai';

  @override
  String get settingsPen => 'Gambar hanya dengan pena';

  @override
  String get settingsPenHint =>
      'Saat pena dipakai, jari menggeser papan dan memilih, bukan menggambar.';

  @override
  String get settingsRest => 'Sandarkan tangan saat menulis';

  @override
  String get settingsRestHint =>
      'Untuk jari atau pena tanpa baterai. Saat pena atau penghapus dipilih, hanya satu sentuhan yang dihitung, jadi tangan bisa bersandar di layar. Untuk menggeser halaman, pilih Pilih dulu.';

  @override
  String get settingsHold => 'Gambar lalu tahan';

  @override
  String get settingsHoldHint =>
      'Diam sejenak di akhir goresan, dan garis atau bentuk yang kasar menjadi rapi.';

  @override
  String get settingsScribble => 'Coret untuk menghapus';

  @override
  String get settingsScribbleHint =>
      'Gerakkan pena bolak-balik di atas tulisan dan tulisan itu hilang. Pensil dan penyorot tidak pernah menghapus.';

  @override
  String get backupSection => 'Cadangan';

  @override
  String get backupAll => 'Cadangkan semuanya…';

  @override
  String get backupRestore => 'Pulihkan cadangan…';

  @override
  String get backupHint =>
      'Semua dokumen dalam satu file yang Anda simpan di mana saja. Gratis, tanpa akun. Memulihkan hanya menambahkan: tidak ada yang diganti atau dihapus di sini. Versi sebelumnya tidak disertakan.';

  @override
  String get backupBusy => 'Diproses…';

  @override
  String get backupDone => 'Cadangan disimpan';

  @override
  String backupCount(int count) {
    return 'Dokumen dalam cadangan: $count';
  }

  @override
  String backupLeftOut(int count) {
    return 'Tidak dapat dibaca dan tidak disertakan: $count';
  }

  @override
  String get restoreDone => 'Cadangan dipulihkan';

  @override
  String restoreAdded(int count) {
    return 'Dokumen ditambahkan: $count';
  }

  @override
  String restoreAlready(int count) {
    return 'Sudah ada dan sama: $count';
  }

  @override
  String restoreLeftOut(int count) {
    return 'Tidak dapat ditambahkan: $count';
  }

  @override
  String restoreNotABackup(String name) {
    return 'Tidak ada dokumen Formea di “$name”.';
  }

  @override
  String get backupFailed =>
      'Tidak berhasil. Pastikan ada ruang kosong, lalu coba lagi.';

  @override
  String get settingsDone => 'Selesai';

  @override
  String get aboutBody =>
      'Papan dan diagram di kanvas tanpa batas. Tanpa akun: dokumenmu tetap di perangkat ini.';

  @override
  String noticeSaveFailed(String title) {
    return '“$title” tidak dapat disimpan.';
  }

  @override
  String noticeNotABoardFile(String name) {
    return '“$name” bukan dokumen yang bisa dibuka aplikasi ini.';
  }

  @override
  String noticeCorruptFile(String name) {
    return '“$name” rusak dan tidak dapat dibuka.';
  }

  @override
  String noticeNeedsNewerApp(String name) {
    return '“$name” dibuat dengan versi yang lebih baru. Perbarui aplikasi untuk membukanya.';
  }

  @override
  String noticeUnreadableFile(String name) {
    return '“$name” tidak dapat dibaca. Mungkin sudah dipindahkan atau dihapus.';
  }

  @override
  String noticeNotDrawio(String name) {
    return '“$name” bukan diagram draw.io.';
  }

  @override
  String noticePictureOnly(String name) {
    return '“$name” hanya gambar: disimpan tanpa dokumen di dalamnya.';
  }

  @override
  String noticeMalformedDrawio(String name) {
    return '“$name” rusak dan tidak dapat diimpor.';
  }

  @override
  String noticeDrawioTooLarge(String name) {
    return '“$name” terlalu besar untuk diimpor.';
  }

  @override
  String noticePdfUnreadable(String name) {
    return 'PDF “$name” tidak dapat dibuka.';
  }

  @override
  String noticePdfPassword(String name) {
    return 'PDF “$name” memiliki kata sandi. Hapus kata sandinya lalu impor lagi.';
  }

  @override
  String noticePdfTooLarge(String name) {
    return 'PDF “$name” terlalu besar untuk diimpor.';
  }

  @override
  String get noticeExported => 'Berhasil diekspor.';

  @override
  String get noticeExportFailed => 'Ekspor gagal.';

  @override
  String get noticeUndoPartial => 'Sebagian perubahan tidak dapat diurungkan.';

  @override
  String get noticeRedoPartial => 'Sebagian perubahan tidak dapat diulangi.';

  @override
  String get noticeRestHand => 'Tangan bisa bersandar di layar saat menulis.';

  @override
  String get noticeRestHandAction => 'Aktifkan';

  @override
  String get presentKeepTitle => 'Simpan yang Anda tulis?';

  @override
  String get presentKeepVersions =>
      'Jika dibuang, tulisan itu tetap ada di “Versi sebelumnya”.';

  @override
  String get presentKeepUndo => 'Jika dibuang, Urungkan mengembalikannya.';

  @override
  String get presentKeep => 'Simpan';

  @override
  String get presentDiscard => 'Buang tulisan saya';

  @override
  String outsideUnsupported(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count item tidak dapat dimasukkan.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnreadableImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gambar tidak dapat dibaca.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnconvertedImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count gambar memakai format yang tidak dapat dikonversi perangkat ini.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideImageTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gambar terlalu besar.',
    );
    return '$_temp0';
  }

  @override
  String get outsidePasteTooLarge =>
      'Terlalu banyak untuk sekali tempel; sebagian tidak disertakan.';

  @override
  String outsideTooManyPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gambar tidak disertakan: terlalu banyak sekaligus.',
    );
    return '$_temp0';
  }

  @override
  String get outsideTextTruncated => 'Teks terlalu panjang dan dipotong.';

  @override
  String get outsideNewerClipboard =>
      'Ini disalin dari versi yang lebih baru dan tidak dapat ditempel di sini.';

  @override
  String outsideFailed(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count item tidak dapat dimasukkan karena masalah di aplikasi.',
    );
    return '$_temp0 $detail';
  }

  @override
  String get tplClassDiagram => 'Diagram kelas';

  @override
  String get tplSequence => 'Sekuens';

  @override
  String get tplFlowchart => 'Flowchart';

  @override
  String get tplClientServer => 'Klien dan server';

  @override
  String get tplErModel => 'Model data';

  @override
  String get tplNetwork => 'Jaringan';

  @override
  String get tplCircuit => 'Rangkaian';

  @override
  String get tplBrainstorm => 'Curah pendapat';

  @override
  String get tplKanban => 'Papan tugas';

  @override
  String get tplRetrospective => 'Retrospektif';

  @override
  String get tplClassEntity => 'Entitas';

  @override
  String get tplClassEntityBody => '+ id: Id\n+ dibuat: Tanggal';

  @override
  String get tplClassUser => 'Pengguna';

  @override
  String get tplClassUserBody =>
      '+ nama: Teks\n+ email: Teks\n---\n+ buatPesanan()';

  @override
  String get tplClassOrder => 'Pesanan';

  @override
  String get tplClassOrderBody =>
      '+ total: Angka\n+ status: Teks\n---\n+ bayar()';

  @override
  String get tplClassPlaces => 'membuat';

  @override
  String get tplSeqUser => 'Pengguna';

  @override
  String get tplSeqApp => 'Aplikasi';

  @override
  String get tplSeqServer => 'Server';

  @override
  String get tplSeqRequest => 'Buka daftar';

  @override
  String get tplSeqQuery => 'Ambil item';

  @override
  String get tplSeqResult => 'Item';

  @override
  String get tplSeqResponse => 'Tampilkan daftar';

  @override
  String get tplFlowStart => 'Mulai';

  @override
  String get tplFlowStep => 'Kerjakan';

  @override
  String get tplFlowCheck => 'Sudah benar?';

  @override
  String get tplFlowFix => 'Perbaiki';

  @override
  String get tplFlowEnd => 'Selesai';

  @override
  String get tplYes => 'Ya';

  @override
  String get tplNo => 'Tidak';

  @override
  String get tplCsClient => 'Klien';

  @override
  String get tplCsBalancer => 'Load balancer';

  @override
  String get tplCsServer => 'Server';

  @override
  String get tplCsCache => 'Cache';

  @override
  String get tplCsDatabase => 'Database';

  @override
  String get tplErCustomer => 'Pelanggan';

  @override
  String get tplErCustomerBody => 'PK id\nnama\nemail';

  @override
  String get tplErOrder => 'Pesanan';

  @override
  String get tplErOrderBody => 'PK id\nFK pelanggan_id\ntotal';

  @override
  String get tplErPlaces => 'membuat';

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
  String get tplBrainTopic => 'Topik utama';

  @override
  String tplBrainIdea(int n) {
    return 'Ide $n';
  }

  @override
  String get tplKanbanTodo => 'Akan dikerjakan';

  @override
  String get tplKanbanDoing => 'Dikerjakan';

  @override
  String get tplKanbanDone => 'Selesai';

  @override
  String tplKanbanTask(int n) {
    return 'Tugas $n';
  }

  @override
  String get tplRetroWell => 'Berjalan baik';

  @override
  String get tplRetroImprove => 'Perlu diperbaiki';

  @override
  String get tplRetroActions => 'Tindakan';

  @override
  String get tplRetroNote => 'Tambah catatan';

  @override
  String get libManagerTitle => 'Pustaka bentuk';

  @override
  String libManagerShapes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString bentuk',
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
      other: '$countString ikon',
    );
    return '$_temp0';
  }

  @override
  String libManagerRelease(String release) {
    return 'Rilis $release';
  }

  @override
  String get libManagerAddHeading => 'Tambah pustaka dari unduhan resmi';

  @override
  String get libManagerAddIntro =>
      'Set ikon ini dibuat di perangkat ini dari zip yang diterbitkan pemiliknya.';

  @override
  String get libManagerAdd => 'Tambah…';

  @override
  String get libManagerUpdate => 'Perbarui…';

  @override
  String get libManagerRemove => 'Hapus';

  @override
  String libManagerRemoveTitle(String name) {
    return 'Hapus $name?';
  }

  @override
  String get libManagerRemoveBody =>
      'Ikonnya hilang dari panel bentuk, dan dokumen yang memakainya menampilkan pengganti sementara sampai kamu menambahkannya lagi.';

  @override
  String libManagerRemoveFailed(String name) {
    return '$name tidak dapat dihapus.';
  }

  @override
  String packImportTitle(String name) {
    return 'Tambah $name';
  }

  @override
  String packUpdateTitle(String name) {
    return 'Perbarui $name';
  }

  @override
  String get packImportStepDownload =>
      'Unduh paket ikon dari situs web pemiliknya.';

  @override
  String get packImportOpenPage => 'Buka halaman unduhan';

  @override
  String get packImportCopyAddress => 'Salin alamat';

  @override
  String get packImportCopied => 'Alamat disalin';

  @override
  String get packImportOpenFailed =>
      'Browser tidak dapat dibuka. Salin alamatnya dan buka sendiri.';

  @override
  String get packImportStepChoose =>
      'Pilih file zip yang kamu unduh. Jika ikonnya ada di beberapa file zip, pilih semuanya sekaligus.';

  @override
  String get packImportChoose => 'Pilih file zip…';

  @override
  String get packImportBuilding => 'Membuat pustaka…';

  @override
  String packImportAdded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ikon ditambahkan ke panel bentuk.',
    );
    return '$_temp0';
  }

  @override
  String packImportNotThisDownload(String name) {
    return 'File ini bukan unduhan ikon $name. Pilih zip dari halaman pemiliknya.';
  }

  @override
  String packImportUnreadable(String file) {
    return '“$file” bukan file zip yang dapat dibaca.';
  }

  @override
  String get packImportFailed => 'Pustaka tidak dapat dibuat atau disimpan.';

  @override
  String get packImportLocal =>
      'Pustaka dibuat di perangkat ini. Tidak ada yang diunggah.';

  @override
  String get packImportDone => 'Selesai';

  @override
  String get packImportLocalWeb =>
      'Pustaka dibuat di browser ini dan tetap di sini. Tidak ada yang diunggah.';

  @override
  String get homeTitle => 'Dokumen';

  @override
  String get homeMore => 'Lainnya';

  @override
  String get homeNewTooltip => 'Dokumen baru';

  @override
  String get homeAllTemplates => 'Semua templat';

  @override
  String get menuOpenDocuments => 'Dokumen terbuka';

  @override
  String get menuLibraries => 'Pustaka bentuk…';

  @override
  String get docActions => 'Tindakan dokumen';

  @override
  String get dialogOk => 'OK';

  @override
  String get aboutLicenses => 'Lisensi';

  @override
  String get licensesTitle => 'Lisensi';

  @override
  String get settingsPenSection => 'Pena';

  @override
  String plusTitle(String plan) {
    return '$plan';
  }

  @override
  String get plusHeadline => 'Semuanya, tanpa batas';

  @override
  String plusReasonPapers(String plan) {
    return 'Kertas ini termasuk dalam $plan';
  }

  @override
  String plusReasonCovers(String plan) {
    return 'Sampul ini termasuk dalam $plan';
  }

  @override
  String plusReasonTemplates(String plan) {
    return 'Templat siap pakai termasuk dalam $plan';
  }

  @override
  String plusReasonLibraries(String plan) {
    return 'Impor pustaka termasuk dalam $plan';
  }

  @override
  String plusReasonShapes(String plan) {
    return 'Bentuk buatanmu termasuk dalam $plan';
  }

  @override
  String get plusBenefitPapers => 'Semua kertas dan sampul';

  @override
  String get plusBenefitPapersDetail =>
      'Cornell, planner, musik, teknik, dan lainnya';

  @override
  String get plusBenefitTemplates => 'Templat siap pakai';

  @override
  String get plusBenefitTemplatesDetail =>
      'Diagram kelas, flowchart, jaringan, kanban, dan lainnya';

  @override
  String get plusBenefitLibraries => 'Impor pustaka bentuk';

  @override
  String get plusBenefitLibrariesDetail =>
      'Masukkan pustaka buatan orang lain, atau buat bentukmu sendiri';

  @override
  String get plusOfferYearly => 'Tahunan';

  @override
  String get plusOfferMonthly => 'Bulanan';

  @override
  String get plusOfferLifetime => 'Selamanya';

  @override
  String plusPriceYearly(String price) {
    return '$price per tahun';
  }

  @override
  String plusPriceMonthly(String price) {
    return '$price per bulan';
  }

  @override
  String plusPriceLifetime(String price) {
    return '$price, sekali bayar';
  }

  @override
  String plusTrialBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Gratis $days hari',
    );
    return '$_temp0';
  }

  @override
  String get plusBuy => 'Lanjutkan';

  @override
  String get plusRestore => 'Pulihkan pembelian';

  @override
  String get plusTerms => 'Langganan diperpanjang sampai kamu membatalkannya.';

  @override
  String get plusPreviewNote => 'Pratinjau: tidak ada biaya yang ditagih.';

  @override
  String get plusDodoNote =>
      'Pembayaran diproses oleh Dodo Payments, reseller dan merchant of record kami.';

  @override
  String get plusManageEmailed =>
      'Kami sudah mengirim email berisi tautan untuk mengelola langgananmu.';

  @override
  String get plusManageFromReceipt =>
      'Buka tautan di email tanda terima Dodo Payments untuk mengelola langgananmu, atau tulis ke dukungan.';

  @override
  String get plusUnavailable =>
      'Toko aplikasi tidak dapat dihubungi saat ini. Coba lagi sebentar lagi.';

  @override
  String get plusOpenCheckout => 'Buka halaman pembayaran';

  @override
  String get plusRetry => 'Coba lagi';

  @override
  String get plusFailed => 'Pembelian tidak dapat diselesaikan.';

  @override
  String get plusNothingToRestore =>
      'Tidak ada pembelian sebelumnya di akun ini.';

  @override
  String plusActiveTitle(String plan) {
    return '$plan aktif';
  }

  @override
  String get plusActiveBody =>
      'Terima kasih. Semuanya terbuka di perangkat ini.';

  @override
  String get plusDone => 'Selesai';

  @override
  String get settingsPlanFree => 'Paket gratis';

  @override
  String settingsPlanSee(String plan) {
    return 'Lihat $plan';
  }

  @override
  String get audioTitle => 'Rekaman';

  @override
  String get audioRecord => 'Rekam';

  @override
  String get audioStop => 'Berhenti merekam';

  @override
  String get audioHint => 'Suara disimpan bersama halaman ini.';

  @override
  String get audioEmpty => 'Belum ada rekaman di halaman ini.';

  @override
  String get audioPlay => 'Putar';

  @override
  String get audioPause => 'Jeda';

  @override
  String get audioDelete => 'Hapus rekaman';

  @override
  String get audioPosition => 'Posisi dalam rekaman';

  @override
  String get audioDenied =>
      'Izinkan mikrofon di pengaturan sistem untuk merekam.';

  @override
  String get audioUnavailable => 'Perangkat ini tidak dapat merekam suara.';

  @override
  String get audioSaved => 'Rekaman disimpan ke halaman ini';

  @override
  String get pageTextTitle => 'Teks halaman ini';

  @override
  String get pageTextReading => 'Membaca halaman…';

  @override
  String get pageTextEmpty => 'Tidak ada teks di halaman ini.';

  @override
  String get pageTextFailed => 'Halaman tidak dapat dibaca.';

  @override
  String get pageTextRetry => 'Coba lagi';

  @override
  String get pageTextHint =>
      'Dibaca di perangkat ini. Periksa dulu sebelum dipakai.';

  @override
  String get pageTextCopy => 'Salin teks';

  @override
  String get pageTextCopied => 'Teks disalin';

  @override
  String get cmdAiCreate => 'Buat dengan AI…';

  @override
  String get cmdAiOrganize => 'Rapikan dengan AI…';

  @override
  String get cmdAiComplete => 'Lengkapi dengan AI…';

  @override
  String plusReasonAi(String plan) {
    return 'AI di dokumenmu termasuk dalam $plan';
  }

  @override
  String get aiDoneCreate => 'Ditambahkan. Sekali Urungkan untuk menghapusnya.';

  @override
  String get aiDoneOrganize =>
      'Halaman dirapikan. Sekali Urungkan untuk mengembalikannya.';

  @override
  String get aiDoneComplete =>
      'Teks dilengkapi. Sekali Urungkan untuk menghapusnya.';

  @override
  String get aiDoneShape => 'Ditambahkan ke Bentuk saya.';

  @override
  String get aiShapeTitle => 'Buat bentuk dengan AI';

  @override
  String get aiShapeAction => 'Buat bentuk';

  @override
  String get aiShapePromptLabel => 'Jelaskan bentuknya';

  @override
  String get aiShapePromptHint =>
      'Pompa sentrifugal, katup bola, server rak, logo petir sederhana…';

  @override
  String get aiShapeNameLabel => 'Nama';

  @override
  String get aiShapeAdd => 'Tambah ke Bentuk saya';

  @override
  String get aiShapeAddInsert => 'Tambah dan sisipkan';

  @override
  String get aiShapeAgain => 'Coba yang lain';

  @override
  String get aiShapePreviewNote =>
      'Mengikuti warna dokumenmu dan bisa dihubungkan seperti bentuk lain.';

  @override
  String shapesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bentuk ditambahkan ke Bentuk saya.',
    );
    return '$_temp0';
  }

  @override
  String get shapesPartsLeftOut =>
      'Teks dan gambar di dalam file tidak disertakan.';

  @override
  String shapeUploadNoDrawing(String name) {
    return '“$name” tidak berisi gambar yang bisa disimpan: hanya garis dan area berisi yang menjadi bentuk.';
  }

  @override
  String shapeUploadTooLarge(String name) {
    return '“$name” terlalu rumit untuk dijadikan bentuk.';
  }

  @override
  String shapeUploadUnreadable(String name) {
    return '“$name” bukan gambar SVG.';
  }

  @override
  String get shapeUploadFailed => 'Bentuk saya tidak dapat disimpan.';

  @override
  String get myShapesTitle => 'Bentuk saya';

  @override
  String get myShapesRename => 'Ganti nama';

  @override
  String get myShapesRemove => 'Hapus';

  @override
  String myShapesRemoveTitle(String name) {
    return 'Hapus “$name”?';
  }

  @override
  String get myShapesRemoveBody =>
      'Bentuk ini hilang dari Bentuk saya. Dokumen yang memakainya tetap menyimpannya.';

  @override
  String get myShapesNone => 'Belum ada bentuk.';

  @override
  String aiRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sisa $count tindakan AI bulan ini.',
      zero: 'Tidak ada sisa tindakan AI bulan ini.',
    );
    return '$_temp0';
  }

  @override
  String get aiSignedOut => 'Masuk lagi untuk memakai AI.';

  @override
  String aiNeedsPlus(String plan) {
    return 'AI memerlukan $plan.';
  }

  @override
  String get aiLimitReached =>
      'Kamu sudah memakai semua tindakan AI bulan ini. Jatahnya diperbarui bulan depan.';

  @override
  String get aiDeclined =>
      'AI menolak permintaan ini. Coba tulis dengan kata lain.';

  @override
  String get aiIncomplete =>
      'Jawabannya tidak lengkap. Coba permintaan yang lebih kecil.';

  @override
  String get aiTooLarge =>
      'Teks yang dikirim terlalu banyak. Coba yang lebih pendek.';

  @override
  String get aiSlowDown =>
      'Terlalu banyak permintaan dalam satu menit. Tunggu sebentar lalu coba lagi.';

  @override
  String get aiBusy => 'AI sedang sibuk. Coba lagi beberapa menit lagi.';

  @override
  String get aiUnavailable => 'AI sedang tidak tersedia. Coba lagi nanti.';

  @override
  String get aiNetwork =>
      'Tidak ada koneksi ke server. Periksa internetmu lalu coba lagi.';

  @override
  String get aiBadAnswer => 'Jawaban AI tidak dapat dipakai. Coba lagi.';

  @override
  String aiPlanPending(String plan) {
    return 'Pembelian $plan masih dalam proses ke akunmu. Coba lagi satu menit lagi.';
  }

  @override
  String get aiNothingToOrganize =>
      'Tidak ada catatan berisi teks di halaman ini untuk dirapikan.';

  @override
  String get aiNothingToComplete => 'Pilih satu teks untuk dilengkapi.';

  @override
  String get aiCreateTitle => 'Buat dengan AI';

  @override
  String get aiCreateAction => 'Buat';

  @override
  String get aiOrganizeTitle => 'Rapikan dengan AI';

  @override
  String get aiOrganizeAction => 'Rapikan';

  @override
  String get aiCompleteTitle => 'Lengkapi dengan AI';

  @override
  String get aiCompleteAction => 'Lanjutkan menulis';

  @override
  String get aiCreatePromptLabel => 'Jelaskan yang ingin digambar';

  @override
  String get aiCreatePromptHint =>
      'Hati, rumah dengan pohon, atau aplikasi web dengan login dan database';

  @override
  String get aiPreparing => 'Membaca halaman…';

  @override
  String aiOrganizeSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count catatan di halaman ini akan diurutkan dengan judul bagian. Tidak ada yang dihapus.',
    );
    return '$_temp0';
  }

  @override
  String get aiCompleteSummary =>
      'Teks yang dipilih akan dilanjutkan dari isi yang sudah ada.';

  @override
  String get aiWorking => 'AI sedang mengerjakannya…';

  @override
  String aiPrivacyNote(String app) {
    return 'Yang kamu kirim diproses oleh layanan AI $app untuk dijawab. Periksa hasil tulisannya.';
  }

  @override
  String get aiTryAgain => 'Coba lagi';

  @override
  String get accountProblemNetwork =>
      'Tidak ada koneksi ke server. Periksa internetmu lalu coba lagi.';

  @override
  String get accountProblemCredentials => 'Email atau kata sandi salah.';

  @override
  String get accountProblemEmailTaken =>
      'Sudah ada akun dengan email ini. Silakan masuk.';

  @override
  String get accountProblemEmail => 'Email ini sepertinya tidak benar.';

  @override
  String accountPasswordHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Minimal $count karakter.',
    );
    return '$_temp0';
  }

  @override
  String get accountProblemSlowDown =>
      'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';

  @override
  String get accountProblemSignedOut => 'Sesimu berakhir. Masuk lagi.';

  @override
  String get accountProblemUnavailable =>
      'Server belum bisa melakukannya. Coba lagi nanti.';

  @override
  String get accountSignedInNotice => 'Kamu sudah masuk.';

  @override
  String get accountName => 'Nama';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountPassword => 'Kata sandi';

  @override
  String get accountShowPassword => 'Tampilkan kata sandi';

  @override
  String get accountHidePassword => 'Sembunyikan kata sandi';

  @override
  String accountIntro(String plan) {
    return 'Dengan akun, kamu bisa memakai AI $plan. Dokumenmu tetap di perangkat ini.';
  }

  @override
  String get accountSignInTab => 'Masuk';

  @override
  String get accountCreateTab => 'Buat akun';

  @override
  String get accountSignInTitle => 'Masuk';

  @override
  String get accountCreateTitle => 'Buat akun';

  @override
  String get accountSignInAction => 'Masuk';

  @override
  String get accountCreateAction => 'Buat akun';

  @override
  String get accountDeletedNotice => 'Akunmu sudah dihapus.';

  @override
  String get accountDeleteTitle => 'Hapus akun';

  @override
  String accountDeleteBody(String email) {
    return 'Akun $email, proyekmu di cloud, file di dalamnya, dan tempatmu di proyek yang dibagikan kepadamu dihapus permanen. Dokumen di perangkat ini tidak disentuh.';
  }

  @override
  String accountDeleteStore(String plan) {
    return 'Menghapus akun tidak membatalkan langganan $plan yang dibeli di App Store atau Google Play. Batalkan di pengaturan langganan toko:';
  }

  @override
  String get accountStoreApple => 'Langganan App Store';

  @override
  String get accountStoreGoogle => 'Langganan Google Play';

  @override
  String get accountDeleteAction => 'Hapus akun saya';

  @override
  String get settingsAccountSection => 'Akun';

  @override
  String settingsAccountFooter(String plan) {
    return 'AI $plan memerlukan akun. Dokumenmu tetap di perangkat ini.';
  }

  @override
  String get settingsAccountSignIn => 'Masuk atau buat akun';

  @override
  String get settingsAccountSignOut => 'Keluar';

  @override
  String get settingsAccountDelete => 'Hapus akun…';

  @override
  String get plusBenefitAi => 'AI yang menggambar dan merapikan untukmu';

  @override
  String get plusBenefitAiDetail =>
      'Gambar dan diagram dari deskripsi, catatan dibagi per bagian, teks dilanjutkan';

  @override
  String get cloudSection => 'Salinan cloud';

  @override
  String get cloudStatusSynced => 'Sudah terbaru';

  @override
  String get cloudStatusSyncing => 'Menyinkronkan…';

  @override
  String get cloudStatusOffline => 'Offline';

  @override
  String cloudStatusNeedsPlus(String plan) {
    return 'Perlu $plan';
  }

  @override
  String cloudStatusTooltip(String state) {
    return 'Salinan cloud: $state';
  }

  @override
  String get cloudFooterOn =>
      'Dokumenmu disalin ke cloud dan muncul di perangkat lain yang masuk dengan akun ini. Dokumen juga tetap di perangkat ini, dan kamu bisa terus bekerja offline.';

  @override
  String get cloudFooterOffline =>
      'Perubahan disimpan di perangkat ini dan dikirim ke cloud saat kamu online lagi.';

  @override
  String cloudFooterNeedsPlus(String plan) {
    return 'Dengan $plan, dokumenmu disalin ke cloud dan muncul di perangkatmu yang lain. Proyek yang dibagikan kepadamu tetap sinkron tanpa itu.';
  }

  @override
  String get cloudJoin => 'Gabung ke proyek bersama…';

  @override
  String cloudNoticeRefused(String title) {
    return 'Perubahan pada “$title” tidak dapat disimpan di cloud dan diurungkan.';
  }

  @override
  String cloudNoticeRemoved(String title) {
    return '“$title” tidak lagi dibagikan kepadamu. Dokumen tetap ada di perangkat ini.';
  }

  @override
  String cloudNoticeOwnerNeedsPlus(String title, String plan) {
    return 'Perubahan pada “$title” menunggu sampai pemiliknya punya $plan lagi.';
  }

  @override
  String get shareMenu => 'Bagikan tautan…';

  @override
  String get sendPdf => 'Kirim sebagai PDF…';

  @override
  String get savePdf => 'Simpan sebagai PDF…';

  @override
  String get sendCopy => 'Kirim salinan…';

  @override
  String get sendCopyDetail =>
      'Seluruh dokumen dalam berkas .formea, bisa diedit di Formea. Tanpa akun.';

  @override
  String get shareIntro =>
      'Kirim tautan dan kerjakan dokumen yang sama bersama-sama. Semua orang melihat perubahannya.';

  @override
  String get shareSendLink => 'Bagikan tautan';

  @override
  String get shareHaveAccount => 'Saya sudah punya akun';

  @override
  String get shareMe => 'Kamu';

  @override
  String shareProblemPlanPending(String plan) {
    return 'Kami sedang memastikan $plan milikmu dengan toko aplikasi. Coba lagi satu menit lagi: kamu tidak akan ditagih lagi.';
  }

  @override
  String get joinInvitedIntro =>
      'Kamu diundang ke dokumen bersama. Gabung untuk membukanya dan melihat perubahannya secara langsung.';

  @override
  String get shareUnnamed => 'Seseorang';

  @override
  String get shareTitle => 'Bagikan';

  @override
  String shareNeedsPlus(String plan) {
    return 'Membagikan dokumenmu memerlukan $plan. Bergabung ke proyek yang dibagikan kepadamu gratis.';
  }

  @override
  String get shareRoleEdit => 'Bisa mengedit';

  @override
  String get shareRoleView => 'Bisa melihat';

  @override
  String get shareRoleOwner => 'Pemilik';

  @override
  String get shareCopyLink => 'Salin tautan';

  @override
  String get shareLinkCopied => 'Tautan disalin.';

  @override
  String get shareLinkFooter =>
      'Siapa pun yang punya tautan bisa bergabung, gratis. Berlaku 7 hari dan hingga 10 orang.';

  @override
  String get shareRevoke => 'Nonaktifkan tautan';

  @override
  String get shareRevoked =>
      'Tautan dinonaktifkan. Orang yang sudah bergabung tetap ada.';

  @override
  String get sharePeopleSection => 'Orang';

  @override
  String shareYou(String name) {
    return '$name (kamu)';
  }

  @override
  String shareRemoveTitle(String name) {
    return 'Keluarkan $name?';
  }

  @override
  String get shareRemoveBody =>
      'Salinan di perangkatnya tetap ada, tetapi perubahan tidak terlihat lagi.';

  @override
  String get shareRemoveAction => 'Keluarkan';

  @override
  String get shareViewOnly =>
      'Kamu bisa melihat proyek ini. Pemiliknya bisa mengizinkanmu mengedit.';

  @override
  String get shareLeave => 'Keluar dari proyek';

  @override
  String get shareLeaveTitle => 'Keluar dari proyek ini?';

  @override
  String get shareLeaveBody =>
      'Dokumen tetap di perangkat ini, tanpa perubahan yang dibuat orang lain mulai sekarang.';

  @override
  String get shareDelete => 'Hapus salinan cloud';

  @override
  String get shareDeleteTitle => 'Hapus salinan cloud?';

  @override
  String get shareDeleteBody =>
      'Proyek dan filenya hilang dari cloud untuk semua orang di dalamnya. Dokumen tetap ada di perangkat ini dan di perangkat mereka.';

  @override
  String get shareDeleteAction => 'Hapus';

  @override
  String get shareProblemNetwork =>
      'Cloud tidak dapat dihubungi. Coba lagi saat kamu online.';

  @override
  String shareProblemOwnerNeedsPlus(String plan) {
    return 'Pemiliknya perlu $plan agar orang lain bisa bergabung.';
  }

  @override
  String get shareProblemNotOwner =>
      'Hanya pemilik proyek yang bisa melakukannya.';

  @override
  String get shareProblemBadLink => 'Itu bukan tautan undangan.';

  @override
  String get shareProblemExpired =>
      'Tautan itu sudah kedaluwarsa atau dinonaktifkan.';

  @override
  String get shareProblemFull => 'Proyek ini sudah mencapai batasnya.';

  @override
  String get joinTitle => 'Gabung ke proyek';

  @override
  String get joinIntro => 'Tempel tautan undangan yang dikirimkan kepadamu.';

  @override
  String get joinField => 'Tautan undangan';

  @override
  String get joinAction => 'Gabung';

  @override
  String get joinDone =>
      'Kamu sudah bergabung. Dokumennya sebentar lagi muncul di pustakamu.';

  @override
  String get plusBenefitCloud => 'Salinan cloud di semua perangkatmu';

  @override
  String get plusBenefitCloudDetail =>
      'Dokumenmu, lengkap dengan PDF, gambar, dan rekaman, sinkron di mana saja';

  @override
  String get plusBenefitShare => 'Bagikan lewat tautan';

  @override
  String get plusBenefitShareDetail =>
      'Undang orang untuk melihat atau mengedit; mereka bergabung gratis';

  @override
  String get aiBarLabel => 'AI';

  @override
  String get aiBarTooltip => 'Tanya AI';

  @override
  String plusGet(String plan) {
    return 'Dapatkan $plan';
  }

  @override
  String get settingsHelpSection => 'Bantuan';

  @override
  String get feedbackMenu => 'Kirim masukan';

  @override
  String get feedbackTitle => 'Kirim masukan';

  @override
  String get feedbackKindLabel => 'Tentang apa?';

  @override
  String get feedbackKindBug => 'Bug';

  @override
  String get feedbackKindIdea => 'Ide';

  @override
  String get feedbackKindOther => 'Lainnya';

  @override
  String get feedbackTextLabel => 'Pesanmu';

  @override
  String get feedbackPlaceholderBug =>
      'Apa yang terjadi, dan apa yang kamu harapkan?';

  @override
  String get feedbackPlaceholderIdea => 'Apa yang ingin bisa kamu lakukan?';

  @override
  String get feedbackPlaceholderOther => 'Ceritakan apa saja.';

  @override
  String get feedbackSentAlong =>
      'Dikirim bersama pesanmu: versi aplikasi, platform, dan bahasa. Tidak ada data lain tentangmu.';

  @override
  String get feedbackSentAlongSignedIn =>
      'Dikirim bersama pesanmu: versi aplikasi, platform, bahasa, dan akunmu, supaya kami tahu itu darimu.';

  @override
  String get feedbackSend => 'Kirim';

  @override
  String get feedbackRetry => 'Coba lagi';

  @override
  String get feedbackThanks => 'Terima kasih! Kami membaca setiap pesan.';

  @override
  String get feedbackErrorSlowDown =>
      'Kamu mengirim beberapa pesan dalam waktu singkat. Coba lagi nanti.';

  @override
  String get feedbackErrorNetwork =>
      'Server tidak dapat dihubungi. Periksa koneksimu lalu coba lagi.';

  @override
  String get feedbackErrorUnavailable =>
      'Pesan belum bisa dikirim. Coba lagi sebentar lagi.';

  @override
  String get feedbackErrorText => 'Pesannya kosong atau terlalu panjang.';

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
    return 'Hemat $percent%';
  }

  @override
  String plusPerMonthEquivalent(String price) {
    return 'Setara $price per bulan';
  }

  @override
  String plusStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Coba gratis $days hari',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenYearly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Gratis $days hari, lalu $price per tahun. Batalkan kapan saja.',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenMonthly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Gratis $days hari, lalu $price per bulan. Batalkan kapan saja.',
    );
    return '$_temp0';
  }

  @override
  String get plusLifetimeNote => 'Sekali bayar. Milikmu selamanya.';

  @override
  String get plusTermsOfUse => 'Ketentuan penggunaan';

  @override
  String get plusPrivacyPolicy => 'Kebijakan privasi';

  @override
  String plusReasonCloud(String plan) {
    return 'Cadangan cloud termasuk dalam $plan';
  }

  @override
  String get welcomeSkip => 'Lewati';

  @override
  String get welcomeNext => 'Lanjut';

  @override
  String get welcomeStart => 'Mulai';

  @override
  String welcomePageOf(int page, int count) {
    return 'Halaman $page dari $count';
  }

  @override
  String get welcomeToolsTitle =>
      'Catatan, papan tulis, dan diagram di satu tempat';

  @override
  String get welcomeToolsBody =>
      'Buku catatan tulis tangan, papan tulis bebas, dan diagram teknik, dalam satu aplikasi.';

  @override
  String get welcomeYoursTitle => 'Dokumenmu adalah milikmu';

  @override
  String get welcomeYoursUnlimited => 'Tanpa batas dan gratis di perangkat ini';

  @override
  String get welcomeYoursExport => 'Termasuk PDF dan semua ekspor';

  @override
  String get welcomeYoursNoAccount => 'Tidak perlu akun';

  @override
  String welcomePlusTitleTrial(String plan) {
    return 'Coba $plan gratis';
  }

  @override
  String welcomePlusTitle(String plan) {
    return 'Ada lebih banyak dengan $plan';
  }

  @override
  String get welcomePlusTemplates => 'Templat, kertas, dan sampul';

  @override
  String get welcomePlusNote => 'Ini opsional. Yang lainnya tetap gratis.';

  @override
  String get welcomeSeePlan => 'Lihat paket';

  @override
  String get welcomeContinueFree => 'Lanjut gratis';

  @override
  String backupNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dokumenmu hanya ada di perangkat ini',
    );
    return '$_temp0';
  }

  @override
  String get backupNudgeBody =>
      'Simpan salinan gratis semuanya dalam satu file, tanpa akun.';

  @override
  String backupNudgeCloud(String plan) {
    return 'Salinan cloud dengan $plan';
  }

  @override
  String get backupNudgeDismiss => 'Jangan tampilkan lagi';

  @override
  String get cmdExportVideo => 'Video…';

  @override
  String get videoTitle => 'Ekspor video';

  @override
  String get videoFormat => 'Format';

  @override
  String get videoFormatVertical => 'Vertikal';

  @override
  String get videoFormatHorizontal => 'Horizontal';

  @override
  String get videoFormatSquare => 'Persegi';

  @override
  String get videoLength => 'Durasi';

  @override
  String videoSeconds(int count) {
    return '$count dtk';
  }

  @override
  String videoMinutes(int count) {
    return '$count mnt';
  }

  @override
  String get videoHand => 'Tangan';

  @override
  String get videoHandHand => 'Tangan';

  @override
  String get videoHandPen => 'Pena saja';

  @override
  String get videoHandNone => 'Tidak ada';

  @override
  String videoWatermark(String app) {
    return 'Dibuat dengan $app';
  }

  @override
  String videoFreeNote(int seconds, String mark, String plan) {
    return 'Video gratis: hingga $seconds dtk dalam 720p, di papan putih, dengan tulisan kecil “$mark”. Coba semuanya di pratinjau; $plan membuatnya dalam 1080p tanpa tulisan itu.';
  }

  @override
  String get videoEmpty =>
      'Halaman ini kosong, jadi belum ada yang bisa digambar.';

  @override
  String get videoMake => 'Buat video';

  @override
  String videoWorking(int percent) {
    return 'Membuat video… $percent %';
  }

  @override
  String get videoDone => 'Videomu sudah siap.';

  @override
  String get videoShare => 'Bagikan';

  @override
  String get videoSave => 'Simpan…';

  @override
  String get videoSaveToPhotos => 'Simpan ke Foto';

  @override
  String get videoSavedToPhotos => 'Disimpan ke Foto.';

  @override
  String get videoPhotosFailed =>
      'Video tidak dapat disimpan ke Foto. Pastikan aplikasi boleh menambahkan foto di Pengaturan.';

  @override
  String get videoFailed => 'Video tidak dapat dibuat di perangkat ini.';

  @override
  String get videoRetry => 'Coba lagi';

  @override
  String get videoBoard => 'Papan';

  @override
  String get videoBoardWhite => 'Papan putih';

  @override
  String get videoBoardChalk => 'Papan kapur';

  @override
  String get videoBoardGlass => 'Kaca';

  @override
  String get videoBoardGreen => 'Layar hijau';

  @override
  String get videoBoardGreenHint =>
      'Latar hijau polos, untuk menaruh gambar di atas rekaman lain di editormu.';

  @override
  String get videoTool => 'Alat';

  @override
  String get videoToolPen => 'Pena';

  @override
  String get videoToolMarker => 'Spidol';

  @override
  String get videoToolChalk => 'Kapur';

  @override
  String get videoToolPencil => 'Pensil';

  @override
  String get videoSkin => 'Warna kulit';

  @override
  String videoSkinTone(int number) {
    return 'Warna kulit $number';
  }

  @override
  String get videoSleeve => 'Lengan baju';

  @override
  String videoSleeveColor(int number) {
    return 'Lengan baju $number';
  }

  @override
  String get videoSleeveNone => 'Tanpa lengan baju';

  @override
  String get videoLeftHanded => 'Tangan kiri';

  @override
  String get videoPages => 'Halaman';

  @override
  String get videoPagesCurrent => 'Halaman ini';

  @override
  String get videoPagesAll => 'Semua halaman';

  @override
  String get videoClean => 'Hapus tanda air';

  @override
  String get videoPlanChalk => 'Videomu dengan papan kapur dan tanpa tanda air';

  @override
  String get videoPlanGlass => 'Videomu dengan papan kaca dan tanpa tanda air';

  @override
  String get videoPlanGreen => 'Videomu dengan layar hijau dan tanpa tanda air';

  @override
  String get videoPlanHand =>
      'Videomu dengan tangan pilihanmu dan tanpa tanda air';

  @override
  String get videoPlanPages =>
      'Videomu dengan semua halaman dan tanpa tanda air';

  @override
  String videoPlanLength(String length) {
    return 'Videomu berdurasi $length tanpa tanda air';
  }

  @override
  String get videoPlanClean => 'Videomu dalam 1080p tanpa tanda air';

  @override
  String get videoPlanFree => 'Buat dengan opsi gratis';

  @override
  String get videoKeepEditing =>
      'Lanjutkan mengedit di CapCut atau editor lain';

  @override
  String get videoAgain => 'Ubah opsi';

  @override
  String plusReasonVideo(String plan) {
    return 'Semua papan dan tangan, video lebih panjang, dan tanpa tanda air termasuk dalam $plan';
  }

  @override
  String get plusBenefitVideo => 'Video sesukamu, tanpa tanda air';

  @override
  String get plusBenefitVideoDetail =>
      'Papan kapur, kaca, dan layar hijau, semua tangan, semua halaman, hingga 3 mnt dalam 1080p';

  @override
  String get settingsDeviceAccount => 'Akun di perangkat ini';

  @override
  String settingsDeviceAccountDetail(String plan) {
    return 'Tambahkan email untuk memakai $plan di perangkatmu yang lain';
  }

  @override
  String get settingsDeviceAccountAddEmail => 'Tambahkan email';

  @override
  String settingsDeviceAccountFooter(String plan) {
    return 'Jika kamu masuk ke akun yang sudah ada, ketuk Pulihkan pembelian di sana untuk membawa $plan bersamamu.';
  }

  @override
  String get accountDeleteBodyDevice =>
      'Akun di perangkat ini, proyekmu di cloud, file di dalamnya, dan tempatmu di proyek yang dibagikan kepadamu dihapus permanen. Dokumen di perangkat ini tidak disentuh.';

  @override
  String get settingsPlusDetailAi =>
      'AI yang menggambar, semua kertas dan templat, dan lainnya';

  @override
  String get settingsPlusDetail => 'Semua kertas, sampul, templat, dan lainnya';

  @override
  String plusWelcomeTitle(String plan) {
    return 'Selamat datang di $plan';
  }

  @override
  String get plusWelcomeBody => 'Semua ini sekarang terbuka untukmu.';

  @override
  String get plusWelcomeStart => 'Mulai';

  @override
  String get plusTryIt => 'Coba';

  @override
  String plusOwnedTitle(String plan) {
    return '$plan milikmu';
  }

  @override
  String get plusOwnedManage => 'Kelola langganan';

  @override
  String get plusOwnedOpenPage => 'Buka halaman langganan';

  @override
  String get plusOwnedRenews =>
      'Langgananmu diperpanjang otomatis. Ubah atau batalkan kapan saja.';

  @override
  String get plusOwnedLifetime => 'Milikmu seumur hidup, tanpa perpanjangan.';

  @override
  String get settingsPlusOwnedDetail => 'Semuanya terbuka';

  @override
  String packDownloadUsageBy(String owner) {
    return 'Kata $owner tentang ikon ini';
  }

  @override
  String packDownloadOwnerPage(String owner) {
    return 'Buka halaman $owner';
  }

  @override
  String get packDownloadAdd => 'Unduh dan tambahkan';

  @override
  String get packDownloadUpdate => 'Unduh dan perbarui';

  @override
  String packDownloadFrom(String owner) {
    return 'Zip dikirim langsung dari $owner ke perangkat ini dan dihapus setelah pustaka selesai dibuat.';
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

    return 'Mengunduh… $doneString dari $totalString MB';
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

    return 'Mengunduh zip $file dari $files… $doneString dari $totalString MB';
  }

  @override
  String packDownloadProgressNoSize(double done) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);

    return 'Mengunduh… $doneString MB';
  }

  @override
  String get packDownloadCancel => 'Batal';

  @override
  String get packDownloadCancelled =>
      'Unduhan dihentikan. Tidak ada yang ditambahkan.';

  @override
  String packDownloadFailed(String owner) {
    return 'Tidak dapat mengunduh dari $owner, atau unduhannya terputus. Periksa koneksi lalu coba lagi.';
  }

  @override
  String packDownloadUnexpected(String owner) {
    return 'Yang diterima dari $owner bukan unduhan ikonnya; mungkin sudah dipindahkan. Buka halamannya, unduh zipnya, lalu pakai “Saya sudah punya zipnya”.';
  }

  @override
  String get packDownloadHaveZip => 'Saya sudah punya zipnya';

  @override
  String get accountContinueApple => 'Lanjutkan dengan Apple';

  @override
  String get accountContinueGoogle => 'Lanjutkan dengan Google';

  @override
  String get accountContinueEmail => 'Lanjutkan dengan email';

  @override
  String get accountSocialEmailTaken =>
      'Email ini sudah punya akun. Lanjutkan dengan email dan masuk dengan kata sandinya.';

  @override
  String accountSocialFailed(String provider) {
    return 'Tidak dapat masuk dengan $provider. Coba lagi.';
  }

  @override
  String plusWebBody(String plan, String app) {
    return '$plan dibeli di aplikasi $app untuk ponsel, tablet, atau komputer. Masuk di sini dengan akun yang sama, dan paketmu juga berlaku di browser.';
  }

  @override
  String get plusWebSignIn => 'Sudah berlangganan? Masuk';

  @override
  String get plusWebCheck => 'Periksa paket saya lagi';

  @override
  String plusWebNotYet(String plan) {
    return 'Akun ini belum punya $plan.';
  }

  @override
  String get plusWebPricing => 'Paket dan harga';

  @override
  String get plusWebDownload => 'Unduh aplikasi';

  @override
  String get accountStaySignedIn => 'Tetap masuk di browser ini';

  @override
  String get accountStaySignedInHint =>
      'Matikan di komputer bersama: menutup tab akan mengeluarkanmu dari akun.';

  @override
  String tabElsewhereTitle(String app) {
    return '$app terbuka di tab lain';
  }

  @override
  String get tabElsewhereBody =>
      'Dokumenmu disimpan di browser ini, dan hanya satu tab yang bekerja pada satu waktu agar tidak ada yang tertimpa.';

  @override
  String tabElsewhereUseHere(String app) {
    return 'Pakai $app di sini';
  }

  @override
  String get cmdInsertMermaid => 'Diagram dari Mermaid…';

  @override
  String get mermaidTitle => 'Diagram dari Mermaid';

  @override
  String get mermaidFieldLabel => 'Teks Mermaid';

  @override
  String get mermaidFieldHint =>
      'flowchart TD\n  A[Mulai] --> B(Periksa)\n  B -->|OK| C[Selesai]';

  @override
  String get mermaidPaste => 'Tempel';

  @override
  String get mermaidInsert => 'Sisipkan diagram';

  @override
  String mermaidElements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elemen',
    );
    return '$_temp0';
  }

  @override
  String mermaidLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count penghubung',
      zero: 'tanpa penghubung',
    );
    return '$_temp0';
  }

  @override
  String mermaidReady(String elements, String links) {
    return '$elements, $links. Semuanya menjadi bentuk yang bisa kamu pindahkan dan edit.';
  }

  @override
  String mermaidNotDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baris ini tidak akan masuk ke gambar:',
    );
    return '$_temp0';
  }

  @override
  String mermaidNotDrawnLine(int line, String text) {
    return 'Baris $line: $text';
  }

  @override
  String mermaidNotDrawnMore(int count) {
    return 'dan $count lagi';
  }

  @override
  String get mermaidNote =>
      'Dibaca di perangkat ini: tanpa akun, tanpa paket, tanpa internet. Flowchart serta diagram status, sekuens, kelas, dan entitas.';

  @override
  String mermaidTooLong(int max) {
    return 'Teks terlalu panjang: batasnya $max karakter.';
  }

  @override
  String mermaidUnsupportedKind(String kind) {
    return 'Diagram “$kind” belum didukung. Yang didukung adalah flowchart serta diagram status, sekuens, kelas, dan entitas.';
  }

  @override
  String get mermaidNoHeader =>
      'Mulai dengan jenis diagram: “flowchart TD”, “stateDiagram-v2”, “sequenceDiagram”, “classDiagram”, atau “erDiagram”.';

  @override
  String mermaidSyntax(int line, String part) {
    return 'Baris $line: tidak dipahami: “$part”.';
  }

  @override
  String mermaidUnsupported(int line) {
    return 'Baris $line: bagian Mermaid ini belum didukung.';
  }

  @override
  String mermaidGroupLink(int line, String name) {
    return 'Baris $line: penghubung ke seluruh “$name” tidak didukung. Hubungkan ke salah satu elemen di dalamnya.';
  }

  @override
  String mermaidUnclosed(int line, String name) {
    return 'Baris $line: “$name” tidak pernah ditutup.';
  }

  @override
  String mermaidTooMany(int nodes, int links) {
    return 'Terlalu besar: maksimal $nodes elemen dan $links penghubung.';
  }

  @override
  String get mermaidNoNodes => 'Belum ada yang bisa digambar.';
}
