// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppL10nTr extends AppL10n {
  AppL10nTr([String locale = 'tr']) : super(locale);

  @override
  String get homeBoardHint => 'Yapışkan notlar';

  @override
  String get homeDiagramHint => 'Akış şeması, UML';

  @override
  String get homeSketchHint => 'Serbest çizim';

  @override
  String get homeNotebookHint => 'El yazısı notlar';

  @override
  String get homeTemplates => 'Şablonla başla';

  @override
  String get homeRecent => 'Son belgeler';

  @override
  String get homeFavorites => 'Favoriler';

  @override
  String get homeTrash => 'Çöp sepeti';

  @override
  String get homeEmpty =>
      'İlk belgenizi oluşturmak için yukarıdan bir kart seçin.';

  @override
  String get homeSearch => 'Belgelerde ara';

  @override
  String homeNoMatch(String query) {
    return '“$query” ile eşleşen bir şey yok.';
  }

  @override
  String get homeInside => 'Belgelerinizin içinde';

  @override
  String get homeInsideReading => 'Belgelerinizin içinde aranıyor…';

  @override
  String get homeInsideHandwriting => 'El yazın hâlâ okunuyor…';

  @override
  String homeInsideMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sayfa daha',
    );
    return '$_temp0';
  }

  @override
  String homeTrashNote(int days) {
    return 'Çöp sepetindeki belgeler $days gün sonra silinir.';
  }

  @override
  String get homeTrashEmpty => 'Çöp sepeti boş.';

  @override
  String get homeBack => 'Belgelere dön';

  @override
  String get homeQuickPage => 'Hızlı sayfa';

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
    return 'Şimdi bir şey oluşturun, $name dersine eklensin.';
  }

  @override
  String get homeSubjects => 'Dersler';

  @override
  String get homeAllDocuments => 'Tümü';

  @override
  String get subjectAdd => 'Ders ekle';

  @override
  String get subjectNewTitle => 'Yeni ders';

  @override
  String get subjectEditTitle => 'Dersi düzenle';

  @override
  String get subjectNameLabel => 'Ad';

  @override
  String get subjectNameHint => 'Matematik, Tarih, Kimya…';

  @override
  String get subjectColorLabel => 'Renk';

  @override
  String get subjectIconLabel => 'Simge';

  @override
  String get subjectCreate => 'Ekle';

  @override
  String get subjectSave => 'Kaydet';

  @override
  String get subjectRename => 'Adını değiştir…';

  @override
  String get subjectRecolor => 'Rengi değiştir…';

  @override
  String get subjectChangeIcon => 'Simgeyi değiştir…';

  @override
  String get subjectDelete => 'Dersi sil…';

  @override
  String subjectDeleteTitle(String name) {
    return '“$name” silinsin mi?';
  }

  @override
  String get subjectDeleteBody => 'Belgeleri silinmez, Tümü altında kalır.';

  @override
  String get subjectDeleteAction => 'Sil';

  @override
  String get subjectIconBook => 'Okuma';

  @override
  String get subjectIconCalculator => 'Matematik';

  @override
  String get subjectIconFlask => 'Kimya';

  @override
  String get subjectIconAtom => 'Fizik';

  @override
  String get subjectIconLeaf => 'Biyoloji';

  @override
  String get subjectIconGlobe => 'Coğrafya';

  @override
  String get subjectIconLandmark => 'Tarih';

  @override
  String get subjectIconLanguages => 'Diller';

  @override
  String get subjectIconPalette => 'Resim';

  @override
  String get subjectIconMusic => 'Müzik';

  @override
  String get subjectIconCode => 'Bilişim';

  @override
  String get subjectIconDumbbell => 'Spor';

  @override
  String get entryMoveToSubject => 'Derse taşı';

  @override
  String get entryNoSubject => 'Ders yok';

  @override
  String get entryNewSubject => 'Yeni ders…';

  @override
  String get entryOpen => 'Aç';

  @override
  String get entryRename => 'Adını değiştir…';

  @override
  String get entryDuplicate => 'Çoğalt';

  @override
  String get entryFavorite => 'Favorilere ekle';

  @override
  String get entryUnfavorite => 'Favorilerden çıkar';

  @override
  String get entryTrash => 'Çöp sepetine taşı';

  @override
  String get entryRestore => 'Geri yükle';

  @override
  String get entryDelete => 'Kalıcı olarak sil';

  @override
  String get entryActions => 'Diğer işlemler';

  @override
  String get editedJustNow => 'Az önce düzenlendi';

  @override
  String editedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dakika önce',
      one: '1 dakika önce',
    );
    return '$_temp0 düzenlendi';
  }

  @override
  String editedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saat önce',
      one: '1 saat önce',
    );
    return '$_temp0 düzenlendi';
  }

  @override
  String get editedYesterday => 'Dün düzenlendi';

  @override
  String editedOn(String date) {
    return 'Düzenlenme: $date';
  }

  @override
  String get untitled => 'Adsız';

  @override
  String copyOf(String title) {
    return '$title kopyası';
  }

  @override
  String get defaultPageName => 'Sayfa 1';

  @override
  String get defaultLayerName => 'Katman 1';

  @override
  String get cmdNew => 'Yeni';

  @override
  String get cmdOpen => 'Aç…';

  @override
  String get cmdSave => 'Kaydet';

  @override
  String get cmdSaveAs => 'Farklı kaydet…';

  @override
  String get cmdClose => 'Kapat';

  @override
  String get cmdImportDrawio => 'draw.io içe aktar…';

  @override
  String get cmdImportPdf => 'PDF içe aktar…';

  @override
  String get cmdVersions => 'Önceki sürümler';

  @override
  String get versionsEmpty =>
      'Siz çalıştıkça bu belgenin önceki sürümleri burada görünür.';

  @override
  String get versionsFooter =>
      'Yalnızca bu cihazda saklanır. Yer kalmayınca önce en eskiler silinir.';

  @override
  String versionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sayfa',
    );
    return '$_temp0';
  }

  @override
  String get versionRestoreMessage =>
      'Geri döndüğünüzde belgenin şimdiki hâli bu listede kalır.';

  @override
  String get versionRestore => 'Bu sürüme dön';

  @override
  String get versionOpenCopy => 'Kopya olarak aç';

  @override
  String get versionFailed => 'Bu sürüm açılamadı. Belge değişmedi.';

  @override
  String get cmdFind => 'Bul…';

  @override
  String get cmdPresent => 'Sun';

  @override
  String importedPageName(int number) {
    return 'Sayfa $number';
  }

  @override
  String get cmdInsertImage => 'Resim…';

  @override
  String get cmdHome => 'Ana sayfa';

  @override
  String get cmdSettings => 'Ayarlar…';

  @override
  String cmdAbout(String appName) {
    return '$appName hakkında';
  }

  @override
  String get menuFile => 'Dosya';

  @override
  String get menuEdit => 'Düzen';

  @override
  String get menuInsert => 'Ekle';

  @override
  String get menuArrange => 'Yerleştir';

  @override
  String get menuView => 'Görüntü';

  @override
  String get menuWindow => 'Pencere';

  @override
  String get menuHelp => 'Yardım';

  @override
  String get menuOpenRecent => 'Son kullanılanı aç';

  @override
  String get menuNoRecent => 'Son kullanılan dosya yok';

  @override
  String get menuExport => 'Dışa aktar';

  @override
  String get exportEditable => 'Formea’da düzenlenebilir';

  @override
  String get exportEditableDetail =>
      'Belgeyi de resmin içinde saklar; üstü kapatılanlar dahil.';

  @override
  String get exportDrawioDetail =>
      'Tüm sayfalar, orada düzenlemeye devam edin. El yazısı resim olarak gider.';

  @override
  String get menuButton => 'Menü';

  @override
  String tabClose(String title) {
    return 'Kapat: $title';
  }

  @override
  String get tabUnsaved => 'Henüz kaydedilmedi';

  @override
  String get statusSaving => 'Kaydediliyor…';

  @override
  String bannerSaveFailed(String title) {
    return '“$title” kaydedilemedi. Değişiklikleriniz hâlâ burada.';
  }

  @override
  String get bannerRetry => 'Yeniden dene';

  @override
  String get bannerSaveCopy => 'Kopyasını kaydet…';

  @override
  String get renameTitle => 'Adını değiştir';

  @override
  String get renameLabel => 'Başlık';

  @override
  String get renameConfirm => 'Değiştir';

  @override
  String get dialogCancel => 'Vazgeç';

  @override
  String get deleteForeverTitle => 'Kalıcı olarak silinsin mi?';

  @override
  String deleteForeverBody(String name) {
    return '“$name” silinecek ve geri getirilemeyecek.';
  }

  @override
  String get deleteForeverAction => 'Sil';

  @override
  String get importTitle => 'draw.io dosyası içe aktarılsın mı?';

  @override
  String importBody(String name) {
    return '“$name” bir draw.io diyagramı. Yeni belge olarak içe aktarılsın mı?';
  }

  @override
  String get importAction => 'İçe aktar';

  @override
  String get importWarningsTitle => 'Farklılıklarla içe aktarıldı';

  @override
  String get importKeptNote =>
      'Değiştirmedikleriniz, burada görünmeyenler dahil, draw.io’ya olduğu gibi geri döner.';

  @override
  String get importWarningsIntro => 'Bazı öğeler aslından farklı görünüyor:';

  @override
  String get importWarningsOk => 'Tamam';

  @override
  String importSummaryTitle(int imported, int total) {
    return '$total dosyadan $imported tanesi içe aktarıldı';
  }

  @override
  String get importSummaryWhere => 'İçe aktarılanlar kitaplığınızda.';

  @override
  String get warnUnknownShape =>
      'Karşılığı olmayan, dikdörtgen olarak çizilen şekiller';

  @override
  String get warnApproximatedShape => 'En yakın karşılığıyla çizilen şekiller';

  @override
  String get warnUnsupportedStyle => 'Sadeleştirilen stil ayarları';

  @override
  String get warnUnsupportedArrow => 'En yakınıyla değiştirilen ok uçları';

  @override
  String get warnUnresolvedEndpoint => 'Boşta kalan bağlayıcı uçları';

  @override
  String get warnDroppedLink =>
      'Web adresi olmadığı için burada açılmayan bağlantılar';

  @override
  String get warnExternalImage => 'Yer tutucu olarak bırakılan web resimleri';

  @override
  String get warnUnreadableImage => 'Okunamayan resimler';

  @override
  String get warnMisplacedCell => 'İlk katmana taşınan öğeler';

  @override
  String get warnDroppedContent => 'Burada gösterilmeyen içerik';

  @override
  String get warnHiddenContent =>
      'Özgün dosyada gizli: gizli kalır, ama gönderdiğiniz kopyalarda yer alır';

  @override
  String get warnUnreadablePage =>
      'Okunamayan, boş olarak içe aktarılan sayfalar';

  @override
  String openLinkTitle(String site) {
    return '$site tarayıcıda açılsın mı?';
  }

  @override
  String get openLinkAction => 'Aç';

  @override
  String get warnMissingIcons =>
      'Kitaplığı eklenene kadar kutu olarak görünen simgeler';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get themeSystem => 'Sistemle aynı';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get languageSystem => 'Sistemle aynı';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get settingsNewDocuments => 'Yeni belge türü';

  @override
  String get settingsPen => 'Yalnızca kalemle çiz';

  @override
  String get settingsPenHint =>
      'Kalem kullanılırken parmaklar çizmez, panoyu kaydırır ve öğe seçer.';

  @override
  String get settingsRest => 'Yazarken elini dayama';

  @override
  String get settingsRestHint =>
      'Parmak ya da pilsiz kalem için. Kalem veya silgi seçiliyken yalnızca tek dokunuş sayılır, bu yüzden eliniz ekranda durabilir. Sayfayı kaydırmak için önce Seç aracını seçin.';

  @override
  String get settingsHold => 'Çiz ve basılı tut';

  @override
  String get settingsHoldHint =>
      'Çizginin sonunda biraz durun; elle çizilen çizgi veya şekil düzgün hale gelir.';

  @override
  String get settingsScribble => 'Karalayarak sil';

  @override
  String get settingsScribbleHint =>
      'Kalemi yazdığınızın üzerinde ileri geri gezdirin, silinir. Kurşun kalem ve fosforlu kalem hiçbir zaman silmez.';

  @override
  String get backupSection => 'Yedekleme';

  @override
  String get backupAll => 'Her şeyi yedekle…';

  @override
  String get backupRestore => 'Yedeği geri yükle…';

  @override
  String get backupHint =>
      'Tüm belgeler, istediğiniz yerde saklayacağınız tek bir dosyada. Ücretsiz ve hesapsız. Geri yükleme yalnızca ekler: buradaki hiçbir şey değiştirilmez veya silinmez. Önceki sürümler dahil değildir.';

  @override
  String get backupBusy => 'Sürüyor…';

  @override
  String get backupDone => 'Yedek kaydedildi';

  @override
  String backupCount(int count) {
    return 'Yedekteki belgeler: $count';
  }

  @override
  String backupLeftOut(int count) {
    return 'Okunamadığı için yedekte olmayanlar: $count';
  }

  @override
  String get restoreDone => 'Yedek geri yüklendi';

  @override
  String restoreAdded(int count) {
    return 'Eklenen belgeler: $count';
  }

  @override
  String restoreAlready(int count) {
    return 'Zaten burada olan, aynı belgeler: $count';
  }

  @override
  String restoreLeftOut(int count) {
    return 'Eklenemeyenler: $count';
  }

  @override
  String restoreNotABackup(String name) {
    return '“$name” içinde Formea belgesi yok.';
  }

  @override
  String get backupFailed =>
      'Olmadı. Boş alan olduğundan emin olup yeniden deneyin.';

  @override
  String get settingsDone => 'Bitti';

  @override
  String get aboutBody =>
      'Sonsuz bir tuvalde panolar ve diyagramlar. Hesap gerekmez: belgeleriniz bu aygıtta kalır.';

  @override
  String noticeSaveFailed(String title) {
    return '“$title” kaydedilemedi.';
  }

  @override
  String noticeNotABoardFile(String name) {
    return '“$name” bu uygulamanın açabileceği bir belge değil.';
  }

  @override
  String noticeCorruptFile(String name) {
    return '“$name” hasarlı olduğu için açılamadı.';
  }

  @override
  String noticeNeedsNewerApp(String name) {
    return '“$name” daha yeni bir sürümle oluşturulmuş. Açmak için uygulamayı güncelleyin.';
  }

  @override
  String noticeUnreadableFile(String name) {
    return '“$name” okunamadı. Taşınmış veya silinmiş olabilir.';
  }

  @override
  String noticeNotDrawio(String name) {
    return '“$name” bir draw.io diyagramı değil.';
  }

  @override
  String noticePictureOnly(String name) {
    return '“$name” yalnızca bir resim: içinde belge olmadan kaydedilmiş.';
  }

  @override
  String noticeMalformedDrawio(String name) {
    return '“$name” hasarlı olduğu için içe aktarılamadı.';
  }

  @override
  String noticeDrawioTooLarge(String name) {
    return '“$name” içe aktarılamayacak kadar büyük.';
  }

  @override
  String noticePdfUnreadable(String name) {
    return '“$name” adlı PDF açılamadı.';
  }

  @override
  String noticePdfPassword(String name) {
    return '“$name” adlı PDF parolalı. Parolayı kaldırıp yeniden içe aktarın.';
  }

  @override
  String noticePdfTooLarge(String name) {
    return '“$name” adlı PDF içe aktarılamayacak kadar büyük.';
  }

  @override
  String get noticeExported => 'Dışa aktarıldı.';

  @override
  String get noticeExportFailed => 'Dışa aktarılamadı.';

  @override
  String get noticeUndoPartial => 'Bazı değişiklikler geri alınamadı.';

  @override
  String get noticeRedoPartial => 'Bazı değişiklikler yinelenemedi.';

  @override
  String get noticeRestHand => 'Yazarken elini ekrana dayayabilirsin.';

  @override
  String get noticeRestHandAction => 'Aç';

  @override
  String get presentKeepTitle => 'Yazdıkların kalsın mı?';

  @override
  String get presentKeepVersions => 'Atarsan “Önceki sürümler” içinde kalır.';

  @override
  String get presentKeepUndo => 'Atarsan Geri al ile geri gelir.';

  @override
  String get presentKeep => 'Kalsın';

  @override
  String get presentDiscard => 'Yazdıklarımı at';

  @override
  String outsideUnsupported(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe eklenemedi.',
      one: '1 öğe eklenemedi.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnreadableImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resim okunamadı.',
      one: '1 resim okunamadı.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnconvertedImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resim bu aygıtın dönüştüremediği bir biçimde.',
      one: '1 resim bu aygıtın dönüştüremediği bir biçimde.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideImageTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resim çok büyük.',
      one: '1 resim çok büyük.',
    );
    return '$_temp0';
  }

  @override
  String get outsidePasteTooLarge =>
      'Bir seferde eklemek için çok fazlaydı; bir kısmı dışarıda kaldı.';

  @override
  String outsideTooManyPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resim eklenmedi: bir seferde çok fazla.',
      one: '1 resim eklenmedi: bir seferde çok fazla.',
    );
    return '$_temp0';
  }

  @override
  String get outsideTextTruncated => 'Metin çok uzundu ve kısaltıldı.';

  @override
  String get outsideNewerClipboard =>
      'Bu içerik daha yeni bir sürümden kopyalanmış, buraya yapıştırılamaz.';

  @override
  String outsideFailed(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe uygulamadaki bir sorun nedeniyle eklenemedi.',
      one: '1 öğe uygulamadaki bir sorun nedeniyle eklenemedi.',
    );
    return '$_temp0 $detail';
  }

  @override
  String get tplClassDiagram => 'Sınıf diyagramı';

  @override
  String get tplSequence => 'Sıra diyagramı';

  @override
  String get tplFlowchart => 'Akış şeması';

  @override
  String get tplClientServer => 'İstemci ve sunucu';

  @override
  String get tplErModel => 'Veri modeli';

  @override
  String get tplNetwork => 'Ağ';

  @override
  String get tplCircuit => 'Devre';

  @override
  String get tplBrainstorm => 'Beyin fırtınası';

  @override
  String get tplKanban => 'Görev panosu';

  @override
  String get tplRetrospective => 'Retrospektif';

  @override
  String get tplClassEntity => 'Varlık';

  @override
  String get tplClassEntityBody => '+ id: Id\n+ olusturma: Tarih';

  @override
  String get tplClassUser => 'Kullanıcı';

  @override
  String get tplClassUserBody =>
      '+ ad: Metin\n+ eposta: Metin\n---\n+ siparisVer()';

  @override
  String get tplClassOrder => 'Sipariş';

  @override
  String get tplClassOrderBody =>
      '+ toplam: Sayi\n+ durum: Metin\n---\n+ ode()';

  @override
  String get tplClassPlaces => 'verir';

  @override
  String get tplSeqUser => 'Kullanıcı';

  @override
  String get tplSeqApp => 'Uygulama';

  @override
  String get tplSeqServer => 'Sunucu';

  @override
  String get tplSeqRequest => 'Listeyi aç';

  @override
  String get tplSeqQuery => 'Öğeleri getir';

  @override
  String get tplSeqResult => 'Öğeler';

  @override
  String get tplSeqResponse => 'Listeyi göster';

  @override
  String get tplFlowStart => 'Başla';

  @override
  String get tplFlowStep => 'İşi yap';

  @override
  String get tplFlowCheck => 'Doğru mu?';

  @override
  String get tplFlowFix => 'Düzelt';

  @override
  String get tplFlowEnd => 'Bitti';

  @override
  String get tplYes => 'Evet';

  @override
  String get tplNo => 'Hayır';

  @override
  String get tplCsClient => 'İstemci';

  @override
  String get tplCsBalancer => 'Yük dengeleyici';

  @override
  String get tplCsServer => 'Sunucu';

  @override
  String get tplCsCache => 'Önbellek';

  @override
  String get tplCsDatabase => 'Veritabanı';

  @override
  String get tplErCustomer => 'Müşteri';

  @override
  String get tplErCustomerBody => 'PK id\nad\neposta';

  @override
  String get tplErOrder => 'Sipariş';

  @override
  String get tplErOrderBody => 'PK id\nFK musteri_id\ntoplam';

  @override
  String get tplErPlaces => 'verir';

  @override
  String get tplNetInternet => 'İnternet';

  @override
  String get tplNetFirewall => 'Güvenlik duvarı';

  @override
  String get tplNetRouter => 'Yönlendirici';

  @override
  String get tplNetSwitch => 'Anahtar';

  @override
  String get tplNetServer => 'Sunucu';

  @override
  String get tplNetLaptop => 'Dizüstü';

  @override
  String get tplBrainTopic => 'Ana konu';

  @override
  String tplBrainIdea(int n) {
    return 'Fikir $n';
  }

  @override
  String get tplKanbanTodo => 'Yapılacak';

  @override
  String get tplKanbanDoing => 'Yapılıyor';

  @override
  String get tplKanbanDone => 'Bitti';

  @override
  String tplKanbanTask(int n) {
    return 'Görev $n';
  }

  @override
  String get tplRetroWell => 'İyi gidenler';

  @override
  String get tplRetroImprove => 'Geliştirilecekler';

  @override
  String get tplRetroActions => 'Aksiyonlar';

  @override
  String get tplRetroNote => 'Not ekle';

  @override
  String get libManagerTitle => 'Şekil kitaplıkları';

  @override
  String libManagerShapes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString şekil',
      one: '1 şekil',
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
      other: '$countString simge',
      one: '1 simge',
    );
    return '$_temp0';
  }

  @override
  String libManagerRelease(String release) {
    return 'Sürüm: $release';
  }

  @override
  String get libManagerAddHeading => 'Resmî indirmeden kitaplık ekle';

  @override
  String get libManagerAddIntro =>
      'Bu simge setleri, sahibinin yayımladığı zip dosyasından bu aygıtta oluşturulur.';

  @override
  String get libManagerAdd => 'Ekle…';

  @override
  String get libManagerUpdate => 'Güncelle…';

  @override
  String get libManagerRemove => 'Kaldır';

  @override
  String libManagerRemoveTitle(String name) {
    return '$name kaldırılsın mı?';
  }

  @override
  String get libManagerRemoveBody =>
      'Simgeleri şekiller panelinden çıkar. Bunları kullanan belgeler, siz yeniden ekleyene kadar yer tutucu gösterir.';

  @override
  String libManagerRemoveFailed(String name) {
    return '$name kaldırılamadı.';
  }

  @override
  String packImportTitle(String name) {
    return 'Ekle: $name';
  }

  @override
  String packUpdateTitle(String name) {
    return 'Güncelle: $name';
  }

  @override
  String get packImportStepDownload =>
      'Simge paketini sahibinin web sitesinden indirin.';

  @override
  String get packImportOpenPage => 'İndirme sayfasını aç';

  @override
  String get packImportCopyAddress => 'Adresi kopyala';

  @override
  String get packImportCopied => 'Adres kopyalandı';

  @override
  String get packImportOpenFailed =>
      'Tarayıcı açılamadı. Adresi kopyalayıp kendiniz açın.';

  @override
  String get packImportStepChoose =>
      'İndirdiğiniz zip dosyasını seçin. Simgeler birden fazla zip dosyasındaysa hepsini birlikte seçin.';

  @override
  String get packImportChoose => 'Zip dosyalarını seç…';

  @override
  String get packImportBuilding => 'Kitaplık oluşturuluyor…';

  @override
  String packImportAdded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Şekiller paneline $countString simge eklendi.',
      one: 'Şekiller paneline 1 simge eklendi.',
    );
    return '$_temp0';
  }

  @override
  String packImportNotThisDownload(String name) {
    return 'Bu dosyalar $name simge indirmesi değil. Zip dosyasını sahibinin sayfasından seçin.';
  }

  @override
  String packImportUnreadable(String file) {
    return '“$file” okunabilen bir zip dosyası değil.';
  }

  @override
  String get packImportFailed => 'Kitaplık oluşturulamadı veya kaydedilemedi.';

  @override
  String get packImportLocal =>
      'Kitaplık bu aygıtta oluşturulur. Hiçbir şey yüklenmez.';

  @override
  String get packImportDone => 'Bitti';

  @override
  String get packImportLocalWeb =>
      'Kitaplık bu tarayıcıda oluşturulur ve burada kalır. Hiçbir şey yüklenmez.';

  @override
  String get homeTitle => 'Belgeler';

  @override
  String get homeMore => 'Diğer';

  @override
  String get homeNewTooltip => 'Yeni belge';

  @override
  String get homeAllTemplates => 'Tüm şablonlar';

  @override
  String get menuOpenDocuments => 'Açık belgeler';

  @override
  String get menuLibraries => 'Şekil kitaplıkları…';

  @override
  String get docActions => 'Belge işlemleri';

  @override
  String get dialogOk => 'Tamam';

  @override
  String get aboutLicenses => 'Lisanslar';

  @override
  String get licensesTitle => 'Lisanslar';

  @override
  String get settingsPenSection => 'Kalem';

  @override
  String plusTitle(String plan) {
    return '$plan';
  }

  @override
  String get plusHeadline => 'Her şey, sınırsız';

  @override
  String plusReasonPapers(String plan) {
    return 'Bu kağıt $plan planına dahil';
  }

  @override
  String plusReasonCovers(String plan) {
    return 'Bu kapak $plan planına dahil';
  }

  @override
  String plusReasonTemplates(String plan) {
    return 'Hazır şablonlar $plan planına dahil';
  }

  @override
  String plusReasonLibraries(String plan) {
    return 'Kitaplık içe aktarma $plan planına dahil';
  }

  @override
  String plusReasonShapes(String plan) {
    return 'Kendi şekilleriniz $plan planına dahil';
  }

  @override
  String get plusBenefitPapers => 'Tüm kağıtlar ve kapaklar';

  @override
  String get plusBenefitPapersDetail =>
      'Cornell, ajanda, müzik, mühendislik ve daha fazlası';

  @override
  String get plusBenefitTemplates => 'Hazır şablonlar';

  @override
  String get plusBenefitTemplatesDetail =>
      'Sınıf diyagramı, akış şeması, ağ, kanban ve daha fazlası';

  @override
  String get plusBenefitLibraries => 'Şekil kitaplıklarını içe aktarma';

  @override
  String get plusBenefitLibrariesDetail =>
      'Başkalarının hazırladığı kitaplıkları ekleyin veya kendi şekillerinizi yapın';

  @override
  String get plusOfferYearly => 'Yıllık';

  @override
  String get plusOfferMonthly => 'Aylık';

  @override
  String get plusOfferLifetime => 'Ömür boyu';

  @override
  String plusPriceYearly(String price) {
    return 'Yılda $price';
  }

  @override
  String plusPriceMonthly(String price) {
    return 'Ayda $price';
  }

  @override
  String plusPriceLifetime(String price) {
    return '$price, tek ödeme';
  }

  @override
  String plusTrialBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün ücretsiz',
      one: '$days gün ücretsiz',
    );
    return '$_temp0';
  }

  @override
  String get plusBuy => 'Devam';

  @override
  String get plusRestore => 'Satın alımları geri yükle';

  @override
  String get plusTerms => 'Abonelikler, siz iptal edene kadar yenilenir.';

  @override
  String get plusPreviewNote => 'Önizleme: ücret alınmaz.';

  @override
  String get plusDodoNote =>
      'Ödemeler, yetkili satıcımız (merchant of record) Dodo Payments tarafından işlenir.';

  @override
  String get plusManageEmailed =>
      'Aboneliğini yönetmen için bağlantıyı e-postayla gönderdik.';

  @override
  String get plusManageFromReceipt =>
      'Aboneliğini yönetmek için Dodo Payments makbuz e-postandaki bağlantıyı aç veya desteğe yaz.';

  @override
  String get plusUnavailable =>
      'Mağazaya şu anda ulaşılamıyor. Biraz sonra yeniden deneyin.';

  @override
  String get plusOpenCheckout => 'Ödeme sayfasını aç';

  @override
  String get plusRetry => 'Yeniden dene';

  @override
  String get plusFailed => 'Satın alma tamamlanamadı.';

  @override
  String get plusNothingToRestore =>
      'Bu hesapta daha önce yapılmış bir satın alma yok.';

  @override
  String plusActiveTitle(String plan) {
    return '$plan etkin';
  }

  @override
  String get plusActiveBody => 'Teşekkürler. Bu aygıtta her şey açık.';

  @override
  String get plusDone => 'Bitti';

  @override
  String get settingsPlanFree => 'Ücretsiz plan';

  @override
  String settingsPlanSee(String plan) {
    return '$plan planını gör';
  }

  @override
  String get audioTitle => 'Kayıtlar';

  @override
  String get audioRecord => 'Ses kaydet';

  @override
  String get audioStop => 'Kaydı durdur';

  @override
  String get audioHint => 'Ses bu sayfayla birlikte saklanır.';

  @override
  String get audioEmpty => 'Bu sayfada henüz kayıt yok.';

  @override
  String get audioPlay => 'Oynat';

  @override
  String get audioPause => 'Duraklat';

  @override
  String get audioDelete => 'Kaydı sil';

  @override
  String get audioPosition => 'Kayıttaki konum';

  @override
  String get audioDenied =>
      'Kayıt yapmak için sistem ayarlarından mikrofona izin verin.';

  @override
  String get audioUnavailable => 'Bu aygıt ses kaydedemiyor.';

  @override
  String get audioSaved => 'Kayıt bu sayfaya eklendi';

  @override
  String get pageTextTitle => 'Bu sayfanın metni';

  @override
  String get pageTextReading => 'Sayfa okunuyor…';

  @override
  String get pageTextEmpty => 'Bu sayfada metin bulunamadı.';

  @override
  String get pageTextFailed => 'Sayfa okunamadı.';

  @override
  String get pageTextRetry => 'Yeniden dene';

  @override
  String get pageTextHint =>
      'Bu aygıtta okundu. Kullanmadan önce kontrol edin.';

  @override
  String get pageTextCopy => 'Metni kopyala';

  @override
  String get pageTextCopied => 'Metin kopyalandı';

  @override
  String get cmdAiCreate => 'Yapay zekâ ile oluştur…';

  @override
  String get cmdAiOrganize => 'Yapay zekâ ile düzenle…';

  @override
  String get cmdAiComplete => 'Yapay zekâ ile tamamla…';

  @override
  String plusReasonAi(String plan) {
    return 'Belgelerinizde yapay zekâ $plan planına dahil';
  }

  @override
  String get aiDoneCreate => 'Eklendi. Kaldırmak için bir kez Geri al yeter.';

  @override
  String get aiDoneOrganize =>
      'Sayfa düzenlendi. Eski hâli için bir kez Geri al yeter.';

  @override
  String get aiDoneComplete =>
      'Metin tamamlandı. Kaldırmak için bir kez Geri al yeter.';

  @override
  String get aiDoneShape => 'Şekillerim kitaplığına eklendi.';

  @override
  String get aiShapeTitle => 'Yapay zekâ ile şekil oluştur';

  @override
  String get aiShapeAction => 'Şekli oluştur';

  @override
  String get aiShapePromptLabel => 'Şekli tarif edin';

  @override
  String get aiShapePromptHint =>
      'Santrifüj pompa, küresel vana, raf tipi sunucu, sade bir şimşek logosu…';

  @override
  String get aiShapeNameLabel => 'Ad';

  @override
  String get aiShapeAdd => 'Şekillerime ekle';

  @override
  String get aiShapeAddInsert => 'Ekle ve yerleştir';

  @override
  String get aiShapeAgain => 'Başka bir tane dene';

  @override
  String get aiShapePreviewNote =>
      'Belgenizin renklerine uyar ve her şekil gibi bağlanır.';

  @override
  String shapesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Şekillerime $count şekil eklendi.',
      one: 'Şekillerime 1 şekil eklendi.',
    );
    return '$_temp0';
  }

  @override
  String get shapesPartsLeftOut => 'Dosyalardaki metin ve resimler alınmadı.';

  @override
  String shapeUploadNoDrawing(String name) {
    return '“$name” dosyasında alınacak bir çizim yok: yalnızca çizgiler ve dolu alanlar şekle dönüşür.';
  }

  @override
  String shapeUploadTooLarge(String name) {
    return '“$name” bir şekil için fazla ayrıntılı.';
  }

  @override
  String shapeUploadUnreadable(String name) {
    return '“$name” bir SVG çizimi değil.';
  }

  @override
  String get shapeUploadFailed => 'Şekillerim kaydedilemedi.';

  @override
  String get myShapesTitle => 'Şekillerim';

  @override
  String get myShapesRename => 'Adını değiştir';

  @override
  String get myShapesRemove => 'Kaldır';

  @override
  String myShapesRemoveTitle(String name) {
    return '“$name” kaldırılsın mı?';
  }

  @override
  String get myShapesRemoveBody =>
      'Şekillerim kitaplığından çıkar. Bu şekli kullanan belgelerde kalır.';

  @override
  String get myShapesNone => 'Henüz şekil yok.';

  @override
  String aiRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu ay $count yapay zekâ işlemi hakkınız kaldı.',
      one: 'Bu ay 1 yapay zekâ işlemi hakkınız kaldı.',
      zero: 'Bu ay yapay zekâ işlemi hakkınız kalmadı.',
    );
    return '$_temp0';
  }

  @override
  String get aiSignedOut => 'Yapay zekâyı kullanmak için yeniden giriş yapın.';

  @override
  String aiNeedsPlus(String plan) {
    return 'Yapay zekâ için $plan gerekir.';
  }

  @override
  String get aiLimitReached =>
      'Bu ayki yapay zekâ işlemlerinizin tümünü kullandınız. Gelecek ay yenilenir.';

  @override
  String get aiDeclined =>
      'Yapay zekâ bu isteği geri çevirdi. Başka bir şekilde yazmayı deneyin.';

  @override
  String get aiIncomplete => 'Yanıt eksik geldi. Daha küçük bir istek deneyin.';

  @override
  String get aiTooLarge =>
      'Gönderilecek metin çok uzun. Daha kısasını deneyin.';

  @override
  String get aiSlowDown =>
      'Bir dakikada çok fazla istek yapıldı. Biraz bekleyip yeniden deneyin.';

  @override
  String get aiBusy =>
      'Yapay zekâ şu anda meşgul. Birkaç dakika sonra yeniden deneyin.';

  @override
  String get aiUnavailable =>
      'Yapay zekâ şu anda kullanılamıyor. Daha sonra yeniden deneyin.';

  @override
  String get aiNetwork =>
      'Sunucuya bağlanılamadı. İnternetinizi kontrol edip yeniden deneyin.';

  @override
  String get aiBadAnswer =>
      'Yapay zekânın yanıtı kullanılamadı. Yeniden deneyin.';

  @override
  String aiPlanPending(String plan) {
    return '$plan satın alımınız hesabınıza henüz ulaşıyor. Bir dakika sonra yeniden deneyin.';
  }

  @override
  String get aiNothingToOrganize => 'Bu sayfada düzenlenecek metinli not yok.';

  @override
  String get aiNothingToComplete => 'Tamamlanacak bir metin seçin.';

  @override
  String get aiCreateTitle => 'Yapay zekâ ile oluştur';

  @override
  String get aiCreateAction => 'Oluştur';

  @override
  String get aiOrganizeTitle => 'Yapay zekâ ile düzenle';

  @override
  String get aiOrganizeAction => 'Düzenle';

  @override
  String get aiCompleteTitle => 'Yapay zekâ ile tamamla';

  @override
  String get aiCompleteAction => 'Yazmaya devam et';

  @override
  String get aiCreatePromptLabel => 'Ne çizileceğini anlatın';

  @override
  String get aiCreatePromptHint =>
      'Bir kalp, ağaçlı bir ev veya girişi ve veritabanı olan bir web uygulaması';

  @override
  String get aiPreparing => 'Sayfa okunuyor…';

  @override
  String aiOrganizeSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Bu sayfadaki $count not, bölüm başlıklarıyla sıraya konacak. Hiçbir şey silinmez.',
      one:
          'Bu sayfadaki 1 not, bölüm başlıklarıyla sıraya konacak. Hiçbir şey silinmez.',
    );
    return '$_temp0';
  }

  @override
  String get aiCompleteSummary =>
      'Seçili metin, bittiği yerden devam ettirilecek.';

  @override
  String get aiWorking => 'Yapay zekâ üzerinde çalışıyor…';

  @override
  String aiPrivacyNote(String app) {
    return 'Gönderdikleriniz yanıtlanmak üzere $app yapay zekâ hizmetine gider. Yazdıklarını kontrol edin.';
  }

  @override
  String get aiTryAgain => 'Yeniden dene';

  @override
  String get accountProblemNetwork =>
      'Sunucuya bağlanılamadı. İnternetinizi kontrol edip yeniden deneyin.';

  @override
  String get accountProblemCredentials => 'E-posta veya parola doğru değil.';

  @override
  String get accountProblemEmailTaken =>
      'Bu e-postayla açılmış bir hesap zaten var. Giriş yapmayı deneyin.';

  @override
  String get accountProblemEmail => 'Bu e-posta adresi doğru görünmüyor.';

  @override
  String accountPasswordHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En az $count karakter.',
    );
    return '$_temp0';
  }

  @override
  String get accountProblemSlowDown =>
      'Çok fazla deneme yapıldı. Biraz bekleyip yeniden deneyin.';

  @override
  String get accountProblemSignedOut =>
      'Oturumunuz sona erdi. Yeniden giriş yapın.';

  @override
  String get accountProblemUnavailable =>
      'Sunucu bunu şu anda yapamadı. Daha sonra yeniden deneyin.';

  @override
  String get accountSignedInNotice => 'Giriş yaptınız.';

  @override
  String get accountName => 'Ad';

  @override
  String get accountEmail => 'E-posta';

  @override
  String get accountPassword => 'Parola';

  @override
  String get accountShowPassword => 'Parolayı göster';

  @override
  String get accountHidePassword => 'Parolayı gizle';

  @override
  String accountIntro(String plan) {
    return 'Hesapla, $plan yapay zekâsını kullanabilirsiniz. Belgeleriniz bu aygıtta kalır.';
  }

  @override
  String get accountSignInTab => 'Giriş yap';

  @override
  String get accountCreateTab => 'Hesap oluştur';

  @override
  String get accountSignInTitle => 'Giriş yap';

  @override
  String get accountCreateTitle => 'Hesap oluştur';

  @override
  String get accountSignInAction => 'Giriş yap';

  @override
  String get accountCreateAction => 'Hesap oluştur';

  @override
  String get accountDeletedNotice => 'Hesabınız silindi.';

  @override
  String get accountDeleteTitle => 'Hesabı sil';

  @override
  String accountDeleteBody(String email) {
    return '$email hesabı, buluttaki projeleriniz, bunların dosyaları ve sizinle paylaşılan projelerdeki yeriniz kalıcı olarak silinir. Bu aygıttaki belgelere dokunulmaz.';
  }

  @override
  String accountDeleteStore(String plan) {
    return 'Hesabı silmek, App Store veya Google Play’den alınan $plan aboneliğini iptal etmez. Aboneliği mağazanın abonelik ayarlarından iptal edin:';
  }

  @override
  String get accountStoreApple => 'App Store abonelikleri';

  @override
  String get accountStoreGoogle => 'Google Play abonelikleri';

  @override
  String get accountDeleteAction => 'Hesabımı sil';

  @override
  String get settingsAccountSection => 'Hesap';

  @override
  String settingsAccountFooter(String plan) {
    return '$plan yapay zekâsı için hesap gerekir. Belgeleriniz bu aygıtta kalır.';
  }

  @override
  String get settingsAccountSignIn => 'Giriş yap veya hesap oluştur';

  @override
  String get settingsAccountSignOut => 'Çıkış yap';

  @override
  String get settingsAccountDelete => 'Hesabı sil…';

  @override
  String get plusBenefitAi => 'Sizin için çizen ve düzenleyen yapay zekâ';

  @override
  String get plusBenefitAiDetail =>
      'Tarifle çizim ve diyagram, bölümlere ayrılan notlar, devam ettirilen metinler';

  @override
  String get cloudSection => 'Bulut kopyası';

  @override
  String get cloudStatusSynced => 'Güncel';

  @override
  String get cloudStatusSyncing => 'Eşzamanlanıyor…';

  @override
  String get cloudStatusOffline => 'Çevrimdışı';

  @override
  String cloudStatusNeedsPlus(String plan) {
    return '$plan gerekir';
  }

  @override
  String cloudStatusTooltip(String state) {
    return 'Bulut kopyası: $state';
  }

  @override
  String get cloudFooterOn =>
      'Belgeleriniz buluta kopyalanır ve bu hesapla giriş yaptığınız diğer aygıtlarda görünür. Bu aygıtta da kalırlar, çevrimdışı çalışmaya devam edebilirsiniz.';

  @override
  String get cloudFooterOffline =>
      'Değişiklikler bu aygıtta saklanır ve yeniden çevrimiçi olduğunuzda buluta gider.';

  @override
  String cloudFooterNeedsPlus(String plan) {
    return '$plan ile belgeleriniz buluta kopyalanır ve diğer aygıtlarınızda görünür. Sizinle paylaşılan projeler onsuz da güncel kalır.';
  }

  @override
  String get cloudJoin => 'Paylaşılan projeye katıl…';

  @override
  String cloudNoticeRefused(String title) {
    return '“$title” belgesindeki bir değişiklik buluta kaydedilemedi ve geri alındı.';
  }

  @override
  String cloudNoticeRemoved(String title) {
    return '“$title” artık sizinle paylaşılmıyor. Bu aygıtta kalır.';
  }

  @override
  String cloudNoticeOwnerNeedsPlus(String title, String plan) {
    return '“$title” belgesindeki değişiklikler, sahibi yeniden $plan alana kadar bekler.';
  }

  @override
  String get shareMenu => 'Bağlantı paylaş…';

  @override
  String get sendPdf => 'PDF olarak gönder…';

  @override
  String get savePdf => 'PDF olarak kaydet…';

  @override
  String get sendCopy => 'Bir kopya gönder…';

  @override
  String get sendCopyDetail =>
      'Belgenin tamamı bir .formea dosyasında, Formea’da düzenlenir. Hesap gerekmez.';

  @override
  String get shareIntro =>
      'Bir bağlantı gönderin ve aynı belgede birlikte çalışın. Herkes değişiklikleri görür.';

  @override
  String get shareSendLink => 'Bağlantıyı paylaş';

  @override
  String get shareHaveAccount => 'Zaten hesabım var';

  @override
  String get shareMe => 'Siz';

  @override
  String shareProblemPlanPending(String plan) {
    return '$plan planınızı mağazayla doğruluyoruz. Bir dakika sonra yeniden deneyin: ikinci kez ücret alınmaz.';
  }

  @override
  String get joinInvitedIntro =>
      'Paylaşılan bir belgeye davet edildiniz. Açmak ve değişiklikleri anında görmek için katılın.';

  @override
  String get shareUnnamed => 'Birisi';

  @override
  String get shareTitle => 'Paylaş';

  @override
  String shareNeedsPlus(String plan) {
    return 'Belgelerinizi paylaşmak için $plan gerekir. Sizinle paylaşılan projelere katılmak ücretsizdir.';
  }

  @override
  String get shareRoleEdit => 'Düzenleyebilir';

  @override
  String get shareRoleView => 'Görüntüleyebilir';

  @override
  String get shareRoleOwner => 'Sahibi';

  @override
  String get shareCopyLink => 'Bağlantıyı kopyala';

  @override
  String get shareLinkCopied => 'Bağlantı kopyalandı.';

  @override
  String get shareLinkFooter =>
      'Bağlantıya sahip herkes ücretsiz katılabilir. 7 gün ve en fazla 10 kişi için geçerlidir.';

  @override
  String get shareRevoke => 'Bağlantıları kapat';

  @override
  String get shareRevoked => 'Bağlantılar kapatıldı. Katılmış olanlar kalır.';

  @override
  String get sharePeopleSection => 'Kişiler';

  @override
  String shareYou(String name) {
    return '$name (siz)';
  }

  @override
  String shareRemoveTitle(String name) {
    return '$name çıkarılsın mı?';
  }

  @override
  String get shareRemoveBody =>
      'Aygıtındaki kopya kalır ama artık değişiklikleri görmez.';

  @override
  String get shareRemoveAction => 'Çıkar';

  @override
  String get shareViewOnly =>
      'Bu projeyi görüntüleyebilirsiniz. Sahibi size düzenleme izni verebilir.';

  @override
  String get shareLeave => 'Projeden ayrıl';

  @override
  String get shareLeaveTitle => 'Bu projeden ayrılınsın mı?';

  @override
  String get shareLeaveBody =>
      'Belge bu aygıtta kalır, ancak başkalarının bundan sonra yaptığı değişiklikler gelmez.';

  @override
  String get shareDelete => 'Bulut kopyasını sil';

  @override
  String get shareDeleteTitle => 'Bulut kopyası silinsin mi?';

  @override
  String get shareDeleteBody =>
      'Proje ve dosyaları, içindeki herkes için buluttan kalkar. Belge bu aygıtta ve onların aygıtlarında kalır.';

  @override
  String get shareDeleteAction => 'Sil';

  @override
  String get shareProblemNetwork =>
      'Buluta ulaşılamıyor. Çevrimiçi olduğunuzda yeniden deneyin.';

  @override
  String shareProblemOwnerNeedsPlus(String plan) {
    return 'Kişilerin katılabilmesi için sahibinin $plan planı olmalı.';
  }

  @override
  String get shareProblemNotOwner => 'Bunu yalnızca projenin sahibi yapabilir.';

  @override
  String get shareProblemBadLink => 'Bu bir davet bağlantısı değil.';

  @override
  String get shareProblemExpired =>
      'Bu bağlantının süresi dolmuş veya bağlantı kapatılmış.';

  @override
  String get shareProblemFull => 'Bu proje sınırına ulaştı.';

  @override
  String get joinTitle => 'Projeye katıl';

  @override
  String get joinIntro => 'Size gönderilen davet bağlantısını yapıştırın.';

  @override
  String get joinField => 'Davet bağlantısı';

  @override
  String get joinAction => 'Katıl';

  @override
  String get joinDone => 'Katıldınız. Belge birazdan kitaplığınızda görünür.';

  @override
  String get plusBenefitCloud => 'Tüm aygıtlarınızda bulut kopyası';

  @override
  String get plusBenefitCloudDetail =>
      'Belgeleriniz; PDF, resim ve kayıtlarıyla her yerde güncel';

  @override
  String get plusBenefitShare => 'Bağlantıyla paylaşma';

  @override
  String get plusBenefitShareDetail =>
      'Görüntülemeye veya düzenlemeye davet edin; ücretsiz katılırlar';

  @override
  String get aiBarLabel => 'AI';

  @override
  String get aiBarTooltip => 'Yapay zekâya sor';

  @override
  String plusGet(String plan) {
    return '$plan planına geç';
  }

  @override
  String get settingsHelpSection => 'Yardım';

  @override
  String get feedbackMenu => 'Geri bildirim gönder';

  @override
  String get feedbackTitle => 'Geri bildirim gönder';

  @override
  String get feedbackKindLabel => 'Konu nedir?';

  @override
  String get feedbackKindBug => 'Hata';

  @override
  String get feedbackKindIdea => 'Fikir';

  @override
  String get feedbackKindOther => 'Diğer';

  @override
  String get feedbackTextLabel => 'Mesajınız';

  @override
  String get feedbackPlaceholderBug => 'Ne oldu, ne olmasını bekliyordunuz?';

  @override
  String get feedbackPlaceholderIdea => 'Ne yapabilmek isterdiniz?';

  @override
  String get feedbackPlaceholderOther => 'Bize istediğinizi yazın.';

  @override
  String get feedbackSentAlong =>
      'Mesajınızla birlikte uygulama sürümü, platform ve dil gönderilir. Hakkınızda başka hiçbir şey gönderilmez.';

  @override
  String get feedbackSentAlongSignedIn =>
      'Mesajınızla birlikte uygulama sürümü, platform, dil ve sizden geldiğini bilmemiz için hesabınız gönderilir.';

  @override
  String get feedbackSend => 'Gönder';

  @override
  String get feedbackRetry => 'Yeniden dene';

  @override
  String get feedbackThanks => 'Teşekkürler! Her mesajı okuyoruz.';

  @override
  String get feedbackErrorSlowDown =>
      'Kısa sürede birkaç mesaj gönderdiniz. Daha sonra yeniden deneyin.';

  @override
  String get feedbackErrorNetwork =>
      'Sunucuya ulaşılamadı. Bağlantınızı kontrol edip yeniden deneyin.';

  @override
  String get feedbackErrorUnavailable =>
      'Mesaj şu anda gönderilemedi. Biraz sonra yeniden deneyin.';

  @override
  String get feedbackErrorText => 'Mesaj boş veya çok uzun.';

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
    return '%$percent tasarruf';
  }

  @override
  String plusPerMonthEquivalent(String price) {
    return 'Ayda $price eder';
  }

  @override
  String plusStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün ücretsiz dene',
      one: '$days gün ücretsiz dene',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenYearly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          '$days gün ücretsiz, sonra yılda $price. İstediğiniz zaman iptal edin.',
      one:
          '$days gün ücretsiz, sonra yılda $price. İstediğiniz zaman iptal edin.',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenMonthly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          '$days gün ücretsiz, sonra ayda $price. İstediğiniz zaman iptal edin.',
      one:
          '$days gün ücretsiz, sonra ayda $price. İstediğiniz zaman iptal edin.',
    );
    return '$_temp0';
  }

  @override
  String get plusLifetimeNote => 'Tek ödeme. Sonsuza dek sizin.';

  @override
  String get plusTermsOfUse => 'Kullanım koşulları';

  @override
  String get plusPrivacyPolicy => 'Gizlilik politikası';

  @override
  String plusReasonCloud(String plan) {
    return 'Bulut yedeği $plan planına dahil';
  }

  @override
  String get welcomeSkip => 'Atla';

  @override
  String get welcomeNext => 'İleri';

  @override
  String get welcomeStart => 'Başla';

  @override
  String welcomePageOf(int page, int count) {
    return 'Sayfa $page / $count';
  }

  @override
  String get welcomeToolsTitle =>
      'Notlar, beyaz tahta ve diyagramlar tek yerde';

  @override
  String get welcomeToolsBody =>
      'El yazısı defterler, serbest bir beyaz tahta ve mühendislik diyagramları aynı uygulamada.';

  @override
  String get welcomeYoursTitle => 'Belgeleriniz sizindir';

  @override
  String get welcomeYoursUnlimited => 'Bu aygıtta sınırsız ve ücretsiz';

  @override
  String get welcomeYoursExport => 'PDF ve tüm dışa aktarmalar dahil';

  @override
  String get welcomeYoursNoAccount => 'Hesap gerekmez';

  @override
  String welcomePlusTitleTrial(String plan) {
    return '$plan planını ücretsiz deneyin';
  }

  @override
  String welcomePlusTitle(String plan) {
    return '$plan ile daha fazlası var';
  }

  @override
  String get welcomePlusTemplates => 'Şablonlar, kağıtlar ve kapaklar';

  @override
  String get welcomePlusNote =>
      'İsteğe bağlıdır. Geri kalan her şey ücretsiz kalır.';

  @override
  String get welcomeSeePlan => 'Planı gör';

  @override
  String get welcomeContinueFree => 'Ücretsiz devam et';

  @override
  String backupNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count belgeniz yalnızca bu aygıtta',
      one: '$count belgeniz yalnızca bu aygıtta',
    );
    return '$_temp0';
  }

  @override
  String get backupNudgeBody =>
      'Hepsinin ücretsiz bir kopyasını hesap açmadan tek dosyada saklayın.';

  @override
  String backupNudgeCloud(String plan) {
    return '$plan ile bulut kopyası';
  }

  @override
  String get backupNudgeDismiss => 'Bunu bir daha gösterme';

  @override
  String get cmdExportVideo => 'Video…';

  @override
  String get videoTitle => 'Videoyu dışa aktar';

  @override
  String get videoFormat => 'Biçim';

  @override
  String get videoFormatVertical => 'Dikey';

  @override
  String get videoFormatHorizontal => 'Yatay';

  @override
  String get videoFormatSquare => 'Kare';

  @override
  String get videoLength => 'Süre';

  @override
  String videoSeconds(int count) {
    return '$count sn';
  }

  @override
  String videoMinutes(int count) {
    return '$count dk';
  }

  @override
  String get videoHand => 'El';

  @override
  String get videoHandHand => 'El';

  @override
  String get videoHandPen => 'Yalnızca kalem';

  @override
  String get videoHandNone => 'Yok';

  @override
  String videoWatermark(String app) {
    return '$app ile yapıldı';
  }

  @override
  String videoFreeNote(int seconds, String mark, String plan) {
    return 'Ücretsiz videolar: beyaz tahtada, 720p, en fazla $seconds sn ve küçük bir “$mark” yazısıyla. Önizlemede her şeyi deneyin; $plan videoyu 1080p ve yazısız hazırlar.';
  }

  @override
  String get videoEmpty => 'Bu sayfa boş, henüz çizilecek bir şey yok.';

  @override
  String get videoMake => 'Video oluştur';

  @override
  String videoWorking(int percent) {
    return 'Video hazırlanıyor… %$percent';
  }

  @override
  String get videoDone => 'Videonuz hazır.';

  @override
  String get videoShare => 'Paylaş';

  @override
  String get videoSave => 'Kaydet…';

  @override
  String get videoSaveToPhotos => 'Fotoğraflar’a kaydet';

  @override
  String get videoSavedToPhotos => 'Fotoğraflar’a kaydedildi.';

  @override
  String get videoPhotosFailed =>
      'Video Fotoğraflar’a kaydedilemedi. Ayarlar’da uygulamanın fotoğraf ekleme iznini kontrol edin.';

  @override
  String get videoFailed => 'Video bu aygıtta oluşturulamadı.';

  @override
  String get videoRetry => 'Yeniden dene';

  @override
  String get videoBoard => 'Tahta';

  @override
  String get videoBoardWhite => 'Beyaz tahta';

  @override
  String get videoBoardChalk => 'Kara tahta';

  @override
  String get videoBoardGlass => 'Cam';

  @override
  String get videoBoardGreen => 'Yeşil ekran';

  @override
  String get videoBoardGreenHint =>
      'Çizimi düzenleyicinizde başka görüntülerin üzerine koymak için düz yeşil arka plan.';

  @override
  String get videoTool => 'Araç';

  @override
  String get videoToolPen => 'Kalem';

  @override
  String get videoToolMarker => 'Keçeli kalem';

  @override
  String get videoToolChalk => 'Tebeşir';

  @override
  String get videoToolPencil => 'Kurşun kalem';

  @override
  String get videoSkin => 'Ten rengi';

  @override
  String videoSkinTone(int number) {
    return 'Ten rengi $number';
  }

  @override
  String get videoSleeve => 'Giysi kolu';

  @override
  String videoSleeveColor(int number) {
    return 'Giysi kolu $number';
  }

  @override
  String get videoSleeveNone => 'Kolsuz';

  @override
  String get videoLeftHanded => 'Sol el';

  @override
  String get videoPages => 'Sayfalar';

  @override
  String get videoPagesCurrent => 'Bu sayfa';

  @override
  String get videoPagesAll => 'Tüm sayfalar';

  @override
  String get videoClean => 'Filigranı kaldır';

  @override
  String get videoPlanChalk => 'Kara tahtalı ve filigransız videonuz';

  @override
  String get videoPlanGlass => 'Cam tahtalı ve filigransız videonuz';

  @override
  String get videoPlanGreen => 'Yeşil ekranlı ve filigransız videonuz';

  @override
  String get videoPlanHand => 'Seçtiğiniz elle ve filigransız videonuz';

  @override
  String get videoPlanPages => 'Tüm sayfalarla ve filigransız videonuz';

  @override
  String videoPlanLength(String length) {
    return '$length uzunluğunda, filigransız videonuz';
  }

  @override
  String get videoPlanClean => '1080p ve filigransız videonuz';

  @override
  String get videoPlanFree => 'Ücretsiz seçeneklerle oluştur';

  @override
  String get videoKeepEditing =>
      'CapCut’ta veya başka bir düzenleyicide devam edin';

  @override
  String get videoAgain => 'Seçenekleri değiştir';

  @override
  String plusReasonVideo(String plan) {
    return 'Tüm tahtalar ve eller, daha uzun ve filigransız videolar $plan planına dahil';
  }

  @override
  String get plusBenefitVideo => 'İstediğiniz gibi, filigransız videolar';

  @override
  String get plusBenefitVideoDetail =>
      'Kara tahta, cam ve yeşil ekran, tüm eller, tüm sayfalar, 1080p’de 3 dakikaya kadar';

  @override
  String get settingsDeviceAccount => 'Bu aygıttaki hesap';

  @override
  String settingsDeviceAccountDetail(String plan) {
    return '$plan planını diğer aygıtlarınızda kullanmak için e-postanızı ekleyin';
  }

  @override
  String get settingsDeviceAccountAddEmail => 'E-posta ekle';

  @override
  String settingsDeviceAccountFooter(String plan) {
    return 'Zaten olan bir hesaba giriş yaparsanız $plan planını da taşımak için orada Satın alımları geri yükle’ye dokunun.';
  }

  @override
  String get accountDeleteBodyDevice =>
      'Bu aygıttaki hesap, buluttaki projeleriniz, bunların dosyaları ve sizinle paylaşılan projelerdeki yeriniz kalıcı olarak silinir. Bu aygıttaki belgelere dokunulmaz.';

  @override
  String get settingsPlusDetailAi =>
      'Çizen yapay zekâ, tüm kağıtlar ve şablonlar, daha fazlası';

  @override
  String get settingsPlusDetail =>
      'Tüm kağıtlar, kapaklar, şablonlar ve daha fazlası';

  @override
  String plusWelcomeTitle(String plan) {
    return '$plan planına hoş geldiniz';
  }

  @override
  String get plusWelcomeBody => 'Bunların hepsi artık size açık.';

  @override
  String get plusWelcomeStart => 'Başla';

  @override
  String get plusTryIt => 'Dene';

  @override
  String plusOwnedTitle(String plan) {
    return '$plan planınız';
  }

  @override
  String get plusOwnedManage => 'Aboneliği yönet';

  @override
  String get plusOwnedOpenPage => 'Abonelik sayfasını aç';

  @override
  String get plusOwnedRenews =>
      'Aboneliğiniz otomatik olarak yenilenir. İstediğiniz zaman değiştirin veya iptal edin.';

  @override
  String get plusOwnedLifetime => 'Ömür boyu sizin, yenileme yok.';

  @override
  String get settingsPlusOwnedDetail => 'Her şey açık';

  @override
  String packDownloadUsageBy(String owner) {
    return '$owner bu simgeler için ne diyor?';
  }

  @override
  String packDownloadOwnerPage(String owner) {
    return '$owner sayfasını aç';
  }

  @override
  String get packDownloadAdd => 'İndir ve ekle';

  @override
  String get packDownloadUpdate => 'İndir ve güncelle';

  @override
  String packDownloadFrom(String owner) {
    return 'Zip dosyası doğrudan $owner sitesinden bu aygıta gelir ve kitaplık oluşturulunca silinir.';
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

    return 'İndiriliyor… $doneString / $totalString MB';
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

    return 'Zip $file / $files indiriliyor… $doneString / $totalString MB';
  }

  @override
  String packDownloadProgressNoSize(double done) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);

    return 'İndiriliyor… $doneString MB';
  }

  @override
  String get packDownloadCancel => 'Vazgeç';

  @override
  String get packDownloadCancelled =>
      'İndirme durduruldu. Hiçbir şey eklenmedi.';

  @override
  String packDownloadFailed(String owner) {
    return '$owner sitesinden indirilemedi veya indirme yarıda kaldı. Bağlantınızı kontrol edip yeniden deneyin.';
  }

  @override
  String packDownloadUnexpected(String owner) {
    return '$owner sitesinden gelen dosya simge indirmesi değil; yerini değiştirmiş olabilirler. Sayfalarını açıp zip dosyasını indirin ve “Zip dosyası bende var” seçeneğini kullanın.';
  }

  @override
  String get packDownloadHaveZip => 'Zip dosyası bende var';

  @override
  String get accountContinueApple => 'Apple ile devam et';

  @override
  String get accountContinueGoogle => 'Google ile devam et';

  @override
  String get accountContinueEmail => 'E-posta ile devam et';

  @override
  String get accountSocialEmailTaken =>
      'Bu e-postanın zaten bir hesabı var. E-posta ile devam edip parolasıyla giriş yapın.';

  @override
  String accountSocialFailed(String provider) {
    return '$provider ile giriş yapılamadı. Yeniden deneyin.';
  }

  @override
  String plusWebBody(String plan, String app) {
    return '$plan; telefon, tablet veya bilgisayardaki $app uygulamasından satın alınır. Burada aynı hesapla giriş yapın, tarayıcınızda da çalışsın.';
  }

  @override
  String get plusWebSignIn => 'Zaten abone misiniz? Giriş yapın';

  @override
  String get plusWebCheck => 'Planımı yeniden kontrol et';

  @override
  String plusWebNotYet(String plan) {
    return 'Bu hesapta henüz $plan yok.';
  }

  @override
  String get plusWebPricing => 'Planlar ve fiyatlar';

  @override
  String get plusWebDownload => 'Uygulamayı edinin';

  @override
  String get accountStaySignedIn => 'Bu tarayıcıda oturum açık kalsın';

  @override
  String get accountStaySignedInHint =>
      'Ortak bilgisayarda kapatın: sekmeyi kapatınca oturumunuz da kapanır.';

  @override
  String tabElsewhereTitle(String app) {
    return '$app başka bir sekmede açık';
  }

  @override
  String get tabElsewhereBody =>
      'Belgeleriniz bu tarayıcıda saklanır. Hiçbir şeyin üzerine yazılmaması için aynı anda tek sekme çalışır.';

  @override
  String tabElsewhereUseHere(String app) {
    return '$app: burada kullan';
  }

  @override
  String get cmdInsertMermaid => 'Mermaid’den diyagram…';

  @override
  String get mermaidTitle => 'Mermaid’den diyagram';

  @override
  String get mermaidFieldLabel => 'Mermaid metni';

  @override
  String get mermaidFieldHint =>
      'flowchart TD\n  A[Başla] --> B(Kontrol)\n  B -->|Tamam| C[Bitti]';

  @override
  String get mermaidPaste => 'Yapıştır';

  @override
  String get mermaidInsert => 'Diyagramı ekle';

  @override
  String mermaidElements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe',
      one: '1 öğe',
    );
    return '$_temp0';
  }

  @override
  String mermaidLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bağlantı',
      one: '1 bağlantı',
      zero: 'bağlantı yok',
    );
    return '$_temp0';
  }

  @override
  String mermaidReady(String elements, String links) {
    return '$elements, $links. Taşıyıp düzenleyebileceğiniz şekillere dönüşürler.';
  }

  @override
  String mermaidNotDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Şu $count satır çizimde yer almayacak:',
    );
    return '$_temp0';
  }

  @override
  String mermaidNotDrawnLine(int line, String text) {
    return 'Satır $line: $text';
  }

  @override
  String mermaidNotDrawnMore(int count) {
    return 've $count satır daha';
  }

  @override
  String get mermaidNote =>
      'Bu aygıtta okunur: hesap, plan veya internet gerekmez. Akış şemaları ile durum, sıralama, sınıf ve varlık diyagramları.';

  @override
  String mermaidTooLong(int max) {
    return 'Metin çok uzun: sınır $max karakter.';
  }

  @override
  String mermaidUnsupportedKind(String kind) {
    return '“$kind” diyagramları henüz desteklenmiyor. Akış şemaları ile durum, sıralama, sınıf ve varlık diyagramları destekleniyor.';
  }

  @override
  String get mermaidNoHeader =>
      'Diyagram türüyle başlayın: “flowchart TD”, “stateDiagram-v2”, “sequenceDiagram”, “classDiagram” veya “erDiagram”.';

  @override
  String mermaidSyntax(int line, String part) {
    return 'Satır $line: anlaşılamadı: “$part”.';
  }

  @override
  String mermaidUnsupported(int line) {
    return 'Satır $line: Mermaid’in bu bölümü henüz desteklenmiyor.';
  }

  @override
  String mermaidGroupLink(int line, String name) {
    return 'Satır $line: “$name” grubunun tümüne bağlantı desteklenmiyor. İçindeki öğelerden birine bağlayın.';
  }

  @override
  String mermaidUnclosed(int line, String name) {
    return 'Satır $line: “$name” hiç kapatılmamış.';
  }

  @override
  String mermaidTooMany(int nodes, int links) {
    return 'Çok büyük: en fazla $nodes öğe ve $links bağlantı.';
  }

  @override
  String get mermaidNoNodes => 'Henüz çizilecek bir şey yok.';
}
