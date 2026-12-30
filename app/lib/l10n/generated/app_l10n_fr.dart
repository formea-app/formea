// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppL10nFr extends AppL10n {
  AppL10nFr([String locale = 'fr']) : super(locale);

  @override
  String get homeBoardHint => 'Pense-bêtes';

  @override
  String get homeDiagramHint => 'Logigrammes, UML';

  @override
  String get homeSketchHint => 'Dessin libre';

  @override
  String get homeNotebookHint => 'Notes manuscrites';

  @override
  String get homeTemplates => 'Partir d’un modèle';

  @override
  String get homeRecent => 'Récents';

  @override
  String get homeFavorites => 'Favoris';

  @override
  String get homeTrash => 'Corbeille';

  @override
  String get homeEmpty =>
      'Choisissez une carte ci-dessus pour créer votre premier document.';

  @override
  String get homeSearch => 'Rechercher un document';

  @override
  String homeNoMatch(String query) {
    return 'Aucun résultat pour « $query ».';
  }

  @override
  String get homeInside => 'Dans vos documents';

  @override
  String get homeInsideReading => 'Recherche dans vos documents…';

  @override
  String get homeInsideHandwriting => 'Lecture de votre écriture en cours…';

  @override
  String homeInsideMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres pages',
      one: '1 autre page',
    );
    return '$_temp0';
  }

  @override
  String homeTrashNote(int days) {
    return 'Les documents de la corbeille sont supprimés après $days jours.';
  }

  @override
  String get homeTrashEmpty => 'La corbeille est vide.';

  @override
  String get homeBack => 'Retour aux documents';

  @override
  String get homeQuickPage => 'Page rapide';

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
    return 'Ce que vous créez maintenant sera rangé dans $name.';
  }

  @override
  String get homeSubjects => 'Matières';

  @override
  String get homeAllDocuments => 'Tout';

  @override
  String get subjectAdd => 'Ajouter une matière';

  @override
  String get subjectNewTitle => 'Nouvelle matière';

  @override
  String get subjectEditTitle => 'Modifier la matière';

  @override
  String get subjectNameLabel => 'Nom';

  @override
  String get subjectNameHint => 'Maths, Histoire, Chimie…';

  @override
  String get subjectColorLabel => 'Couleur';

  @override
  String get subjectIconLabel => 'Icône';

  @override
  String get subjectCreate => 'Ajouter';

  @override
  String get subjectSave => 'Enregistrer';

  @override
  String get subjectRename => 'Renommer…';

  @override
  String get subjectRecolor => 'Changer la couleur…';

  @override
  String get subjectChangeIcon => 'Changer l’icône…';

  @override
  String get subjectDelete => 'Supprimer la matière…';

  @override
  String subjectDeleteTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get subjectDeleteBody =>
      'Ses documents sont conservés et restent dans Tout.';

  @override
  String get subjectDeleteAction => 'Supprimer';

  @override
  String get subjectIconBook => 'Lecture';

  @override
  String get subjectIconCalculator => 'Maths';

  @override
  String get subjectIconFlask => 'Chimie';

  @override
  String get subjectIconAtom => 'Physique';

  @override
  String get subjectIconLeaf => 'Biologie';

  @override
  String get subjectIconGlobe => 'Géographie';

  @override
  String get subjectIconLandmark => 'Histoire';

  @override
  String get subjectIconLanguages => 'Langues';

  @override
  String get subjectIconPalette => 'Arts';

  @override
  String get subjectIconMusic => 'Musique';

  @override
  String get subjectIconCode => 'Informatique';

  @override
  String get subjectIconDumbbell => 'Sport';

  @override
  String get entryMoveToSubject => 'Déplacer vers une matière';

  @override
  String get entryNoSubject => 'Sans matière';

  @override
  String get entryNewSubject => 'Nouvelle matière…';

  @override
  String get entryOpen => 'Ouvrir';

  @override
  String get entryRename => 'Renommer…';

  @override
  String get entryDuplicate => 'Dupliquer';

  @override
  String get entryFavorite => 'Ajouter aux favoris';

  @override
  String get entryUnfavorite => 'Retirer des favoris';

  @override
  String get entryTrash => 'Mettre à la corbeille';

  @override
  String get entryRestore => 'Restaurer';

  @override
  String get entryDelete => 'Supprimer définitivement';

  @override
  String get entryActions => 'Plus d’actions';

  @override
  String get editedJustNow => 'Modifié à l’instant';

  @override
  String editedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count minutes',
      one: 'il y a 1 minute',
    );
    return 'Modifié $_temp0';
  }

  @override
  String editedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count heures',
      one: 'il y a 1 heure',
    );
    return 'Modifié $_temp0';
  }

  @override
  String get editedYesterday => 'Modifié hier';

  @override
  String editedOn(String date) {
    return 'Modifié le $date';
  }

  @override
  String get untitled => 'Sans titre';

  @override
  String copyOf(String title) {
    return '$title (copie)';
  }

  @override
  String get defaultPageName => 'Page 1';

  @override
  String get defaultLayerName => 'Calque 1';

  @override
  String get cmdNew => 'Nouveau';

  @override
  String get cmdOpen => 'Ouvrir…';

  @override
  String get cmdSave => 'Enregistrer';

  @override
  String get cmdSaveAs => 'Enregistrer sous…';

  @override
  String get cmdClose => 'Fermer';

  @override
  String get cmdImportDrawio => 'Importer un draw.io…';

  @override
  String get cmdImportPdf => 'Importer un PDF…';

  @override
  String get cmdVersions => 'Versions précédentes';

  @override
  String get versionsEmpty =>
      'Les versions précédentes de ce document apparaissent ici au fil de votre travail.';

  @override
  String get versionsFooter =>
      'Gardées uniquement sur cet appareil. Quand la place manque, les plus anciennes partent en premier.';

  @override
  String versionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get versionRestoreMessage =>
      'Si vous revenez en arrière, le document actuel reste dans cette liste.';

  @override
  String get versionRestore => 'Revenir à cette version';

  @override
  String get versionOpenCopy => 'Ouvrir comme copie';

  @override
  String get versionFailed =>
      'Impossible d’ouvrir cette version. Le document n’a pas changé.';

  @override
  String get cmdFind => 'Rechercher…';

  @override
  String get cmdPresent => 'Présenter';

  @override
  String importedPageName(int number) {
    return 'Page $number';
  }

  @override
  String get cmdInsertImage => 'Image…';

  @override
  String get cmdHome => 'Accueil';

  @override
  String get cmdSettings => 'Réglages…';

  @override
  String cmdAbout(String appName) {
    return 'À propos de $appName';
  }

  @override
  String get menuFile => 'Fichier';

  @override
  String get menuEdit => 'Édition';

  @override
  String get menuInsert => 'Insertion';

  @override
  String get menuArrange => 'Disposition';

  @override
  String get menuView => 'Présentation';

  @override
  String get menuWindow => 'Fenêtre';

  @override
  String get menuHelp => 'Aide';

  @override
  String get menuOpenRecent => 'Ouvrir l’élément récent';

  @override
  String get menuNoRecent => 'Aucun fichier récent';

  @override
  String get menuExport => 'Exporter';

  @override
  String get exportEditable => 'Modifiable dans Formea';

  @override
  String get exportEditableDetail =>
      'Garde aussi le document dans l’image, même ce qui est caché.';

  @override
  String get exportDrawioDetail =>
      'Toutes les pages, à continuer là-bas. L’écriture manuscrite part en image.';

  @override
  String get menuButton => 'Menu';

  @override
  String tabClose(String title) {
    return 'Fermer $title';
  }

  @override
  String get tabUnsaved => 'Pas encore enregistré';

  @override
  String get statusSaving => 'Enregistrement…';

  @override
  String bannerSaveFailed(String title) {
    return 'Impossible d’enregistrer « $title ». Vos modifications sont toujours là.';
  }

  @override
  String get bannerRetry => 'Réessayer';

  @override
  String get bannerSaveCopy => 'Enregistrer une copie…';

  @override
  String get renameTitle => 'Renommer';

  @override
  String get renameLabel => 'Titre';

  @override
  String get renameConfirm => 'Renommer';

  @override
  String get dialogCancel => 'Annuler';

  @override
  String get deleteForeverTitle => 'Supprimer définitivement ?';

  @override
  String deleteForeverBody(String name) {
    return '« $name » sera supprimé et ne pourra pas être récupéré.';
  }

  @override
  String get deleteForeverAction => 'Supprimer';

  @override
  String get importTitle => 'Importer un fichier draw.io ?';

  @override
  String importBody(String name) {
    return '« $name » est un diagramme draw.io. L’importer comme nouveau document ?';
  }

  @override
  String get importAction => 'Importer';

  @override
  String get importWarningsTitle => 'Importé avec des différences';

  @override
  String get importKeptNote =>
      'Ce que vous ne modifiez pas retourne dans draw.io tel quel, même ce qui n’est pas affiché ici.';

  @override
  String get importWarningsIntro =>
      'Certains éléments diffèrent de l’original :';

  @override
  String get importWarningsOk => 'OK';

  @override
  String importSummaryTitle(int imported, int total) {
    return '$imported fichiers importés sur $total';
  }

  @override
  String get importSummaryWhere =>
      'Les fichiers importés sont dans votre bibliothèque.';

  @override
  String get warnUnknownShape =>
      'Formes sans équivalent, dessinées comme des rectangles';

  @override
  String get warnApproximatedShape =>
      'Formes dessinées avec l’équivalent le plus proche';

  @override
  String get warnUnsupportedStyle => 'Réglages de style simplifiés';

  @override
  String get warnUnsupportedArrow =>
      'Pointes de flèche remplacées par la plus proche';

  @override
  String get warnUnresolvedEndpoint =>
      'Extrémités de connecteurs laissées libres';

  @override
  String get warnDroppedLink =>
      'Liens qui ne sont pas des adresses web et ne s’ouvrent pas ici';

  @override
  String get warnExternalImage =>
      'Images du web, gardées comme emplacements vides';

  @override
  String get warnUnreadableImage => 'Images impossibles à lire';

  @override
  String get warnMisplacedCell => 'Éléments déplacés vers le premier calque';

  @override
  String get warnDroppedContent => 'Contenu qui ne s’affiche pas ici';

  @override
  String get warnHiddenContent =>
      'Masqués dans l’original : ils le restent, mais figurent dans les copies que vous envoyez';

  @override
  String get warnUnreadablePage => 'Pages impossibles à lire, importées vides';

  @override
  String openLinkTitle(String site) {
    return 'Ouvrir $site dans le navigateur ?';
  }

  @override
  String get openLinkAction => 'Ouvrir';

  @override
  String get warnMissingIcons =>
      'Icônes affichées comme des cadres tant que leur bibliothèque n’est pas ajoutée';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get themeSystem => 'Comme le système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get languageSystem => 'Comme le système';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get settingsNewDocuments => 'Les nouveaux documents s’ouvrent en';

  @override
  String get settingsPen => 'Dessiner uniquement avec le stylo';

  @override
  String get settingsPenHint =>
      'Quand vous utilisez un stylo, les doigts déplacent le tableau et sélectionnent au lieu de dessiner.';

  @override
  String get settingsRest => 'Poser la main en écrivant';

  @override
  String get settingsRestHint =>
      'Pour le doigt ou un stylo sans pile. Avec le stylo ou la gomme en main, un seul contact compte : votre main peut reposer sur l’écran. Pour déplacer la page, choisissez d’abord Sélection.';

  @override
  String get settingsHold => 'Dessiner et maintenir';

  @override
  String get settingsHoldHint =>
      'Restez immobile à la fin du trait : la ligne ou la forme tracée à la main devient nette.';

  @override
  String get settingsScribble => 'Gribouiller pour effacer';

  @override
  String get settingsScribbleHint =>
      'Faites des allers-retours avec le stylo sur ce que vous avez écrit et cela s’efface. Le crayon et le surligneur n’effacent jamais.';

  @override
  String get backupSection => 'Sauvegarde';

  @override
  String get backupAll => 'Tout sauvegarder…';

  @override
  String get backupRestore => 'Restaurer une sauvegarde…';

  @override
  String get backupHint =>
      'Tous vos documents dans un seul fichier, à garder où vous voulez. Gratuit et sans compte. La restauration ne fait qu’ajouter : rien de ce que vous avez ici n’est remplacé ni supprimé. Les versions précédentes n’y sont pas.';

  @override
  String get backupBusy => 'En cours…';

  @override
  String get backupDone => 'Sauvegarde enregistrée';

  @override
  String backupCount(int count) {
    return 'Documents dans la sauvegarde : $count';
  }

  @override
  String backupLeftOut(int count) {
    return 'Illisibles et donc absents : $count';
  }

  @override
  String get restoreDone => 'Sauvegarde restaurée';

  @override
  String restoreAdded(int count) {
    return 'Documents ajoutés : $count';
  }

  @override
  String restoreAlready(int count) {
    return 'Déjà présents, identiques : $count';
  }

  @override
  String restoreLeftOut(int count) {
    return 'N’ont pas pu être ajoutés : $count';
  }

  @override
  String restoreNotABackup(String name) {
    return 'Il n’y a aucun document Formea dans « $name ».';
  }

  @override
  String get backupFailed =>
      'Cela n’a pas fonctionné. Vérifiez qu’il reste de l’espace libre et réessayez.';

  @override
  String get settingsDone => 'OK';

  @override
  String get aboutBody =>
      'Tableaux et diagrammes sur une surface sans fin. Aucun compte nécessaire : vos documents restent sur cet appareil.';

  @override
  String noticeSaveFailed(String title) {
    return 'Impossible d’enregistrer « $title ».';
  }

  @override
  String noticeNotABoardFile(String name) {
    return '« $name » n’est pas un document que cette app peut ouvrir.';
  }

  @override
  String noticeCorruptFile(String name) {
    return '« $name » est endommagé et n’a pas pu être ouvert.';
  }

  @override
  String noticeNeedsNewerApp(String name) {
    return '« $name » a été créé avec une version plus récente. Mettez l’app à jour pour l’ouvrir.';
  }

  @override
  String noticeUnreadableFile(String name) {
    return 'Impossible de lire « $name ». Il a peut-être été déplacé ou supprimé.';
  }

  @override
  String noticeNotDrawio(String name) {
    return '« $name » n’est pas un diagramme draw.io.';
  }

  @override
  String noticePictureOnly(String name) {
    return '« $name » n’est qu’une image : elle a été enregistrée sans son document.';
  }

  @override
  String noticeMalformedDrawio(String name) {
    return '« $name » est endommagé et n’a pas pu être importé.';
  }

  @override
  String noticeDrawioTooLarge(String name) {
    return '« $name » est trop volumineux pour être importé.';
  }

  @override
  String noticePdfUnreadable(String name) {
    return 'Impossible d’ouvrir le PDF « $name ».';
  }

  @override
  String noticePdfPassword(String name) {
    return 'Le PDF « $name » a un mot de passe. Retirez-le, puis importez-le de nouveau.';
  }

  @override
  String noticePdfTooLarge(String name) {
    return 'Le PDF « $name » est trop volumineux pour être importé.';
  }

  @override
  String get noticeExported => 'Exporté.';

  @override
  String get noticeExportFailed => 'L’exportation a échoué.';

  @override
  String get noticeUndoPartial =>
      'Certaines modifications n’ont pas pu être annulées.';

  @override
  String get noticeRedoPartial =>
      'Certaines modifications n’ont pas pu être rétablies.';

  @override
  String get noticeRestHand => 'Vous pouvez poser la main pour écrire.';

  @override
  String get noticeRestHandAction => 'Activer';

  @override
  String get presentKeepTitle => 'Garder ce que vous avez écrit ?';

  @override
  String get presentKeepVersions =>
      'Si vous l’abandonnez, cela reste dans « Versions précédentes ».';

  @override
  String get presentKeepUndo => 'Si vous l’abandonnez, Annuler le rétablit.';

  @override
  String get presentKeep => 'Garder';

  @override
  String get presentDiscard => 'Abandonner ce que j’ai écrit';

  @override
  String outsideUnsupported(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments n’ont pas pu être ajoutés.',
      one: '1 élément n’a pas pu être ajouté.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnreadableImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images n’ont pas pu être lues.',
      one: '1 image n’a pas pu être lue.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnconvertedImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count images sont dans un format que cet appareil ne peut pas convertir.',
      one: '1 image est dans un format que cet appareil ne peut pas convertir.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideImageTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images sont trop volumineuses.',
      one: '1 image est trop volumineuse.',
    );
    return '$_temp0';
  }

  @override
  String get outsidePasteTooLarge =>
      'Il y avait trop de contenu à la fois ; une partie a été laissée de côté.';

  @override
  String outsideTooManyPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count images ont été laissées de côté : il y en avait trop à la fois.',
      one: '1 image a été laissée de côté : il y en avait trop à la fois.',
    );
    return '$_temp0';
  }

  @override
  String get outsideTextTruncated => 'Le texte était trop long et a été coupé.';

  @override
  String get outsideNewerClipboard =>
      'Ce contenu a été copié depuis une version plus récente et ne peut pas être collé ici.';

  @override
  String outsideFailed(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count éléments n’ont pas pu être ajoutés à cause d’un problème dans l’app.',
      one: '1 élément n’a pas pu être ajouté à cause d’un problème dans l’app.',
    );
    return '$_temp0 $detail';
  }

  @override
  String get tplClassDiagram => 'Diagramme de classes';

  @override
  String get tplSequence => 'Séquence';

  @override
  String get tplFlowchart => 'Logigramme';

  @override
  String get tplClientServer => 'Client et serveur';

  @override
  String get tplErModel => 'Modèle de données';

  @override
  String get tplNetwork => 'Réseau';

  @override
  String get tplCircuit => 'Circuit';

  @override
  String get tplBrainstorm => 'Brainstorming';

  @override
  String get tplKanban => 'Tableau de tâches';

  @override
  String get tplRetrospective => 'Rétrospective';

  @override
  String get tplClassEntity => 'Entité';

  @override
  String get tplClassEntityBody => '+ id: Id\n+ creation: Date';

  @override
  String get tplClassUser => 'Utilisateur';

  @override
  String get tplClassUserBody =>
      '+ nom: Texte\n+ email: Texte\n---\n+ commander()';

  @override
  String get tplClassOrder => 'Commande';

  @override
  String get tplClassOrderBody =>
      '+ total: Nombre\n+ statut: Texte\n---\n+ payer()';

  @override
  String get tplClassPlaces => 'passe';

  @override
  String get tplSeqUser => 'Utilisateur';

  @override
  String get tplSeqApp => 'App';

  @override
  String get tplSeqServer => 'Serveur';

  @override
  String get tplSeqRequest => 'Ouvrir la liste';

  @override
  String get tplSeqQuery => 'Lire les éléments';

  @override
  String get tplSeqResult => 'Éléments';

  @override
  String get tplSeqResponse => 'Afficher la liste';

  @override
  String get tplFlowStart => 'Début';

  @override
  String get tplFlowStep => 'Faire le travail';

  @override
  String get tplFlowCheck => 'Est-ce correct ?';

  @override
  String get tplFlowFix => 'Corriger';

  @override
  String get tplFlowEnd => 'Fin';

  @override
  String get tplYes => 'Oui';

  @override
  String get tplNo => 'Non';

  @override
  String get tplCsClient => 'Client';

  @override
  String get tplCsBalancer => 'Répartiteur de charge';

  @override
  String get tplCsServer => 'Serveur';

  @override
  String get tplCsCache => 'Cache';

  @override
  String get tplCsDatabase => 'Base de données';

  @override
  String get tplErCustomer => 'Client';

  @override
  String get tplErCustomerBody => 'PK id\nnom\nemail';

  @override
  String get tplErOrder => 'Commande';

  @override
  String get tplErOrderBody => 'PK id\nFK client_id\ntotal';

  @override
  String get tplErPlaces => 'passe';

  @override
  String get tplNetInternet => 'Internet';

  @override
  String get tplNetFirewall => 'Pare-feu';

  @override
  String get tplNetRouter => 'Routeur';

  @override
  String get tplNetSwitch => 'Commutateur';

  @override
  String get tplNetServer => 'Serveur';

  @override
  String get tplNetLaptop => 'Portable';

  @override
  String get tplBrainTopic => 'Sujet principal';

  @override
  String tplBrainIdea(int n) {
    return 'Idée $n';
  }

  @override
  String get tplKanbanTodo => 'À faire';

  @override
  String get tplKanbanDoing => 'En cours';

  @override
  String get tplKanbanDone => 'Terminé';

  @override
  String tplKanbanTask(int n) {
    return 'Tâche $n';
  }

  @override
  String get tplRetroWell => 'Points forts';

  @override
  String get tplRetroImprove => 'À améliorer';

  @override
  String get tplRetroActions => 'Actions';

  @override
  String get tplRetroNote => 'Ajoutez une note';

  @override
  String get libManagerTitle => 'Bibliothèques de formes';

  @override
  String libManagerShapes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString formes',
      one: '1 forme',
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
      other: '$countString icônes',
      one: '1 icône',
    );
    return '$_temp0';
  }

  @override
  String libManagerRelease(String release) {
    return 'Version $release';
  }

  @override
  String get libManagerAddHeading =>
      'Ajouter une bibliothèque depuis le téléchargement officiel';

  @override
  String get libManagerAddIntro =>
      'Ces jeux d’icônes sont assemblés sur cet appareil à partir du zip publié par leur propriétaire.';

  @override
  String get libManagerAdd => 'Ajouter…';

  @override
  String get libManagerUpdate => 'Mettre à jour…';

  @override
  String get libManagerRemove => 'Retirer';

  @override
  String libManagerRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get libManagerRemoveBody =>
      'Ses icônes quittent le panneau des formes, et les documents qui les utilisent affichent des emplacements vides jusqu’à ce que vous l’ajoutiez de nouveau.';

  @override
  String libManagerRemoveFailed(String name) {
    return 'Impossible de retirer $name.';
  }

  @override
  String packImportTitle(String name) {
    return 'Ajouter $name';
  }

  @override
  String packUpdateTitle(String name) {
    return 'Mettre à jour $name';
  }

  @override
  String get packImportStepDownload =>
      'Téléchargez le jeu d’icônes sur le site de son propriétaire.';

  @override
  String get packImportOpenPage => 'Ouvrir la page de téléchargement';

  @override
  String get packImportCopyAddress => 'Copier l’adresse';

  @override
  String get packImportCopied => 'Adresse copiée';

  @override
  String get packImportOpenFailed =>
      'Impossible d’ouvrir le navigateur. Copiez l’adresse et ouvrez-la vous-même.';

  @override
  String get packImportStepChoose =>
      'Choisissez le fichier zip que vous avez téléchargé. Si les icônes sont réparties dans plusieurs zips, choisissez-les tous à la fois.';

  @override
  String get packImportChoose => 'Choisir les fichiers zip…';

  @override
  String get packImportBuilding => 'Création de la bibliothèque…';

  @override
  String packImportAdded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString icônes ajoutées au panneau des formes.',
      one: '1 icône ajoutée au panneau des formes.',
    );
    return '$_temp0';
  }

  @override
  String packImportNotThisDownload(String name) {
    return 'Ces fichiers ne sont pas le jeu d’icônes de $name. Choisissez le zip de la page du propriétaire.';
  }

  @override
  String packImportUnreadable(String file) {
    return '« $file » n’est pas un fichier zip lisible.';
  }

  @override
  String get packImportFailed =>
      'Impossible de créer ou d’enregistrer la bibliothèque.';

  @override
  String get packImportLocal =>
      'La bibliothèque est créée sur cet appareil. Rien n’est envoyé.';

  @override
  String get packImportDone => 'OK';

  @override
  String get packImportLocalWeb =>
      'La bibliothèque est créée dans ce navigateur et y reste. Rien n’est envoyé.';

  @override
  String get homeTitle => 'Documents';

  @override
  String get homeMore => 'Plus';

  @override
  String get homeNewTooltip => 'Nouveau document';

  @override
  String get homeAllTemplates => 'Tous les modèles';

  @override
  String get menuOpenDocuments => 'Documents ouverts';

  @override
  String get menuLibraries => 'Bibliothèques de formes…';

  @override
  String get docActions => 'Actions du document';

  @override
  String get dialogOk => 'OK';

  @override
  String get aboutLicenses => 'Licences';

  @override
  String get licensesTitle => 'Licences';

  @override
  String get settingsPenSection => 'Stylo';

  @override
  String plusTitle(String plan) {
    return '$plan';
  }

  @override
  String get plusHeadline => 'Tout, sans limites';

  @override
  String plusReasonPapers(String plan) {
    return 'Ce papier fait partie de $plan';
  }

  @override
  String plusReasonCovers(String plan) {
    return 'Cette couverture fait partie de $plan';
  }

  @override
  String plusReasonTemplates(String plan) {
    return 'Les modèles prêts à l’emploi font partie de $plan';
  }

  @override
  String plusReasonLibraries(String plan) {
    return 'L’import de bibliothèques fait partie de $plan';
  }

  @override
  String plusReasonShapes(String plan) {
    return 'Vos propres formes font partie de $plan';
  }

  @override
  String get plusBenefitPapers => 'Tous les papiers et couvertures';

  @override
  String get plusBenefitPapersDetail =>
      'Cornell, agendas, musique, ingénierie et plus';

  @override
  String get plusBenefitTemplates => 'Modèles prêts à l’emploi';

  @override
  String get plusBenefitTemplatesDetail =>
      'Diagrammes de classes, logigrammes, réseaux, kanban et plus';

  @override
  String get plusBenefitLibraries => 'Import de bibliothèques de formes';

  @override
  String get plusBenefitLibrariesDetail =>
      'Ajoutez des bibliothèques créées par d’autres, ou faites vos propres formes';

  @override
  String get plusOfferYearly => 'Annuel';

  @override
  String get plusOfferMonthly => 'Mensuel';

  @override
  String get plusOfferLifetime => 'À vie';

  @override
  String plusPriceYearly(String price) {
    return '$price par an';
  }

  @override
  String plusPriceMonthly(String price) {
    return '$price par mois';
  }

  @override
  String plusPriceLifetime(String price) {
    return '$price, payé une fois';
  }

  @override
  String plusTrialBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours offerts',
      one: '$days jour offert',
    );
    return '$_temp0';
  }

  @override
  String get plusBuy => 'Continuer';

  @override
  String get plusRestore => 'Restaurer les achats';

  @override
  String get plusTerms =>
      'Les abonnements se renouvellent jusqu’à leur annulation.';

  @override
  String get plusPreviewNote => 'Aperçu : rien n’est facturé.';

  @override
  String get plusDodoNote =>
      'Les paiements sont traités par Dodo Payments, notre revendeur et vendeur officiel.';

  @override
  String get plusManageEmailed =>
      'Nous vous avons envoyé un e-mail avec le lien pour gérer votre abonnement.';

  @override
  String get plusManageFromReceipt =>
      'Ouvrez le lien dans l’e-mail de reçu de Dodo Payments pour gérer votre abonnement, ou écrivez à l’assistance.';

  @override
  String get plusUnavailable =>
      'La boutique est injoignable pour le moment. Réessayez dans un instant.';

  @override
  String get plusOpenCheckout => 'Ouvrir la page de paiement';

  @override
  String get plusRetry => 'Réessayer';

  @override
  String get plusFailed => 'L’achat n’a pas pu être finalisé.';

  @override
  String get plusNothingToRestore =>
      'Il n’y a aucun achat antérieur sur ce compte.';

  @override
  String plusActiveTitle(String plan) {
    return '$plan est actif';
  }

  @override
  String get plusActiveBody => 'Merci. Tout est débloqué sur cet appareil.';

  @override
  String get plusDone => 'OK';

  @override
  String get settingsPlanFree => 'Version gratuite';

  @override
  String settingsPlanSee(String plan) {
    return 'Voir $plan';
  }

  @override
  String get audioTitle => 'Enregistrements';

  @override
  String get audioRecord => 'Enregistrer';

  @override
  String get audioStop => 'Arrêter l’enregistrement';

  @override
  String get audioHint => 'Le son est gardé avec cette page.';

  @override
  String get audioEmpty => 'Aucun enregistrement sur cette page.';

  @override
  String get audioPlay => 'Lire';

  @override
  String get audioPause => 'Pause';

  @override
  String get audioDelete => 'Supprimer l’enregistrement';

  @override
  String get audioPosition => 'Position dans l’enregistrement';

  @override
  String get audioDenied =>
      'Autorisez le micro dans les réglages du système pour enregistrer.';

  @override
  String get audioUnavailable => 'Cet appareil ne peut pas enregistrer de son.';

  @override
  String get audioSaved => 'Enregistrement gardé sur cette page';

  @override
  String get pageTextTitle => 'Texte de cette page';

  @override
  String get pageTextReading => 'Lecture de la page…';

  @override
  String get pageTextEmpty => 'Aucun texte trouvé sur cette page.';

  @override
  String get pageTextFailed => 'La page n’a pas pu être lue.';

  @override
  String get pageTextRetry => 'Réessayer';

  @override
  String get pageTextHint =>
      'Lu sur cet appareil. Vérifiez-le avant de l’utiliser.';

  @override
  String get pageTextCopy => 'Copier le texte';

  @override
  String get pageTextCopied => 'Texte copié';

  @override
  String get cmdAiCreate => 'Créer avec l’IA…';

  @override
  String get cmdAiOrganize => 'Organiser avec l’IA…';

  @override
  String get cmdAiComplete => 'Compléter avec l’IA…';

  @override
  String plusReasonAi(String plan) {
    return 'L’IA dans vos documents fait partie de $plan';
  }

  @override
  String get aiDoneCreate => 'Ajouté. Un seul Annuler suffit pour l’enlever.';

  @override
  String get aiDoneOrganize =>
      'Page organisée. Un seul Annuler la remet comme avant.';

  @override
  String get aiDoneComplete =>
      'Texte complété. Un seul Annuler suffit pour l’enlever.';

  @override
  String get aiDoneShape => 'Ajoutée à Mes formes.';

  @override
  String get aiShapeTitle => 'Créer une forme avec l’IA';

  @override
  String get aiShapeAction => 'Créer la forme';

  @override
  String get aiShapePromptLabel => 'Décrivez la forme';

  @override
  String get aiShapePromptHint =>
      'Une pompe centrifuge, un robinet à boisseau sphérique, un serveur en rack, un logo éclair tout simple…';

  @override
  String get aiShapeNameLabel => 'Nom';

  @override
  String get aiShapeAdd => 'Ajouter à Mes formes';

  @override
  String get aiShapeAddInsert => 'Ajouter et insérer';

  @override
  String get aiShapeAgain => 'En essayer une autre';

  @override
  String get aiShapePreviewNote =>
      'Elle suit les couleurs de votre document et se relie comme toute autre forme.';

  @override
  String shapesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count formes ajoutées à Mes formes.',
      one: '1 forme ajoutée à Mes formes.',
    );
    return '$_temp0';
  }

  @override
  String get shapesPartsLeftOut =>
      'Le texte et les images des fichiers ont été laissés de côté.';

  @override
  String shapeUploadNoDrawing(String name) {
    return '« $name » ne contient aucun dessin à garder : seules les lignes et les zones remplies deviennent une forme.';
  }

  @override
  String shapeUploadTooLarge(String name) {
    return '« $name » est trop détaillé pour devenir une forme.';
  }

  @override
  String shapeUploadUnreadable(String name) {
    return '« $name » n’est pas un dessin SVG.';
  }

  @override
  String get shapeUploadFailed => 'Impossible d’enregistrer Mes formes.';

  @override
  String get myShapesTitle => 'Mes formes';

  @override
  String get myShapesRename => 'Renommer';

  @override
  String get myShapesRemove => 'Retirer';

  @override
  String myShapesRemoveTitle(String name) {
    return 'Retirer « $name » ?';
  }

  @override
  String get myShapesRemoveBody =>
      'Elle quitte Mes formes. Les documents qui l’utilisent la gardent.';

  @override
  String get myShapesNone => 'Aucune forme pour l’instant.';

  @override
  String aiRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il vous reste $count actions IA ce mois-ci.',
      one: 'Il vous reste 1 action IA ce mois-ci.',
      zero: 'Il ne vous reste aucune action IA ce mois-ci.',
    );
    return '$_temp0';
  }

  @override
  String get aiSignedOut => 'Reconnectez-vous pour utiliser l’IA.';

  @override
  String aiNeedsPlus(String plan) {
    return 'L’IA nécessite $plan.';
  }

  @override
  String get aiLimitReached =>
      'Vous avez utilisé toutes les actions IA de ce mois. Elles se renouvellent le mois prochain.';

  @override
  String get aiDeclined =>
      'L’IA a refusé cette demande. Essayez de la formuler autrement.';

  @override
  String get aiIncomplete =>
      'La réponse est arrivée incomplète. Essayez une demande plus petite.';

  @override
  String get aiTooLarge =>
      'Il y a trop de texte à envoyer. Essayez-en un plus court.';

  @override
  String get aiSlowDown =>
      'Trop de demandes en une minute. Patientez un instant et réessayez.';

  @override
  String get aiBusy =>
      'L’IA est très sollicitée en ce moment. Réessayez dans quelques minutes.';

  @override
  String get aiUnavailable =>
      'L’IA n’est pas disponible pour le moment. Réessayez plus tard.';

  @override
  String get aiNetwork =>
      'Pas de connexion au serveur. Vérifiez votre accès à Internet et réessayez.';

  @override
  String get aiBadAnswer =>
      'La réponse de l’IA n’a pas pu être utilisée. Réessayez.';

  @override
  String aiPlanPending(String plan) {
    return 'Votre achat de $plan n’est pas encore arrivé sur votre compte. Réessayez dans une minute.';
  }

  @override
  String get aiNothingToOrganize =>
      'Il n’y a aucune note avec du texte à organiser sur cette page.';

  @override
  String get aiNothingToComplete => 'Sélectionnez un texte à compléter.';

  @override
  String get aiCreateTitle => 'Créer avec l’IA';

  @override
  String get aiCreateAction => 'Créer';

  @override
  String get aiOrganizeTitle => 'Organiser avec l’IA';

  @override
  String get aiOrganizeAction => 'Organiser';

  @override
  String get aiCompleteTitle => 'Compléter avec l’IA';

  @override
  String get aiCompleteAction => 'Continuer le texte';

  @override
  String get aiCreatePromptLabel => 'Décrivez ce qu’il faut dessiner';

  @override
  String get aiCreatePromptHint =>
      'Un cœur, une maison avec un arbre, ou une app web avec connexion et base de données';

  @override
  String get aiPreparing => 'Lecture de la page…';

  @override
  String aiOrganizeSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count notes de cette page seront mises en ordre avec des titres de section. Rien n’est supprimé.',
      one:
          '1 note de cette page sera mise en ordre avec des titres de section. Rien n’est supprimé.',
    );
    return '$_temp0';
  }

  @override
  String get aiCompleteSummary =>
      'Le texte sélectionné sera prolongé à la suite de ce qu’il dit déjà.';

  @override
  String get aiWorking => 'L’IA y travaille…';

  @override
  String aiPrivacyNote(String app) {
    return 'Ce que vous envoyez va au service d’IA de $app pour obtenir une réponse. Vérifiez ce qu’elle écrit.';
  }

  @override
  String get aiTryAgain => 'Réessayer';

  @override
  String get accountProblemNetwork =>
      'Pas de connexion au serveur. Vérifiez votre accès à Internet et réessayez.';

  @override
  String get accountProblemCredentials =>
      'L’e-mail ou le mot de passe est incorrect.';

  @override
  String get accountProblemEmailTaken =>
      'Un compte existe déjà avec cet e-mail. Connectez-vous plutôt.';

  @override
  String get accountProblemEmail => 'Cet e-mail ne semble pas correct.';

  @override
  String accountPasswordHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Au moins $count caractères.',
    );
    return '$_temp0';
  }

  @override
  String get accountProblemSlowDown =>
      'Trop de tentatives. Patientez un instant et réessayez.';

  @override
  String get accountProblemSignedOut =>
      'Votre session a pris fin. Reconnectez-vous.';

  @override
  String get accountProblemUnavailable =>
      'Le serveur n’a pas pu le faire pour le moment. Réessayez plus tard.';

  @override
  String get accountSignedInNotice => 'Vous êtes connecté.';

  @override
  String get accountName => 'Nom';

  @override
  String get accountEmail => 'E-mail';

  @override
  String get accountPassword => 'Mot de passe';

  @override
  String get accountShowPassword => 'Afficher le mot de passe';

  @override
  String get accountHidePassword => 'Masquer le mot de passe';

  @override
  String accountIntro(String plan) {
    return 'Un compte vous permet d’utiliser l’IA de $plan. Vos documents restent sur cet appareil.';
  }

  @override
  String get accountSignInTab => 'Se connecter';

  @override
  String get accountCreateTab => 'Créer un compte';

  @override
  String get accountSignInTitle => 'Se connecter';

  @override
  String get accountCreateTitle => 'Créer un compte';

  @override
  String get accountSignInAction => 'Se connecter';

  @override
  String get accountCreateAction => 'Créer un compte';

  @override
  String get accountDeletedNotice => 'Votre compte a été supprimé.';

  @override
  String get accountDeleteTitle => 'Supprimer le compte';

  @override
  String accountDeleteBody(String email) {
    return 'Le compte $email, vos projets dans le cloud, leurs fichiers et votre place dans les projets partagés avec vous sont supprimés définitivement. Les documents de cet appareil ne changent pas.';
  }

  @override
  String accountDeleteStore(String plan) {
    return 'Supprimer le compte n’annule pas un abonnement $plan acheté sur l’App Store ou Google Play. Annulez-le dans les réglages d’abonnement de la boutique :';
  }

  @override
  String get accountStoreApple => 'Abonnements App Store';

  @override
  String get accountStoreGoogle => 'Abonnements Google Play';

  @override
  String get accountDeleteAction => 'Supprimer mon compte';

  @override
  String get settingsAccountSection => 'Compte';

  @override
  String settingsAccountFooter(String plan) {
    return 'Un compte est nécessaire pour l’IA de $plan. Vos documents restent sur cet appareil.';
  }

  @override
  String get settingsAccountSignIn => 'Se connecter ou créer un compte';

  @override
  String get settingsAccountSignOut => 'Se déconnecter';

  @override
  String get settingsAccountDelete => 'Supprimer le compte…';

  @override
  String get plusBenefitAi => 'L’IA qui dessine et organise pour vous';

  @override
  String get plusBenefitAiDetail =>
      'Dessins et diagrammes à partir d’une description, notes classées en sections, textes prolongés';

  @override
  String get cloudSection => 'Copie dans le cloud';

  @override
  String get cloudStatusSynced => 'À jour';

  @override
  String get cloudStatusSyncing => 'Synchronisation…';

  @override
  String get cloudStatusOffline => 'Hors ligne';

  @override
  String cloudStatusNeedsPlus(String plan) {
    return 'Nécessite $plan';
  }

  @override
  String cloudStatusTooltip(String state) {
    return 'Copie dans le cloud : $state';
  }

  @override
  String get cloudFooterOn =>
      'Vos documents sont copiés dans le cloud et apparaissent sur vos autres appareils connectés à ce compte. Ils restent aussi sur cet appareil, et vous pouvez continuer à travailler hors ligne.';

  @override
  String get cloudFooterOffline =>
      'Les modifications sont gardées sur cet appareil et partent dans le cloud dès que vous êtes de nouveau en ligne.';

  @override
  String cloudFooterNeedsPlus(String plan) {
    return 'Avec $plan, vos documents sont copiés dans le cloud et apparaissent sur vos autres appareils. Les projets que l’on partage avec vous restent à jour sans lui.';
  }

  @override
  String get cloudJoin => 'Rejoindre un projet partagé…';

  @override
  String cloudNoticeRefused(String title) {
    return 'Une modification de « $title » n’a pas pu être enregistrée dans le cloud et a été annulée.';
  }

  @override
  String cloudNoticeRemoved(String title) {
    return '« $title » n’est plus partagé avec vous. Il reste sur cet appareil.';
  }

  @override
  String cloudNoticeOwnerNeedsPlus(String title, String plan) {
    return 'Les modifications de « $title » attendent que son propriétaire ait de nouveau $plan.';
  }

  @override
  String get shareMenu => 'Partager un lien…';

  @override
  String get sendPdf => 'Envoyer en PDF…';

  @override
  String get savePdf => 'Enregistrer en PDF…';

  @override
  String get sendCopy => 'Envoyer une copie…';

  @override
  String get sendCopyDetail =>
      'Tout le document dans un fichier .formea, à modifier dans Formea. Sans compte.';

  @override
  String get shareIntro =>
      'Envoyez un lien et travaillez ensemble sur le même document. Chacun voit les modifications.';

  @override
  String get shareSendLink => 'Partager le lien';

  @override
  String get shareHaveAccount => 'J’ai déjà un compte';

  @override
  String get shareMe => 'Vous';

  @override
  String shareProblemPlanPending(String plan) {
    return 'Nous confirmons votre $plan auprès de la boutique. Réessayez dans une minute : vous ne serez pas facturé une seconde fois.';
  }

  @override
  String get joinInvitedIntro =>
      'Vous êtes invité à un document partagé. Rejoignez-le pour l’ouvrir et voir les modifications en direct.';

  @override
  String get shareUnnamed => 'Quelqu’un';

  @override
  String get shareTitle => 'Partager';

  @override
  String shareNeedsPlus(String plan) {
    return 'Partager vos documents nécessite $plan. Rejoindre les projets que l’on partage avec vous est gratuit.';
  }

  @override
  String get shareRoleEdit => 'Peut modifier';

  @override
  String get shareRoleView => 'Peut voir';

  @override
  String get shareRoleOwner => 'Propriétaire';

  @override
  String get shareCopyLink => 'Copier le lien';

  @override
  String get shareLinkCopied => 'Lien copié.';

  @override
  String get shareLinkFooter =>
      'Toute personne ayant le lien peut rejoindre le projet, gratuitement. Il est valable 7 jours et pour 10 personnes au maximum.';

  @override
  String get shareRevoke => 'Désactiver les liens';

  @override
  String get shareRevoked =>
      'Liens désactivés. Les personnes déjà présentes restent.';

  @override
  String get sharePeopleSection => 'Personnes';

  @override
  String shareYou(String name) {
    return '$name (vous)';
  }

  @override
  String shareRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get shareRemoveBody =>
      'Cette personne garde la copie sur son appareil mais ne voit plus les modifications.';

  @override
  String get shareRemoveAction => 'Retirer';

  @override
  String get shareViewOnly =>
      'Vous pouvez voir ce projet. Son propriétaire peut vous autoriser à le modifier.';

  @override
  String get shareLeave => 'Quitter le projet';

  @override
  String get shareLeaveTitle => 'Quitter ce projet ?';

  @override
  String get shareLeaveBody =>
      'Le document reste sur cet appareil, sans les modifications que les autres feront à partir de maintenant.';

  @override
  String get shareDelete => 'Supprimer la copie dans le cloud';

  @override
  String get shareDeleteTitle => 'Supprimer la copie dans le cloud ?';

  @override
  String get shareDeleteBody =>
      'Le projet et ses fichiers quittent le cloud pour tous ses membres. Le document reste sur cet appareil, et sur les leurs.';

  @override
  String get shareDeleteAction => 'Supprimer';

  @override
  String get shareProblemNetwork =>
      'Le cloud est injoignable. Réessayez quand vous serez en ligne.';

  @override
  String shareProblemOwnerNeedsPlus(String plan) {
    return 'Son propriétaire doit avoir $plan pour que d’autres puissent le rejoindre.';
  }

  @override
  String get shareProblemNotOwner =>
      'Seul le propriétaire du projet peut faire cela.';

  @override
  String get shareProblemBadLink => 'Ce n’est pas un lien d’invitation.';

  @override
  String get shareProblemExpired => 'Ce lien a expiré ou a été désactivé.';

  @override
  String get shareProblemFull => 'Ce projet a atteint sa limite.';

  @override
  String get joinTitle => 'Rejoindre un projet';

  @override
  String get joinIntro => 'Collez le lien d’invitation que vous avez reçu.';

  @override
  String get joinField => 'Lien d’invitation';

  @override
  String get joinAction => 'Rejoindre';

  @override
  String get joinDone =>
      'C’est fait. Le document apparaît dans votre bibliothèque dans un instant.';

  @override
  String get plusBenefitCloud => 'Copie dans le cloud sur tous vos appareils';

  @override
  String get plusBenefitCloudDetail =>
      'Vos documents, avec leurs PDF, images et enregistrements, à jour partout';

  @override
  String get plusBenefitShare => 'Partage par lien';

  @override
  String get plusBenefitShareDetail =>
      'Invitez à voir ou à modifier ; vos invités participent gratuitement';

  @override
  String get aiBarLabel => 'IA';

  @override
  String get aiBarTooltip => 'Demander à l’IA';

  @override
  String plusGet(String plan) {
    return 'Obtenir $plan';
  }

  @override
  String get settingsHelpSection => 'Aide';

  @override
  String get feedbackMenu => 'Envoyer un commentaire';

  @override
  String get feedbackTitle => 'Envoyer un commentaire';

  @override
  String get feedbackKindLabel => 'De quoi s’agit-il ?';

  @override
  String get feedbackKindBug => 'Bug';

  @override
  String get feedbackKindIdea => 'Idée';

  @override
  String get feedbackKindOther => 'Autre';

  @override
  String get feedbackTextLabel => 'Votre message';

  @override
  String get feedbackPlaceholderBug =>
      'Que s’est-il passé, et à quoi vous attendiez-vous ?';

  @override
  String get feedbackPlaceholderIdea => 'Qu’aimeriez-vous pouvoir faire ?';

  @override
  String get feedbackPlaceholderOther => 'Dites-nous ce que vous voulez.';

  @override
  String get feedbackSentAlong =>
      'Envoyé avec votre message : la version de l’app, la plateforme et la langue. Rien d’autre sur vous.';

  @override
  String get feedbackSentAlongSignedIn =>
      'Envoyé avec votre message : la version de l’app, la plateforme, la langue et votre compte, pour savoir qu’il vient de vous.';

  @override
  String get feedbackSend => 'Envoyer';

  @override
  String get feedbackRetry => 'Réessayer';

  @override
  String get feedbackThanks => 'Merci ! Nous lisons chaque message.';

  @override
  String get feedbackErrorSlowDown =>
      'Vous avez envoyé plusieurs messages en peu de temps. Réessayez plus tard.';

  @override
  String get feedbackErrorNetwork =>
      'Serveur injoignable. Vérifiez votre connexion et réessayez.';

  @override
  String get feedbackErrorUnavailable =>
      'Le message n’a pas pu être envoyé pour le moment. Réessayez dans un instant.';

  @override
  String get feedbackErrorText => 'Le message est vide ou trop long.';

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
    return 'Économisez $percent %';
  }

  @override
  String plusPerMonthEquivalent(String price) {
    return 'Soit $price par mois';
  }

  @override
  String plusStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Essayer $days jours gratuits',
      one: 'Essayer $days jour gratuit',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenYearly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Gratuit pendant $days jours, puis $price par an. Annulez à tout moment.',
      one:
          'Gratuit pendant $days jour, puis $price par an. Annulez à tout moment.',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenMonthly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Gratuit pendant $days jours, puis $price par mois. Annulez à tout moment.',
      one:
          'Gratuit pendant $days jour, puis $price par mois. Annulez à tout moment.',
    );
    return '$_temp0';
  }

  @override
  String get plusLifetimeNote => 'Un seul paiement. À vous pour toujours.';

  @override
  String get plusTermsOfUse => 'Conditions d’utilisation';

  @override
  String get plusPrivacyPolicy => 'Politique de confidentialité';

  @override
  String plusReasonCloud(String plan) {
    return 'La copie dans le cloud fait partie de $plan';
  }

  @override
  String get welcomeSkip => 'Passer';

  @override
  String get welcomeNext => 'Suivant';

  @override
  String get welcomeStart => 'Commencer';

  @override
  String welcomePageOf(int page, int count) {
    return 'Page $page sur $count';
  }

  @override
  String get welcomeToolsTitle =>
      'Notes, tableau blanc et diagrammes au même endroit';

  @override
  String get welcomeToolsBody =>
      'Des cahiers manuscrits, un tableau blanc libre et des diagrammes d’ingénierie, dans la même app.';

  @override
  String get welcomeYoursTitle => 'Vos documents sont à vous';

  @override
  String get welcomeYoursUnlimited => 'Illimités et gratuits sur cet appareil';

  @override
  String get welcomeYoursExport => 'PDF et toutes les exportations inclus';

  @override
  String get welcomeYoursNoAccount => 'Aucun compte nécessaire';

  @override
  String welcomePlusTitleTrial(String plan) {
    return 'Essayez $plan gratuitement';
  }

  @override
  String welcomePlusTitle(String plan) {
    return 'Allez plus loin avec $plan';
  }

  @override
  String get welcomePlusTemplates => 'Modèles, papiers et couvertures';

  @override
  String get welcomePlusNote =>
      'C’est facultatif. Tout le reste demeure gratuit.';

  @override
  String get welcomeSeePlan => 'Voir l’offre';

  @override
  String get welcomeContinueFree => 'Continuer gratuitement';

  @override
  String backupNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vos $count documents ne sont que sur cet appareil',
      one: 'Votre $count document n’est que sur cet appareil',
    );
    return '$_temp0';
  }

  @override
  String get backupNudgeBody =>
      'Gardez-en une copie gratuite dans un seul fichier, sans compte.';

  @override
  String backupNudgeCloud(String plan) {
    return 'Copie dans le cloud avec $plan';
  }

  @override
  String get backupNudgeDismiss => 'Ne plus afficher';

  @override
  String get cmdExportVideo => 'Vidéo…';

  @override
  String get videoTitle => 'Exporter une vidéo';

  @override
  String get videoFormat => 'Format';

  @override
  String get videoFormatVertical => 'Vertical';

  @override
  String get videoFormatHorizontal => 'Horizontal';

  @override
  String get videoFormatSquare => 'Carré';

  @override
  String get videoLength => 'Durée';

  @override
  String videoSeconds(int count) {
    return '$count s';
  }

  @override
  String videoMinutes(int count) {
    return '$count min';
  }

  @override
  String get videoHand => 'Main';

  @override
  String get videoHandHand => 'Main';

  @override
  String get videoHandPen => 'Stylo seul';

  @override
  String get videoHandNone => 'Rien';

  @override
  String videoWatermark(String app) {
    return 'Fait avec $app';
  }

  @override
  String videoFreeNote(int seconds, String mark, String plan) {
    return 'Vidéos gratuites : jusqu’à $seconds s en 720p, sur le tableau blanc, avec un petit « $mark ». Essayez tout dans l’aperçu ; $plan les crée en 1080p sans la mention.';
  }

  @override
  String get videoEmpty =>
      'Cette page est vide, il n’y a donc rien à dessiner pour l’instant.';

  @override
  String get videoMake => 'Créer la vidéo';

  @override
  String videoWorking(int percent) {
    return 'Création de la vidéo… $percent %';
  }

  @override
  String get videoDone => 'Votre vidéo est prête.';

  @override
  String get videoShare => 'Partager';

  @override
  String get videoSave => 'Enregistrer…';

  @override
  String get videoSaveToPhotos => 'Enregistrer dans Photos';

  @override
  String get videoSavedToPhotos => 'Enregistrée dans Photos.';

  @override
  String get videoPhotosFailed =>
      'La vidéo n’a pas pu être enregistrée dans Photos. Vérifiez dans Réglages que l’app peut ajouter des photos.';

  @override
  String get videoFailed => 'La vidéo n’a pas pu être créée sur cet appareil.';

  @override
  String get videoRetry => 'Réessayer';

  @override
  String get videoBoard => 'Tableau';

  @override
  String get videoBoardWhite => 'Tableau blanc';

  @override
  String get videoBoardChalk => 'Tableau noir';

  @override
  String get videoBoardGlass => 'Verre';

  @override
  String get videoBoardGreen => 'Fond vert';

  @override
  String get videoBoardGreenHint =>
      'Un fond vert uni, pour placer le dessin sur d’autres images dans votre logiciel de montage.';

  @override
  String get videoTool => 'Outil';

  @override
  String get videoToolPen => 'Stylo';

  @override
  String get videoToolMarker => 'Feutre';

  @override
  String get videoToolChalk => 'Craie';

  @override
  String get videoToolPencil => 'Crayon';

  @override
  String get videoSkin => 'Couleur de peau';

  @override
  String videoSkinTone(int number) {
    return 'Couleur de peau $number';
  }

  @override
  String get videoSleeve => 'Manche';

  @override
  String videoSleeveColor(int number) {
    return 'Manche $number';
  }

  @override
  String get videoSleeveNone => 'Sans manche';

  @override
  String get videoLeftHanded => 'Main gauche';

  @override
  String get videoPages => 'Pages';

  @override
  String get videoPagesCurrent => 'Cette page';

  @override
  String get videoPagesAll => 'Toutes les pages';

  @override
  String get videoClean => 'Retirer le filigrane';

  @override
  String get videoPlanChalk =>
      'Votre vidéo avec le tableau noir et sans filigrane';

  @override
  String get videoPlanGlass =>
      'Votre vidéo avec le tableau en verre et sans filigrane';

  @override
  String get videoPlanGreen =>
      'Votre vidéo avec le fond vert et sans filigrane';

  @override
  String get videoPlanHand =>
      'Votre vidéo avec la main choisie et sans filigrane';

  @override
  String get videoPlanPages =>
      'Votre vidéo avec toutes les pages et sans filigrane';

  @override
  String videoPlanLength(String length) {
    return 'Votre vidéo de $length sans filigrane';
  }

  @override
  String get videoPlanClean => 'Votre vidéo en 1080p sans filigrane';

  @override
  String get videoPlanFree => 'La créer avec les options gratuites';

  @override
  String get videoKeepEditing =>
      'Continuez le montage dans CapCut ou tout autre éditeur';

  @override
  String get videoAgain => 'Changer les options';

  @override
  String plusReasonVideo(String plan) {
    return 'Tous les tableaux et mains, les vidéos plus longues et sans filigrane font partie de $plan';
  }

  @override
  String get plusBenefitVideo => 'Des vidéos à votre goût, sans filigrane';

  @override
  String get plusBenefitVideoDetail =>
      'Tableau noir, verre et fond vert, toutes les mains, toutes les pages, jusqu’à 3 min en 1080p';

  @override
  String get settingsDeviceAccount => 'Compte sur cet appareil';

  @override
  String settingsDeviceAccountDetail(String plan) {
    return 'Ajoutez votre e-mail pour utiliser $plan sur vos autres appareils';
  }

  @override
  String get settingsDeviceAccountAddEmail => 'Ajouter votre e-mail';

  @override
  String settingsDeviceAccountFooter(String plan) {
    return 'Si vous vous connectez à un compte que vous avez déjà, touchez-y Restaurer les achats pour y retrouver $plan.';
  }

  @override
  String get accountDeleteBodyDevice =>
      'Le compte de cet appareil, vos projets dans le cloud, leurs fichiers et votre place dans les projets partagés avec vous sont supprimés définitivement. Les documents de cet appareil ne changent pas.';

  @override
  String get settingsPlusDetailAi =>
      'L’IA qui dessine, tous les papiers et modèles, et plus';

  @override
  String get settingsPlusDetail =>
      'Tous les papiers, couvertures et modèles, et plus';

  @override
  String plusWelcomeTitle(String plan) {
    return 'Bienvenue dans $plan';
  }

  @override
  String get plusWelcomeBody => 'Tout ceci vous est maintenant ouvert.';

  @override
  String get plusWelcomeStart => 'Commencer';

  @override
  String get plusTryIt => 'Essayer';

  @override
  String plusOwnedTitle(String plan) {
    return 'Votre $plan';
  }

  @override
  String get plusOwnedManage => 'Gérer l’abonnement';

  @override
  String get plusOwnedOpenPage => 'Ouvrir la page de l’abonnement';

  @override
  String get plusOwnedRenews =>
      'Votre abonnement se renouvelle automatiquement. Vous pouvez le modifier ou l’annuler à tout moment.';

  @override
  String get plusOwnedLifetime => 'À vous pour toujours, sans renouvellement.';

  @override
  String get settingsPlusOwnedDetail => 'Tout est débloqué';

  @override
  String packDownloadUsageBy(String owner) {
    return 'Ce que $owner dit de ces icônes';
  }

  @override
  String packDownloadOwnerPage(String owner) {
    return 'Ouvrir la page de $owner';
  }

  @override
  String get packDownloadAdd => 'Télécharger et ajouter';

  @override
  String get packDownloadUpdate => 'Télécharger et mettre à jour';

  @override
  String packDownloadFrom(String owner) {
    return 'Le zip vient directement de $owner sur cet appareil et est supprimé une fois la bibliothèque créée.';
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

    return 'Téléchargement… $doneString sur $totalString Mo';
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

    return 'Téléchargement du zip $file sur $files… $doneString sur $totalString Mo';
  }

  @override
  String packDownloadProgressNoSize(double done) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);

    return 'Téléchargement… $doneString Mo';
  }

  @override
  String get packDownloadCancel => 'Annuler';

  @override
  String get packDownloadCancelled =>
      'Téléchargement arrêté. Rien n’a été ajouté.';

  @override
  String packDownloadFailed(String owner) {
    return 'Impossible de télécharger depuis $owner, ou le téléchargement a été interrompu. Vérifiez la connexion et réessayez.';
  }

  @override
  String packDownloadUnexpected(String owner) {
    return 'Ce qui vient de $owner n’est pas son jeu d’icônes ; il a peut-être été déplacé. Ouvrez sa page, téléchargez le zip et utilisez « J’ai déjà le zip ».';
  }

  @override
  String get packDownloadHaveZip => 'J’ai déjà le zip';

  @override
  String get accountContinueApple => 'Continuer avec Apple';

  @override
  String get accountContinueGoogle => 'Continuer avec Google';

  @override
  String get accountContinueEmail => 'Continuer avec un e-mail';

  @override
  String get accountSocialEmailTaken =>
      'Cet e-mail a déjà un compte. Continuez avec votre e-mail et connectez-vous avec son mot de passe.';

  @override
  String accountSocialFailed(String provider) {
    return 'Connexion avec $provider impossible. Réessayez.';
  }

  @override
  String plusWebBody(String plan, String app) {
    return '$plan s’achète dans l’app $app pour téléphone, tablette ou ordinateur. Connectez-vous ici avec le compte que vous y utilisez, et tout fonctionne aussi dans votre navigateur.';
  }

  @override
  String get plusWebSignIn => 'Déjà abonné ? Se connecter';

  @override
  String get plusWebCheck => 'Vérifier de nouveau mon offre';

  @override
  String plusWebNotYet(String plan) {
    return 'Ce compte n’a pas encore $plan.';
  }

  @override
  String get plusWebPricing => 'Offres et prix';

  @override
  String get plusWebDownload => 'Télécharger l’app';

  @override
  String get accountStaySignedIn => 'Rester connecté sur ce navigateur';

  @override
  String get accountStaySignedInHint =>
      'Désactivez cette option sur un ordinateur partagé : fermer l’onglet vous déconnecte.';

  @override
  String tabElsewhereTitle(String app) {
    return '$app est ouvert dans un autre onglet';
  }

  @override
  String get tabElsewhereBody =>
      'Vos documents sont gardés dans ce navigateur, et un seul onglet à la fois y travaille pour que rien ne soit écrasé.';

  @override
  String tabElsewhereUseHere(String app) {
    return 'Utiliser $app ici';
  }

  @override
  String get cmdInsertMermaid => 'Diagramme Mermaid…';

  @override
  String get mermaidTitle => 'Diagramme Mermaid';

  @override
  String get mermaidFieldLabel => 'Texte Mermaid';

  @override
  String get mermaidFieldHint =>
      'flowchart TD\n  A[Début] --> B(Vérifier)\n  B -->|OK| C[Fin]';

  @override
  String get mermaidPaste => 'Coller';

  @override
  String get mermaidInsert => 'Insérer le diagramme';

  @override
  String mermaidElements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return '$_temp0';
  }

  @override
  String mermaidLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count liens',
      one: '1 lien',
      zero: 'aucun lien',
    );
    return '$_temp0';
  }

  @override
  String mermaidReady(String elements, String links) {
    return '$elements, $links. Ils deviennent des formes à déplacer et à modifier.';
  }

  @override
  String mermaidNotDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ces $count lignes ne seront pas dans le dessin :',
      one: 'Cette ligne ne sera pas dans le dessin :',
    );
    return '$_temp0';
  }

  @override
  String mermaidNotDrawnLine(int line, String text) {
    return 'Ligne $line : $text';
  }

  @override
  String mermaidNotDrawnMore(int count) {
    return 'et $count de plus';
  }

  @override
  String get mermaidNote =>
      'Lu sur cet appareil : sans compte, sans abonnement, sans Internet. Logigrammes et diagrammes d’états, de séquence, de classes et d’entités.';

  @override
  String mermaidTooLong(int max) {
    return 'Le texte est trop long : la limite est de $max caractères.';
  }

  @override
  String mermaidUnsupportedKind(String kind) {
    return 'Les diagrammes « $kind » ne sont pas encore pris en charge. Les logigrammes et les diagrammes d’états, de séquence, de classes et d’entités le sont.';
  }

  @override
  String get mermaidNoHeader =>
      'Commencez par le type de diagramme : « flowchart TD », « stateDiagram-v2 », « sequenceDiagram », « classDiagram » ou « erDiagram ».';

  @override
  String mermaidSyntax(int line, String part) {
    return 'Ligne $line : « $part » n’a pas été compris.';
  }

  @override
  String mermaidUnsupported(int line) {
    return 'Ligne $line : cette partie de Mermaid n’est pas encore prise en charge.';
  }

  @override
  String mermaidGroupLink(int line, String name) {
    return 'Ligne $line : un lien vers « $name » dans son ensemble n’est pas pris en charge. Reliez plutôt l’un des éléments qu’il contient.';
  }

  @override
  String mermaidUnclosed(int line, String name) {
    return 'Ligne $line : « $name » n’est jamais fermé.';
  }

  @override
  String mermaidTooMany(int nodes, int links) {
    return 'Trop grand : au plus $nodes éléments et $links liens.';
  }

  @override
  String get mermaidNoNodes => 'Il n’y a encore rien à dessiner.';
}
