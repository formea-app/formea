// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get homeBoardHint => 'Sticky notes';

  @override
  String get homeDiagramHint => 'Flowcharts, UML';

  @override
  String get homeSketchHint => 'Draw freely';

  @override
  String get homeNotebookHint => 'Handwritten notes';

  @override
  String get homeTemplates => 'Start from a template';

  @override
  String get homeRecent => 'Recent';

  @override
  String get homeFavorites => 'Favourites';

  @override
  String get homeTrash => 'Trash';

  @override
  String get homeEmpty => 'Pick a card above to make your first document.';

  @override
  String get homeSearch => 'Search documents';

  @override
  String homeNoMatch(String query) {
    return 'Nothing matches “$query”.';
  }

  @override
  String get homeInside => 'Inside your documents';

  @override
  String get homeInsideReading => 'Looking inside your documents…';

  @override
  String get homeInsideHandwriting => 'Still reading your handwriting…';

  @override
  String homeInsideMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more pages',
      one: '1 more page',
    );
    return '$_temp0';
  }

  @override
  String homeTrashNote(int days) {
    return 'Documents in the trash are deleted after $days days.';
  }

  @override
  String get homeTrashEmpty => 'The trash is empty.';

  @override
  String get homeBack => 'Back to the documents';

  @override
  String get homeQuickPage => 'Quick page';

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
    return 'Make something now and it goes into $name.';
  }

  @override
  String get homeSubjects => 'Subjects';

  @override
  String get homeAllDocuments => 'All';

  @override
  String get subjectAdd => 'Add subject';

  @override
  String get subjectNewTitle => 'New subject';

  @override
  String get subjectEditTitle => 'Edit subject';

  @override
  String get subjectNameLabel => 'Name';

  @override
  String get subjectNameHint => 'Maths, History, Chemistry…';

  @override
  String get subjectColorLabel => 'Colour';

  @override
  String get subjectIconLabel => 'Icon';

  @override
  String get subjectCreate => 'Add';

  @override
  String get subjectSave => 'Save';

  @override
  String get subjectRename => 'Rename…';

  @override
  String get subjectRecolor => 'Change colour…';

  @override
  String get subjectChangeIcon => 'Change icon…';

  @override
  String get subjectDelete => 'Delete subject…';

  @override
  String subjectDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get subjectDeleteBody => 'Its documents are kept and stay in All.';

  @override
  String get subjectDeleteAction => 'Delete';

  @override
  String get subjectIconBook => 'Reading';

  @override
  String get subjectIconCalculator => 'Maths';

  @override
  String get subjectIconFlask => 'Chemistry';

  @override
  String get subjectIconAtom => 'Physics';

  @override
  String get subjectIconLeaf => 'Biology';

  @override
  String get subjectIconGlobe => 'Geography';

  @override
  String get subjectIconLandmark => 'History';

  @override
  String get subjectIconLanguages => 'Languages';

  @override
  String get subjectIconPalette => 'Art';

  @override
  String get subjectIconMusic => 'Music';

  @override
  String get subjectIconCode => 'Computing';

  @override
  String get subjectIconDumbbell => 'Sport';

  @override
  String get entryMoveToSubject => 'Move to subject';

  @override
  String get entryNoSubject => 'No subject';

  @override
  String get entryNewSubject => 'New subject…';

  @override
  String get entryOpen => 'Open';

  @override
  String get entryRename => 'Rename…';

  @override
  String get entryDuplicate => 'Duplicate';

  @override
  String get entryFavorite => 'Add to favourites';

  @override
  String get entryUnfavorite => 'Remove from favourites';

  @override
  String get entryTrash => 'Move to trash';

  @override
  String get entryRestore => 'Restore';

  @override
  String get entryDelete => 'Delete forever';

  @override
  String get entryActions => 'More actions';

  @override
  String get editedJustNow => 'Edited just now';

  @override
  String editedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return 'Edited $_temp0';
  }

  @override
  String editedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return 'Edited $_temp0';
  }

  @override
  String get editedYesterday => 'Edited yesterday';

  @override
  String editedOn(String date) {
    return 'Edited $date';
  }

  @override
  String get untitled => 'Untitled';

  @override
  String copyOf(String title) {
    return '$title copy';
  }

  @override
  String get defaultPageName => 'Page 1';

  @override
  String get defaultLayerName => 'Layer 1';

  @override
  String get cmdNew => 'New';

  @override
  String get cmdOpen => 'Open…';

  @override
  String get cmdSave => 'Save';

  @override
  String get cmdSaveAs => 'Save As…';

  @override
  String get cmdClose => 'Close';

  @override
  String get cmdImportDrawio => 'Import draw.io…';

  @override
  String get cmdImportPdf => 'Import PDF…';

  @override
  String get cmdVersions => 'Earlier versions';

  @override
  String get versionsEmpty =>
      'Earlier versions of this document appear here as you work.';

  @override
  String get versionsFooter =>
      'Kept on this device only. When space runs out, the oldest go first.';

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
      'Going back keeps the document as it is now in this list.';

  @override
  String get versionRestore => 'Go back to this version';

  @override
  String get versionOpenCopy => 'Open as a copy';

  @override
  String get versionFailed =>
      'That version could not be opened. The document did not change.';

  @override
  String get cmdFind => 'Find…';

  @override
  String get cmdPresent => 'Present';

  @override
  String importedPageName(int number) {
    return 'Page $number';
  }

  @override
  String get cmdInsertImage => 'Picture…';

  @override
  String get cmdHome => 'Home';

  @override
  String get cmdSettings => 'Settings…';

  @override
  String cmdAbout(String appName) {
    return 'About $appName';
  }

  @override
  String get menuFile => 'File';

  @override
  String get menuEdit => 'Edit';

  @override
  String get menuInsert => 'Insert';

  @override
  String get menuArrange => 'Arrange';

  @override
  String get menuView => 'View';

  @override
  String get menuWindow => 'Window';

  @override
  String get menuHelp => 'Help';

  @override
  String get menuOpenRecent => 'Open Recent';

  @override
  String get menuNoRecent => 'No recent files';

  @override
  String get menuExport => 'Export';

  @override
  String get exportEditable => 'Editable in Formea';

  @override
  String get exportEditableDetail =>
      'Also keeps the document inside the picture, even what is covered.';

  @override
  String get exportDrawioDetail =>
      'Every page, to go on editing there. Handwriting goes as pictures.';

  @override
  String get menuButton => 'Menu';

  @override
  String tabClose(String title) {
    return 'Close $title';
  }

  @override
  String get tabUnsaved => 'Not saved yet';

  @override
  String get statusSaving => 'Saving…';

  @override
  String bannerSaveFailed(String title) {
    return '“$title” could not be saved. Your changes are still here.';
  }

  @override
  String get bannerRetry => 'Try again';

  @override
  String get bannerSaveCopy => 'Save a copy…';

  @override
  String get renameTitle => 'Rename';

  @override
  String get renameLabel => 'Title';

  @override
  String get renameConfirm => 'Rename';

  @override
  String get dialogCancel => 'Cancel';

  @override
  String get deleteForeverTitle => 'Delete forever?';

  @override
  String deleteForeverBody(String name) {
    return '“$name” will be deleted and cannot be recovered.';
  }

  @override
  String get deleteForeverAction => 'Delete';

  @override
  String get importTitle => 'Import a draw.io file?';

  @override
  String importBody(String name) {
    return '“$name” is a draw.io diagram. Import it as a new document?';
  }

  @override
  String get importAction => 'Import';

  @override
  String get importWarningsTitle => 'Imported with differences';

  @override
  String get importKeptNote =>
      'What you do not change goes back to draw.io as it was, even what is not shown here.';

  @override
  String get importWarningsIntro =>
      'Some things look different from the original:';

  @override
  String get importWarningsOk => 'OK';

  @override
  String importSummaryTitle(int imported, int total) {
    return '$imported of $total files imported';
  }

  @override
  String get importSummaryWhere => 'What was imported is in your library.';

  @override
  String get warnUnknownShape =>
      'Shapes with no equivalent, drawn as rectangles';

  @override
  String get warnApproximatedShape =>
      'Shapes drawn with the closest equivalent';

  @override
  String get warnUnsupportedStyle => 'Style settings that were simplified';

  @override
  String get warnUnsupportedArrow => 'Arrow heads replaced by the closest one';

  @override
  String get warnUnresolvedEndpoint => 'Connector ends left unattached';

  @override
  String get warnDroppedLink =>
      'Links that are not web addresses, which do not open here';

  @override
  String get warnExternalImage => 'Pictures from the web, kept as placeholders';

  @override
  String get warnUnreadableImage => 'Pictures that could not be read';

  @override
  String get warnMisplacedCell => 'Elements moved to the first layer';

  @override
  String get warnDroppedContent => 'Content that is not shown here';

  @override
  String get warnHiddenContent =>
      'Hidden in the original: still hidden, but included in the copies you send';

  @override
  String get warnUnreadablePage =>
      'Pages that could not be read, imported empty';

  @override
  String openLinkTitle(String site) {
    return 'Open $site in the browser?';
  }

  @override
  String get openLinkAction => 'Open';

  @override
  String get warnMissingIcons =>
      'Icons shown as boxes until you add their library';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeSystem => 'Like the system';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Like the system';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get settingsNewDocuments => 'New documents start as';

  @override
  String get settingsPen => 'Draw only with the pen';

  @override
  String get settingsPenHint =>
      'When a pen is used, fingers move the board and select instead of drawing.';

  @override
  String get settingsRest => 'Rest your hand while writing';

  @override
  String get settingsRestHint =>
      'For a finger or a stylus without a battery. With the pen or the eraser in hand only one touch counts, so your hand can lie on the screen. To move the page, choose Select first.';

  @override
  String get settingsHold => 'Draw and hold';

  @override
  String get settingsHoldHint =>
      'Hold still at the end of a stroke and a rough line or shape becomes a neat one.';

  @override
  String get settingsScribble => 'Scribble to erase';

  @override
  String get settingsScribbleHint =>
      'Go back and forth over what you wrote and it is gone. The pencil and the highlighter never erase.';

  @override
  String get backupSection => 'Backup';

  @override
  String get backupAll => 'Back up everything…';

  @override
  String get backupRestore => 'Restore a backup…';

  @override
  String get backupHint =>
      'Every document in one file, which you keep wherever you like. Free, with no account. Restoring only adds: nothing you have here is replaced or deleted. It does not include earlier versions.';

  @override
  String get backupBusy => 'Working…';

  @override
  String get backupDone => 'Backup saved';

  @override
  String backupCount(int count) {
    return 'Documents in the backup: $count';
  }

  @override
  String backupLeftOut(int count) {
    return 'Could not be read and are missing from it: $count';
  }

  @override
  String get restoreDone => 'Backup restored';

  @override
  String restoreAdded(int count) {
    return 'Documents added: $count';
  }

  @override
  String restoreAlready(int count) {
    return 'Already here, unchanged: $count';
  }

  @override
  String restoreLeftOut(int count) {
    return 'Could not be added: $count';
  }

  @override
  String restoreNotABackup(String name) {
    return 'There are no Formea documents in “$name”.';
  }

  @override
  String get backupFailed =>
      'That did not work. Check that there is free space and try again.';

  @override
  String get settingsDone => 'Done';

  @override
  String get aboutBody =>
      'Boards and diagrams on an endless canvas. No account needed: your documents stay on this device.';

  @override
  String noticeSaveFailed(String title) {
    return '“$title” could not be saved.';
  }

  @override
  String noticeNotABoardFile(String name) {
    return '“$name” is not a document this app can open.';
  }

  @override
  String noticeCorruptFile(String name) {
    return '“$name” is damaged and could not be opened.';
  }

  @override
  String noticeNeedsNewerApp(String name) {
    return '“$name” was made with a newer version. Update the app to open it.';
  }

  @override
  String noticeUnreadableFile(String name) {
    return '“$name” could not be read. It may have been moved or deleted.';
  }

  @override
  String noticeNotDrawio(String name) {
    return '“$name” is not a draw.io diagram.';
  }

  @override
  String noticePictureOnly(String name) {
    return '“$name” is only a picture: it was saved without its document inside.';
  }

  @override
  String noticeMalformedDrawio(String name) {
    return '“$name” is damaged and could not be imported.';
  }

  @override
  String noticeDrawioTooLarge(String name) {
    return '“$name” is too large to import.';
  }

  @override
  String noticePdfUnreadable(String name) {
    return 'Couldn’t open the PDF “$name”.';
  }

  @override
  String noticePdfPassword(String name) {
    return 'The PDF “$name” has a password. Remove it and import it again.';
  }

  @override
  String noticePdfTooLarge(String name) {
    return 'The PDF “$name” is too large to import.';
  }

  @override
  String get noticeExported => 'Exported.';

  @override
  String get noticeExportFailed => 'The export failed.';

  @override
  String get noticeUndoPartial => 'Some changes could not be undone.';

  @override
  String get noticeRedoPartial => 'Some changes could not be redone.';

  @override
  String get noticeRestHand =>
      'Your hand can rest on the screen while you write.';

  @override
  String get noticeRestHandAction => 'Turn on';

  @override
  String get presentKeepTitle => 'Keep what you wrote?';

  @override
  String get presentKeepVersions =>
      'If you discard it, it stays in “Earlier versions”.';

  @override
  String get presentKeepUndo => 'If you discard it, Undo brings it back.';

  @override
  String get presentKeep => 'Keep';

  @override
  String get presentDiscard => 'Discard what I wrote';

  @override
  String outsideUnsupported(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items could not be brought in.',
      one: '1 item could not be brought in.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnreadableImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pictures could not be read.',
      one: '1 picture could not be read.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnconvertedImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pictures are in a format this device cannot convert.',
      one: '1 picture is in a format this device cannot convert.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideImageTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pictures are too large.',
      one: '1 picture is too large.',
    );
    return '$_temp0';
  }

  @override
  String get outsidePasteTooLarge =>
      'That was too much to bring in at once; part of it was left out.';

  @override
  String outsideTooManyPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pictures were left out: too many at once.',
      one: '1 picture was left out: too many at once.',
    );
    return '$_temp0';
  }

  @override
  String get outsideTextTruncated => 'The text was too long and was cut.';

  @override
  String get outsideNewerClipboard =>
      'This was copied from a newer version and cannot be pasted here.';

  @override
  String outsideFailed(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count items could not be brought in because of a problem in the app.',
      one: '1 item could not be brought in because of a problem in the app.',
    );
    return '$_temp0 $detail';
  }

  @override
  String get tplClassDiagram => 'Class diagram';

  @override
  String get tplSequence => 'Sequence';

  @override
  String get tplFlowchart => 'Flowchart';

  @override
  String get tplClientServer => 'Client and server';

  @override
  String get tplErModel => 'Data model';

  @override
  String get tplNetwork => 'Network';

  @override
  String get tplCircuit => 'Circuit';

  @override
  String get tplBrainstorm => 'Brainstorm';

  @override
  String get tplKanban => 'Task board';

  @override
  String get tplRetrospective => 'Retrospective';

  @override
  String get tplClassEntity => 'Entity';

  @override
  String get tplClassEntityBody => '+ id: Id\n+ created: Date';

  @override
  String get tplClassUser => 'User';

  @override
  String get tplClassUserBody =>
      '+ name: Text\n+ email: Text\n---\n+ placeOrder()';

  @override
  String get tplClassOrder => 'Order';

  @override
  String get tplClassOrderBody =>
      '+ total: Number\n+ status: Text\n---\n+ pay()';

  @override
  String get tplClassPlaces => 'places';

  @override
  String get tplSeqUser => 'User';

  @override
  String get tplSeqApp => 'App';

  @override
  String get tplSeqServer => 'Server';

  @override
  String get tplSeqRequest => 'Open the list';

  @override
  String get tplSeqQuery => 'Get items';

  @override
  String get tplSeqResult => 'Items';

  @override
  String get tplSeqResponse => 'Show the list';

  @override
  String get tplFlowStart => 'Start';

  @override
  String get tplFlowStep => 'Do the work';

  @override
  String get tplFlowCheck => 'Is it right?';

  @override
  String get tplFlowFix => 'Fix it';

  @override
  String get tplFlowEnd => 'Done';

  @override
  String get tplYes => 'Yes';

  @override
  String get tplNo => 'No';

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
  String get tplErCustomer => 'Customer';

  @override
  String get tplErCustomerBody => 'PK id\nname\nemail';

  @override
  String get tplErOrder => 'Order';

  @override
  String get tplErOrderBody => 'PK id\nFK customer_id\ntotal';

  @override
  String get tplErPlaces => 'places';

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
  String get tplBrainTopic => 'Main topic';

  @override
  String tplBrainIdea(int n) {
    return 'Idea $n';
  }

  @override
  String get tplKanbanTodo => 'To do';

  @override
  String get tplKanbanDoing => 'Doing';

  @override
  String get tplKanbanDone => 'Done';

  @override
  String tplKanbanTask(int n) {
    return 'Task $n';
  }

  @override
  String get tplRetroWell => 'Went well';

  @override
  String get tplRetroImprove => 'To improve';

  @override
  String get tplRetroActions => 'Actions';

  @override
  String get tplRetroNote => 'Add a note';

  @override
  String get libManagerTitle => 'Shape libraries';

  @override
  String libManagerShapes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString shapes',
      one: '1 shape',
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
      other: '$countString icons',
      one: '1 icon',
    );
    return '$_temp0';
  }

  @override
  String libManagerRelease(String release) {
    return 'Release $release';
  }

  @override
  String get libManagerAddHeading => 'Add a library from the official download';

  @override
  String get libManagerAddIntro =>
      'These icon sets are built on this device from the zip their owner publishes.';

  @override
  String get libManagerAdd => 'Add…';

  @override
  String get libManagerUpdate => 'Update…';

  @override
  String get libManagerRemove => 'Remove';

  @override
  String libManagerRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get libManagerRemoveBody =>
      'Its icons leave the shapes panel, and documents that use them show placeholders until you add it again.';

  @override
  String libManagerRemoveFailed(String name) {
    return '$name could not be removed.';
  }

  @override
  String packImportTitle(String name) {
    return 'Add $name';
  }

  @override
  String packUpdateTitle(String name) {
    return 'Update $name';
  }

  @override
  String get packImportStepDownload =>
      'Download the icon package from its owner\'s website.';

  @override
  String get packImportOpenPage => 'Open the download page';

  @override
  String get packImportCopyAddress => 'Copy address';

  @override
  String get packImportCopied => 'Address copied';

  @override
  String get packImportOpenFailed =>
      'The browser could not be opened. Copy the address and open it yourself.';

  @override
  String get packImportStepChoose =>
      'Choose the zip file you downloaded. If the icons come in several zip files, choose them all at once.';

  @override
  String get packImportChoose => 'Choose zip files…';

  @override
  String get packImportBuilding => 'Building the library…';

  @override
  String packImportAdded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $countString icons to the shapes panel.',
      one: 'Added 1 icon to the shapes panel.',
    );
    return '$_temp0';
  }

  @override
  String packImportNotThisDownload(String name) {
    return 'These files are not the $name icon download. Choose the zip from the owner\'s page.';
  }

  @override
  String packImportUnreadable(String file) {
    return '“$file” is not a zip file that can be read.';
  }

  @override
  String get packImportFailed => 'The library could not be built or saved.';

  @override
  String get packImportLocal =>
      'The library is built on this device. Nothing is uploaded.';

  @override
  String get packImportDone => 'Done';

  @override
  String get packImportLocalWeb =>
      'The library is built in this browser and stays in it. Nothing is uploaded.';

  @override
  String get homeTitle => 'Documents';

  @override
  String get homeMore => 'More';

  @override
  String get homeNewTooltip => 'New document';

  @override
  String get homeAllTemplates => 'All templates';

  @override
  String get menuOpenDocuments => 'Open documents';

  @override
  String get menuLibraries => 'Shape libraries…';

  @override
  String get docActions => 'Document actions';

  @override
  String get dialogOk => 'OK';

  @override
  String get aboutLicenses => 'Licences';

  @override
  String get licensesTitle => 'Licences';

  @override
  String get settingsPenSection => 'Pen';

  @override
  String plusTitle(String plan) {
    return '$plan';
  }

  @override
  String get plusHeadline => 'Everything, without limits';

  @override
  String plusReasonPapers(String plan) {
    return 'This paper is part of $plan';
  }

  @override
  String plusReasonCovers(String plan) {
    return 'This cover is part of $plan';
  }

  @override
  String plusReasonTemplates(String plan) {
    return 'Ready-made templates are part of $plan';
  }

  @override
  String plusReasonLibraries(String plan) {
    return 'Importing libraries is part of $plan';
  }

  @override
  String plusReasonShapes(String plan) {
    return 'Your own shapes are part of $plan';
  }

  @override
  String get plusBenefitPapers => 'Every paper and cover';

  @override
  String get plusBenefitPapersDetail =>
      'Cornell, planners, music, engineering and more';

  @override
  String get plusBenefitTemplates => 'Ready-made templates';

  @override
  String get plusBenefitTemplatesDetail =>
      'Class diagrams, flowcharts, networks, kanban and more';

  @override
  String get plusBenefitLibraries => 'Import shape libraries';

  @override
  String get plusBenefitLibrariesDetail =>
      'Bring in libraries made by others, or make your own shapes';

  @override
  String get plusOfferYearly => 'Yearly';

  @override
  String get plusOfferMonthly => 'Monthly';

  @override
  String get plusOfferLifetime => 'Forever';

  @override
  String plusPriceYearly(String price) {
    return '$price a year';
  }

  @override
  String plusPriceMonthly(String price) {
    return '$price a month';
  }

  @override
  String plusPriceLifetime(String price) {
    return '$price, paid once';
  }

  @override
  String plusTrialBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days free',
      one: '$days day free',
    );
    return '$_temp0';
  }

  @override
  String get plusBuy => 'Continue';

  @override
  String get plusRestore => 'Restore purchases';

  @override
  String get plusTerms => 'Subscriptions renew until you cancel.';

  @override
  String get plusPreviewNote => 'Preview: nothing is charged.';

  @override
  String get plusDodoNote =>
      'Payments are processed by Dodo Payments, our reseller and merchant of record.';

  @override
  String get plusManageEmailed =>
      'We sent you an email with the link to manage your subscription.';

  @override
  String get plusManageFromReceipt =>
      'Open the link in your Dodo Payments receipt email to manage your subscription, or write to support.';

  @override
  String get plusUnavailable =>
      'The store cannot be reached right now. Try again in a moment.';

  @override
  String get plusOpenCheckout => 'Open the payment page';

  @override
  String get plusRetry => 'Try again';

  @override
  String get plusFailed => 'The purchase could not be completed.';

  @override
  String get plusNothingToRestore =>
      'There are no earlier purchases on this account.';

  @override
  String plusActiveTitle(String plan) {
    return '$plan is active';
  }

  @override
  String get plusActiveBody =>
      'Thank you. Everything is unlocked on this device.';

  @override
  String get plusDone => 'Done';

  @override
  String get settingsPlanFree => 'Free plan';

  @override
  String settingsPlanSee(String plan) {
    return 'See $plan';
  }

  @override
  String get audioTitle => 'Recordings';

  @override
  String get audioRecord => 'Record';

  @override
  String get audioStop => 'Stop recording';

  @override
  String get audioHint => 'The sound is saved with this page.';

  @override
  String get audioEmpty => 'Nothing recorded on this page yet.';

  @override
  String get audioPlay => 'Play';

  @override
  String get audioPause => 'Pause';

  @override
  String get audioDelete => 'Delete recording';

  @override
  String get audioPosition => 'Position in the recording';

  @override
  String get audioDenied =>
      'Allow the microphone in the system settings to record.';

  @override
  String get audioUnavailable => 'This device cannot record sound.';

  @override
  String get audioSaved => 'Recording saved to this page';

  @override
  String get pageTextTitle => 'Text of this page';

  @override
  String get pageTextReading => 'Reading the page…';

  @override
  String get pageTextEmpty => 'No text was found on this page.';

  @override
  String get pageTextFailed => 'The page could not be read.';

  @override
  String get pageTextRetry => 'Try again';

  @override
  String get pageTextHint => 'Read on this device. Check it before you use it.';

  @override
  String get pageTextCopy => 'Copy text';

  @override
  String get pageTextCopied => 'Text copied';

  @override
  String get cmdAiCreate => 'Create with AI…';

  @override
  String get cmdAiOrganize => 'Organize with AI…';

  @override
  String get cmdAiComplete => 'Complete with AI…';

  @override
  String plusReasonAi(String plan) {
    return 'AI in your documents is part of $plan';
  }

  @override
  String get aiDoneCreate => 'Added. One Undo removes it.';

  @override
  String get aiDoneOrganize => 'Page organized. One Undo puts it back.';

  @override
  String get aiDoneComplete => 'Text completed. One Undo removes it.';

  @override
  String get aiDoneShape => 'Added to My shapes.';

  @override
  String get aiShapeTitle => 'Create shape with AI';

  @override
  String get aiShapeAction => 'Create shape';

  @override
  String get aiShapePromptLabel => 'Describe the shape';

  @override
  String get aiShapePromptHint =>
      'A centrifugal pump, a ball valve, a rack server, a simple lightning logo…';

  @override
  String get aiShapeNameLabel => 'Name';

  @override
  String get aiShapeAdd => 'Add to My shapes';

  @override
  String get aiShapeAddInsert => 'Add and insert';

  @override
  String get aiShapeAgain => 'Try another';

  @override
  String get aiShapePreviewNote =>
      'It follows your document\'s colours and connects like any shape.';

  @override
  String shapesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shapes added to My shapes.',
      one: '1 shape added to My shapes.',
    );
    return '$_temp0';
  }

  @override
  String get shapesPartsLeftOut =>
      'Text and pictures in the files were left out.';

  @override
  String shapeUploadNoDrawing(String name) {
    return '“$name” has no drawing to keep: only lines and filled areas become a shape.';
  }

  @override
  String shapeUploadTooLarge(String name) {
    return '“$name” is too detailed to be a shape.';
  }

  @override
  String shapeUploadUnreadable(String name) {
    return '“$name” is not an SVG drawing.';
  }

  @override
  String get shapeUploadFailed => 'My shapes could not be saved.';

  @override
  String get myShapesTitle => 'My shapes';

  @override
  String get myShapesRename => 'Rename';

  @override
  String get myShapesRemove => 'Remove';

  @override
  String myShapesRemoveTitle(String name) {
    return 'Remove “$name”?';
  }

  @override
  String get myShapesRemoveBody =>
      'It leaves My shapes. Documents that use it keep it.';

  @override
  String get myShapesNone => 'No shapes yet.';

  @override
  String aiRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count AI actions left this month.',
      one: '1 AI action left this month.',
      zero: 'No AI actions left this month.',
    );
    return '$_temp0';
  }

  @override
  String get aiSignedOut => 'Sign in again to use the AI.';

  @override
  String aiNeedsPlus(String plan) {
    return 'The AI needs $plan.';
  }

  @override
  String get aiLimitReached =>
      'You have used all of this month\'s AI actions. They renew next month.';

  @override
  String get aiDeclined =>
      'The AI declined this request. Try wording it differently.';

  @override
  String get aiIncomplete =>
      'The answer came back incomplete. Try a smaller request.';

  @override
  String get aiTooLarge => 'There is too much text to send. Try a shorter one.';

  @override
  String get aiSlowDown =>
      'Too many requests in a minute. Wait a moment and try again.';

  @override
  String get aiBusy => 'The AI is busy right now. Try again in a few minutes.';

  @override
  String get aiUnavailable =>
      'The AI is not available right now. Try again later.';

  @override
  String get aiNetwork =>
      'No connection to the server. Check your internet and try again.';

  @override
  String get aiBadAnswer => 'The AI\'s answer could not be used. Try again.';

  @override
  String aiPlanPending(String plan) {
    return 'Your $plan purchase is still reaching your account. Try again in a minute.';
  }

  @override
  String get aiNothingToOrganize =>
      'There are no notes with text on this page to organize.';

  @override
  String get aiNothingToComplete => 'Select one text to complete.';

  @override
  String get aiCreateTitle => 'Create with AI';

  @override
  String get aiCreateAction => 'Create';

  @override
  String get aiOrganizeTitle => 'Organize with AI';

  @override
  String get aiOrganizeAction => 'Organize';

  @override
  String get aiCompleteTitle => 'Complete with AI';

  @override
  String get aiCompleteAction => 'Continue writing';

  @override
  String get aiCreatePromptLabel => 'Describe what to draw';

  @override
  String get aiCreatePromptHint =>
      'A heart, a house with a tree, or a web app with a login and a database';

  @override
  String get aiPreparing => 'Reading the page…';

  @override
  String aiOrganizeSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count notes of this page will be put in order with section titles. Nothing is deleted.',
      one:
          '1 note of this page will be put in order with section titles. Nothing is deleted.',
    );
    return '$_temp0';
  }

  @override
  String get aiCompleteSummary =>
      'The selected text will be continued after what it already says.';

  @override
  String get aiWorking => 'The AI is working on it…';

  @override
  String aiPrivacyNote(String app) {
    return 'What you send goes to $app\'s AI service to be answered. Check what it writes.';
  }

  @override
  String get aiTryAgain => 'Try again';

  @override
  String get accountProblemNetwork =>
      'No connection to the server. Check your internet and try again.';

  @override
  String get accountProblemCredentials =>
      'The e-mail or the password is not right.';

  @override
  String get accountProblemEmailTaken =>
      'There is already an account with this e-mail. Sign in instead.';

  @override
  String get accountProblemEmail => 'This e-mail does not look right.';

  @override
  String accountPasswordHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'At least $count characters.',
    );
    return '$_temp0';
  }

  @override
  String get accountProblemSlowDown =>
      'Too many tries. Wait a moment and try again.';

  @override
  String get accountProblemSignedOut => 'Your session ended. Sign in again.';

  @override
  String get accountProblemUnavailable =>
      'The server could not do it right now. Try again later.';

  @override
  String get accountSignedInNotice => 'You are signed in.';

  @override
  String get accountName => 'Name';

  @override
  String get accountEmail => 'E-mail';

  @override
  String get accountPassword => 'Password';

  @override
  String get accountShowPassword => 'Show password';

  @override
  String get accountHidePassword => 'Hide password';

  @override
  String accountIntro(String plan) {
    return 'An account lets you use the AI of $plan. Your documents stay on this device.';
  }

  @override
  String get accountSignInTab => 'Sign in';

  @override
  String get accountCreateTab => 'Create account';

  @override
  String get accountSignInTitle => 'Sign in';

  @override
  String get accountCreateTitle => 'Create an account';

  @override
  String get accountSignInAction => 'Sign in';

  @override
  String get accountCreateAction => 'Create account';

  @override
  String get accountDeletedNotice => 'Your account was deleted.';

  @override
  String get accountDeleteTitle => 'Delete account';

  @override
  String accountDeleteBody(String email) {
    return 'The account $email, your projects in the cloud, their files and your place in projects shared with you are deleted for good. Documents on this device are not touched.';
  }

  @override
  String accountDeleteStore(String plan) {
    return 'Deleting the account does not cancel a $plan subscription bought in the App Store or Google Play. Cancel it in the store\'s subscription settings:';
  }

  @override
  String get accountStoreApple => 'App Store subscriptions';

  @override
  String get accountStoreGoogle => 'Google Play subscriptions';

  @override
  String get accountDeleteAction => 'Delete my account';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String settingsAccountFooter(String plan) {
    return 'An account is needed for the AI of $plan. Your documents stay on this device.';
  }

  @override
  String get settingsAccountSignIn => 'Sign in or create an account';

  @override
  String get settingsAccountSignOut => 'Sign out';

  @override
  String get settingsAccountDelete => 'Delete account…';

  @override
  String get plusBenefitAi => 'AI that draws and organizes for you';

  @override
  String get plusBenefitAiDetail =>
      'Drawings and diagrams from a description, notes put in sections, texts continued';

  @override
  String get cloudSection => 'Cloud copy';

  @override
  String get cloudStatusSynced => 'Up to date';

  @override
  String get cloudStatusSyncing => 'Syncing…';

  @override
  String get cloudStatusOffline => 'Offline';

  @override
  String cloudStatusNeedsPlus(String plan) {
    return 'Needs $plan';
  }

  @override
  String cloudStatusTooltip(String state) {
    return 'Cloud copy: $state';
  }

  @override
  String get cloudFooterOn =>
      'Your documents are copied to the cloud and appear on your other devices signed in to this account. They stay on this device too, and you can keep working offline.';

  @override
  String get cloudFooterOffline =>
      'Changes are kept on this device and go to the cloud when you are back online.';

  @override
  String cloudFooterNeedsPlus(String plan) {
    return 'With $plan, your documents are copied to the cloud and appear on your other devices. Projects others share with you stay in step without it.';
  }

  @override
  String get cloudJoin => 'Join a shared project…';

  @override
  String cloudNoticeRefused(String title) {
    return 'A change to “$title” could not be saved in the cloud and was undone.';
  }

  @override
  String cloudNoticeRemoved(String title) {
    return '“$title” is no longer shared with you. It stays on this device.';
  }

  @override
  String cloudNoticeOwnerNeedsPlus(String title, String plan) {
    return 'Changes to “$title” wait until its owner has $plan again.';
  }

  @override
  String get shareMenu => 'Share link…';

  @override
  String get sendPdf => 'Send as PDF…';

  @override
  String get savePdf => 'Save as PDF…';

  @override
  String get sendCopy => 'Send a copy…';

  @override
  String get sendCopyDetail =>
      'The whole document in a .formea file, to edit in Formea. No account needed.';

  @override
  String get shareIntro =>
      'Send a link and work on the same document together. Everyone sees the changes.';

  @override
  String get shareSendLink => 'Share link';

  @override
  String get shareHaveAccount => 'I already have an account';

  @override
  String get shareMe => 'You';

  @override
  String shareProblemPlanPending(String plan) {
    return 'We are confirming your $plan with the store. Try again in a minute: you will not be charged again.';
  }

  @override
  String get joinInvitedIntro =>
      'You were invited to a shared document. Join to open it and see its changes as they happen.';

  @override
  String get shareUnnamed => 'Someone';

  @override
  String get shareTitle => 'Share';

  @override
  String shareNeedsPlus(String plan) {
    return 'Sharing your documents needs $plan. Projects others share with you are free to join.';
  }

  @override
  String get shareRoleEdit => 'Can edit';

  @override
  String get shareRoleView => 'Can view';

  @override
  String get shareRoleOwner => 'Owner';

  @override
  String get shareCopyLink => 'Copy link';

  @override
  String get shareLinkCopied => 'Link copied.';

  @override
  String get shareLinkFooter =>
      'Anyone with the link can join, for free. It works for 7 days and up to 10 people.';

  @override
  String get shareRevoke => 'Turn off links';

  @override
  String get shareRevoked => 'Links turned off. People already in stay.';

  @override
  String get sharePeopleSection => 'People';

  @override
  String shareYou(String name) {
    return '$name (you)';
  }

  @override
  String shareRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get shareRemoveBody =>
      'They keep the copy on their device but no longer see changes.';

  @override
  String get shareRemoveAction => 'Remove';

  @override
  String get shareViewOnly =>
      'You can view this project. Its owner can let you edit it.';

  @override
  String get shareLeave => 'Leave project';

  @override
  String get shareLeaveTitle => 'Leave this project?';

  @override
  String get shareLeaveBody =>
      'The document stays on this device, without the changes others make from now on.';

  @override
  String get shareDelete => 'Delete cloud copy';

  @override
  String get shareDeleteTitle => 'Delete the cloud copy?';

  @override
  String get shareDeleteBody =>
      'The project and its files leave the cloud for everyone in it. The document stays on this device, and on theirs.';

  @override
  String get shareDeleteAction => 'Delete';

  @override
  String get shareProblemNetwork =>
      'Cannot reach the cloud. Try again when you are online.';

  @override
  String shareProblemOwnerNeedsPlus(String plan) {
    return 'Its owner needs $plan for people to join.';
  }

  @override
  String get shareProblemNotOwner => 'Only the project’s owner can do that.';

  @override
  String get shareProblemBadLink => 'That is not an invitation link.';

  @override
  String get shareProblemExpired => 'That link has expired or was turned off.';

  @override
  String get shareProblemFull => 'This project has reached its limit.';

  @override
  String get joinTitle => 'Join a project';

  @override
  String get joinIntro => 'Paste the invitation link someone sent you.';

  @override
  String get joinField => 'Invitation link';

  @override
  String get joinAction => 'Join';

  @override
  String get joinDone =>
      'You joined. The document appears in your library in a moment.';

  @override
  String get plusBenefitCloud => 'Cloud copy on all your devices';

  @override
  String get plusBenefitCloudDetail =>
      'Your documents, with their PDFs, pictures and recordings, in step everywhere';

  @override
  String get plusBenefitShare => 'Share by link';

  @override
  String get plusBenefitShareDetail =>
      'Invite people to view or edit; they join for free';

  @override
  String get aiBarLabel => 'AI';

  @override
  String get aiBarTooltip => 'Ask the AI';

  @override
  String plusGet(String plan) {
    return 'Get $plan';
  }

  @override
  String get settingsHelpSection => 'Help';

  @override
  String get feedbackMenu => 'Send feedback';

  @override
  String get feedbackTitle => 'Send feedback';

  @override
  String get feedbackKindLabel => 'What is it about?';

  @override
  String get feedbackKindBug => 'Bug';

  @override
  String get feedbackKindIdea => 'Idea';

  @override
  String get feedbackKindOther => 'Other';

  @override
  String get feedbackTextLabel => 'Your message';

  @override
  String get feedbackPlaceholderBug =>
      'What happened, and what did you expect?';

  @override
  String get feedbackPlaceholderIdea => 'What would you like to be able to do?';

  @override
  String get feedbackPlaceholderOther => 'Tell us anything.';

  @override
  String get feedbackSentAlong =>
      'Sent with your message: the app version, the platform and the language. Nothing else about you.';

  @override
  String get feedbackSentAlongSignedIn =>
      'Sent with your message: the app version, the platform, the language and your account, so we know it is yours.';

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackRetry => 'Retry';

  @override
  String get feedbackThanks => 'Thanks! We read every message.';

  @override
  String get feedbackErrorSlowDown =>
      'You have sent several messages in a short time. Try again later.';

  @override
  String get feedbackErrorNetwork =>
      'Could not reach the server. Check your connection and retry.';

  @override
  String get feedbackErrorUnavailable =>
      'The message could not be sent right now. Retry in a moment.';

  @override
  String get feedbackErrorText => 'The message is empty or too long.';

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
    return 'Save $percent%';
  }

  @override
  String plusPerMonthEquivalent(String price) {
    return 'Equals $price a month';
  }

  @override
  String plusStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Start $days-day free trial',
      one: 'Start $days-day free trial',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenYearly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Free for $days days, then $price per year. Cancel anytime.',
      one: 'Free for $days day, then $price per year. Cancel anytime.',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenMonthly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Free for $days days, then $price per month. Cancel anytime.',
      one: 'Free for $days day, then $price per month. Cancel anytime.',
    );
    return '$_temp0';
  }

  @override
  String get plusLifetimeNote => 'One payment. Yours forever.';

  @override
  String get plusTermsOfUse => 'Terms of use';

  @override
  String get plusPrivacyPolicy => 'Privacy policy';

  @override
  String plusReasonCloud(String plan) {
    return 'Cloud backup is part of $plan';
  }

  @override
  String get welcomeSkip => 'Skip';

  @override
  String get welcomeNext => 'Next';

  @override
  String get welcomeStart => 'Start';

  @override
  String welcomePageOf(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String get welcomeToolsTitle => 'Notes, whiteboard and diagrams in one place';

  @override
  String get welcomeToolsBody =>
      'Handwritten notebooks, a free-form whiteboard and engineering diagrams, in the same app.';

  @override
  String get welcomeYoursTitle => 'Your documents are yours';

  @override
  String get welcomeYoursUnlimited => 'Unlimited and free on this device';

  @override
  String get welcomeYoursExport => 'PDF and every export included';

  @override
  String get welcomeYoursNoAccount => 'No account needed';

  @override
  String welcomePlusTitleTrial(String plan) {
    return 'Try $plan free';
  }

  @override
  String welcomePlusTitle(String plan) {
    return 'There is more with $plan';
  }

  @override
  String get welcomePlusTemplates => 'Templates, papers and covers';

  @override
  String get welcomePlusNote => 'It is optional. Everything else stays free.';

  @override
  String get welcomeSeePlan => 'See the plan';

  @override
  String get welcomeContinueFree => 'Continue free';

  @override
  String backupNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Your $count documents live only on this device',
      one: 'Your $count document lives only on this device',
    );
    return '$_temp0';
  }

  @override
  String get backupNudgeBody =>
      'Keep a free copy of them all in one file, with no account.';

  @override
  String backupNudgeCloud(String plan) {
    return 'Cloud copy with $plan';
  }

  @override
  String get backupNudgeDismiss => 'Don\'t show this again';

  @override
  String get cmdExportVideo => 'Video…';

  @override
  String get videoTitle => 'Export video';

  @override
  String get videoFormat => 'Format';

  @override
  String get videoFormatVertical => 'Vertical';

  @override
  String get videoFormatHorizontal => 'Horizontal';

  @override
  String get videoFormatSquare => 'Square';

  @override
  String get videoLength => 'Length';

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
  String get videoHandPen => 'Pen only';

  @override
  String get videoHandNone => 'None';

  @override
  String videoWatermark(String app) {
    return 'Made with $app';
  }

  @override
  String videoFreeNote(int seconds, String mark, String plan) {
    return 'Free videos: up to $seconds s in 720p, on the whiteboard, with a small “$mark”. Try everything in the preview; $plan makes it in 1080p without the mark.';
  }

  @override
  String get videoEmpty =>
      'This page is empty, so there is nothing to draw yet.';

  @override
  String get videoMake => 'Make video';

  @override
  String videoWorking(int percent) {
    return 'Making the video… $percent %';
  }

  @override
  String get videoDone => 'Your video is ready.';

  @override
  String get videoShare => 'Share';

  @override
  String get videoSave => 'Save…';

  @override
  String get videoSaveToPhotos => 'Save to Photos';

  @override
  String get videoSavedToPhotos => 'Saved to Photos.';

  @override
  String get videoPhotosFailed =>
      'The video could not be saved to Photos. Check that the app may add photos in Settings.';

  @override
  String get videoFailed => 'The video could not be made on this device.';

  @override
  String get videoRetry => 'Try again';

  @override
  String get videoBoard => 'Board';

  @override
  String get videoBoardWhite => 'Whiteboard';

  @override
  String get videoBoardChalk => 'Chalkboard';

  @override
  String get videoBoardGlass => 'Glass';

  @override
  String get videoBoardGreen => 'Green screen';

  @override
  String get videoBoardGreenHint =>
      'A flat green background, to put the drawing over other footage in your editor.';

  @override
  String get videoTool => 'Tool';

  @override
  String get videoToolPen => 'Pen';

  @override
  String get videoToolMarker => 'Marker';

  @override
  String get videoToolChalk => 'Chalk';

  @override
  String get videoToolPencil => 'Pencil';

  @override
  String get videoSkin => 'Skin tone';

  @override
  String videoSkinTone(int number) {
    return 'Skin tone $number';
  }

  @override
  String get videoSleeve => 'Sleeve';

  @override
  String videoSleeveColor(int number) {
    return 'Sleeve $number';
  }

  @override
  String get videoSleeveNone => 'No sleeve';

  @override
  String get videoLeftHanded => 'Left hand';

  @override
  String get videoPages => 'Pages';

  @override
  String get videoPagesCurrent => 'This page';

  @override
  String get videoPagesAll => 'All pages';

  @override
  String get videoClean => 'Remove watermark';

  @override
  String get videoPlanChalk =>
      'Your video with the chalkboard and no watermark';

  @override
  String get videoPlanGlass =>
      'Your video with the glass board and no watermark';

  @override
  String get videoPlanGreen =>
      'Your video with the green screen and no watermark';

  @override
  String get videoPlanHand =>
      'Your video with the hand you chose and no watermark';

  @override
  String get videoPlanPages => 'Your video with all the pages and no watermark';

  @override
  String videoPlanLength(String length) {
    return 'Your $length video with no watermark';
  }

  @override
  String get videoPlanClean => 'Your video in 1080p with no watermark';

  @override
  String get videoPlanFree => 'Make it with the free options';

  @override
  String get videoKeepEditing => 'Keep editing in CapCut or any editor';

  @override
  String get videoAgain => 'Change the options';

  @override
  String plusReasonVideo(String plan) {
    return 'Every board and hand, longer videos and no watermark are part of $plan';
  }

  @override
  String get plusBenefitVideo => 'Videos your way, no watermark';

  @override
  String get plusBenefitVideoDetail =>
      'Chalkboard, glass and green screen, every hand, all pages, up to 3 min in 1080p';

  @override
  String get settingsDeviceAccount => 'Account on this device';

  @override
  String settingsDeviceAccountDetail(String plan) {
    return 'Add your email to use $plan on your other devices';
  }

  @override
  String get settingsDeviceAccountAddEmail => 'Add your email';

  @override
  String settingsDeviceAccountFooter(String plan) {
    return 'If you sign in to an account you already have, tap Restore purchases there to bring $plan with you.';
  }

  @override
  String get accountDeleteBodyDevice =>
      'The account on this device, your projects in the cloud, their files and your place in projects shared with you are deleted for good. Documents on this device are not touched.';

  @override
  String get settingsPlusDetailAi =>
      'AI that draws, every paper and template, and more';

  @override
  String get settingsPlusDetail => 'Every paper, cover and template, and more';

  @override
  String plusWelcomeTitle(String plan) {
    return 'Welcome to $plan';
  }

  @override
  String get plusWelcomeBody => 'All of this is open for you now.';

  @override
  String get plusWelcomeStart => 'Start';

  @override
  String get plusTryIt => 'Try it';

  @override
  String plusOwnedTitle(String plan) {
    return 'Your $plan';
  }

  @override
  String get plusOwnedManage => 'Manage subscription';

  @override
  String get plusOwnedOpenPage => 'Open the subscription page';

  @override
  String get plusOwnedRenews =>
      'Your subscription renews on its own. Change or cancel it anytime.';

  @override
  String get plusOwnedLifetime => 'Yours for life, with no renewals.';

  @override
  String get settingsPlusOwnedDetail => 'Everything is unlocked';

  @override
  String packDownloadUsageBy(String owner) {
    return 'What $owner says about these icons';
  }

  @override
  String packDownloadOwnerPage(String owner) {
    return 'Open the $owner page';
  }

  @override
  String get packDownloadAdd => 'Download and add';

  @override
  String get packDownloadUpdate => 'Download and update';

  @override
  String packDownloadFrom(String owner) {
    return 'The zip comes straight from $owner to this device and is deleted once the library is built.';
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

    return 'Downloading… $doneString of $totalString MB';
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

    return 'Downloading zip $file of $files… $doneString of $totalString MB';
  }

  @override
  String packDownloadProgressNoSize(double done) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);

    return 'Downloading… $doneString MB';
  }

  @override
  String get packDownloadCancel => 'Cancel';

  @override
  String get packDownloadCancelled => 'Download stopped. Nothing was added.';

  @override
  String packDownloadFailed(String owner) {
    return 'Could not download from $owner, or the download was cut short. Check the connection and try again.';
  }

  @override
  String packDownloadUnexpected(String owner) {
    return 'What came from $owner is not their icon download; they may have moved it. Open their page, download the zip and use “I already have the zip”.';
  }

  @override
  String get packDownloadHaveZip => 'I already have the zip';

  @override
  String get accountContinueApple => 'Continue with Apple';

  @override
  String get accountContinueGoogle => 'Continue with Google';

  @override
  String get accountContinueEmail => 'Continue with email';

  @override
  String get accountSocialEmailTaken =>
      'This email already has an account. Continue with email and sign in with its password.';

  @override
  String accountSocialFailed(String provider) {
    return 'Couldn\'t sign in with $provider. Try again.';
  }

  @override
  String plusWebBody(String plan, String app) {
    return '$plan is bought in the $app app for phone, tablet or computer. Sign in here with the account you use there and it works in your browser too.';
  }

  @override
  String get plusWebSignIn => 'Already subscribed? Sign in';

  @override
  String get plusWebCheck => 'Check my plan again';

  @override
  String plusWebNotYet(String plan) {
    return 'This account does not have $plan yet.';
  }

  @override
  String get plusWebPricing => 'Plans and prices';

  @override
  String get plusWebDownload => 'Get the app';

  @override
  String get accountStaySignedIn => 'Stay signed in on this browser';

  @override
  String get accountStaySignedInHint =>
      'Turn it off on a shared computer: closing the tab signs you out.';

  @override
  String tabElsewhereTitle(String app) {
    return '$app is open in another tab';
  }

  @override
  String get tabElsewhereBody =>
      'Your documents are kept in this browser, and one tab at a time works on them so nothing is overwritten.';

  @override
  String tabElsewhereUseHere(String app) {
    return 'Use $app here';
  }

  @override
  String get cmdInsertMermaid => 'Diagram from Mermaid…';

  @override
  String get mermaidTitle => 'Diagram from Mermaid';

  @override
  String get mermaidFieldLabel => 'Mermaid text';

  @override
  String get mermaidFieldHint =>
      'flowchart TD\n  A[Start] --> B(Check)\n  B -->|OK| C[Done]';

  @override
  String get mermaidPaste => 'Paste';

  @override
  String get mermaidInsert => 'Insert diagram';

  @override
  String mermaidElements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elements',
      one: '1 element',
    );
    return '$_temp0';
  }

  @override
  String mermaidLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count links',
      one: '1 link',
      zero: 'no links',
    );
    return '$_temp0';
  }

  @override
  String mermaidReady(String elements, String links) {
    return '$elements, $links. They become shapes you can move and edit.';
  }

  @override
  String mermaidNotDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'These $count lines will not be in the drawing:',
      one: 'This line will not be in the drawing:',
    );
    return '$_temp0';
  }

  @override
  String mermaidNotDrawnLine(int line, String text) {
    return 'Line $line: $text';
  }

  @override
  String mermaidNotDrawnMore(int count) {
    return 'and $count more';
  }

  @override
  String get mermaidNote =>
      'Read on this device: no account, no plan, no internet. Flowcharts, states, sequences, classes and entities.';

  @override
  String mermaidTooLong(int max) {
    return 'The text is too long: the limit is $max characters.';
  }

  @override
  String mermaidUnsupportedKind(String kind) {
    return '“$kind” diagrams are not supported yet. Flowcharts, states, sequences, classes and entities are.';
  }

  @override
  String get mermaidNoHeader =>
      'Start with the kind of diagram: “flowchart TD”, “stateDiagram-v2”, “sequenceDiagram”, “classDiagram” or “erDiagram”.';

  @override
  String mermaidSyntax(int line, String part) {
    return 'Line $line: not understood: “$part”.';
  }

  @override
  String mermaidUnsupported(int line) {
    return 'Line $line: this part of Mermaid is not supported yet.';
  }

  @override
  String mermaidGroupLink(int line, String name) {
    return 'Line $line: a link to “$name” as a whole is not supported. Link to one of the elements inside it.';
  }

  @override
  String mermaidUnclosed(int line, String name) {
    return 'Line $line: “$name” is never closed.';
  }

  @override
  String mermaidTooMany(int nodes, int links) {
    return 'Too large: at most $nodes elements and $links links.';
  }

  @override
  String get mermaidNoNodes => 'There is nothing to draw yet.';
}
