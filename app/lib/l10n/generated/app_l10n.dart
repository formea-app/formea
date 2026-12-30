import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_l10n_de.dart';
import 'app_l10n_en.dart';
import 'app_l10n_es.dart';
import 'app_l10n_fr.dart';
import 'app_l10n_id.dart';
import 'app_l10n_it.dart';
import 'app_l10n_ja.dart';
import 'app_l10n_ko.dart';
import 'app_l10n_nl.dart';
import 'app_l10n_pl.dart';
import 'app_l10n_pt.dart';
import 'app_l10n_tr.dart';
import 'app_l10n_vi.dart';
import 'app_l10n_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('tr'),
    Locale('vi'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @homeBoardHint.
  ///
  /// In en, this message translates to:
  /// **'Sticky notes'**
  String get homeBoardHint;

  /// No description provided for @homeDiagramHint.
  ///
  /// In en, this message translates to:
  /// **'Flowcharts, UML'**
  String get homeDiagramHint;

  /// No description provided for @homeSketchHint.
  ///
  /// In en, this message translates to:
  /// **'Draw freely'**
  String get homeSketchHint;

  /// No description provided for @homeNotebookHint.
  ///
  /// In en, this message translates to:
  /// **'Handwritten notes'**
  String get homeNotebookHint;

  /// No description provided for @homeTemplates.
  ///
  /// In en, this message translates to:
  /// **'Start from a template'**
  String get homeTemplates;

  /// No description provided for @homeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get homeRecent;

  /// No description provided for @homeFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get homeFavorites;

  /// No description provided for @homeTrash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get homeTrash;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Pick a card above to make your first document.'**
  String get homeEmpty;

  /// No description provided for @homeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search documents'**
  String get homeSearch;

  /// No description provided for @homeNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”.'**
  String homeNoMatch(String query);

  /// No description provided for @homeInside.
  ///
  /// In en, this message translates to:
  /// **'Inside your documents'**
  String get homeInside;

  /// No description provided for @homeInsideReading.
  ///
  /// In en, this message translates to:
  /// **'Looking inside your documents…'**
  String get homeInsideReading;

  /// No description provided for @homeInsideHandwriting.
  ///
  /// In en, this message translates to:
  /// **'Still reading your handwriting…'**
  String get homeInsideHandwriting;

  /// No description provided for @homeInsideMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more page} other{{count} more pages}}'**
  String homeInsideMore(int count);

  /// No description provided for @homeTrashNote.
  ///
  /// In en, this message translates to:
  /// **'Documents in the trash are deleted after {days} days.'**
  String homeTrashNote(int days);

  /// No description provided for @homeTrashEmpty.
  ///
  /// In en, this message translates to:
  /// **'The trash is empty.'**
  String get homeTrashEmpty;

  /// No description provided for @homeBack.
  ///
  /// In en, this message translates to:
  /// **'Back to the documents'**
  String get homeBack;

  /// No description provided for @homeQuickPage.
  ///
  /// In en, this message translates to:
  /// **'Quick page'**
  String get homeQuickPage;

  /// No description provided for @quickPageTitle.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String quickPageTitle(DateTime date);

  /// No description provided for @quickPageTitleNumbered.
  ///
  /// In en, this message translates to:
  /// **'{title} ({number})'**
  String quickPageTitleNumbered(String title, int number);

  /// No description provided for @homeSubjectEmpty.
  ///
  /// In en, this message translates to:
  /// **'Make something now and it goes into {name}.'**
  String homeSubjectEmpty(String name);

  /// No description provided for @homeSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get homeSubjects;

  /// No description provided for @homeAllDocuments.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeAllDocuments;

  /// No description provided for @subjectAdd.
  ///
  /// In en, this message translates to:
  /// **'Add subject'**
  String get subjectAdd;

  /// No description provided for @subjectNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New subject'**
  String get subjectNewTitle;

  /// No description provided for @subjectEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit subject'**
  String get subjectEditTitle;

  /// No description provided for @subjectNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get subjectNameLabel;

  /// No description provided for @subjectNameHint.
  ///
  /// In en, this message translates to:
  /// **'Maths, History, Chemistry…'**
  String get subjectNameHint;

  /// No description provided for @subjectColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get subjectColorLabel;

  /// No description provided for @subjectIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get subjectIconLabel;

  /// No description provided for @subjectCreate.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get subjectCreate;

  /// No description provided for @subjectSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get subjectSave;

  /// No description provided for @subjectRename.
  ///
  /// In en, this message translates to:
  /// **'Rename…'**
  String get subjectRename;

  /// No description provided for @subjectRecolor.
  ///
  /// In en, this message translates to:
  /// **'Change colour…'**
  String get subjectRecolor;

  /// No description provided for @subjectChangeIcon.
  ///
  /// In en, this message translates to:
  /// **'Change icon…'**
  String get subjectChangeIcon;

  /// No description provided for @subjectDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete subject…'**
  String get subjectDelete;

  /// No description provided for @subjectDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String subjectDeleteTitle(String name);

  /// No description provided for @subjectDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Its documents are kept and stay in All.'**
  String get subjectDeleteBody;

  /// No description provided for @subjectDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get subjectDeleteAction;

  /// No description provided for @subjectIconBook.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get subjectIconBook;

  /// No description provided for @subjectIconCalculator.
  ///
  /// In en, this message translates to:
  /// **'Maths'**
  String get subjectIconCalculator;

  /// No description provided for @subjectIconFlask.
  ///
  /// In en, this message translates to:
  /// **'Chemistry'**
  String get subjectIconFlask;

  /// No description provided for @subjectIconAtom.
  ///
  /// In en, this message translates to:
  /// **'Physics'**
  String get subjectIconAtom;

  /// No description provided for @subjectIconLeaf.
  ///
  /// In en, this message translates to:
  /// **'Biology'**
  String get subjectIconLeaf;

  /// No description provided for @subjectIconGlobe.
  ///
  /// In en, this message translates to:
  /// **'Geography'**
  String get subjectIconGlobe;

  /// No description provided for @subjectIconLandmark.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get subjectIconLandmark;

  /// No description provided for @subjectIconLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get subjectIconLanguages;

  /// No description provided for @subjectIconPalette.
  ///
  /// In en, this message translates to:
  /// **'Art'**
  String get subjectIconPalette;

  /// No description provided for @subjectIconMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get subjectIconMusic;

  /// No description provided for @subjectIconCode.
  ///
  /// In en, this message translates to:
  /// **'Computing'**
  String get subjectIconCode;

  /// No description provided for @subjectIconDumbbell.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get subjectIconDumbbell;

  /// No description provided for @entryMoveToSubject.
  ///
  /// In en, this message translates to:
  /// **'Move to subject'**
  String get entryMoveToSubject;

  /// No description provided for @entryNoSubject.
  ///
  /// In en, this message translates to:
  /// **'No subject'**
  String get entryNoSubject;

  /// No description provided for @entryNewSubject.
  ///
  /// In en, this message translates to:
  /// **'New subject…'**
  String get entryNewSubject;

  /// No description provided for @entryOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get entryOpen;

  /// No description provided for @entryRename.
  ///
  /// In en, this message translates to:
  /// **'Rename…'**
  String get entryRename;

  /// No description provided for @entryDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get entryDuplicate;

  /// No description provided for @entryFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get entryFavorite;

  /// No description provided for @entryUnfavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get entryUnfavorite;

  /// No description provided for @entryTrash.
  ///
  /// In en, this message translates to:
  /// **'Move to trash'**
  String get entryTrash;

  /// No description provided for @entryRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get entryRestore;

  /// No description provided for @entryDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get entryDelete;

  /// No description provided for @entryActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get entryActions;

  /// No description provided for @editedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Edited just now'**
  String get editedJustNow;

  /// No description provided for @editedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Edited {count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String editedMinutes(int count);

  /// No description provided for @editedHours.
  ///
  /// In en, this message translates to:
  /// **'Edited {count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String editedHours(int count);

  /// No description provided for @editedYesterday.
  ///
  /// In en, this message translates to:
  /// **'Edited yesterday'**
  String get editedYesterday;

  /// No description provided for @editedOn.
  ///
  /// In en, this message translates to:
  /// **'Edited {date}'**
  String editedOn(String date);

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get untitled;

  /// No description provided for @copyOf.
  ///
  /// In en, this message translates to:
  /// **'{title} copy'**
  String copyOf(String title);

  /// No description provided for @defaultPageName.
  ///
  /// In en, this message translates to:
  /// **'Page 1'**
  String get defaultPageName;

  /// No description provided for @defaultLayerName.
  ///
  /// In en, this message translates to:
  /// **'Layer 1'**
  String get defaultLayerName;

  /// No description provided for @cmdNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get cmdNew;

  /// No description provided for @cmdOpen.
  ///
  /// In en, this message translates to:
  /// **'Open…'**
  String get cmdOpen;

  /// No description provided for @cmdSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get cmdSave;

  /// No description provided for @cmdSaveAs.
  ///
  /// In en, this message translates to:
  /// **'Save As…'**
  String get cmdSaveAs;

  /// No description provided for @cmdClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get cmdClose;

  /// No description provided for @cmdImportDrawio.
  ///
  /// In en, this message translates to:
  /// **'Import draw.io…'**
  String get cmdImportDrawio;

  /// No description provided for @cmdImportPdf.
  ///
  /// In en, this message translates to:
  /// **'Import PDF…'**
  String get cmdImportPdf;

  /// No description provided for @cmdVersions.
  ///
  /// In en, this message translates to:
  /// **'Earlier versions'**
  String get cmdVersions;

  /// No description provided for @versionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Earlier versions of this document appear here as you work.'**
  String get versionsEmpty;

  /// No description provided for @versionsFooter.
  ///
  /// In en, this message translates to:
  /// **'Kept on this device only. When space runs out, the oldest go first.'**
  String get versionsFooter;

  /// No description provided for @versionPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String versionPages(int count);

  /// No description provided for @versionRestoreMessage.
  ///
  /// In en, this message translates to:
  /// **'Going back keeps the document as it is now in this list.'**
  String get versionRestoreMessage;

  /// No description provided for @versionRestore.
  ///
  /// In en, this message translates to:
  /// **'Go back to this version'**
  String get versionRestore;

  /// No description provided for @versionOpenCopy.
  ///
  /// In en, this message translates to:
  /// **'Open as a copy'**
  String get versionOpenCopy;

  /// No description provided for @versionFailed.
  ///
  /// In en, this message translates to:
  /// **'That version could not be opened. The document did not change.'**
  String get versionFailed;

  /// No description provided for @cmdFind.
  ///
  /// In en, this message translates to:
  /// **'Find…'**
  String get cmdFind;

  /// No description provided for @cmdPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get cmdPresent;

  /// No description provided for @importedPageName.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String importedPageName(int number);

  /// No description provided for @cmdInsertImage.
  ///
  /// In en, this message translates to:
  /// **'Picture…'**
  String get cmdInsertImage;

  /// No description provided for @cmdHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get cmdHome;

  /// No description provided for @cmdSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings…'**
  String get cmdSettings;

  /// No description provided for @cmdAbout.
  ///
  /// In en, this message translates to:
  /// **'About {appName}'**
  String cmdAbout(String appName);

  /// No description provided for @menuFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get menuFile;

  /// No description provided for @menuEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get menuEdit;

  /// No description provided for @menuInsert.
  ///
  /// In en, this message translates to:
  /// **'Insert'**
  String get menuInsert;

  /// No description provided for @menuArrange.
  ///
  /// In en, this message translates to:
  /// **'Arrange'**
  String get menuArrange;

  /// No description provided for @menuView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get menuView;

  /// No description provided for @menuWindow.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get menuWindow;

  /// No description provided for @menuHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get menuHelp;

  /// No description provided for @menuOpenRecent.
  ///
  /// In en, this message translates to:
  /// **'Open Recent'**
  String get menuOpenRecent;

  /// No description provided for @menuNoRecent.
  ///
  /// In en, this message translates to:
  /// **'No recent files'**
  String get menuNoRecent;

  /// No description provided for @menuExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get menuExport;

  /// No description provided for @exportEditable.
  ///
  /// In en, this message translates to:
  /// **'Editable in Formea'**
  String get exportEditable;

  /// No description provided for @exportEditableDetail.
  ///
  /// In en, this message translates to:
  /// **'Also keeps the document inside the picture, even what is covered.'**
  String get exportEditableDetail;

  /// No description provided for @exportDrawioDetail.
  ///
  /// In en, this message translates to:
  /// **'Every page, to go on editing there. Handwriting goes as pictures.'**
  String get exportDrawioDetail;

  /// No description provided for @menuButton.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menuButton;

  /// No description provided for @tabClose.
  ///
  /// In en, this message translates to:
  /// **'Close {title}'**
  String tabClose(String title);

  /// No description provided for @tabUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet'**
  String get tabUnsaved;

  /// No description provided for @statusSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get statusSaving;

  /// No description provided for @bannerSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'“{title}” could not be saved. Your changes are still here.'**
  String bannerSaveFailed(String title);

  /// No description provided for @bannerRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get bannerRetry;

  /// No description provided for @bannerSaveCopy.
  ///
  /// In en, this message translates to:
  /// **'Save a copy…'**
  String get bannerSaveCopy;

  /// No description provided for @renameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameTitle;

  /// No description provided for @renameLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get renameLabel;

  /// No description provided for @renameConfirm.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameConfirm;

  /// No description provided for @dialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dialogCancel;

  /// No description provided for @deleteForeverTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete forever?'**
  String get deleteForeverTitle;

  /// No description provided for @deleteForeverBody.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be deleted and cannot be recovered.'**
  String deleteForeverBody(String name);

  /// No description provided for @deleteForeverAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteForeverAction;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import a draw.io file?'**
  String get importTitle;

  /// No description provided for @importBody.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is a draw.io diagram. Import it as a new document?'**
  String importBody(String name);

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importAction;

  /// No description provided for @importWarningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Imported with differences'**
  String get importWarningsTitle;

  /// No description provided for @importKeptNote.
  ///
  /// In en, this message translates to:
  /// **'What you do not change goes back to draw.io as it was, even what is not shown here.'**
  String get importKeptNote;

  /// No description provided for @importWarningsIntro.
  ///
  /// In en, this message translates to:
  /// **'Some things look different from the original:'**
  String get importWarningsIntro;

  /// No description provided for @importWarningsOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get importWarningsOk;

  /// No description provided for @importSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'{imported} of {total} files imported'**
  String importSummaryTitle(int imported, int total);

  /// No description provided for @importSummaryWhere.
  ///
  /// In en, this message translates to:
  /// **'What was imported is in your library.'**
  String get importSummaryWhere;

  /// No description provided for @warnUnknownShape.
  ///
  /// In en, this message translates to:
  /// **'Shapes with no equivalent, drawn as rectangles'**
  String get warnUnknownShape;

  /// No description provided for @warnApproximatedShape.
  ///
  /// In en, this message translates to:
  /// **'Shapes drawn with the closest equivalent'**
  String get warnApproximatedShape;

  /// No description provided for @warnUnsupportedStyle.
  ///
  /// In en, this message translates to:
  /// **'Style settings that were simplified'**
  String get warnUnsupportedStyle;

  /// No description provided for @warnUnsupportedArrow.
  ///
  /// In en, this message translates to:
  /// **'Arrow heads replaced by the closest one'**
  String get warnUnsupportedArrow;

  /// No description provided for @warnUnresolvedEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Connector ends left unattached'**
  String get warnUnresolvedEndpoint;

  /// No description provided for @warnDroppedLink.
  ///
  /// In en, this message translates to:
  /// **'Links that are not web addresses, which do not open here'**
  String get warnDroppedLink;

  /// No description provided for @warnExternalImage.
  ///
  /// In en, this message translates to:
  /// **'Pictures from the web, kept as placeholders'**
  String get warnExternalImage;

  /// No description provided for @warnUnreadableImage.
  ///
  /// In en, this message translates to:
  /// **'Pictures that could not be read'**
  String get warnUnreadableImage;

  /// No description provided for @warnMisplacedCell.
  ///
  /// In en, this message translates to:
  /// **'Elements moved to the first layer'**
  String get warnMisplacedCell;

  /// No description provided for @warnDroppedContent.
  ///
  /// In en, this message translates to:
  /// **'Content that is not shown here'**
  String get warnDroppedContent;

  /// No description provided for @warnHiddenContent.
  ///
  /// In en, this message translates to:
  /// **'Hidden in the original: still hidden, but included in the copies you send'**
  String get warnHiddenContent;

  /// No description provided for @warnUnreadablePage.
  ///
  /// In en, this message translates to:
  /// **'Pages that could not be read, imported empty'**
  String get warnUnreadablePage;

  /// No description provided for @openLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Open {site} in the browser?'**
  String openLinkTitle(String site);

  /// No description provided for @openLinkAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openLinkAction;

  /// No description provided for @warnMissingIcons.
  ///
  /// In en, this message translates to:
  /// **'Icons shown as boxes until you add their library'**
  String get warnMissingIcons;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Like the system'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Like the system'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @settingsNewDocuments.
  ///
  /// In en, this message translates to:
  /// **'New documents start as'**
  String get settingsNewDocuments;

  /// No description provided for @settingsPen.
  ///
  /// In en, this message translates to:
  /// **'Draw only with the pen'**
  String get settingsPen;

  /// No description provided for @settingsPenHint.
  ///
  /// In en, this message translates to:
  /// **'When a pen is used, fingers move the board and select instead of drawing.'**
  String get settingsPenHint;

  /// No description provided for @settingsRest.
  ///
  /// In en, this message translates to:
  /// **'Rest your hand while writing'**
  String get settingsRest;

  /// No description provided for @settingsRestHint.
  ///
  /// In en, this message translates to:
  /// **'For a finger or a stylus without a battery. With the pen or the eraser in hand only one touch counts, so your hand can lie on the screen. To move the page, choose Select first.'**
  String get settingsRestHint;

  /// No description provided for @settingsHold.
  ///
  /// In en, this message translates to:
  /// **'Draw and hold'**
  String get settingsHold;

  /// No description provided for @settingsHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Hold still at the end of a stroke and a rough line or shape becomes a neat one.'**
  String get settingsHoldHint;

  /// No description provided for @settingsScribble.
  ///
  /// In en, this message translates to:
  /// **'Scribble to erase'**
  String get settingsScribble;

  /// No description provided for @settingsScribbleHint.
  ///
  /// In en, this message translates to:
  /// **'Go back and forth over what you wrote and it is gone. The pencil and the highlighter never erase.'**
  String get settingsScribbleHint;

  /// No description provided for @backupSection.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupSection;

  /// No description provided for @backupAll.
  ///
  /// In en, this message translates to:
  /// **'Back up everything…'**
  String get backupAll;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup…'**
  String get backupRestore;

  /// No description provided for @backupHint.
  ///
  /// In en, this message translates to:
  /// **'Every document in one file, which you keep wherever you like. Free, with no account. Restoring only adds: nothing you have here is replaced or deleted. It does not include earlier versions.'**
  String get backupHint;

  /// No description provided for @backupBusy.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get backupBusy;

  /// No description provided for @backupDone.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupDone;

  /// No description provided for @backupCount.
  ///
  /// In en, this message translates to:
  /// **'Documents in the backup: {count}'**
  String backupCount(int count);

  /// No description provided for @backupLeftOut.
  ///
  /// In en, this message translates to:
  /// **'Could not be read and are missing from it: {count}'**
  String backupLeftOut(int count);

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get restoreDone;

  /// No description provided for @restoreAdded.
  ///
  /// In en, this message translates to:
  /// **'Documents added: {count}'**
  String restoreAdded(int count);

  /// No description provided for @restoreAlready.
  ///
  /// In en, this message translates to:
  /// **'Already here, unchanged: {count}'**
  String restoreAlready(int count);

  /// No description provided for @restoreLeftOut.
  ///
  /// In en, this message translates to:
  /// **'Could not be added: {count}'**
  String restoreLeftOut(int count);

  /// No description provided for @restoreNotABackup.
  ///
  /// In en, this message translates to:
  /// **'There are no Formea documents in “{name}”.'**
  String restoreNotABackup(String name);

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Check that there is free space and try again.'**
  String get backupFailed;

  /// No description provided for @settingsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get settingsDone;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Boards and diagrams on an endless canvas. No account needed: your documents stay on this device.'**
  String get aboutBody;

  /// No description provided for @noticeSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'“{title}” could not be saved.'**
  String noticeSaveFailed(String title);

  /// No description provided for @noticeNotABoardFile.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is not a document this app can open.'**
  String noticeNotABoardFile(String name);

  /// No description provided for @noticeCorruptFile.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is damaged and could not be opened.'**
  String noticeCorruptFile(String name);

  /// No description provided for @noticeNeedsNewerApp.
  ///
  /// In en, this message translates to:
  /// **'“{name}” was made with a newer version. Update the app to open it.'**
  String noticeNeedsNewerApp(String name);

  /// No description provided for @noticeUnreadableFile.
  ///
  /// In en, this message translates to:
  /// **'“{name}” could not be read. It may have been moved or deleted.'**
  String noticeUnreadableFile(String name);

  /// No description provided for @noticeNotDrawio.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is not a draw.io diagram.'**
  String noticeNotDrawio(String name);

  /// No description provided for @noticePictureOnly.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is only a picture: it was saved without its document inside.'**
  String noticePictureOnly(String name);

  /// No description provided for @noticeMalformedDrawio.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is damaged and could not be imported.'**
  String noticeMalformedDrawio(String name);

  /// No description provided for @noticeDrawioTooLarge.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is too large to import.'**
  String noticeDrawioTooLarge(String name);

  /// No description provided for @noticePdfUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the PDF “{name}”.'**
  String noticePdfUnreadable(String name);

  /// No description provided for @noticePdfPassword.
  ///
  /// In en, this message translates to:
  /// **'The PDF “{name}” has a password. Remove it and import it again.'**
  String noticePdfPassword(String name);

  /// No description provided for @noticePdfTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The PDF “{name}” is too large to import.'**
  String noticePdfTooLarge(String name);

  /// No description provided for @noticeExported.
  ///
  /// In en, this message translates to:
  /// **'Exported.'**
  String get noticeExported;

  /// No description provided for @noticeExportFailed.
  ///
  /// In en, this message translates to:
  /// **'The export failed.'**
  String get noticeExportFailed;

  /// No description provided for @noticeUndoPartial.
  ///
  /// In en, this message translates to:
  /// **'Some changes could not be undone.'**
  String get noticeUndoPartial;

  /// No description provided for @noticeRedoPartial.
  ///
  /// In en, this message translates to:
  /// **'Some changes could not be redone.'**
  String get noticeRedoPartial;

  /// No description provided for @noticeRestHand.
  ///
  /// In en, this message translates to:
  /// **'Your hand can rest on the screen while you write.'**
  String get noticeRestHand;

  /// No description provided for @noticeRestHandAction.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get noticeRestHandAction;

  /// No description provided for @presentKeepTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep what you wrote?'**
  String get presentKeepTitle;

  /// No description provided for @presentKeepVersions.
  ///
  /// In en, this message translates to:
  /// **'If you discard it, it stays in “Earlier versions”.'**
  String get presentKeepVersions;

  /// No description provided for @presentKeepUndo.
  ///
  /// In en, this message translates to:
  /// **'If you discard it, Undo brings it back.'**
  String get presentKeepUndo;

  /// No description provided for @presentKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get presentKeep;

  /// No description provided for @presentDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard what I wrote'**
  String get presentDiscard;

  /// No description provided for @outsideUnsupported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item could not be brought in.} other{{count} items could not be brought in.}} {detail}'**
  String outsideUnsupported(int count, String detail);

  /// No description provided for @outsideUnreadableImage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 picture could not be read.} other{{count} pictures could not be read.}} {detail}'**
  String outsideUnreadableImage(int count, String detail);

  /// No description provided for @outsideUnconvertedImage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 picture is in a format this device cannot convert.} other{{count} pictures are in a format this device cannot convert.}} {detail}'**
  String outsideUnconvertedImage(int count, String detail);

  /// No description provided for @outsideImageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 picture is too large.} other{{count} pictures are too large.}}'**
  String outsideImageTooLarge(int count);

  /// No description provided for @outsidePasteTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That was too much to bring in at once; part of it was left out.'**
  String get outsidePasteTooLarge;

  /// No description provided for @outsideTooManyPictures.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 picture was left out: too many at once.} other{{count} pictures were left out: too many at once.}}'**
  String outsideTooManyPictures(int count);

  /// No description provided for @outsideTextTruncated.
  ///
  /// In en, this message translates to:
  /// **'The text was too long and was cut.'**
  String get outsideTextTruncated;

  /// No description provided for @outsideNewerClipboard.
  ///
  /// In en, this message translates to:
  /// **'This was copied from a newer version and cannot be pasted here.'**
  String get outsideNewerClipboard;

  /// No description provided for @outsideFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item could not be brought in because of a problem in the app.} other{{count} items could not be brought in because of a problem in the app.}} {detail}'**
  String outsideFailed(int count, String detail);

  /// No description provided for @tplClassDiagram.
  ///
  /// In en, this message translates to:
  /// **'Class diagram'**
  String get tplClassDiagram;

  /// No description provided for @tplSequence.
  ///
  /// In en, this message translates to:
  /// **'Sequence'**
  String get tplSequence;

  /// No description provided for @tplFlowchart.
  ///
  /// In en, this message translates to:
  /// **'Flowchart'**
  String get tplFlowchart;

  /// No description provided for @tplClientServer.
  ///
  /// In en, this message translates to:
  /// **'Client and server'**
  String get tplClientServer;

  /// No description provided for @tplErModel.
  ///
  /// In en, this message translates to:
  /// **'Data model'**
  String get tplErModel;

  /// No description provided for @tplNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get tplNetwork;

  /// No description provided for @tplCircuit.
  ///
  /// In en, this message translates to:
  /// **'Circuit'**
  String get tplCircuit;

  /// No description provided for @tplBrainstorm.
  ///
  /// In en, this message translates to:
  /// **'Brainstorm'**
  String get tplBrainstorm;

  /// No description provided for @tplKanban.
  ///
  /// In en, this message translates to:
  /// **'Task board'**
  String get tplKanban;

  /// No description provided for @tplRetrospective.
  ///
  /// In en, this message translates to:
  /// **'Retrospective'**
  String get tplRetrospective;

  /// No description provided for @tplClassEntity.
  ///
  /// In en, this message translates to:
  /// **'Entity'**
  String get tplClassEntity;

  /// No description provided for @tplClassEntityBody.
  ///
  /// In en, this message translates to:
  /// **'+ id: Id\n+ created: Date'**
  String get tplClassEntityBody;

  /// No description provided for @tplClassUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get tplClassUser;

  /// No description provided for @tplClassUserBody.
  ///
  /// In en, this message translates to:
  /// **'+ name: Text\n+ email: Text\n---\n+ placeOrder()'**
  String get tplClassUserBody;

  /// No description provided for @tplClassOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get tplClassOrder;

  /// No description provided for @tplClassOrderBody.
  ///
  /// In en, this message translates to:
  /// **'+ total: Number\n+ status: Text\n---\n+ pay()'**
  String get tplClassOrderBody;

  /// No description provided for @tplClassPlaces.
  ///
  /// In en, this message translates to:
  /// **'places'**
  String get tplClassPlaces;

  /// No description provided for @tplSeqUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get tplSeqUser;

  /// No description provided for @tplSeqApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get tplSeqApp;

  /// No description provided for @tplSeqServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get tplSeqServer;

  /// No description provided for @tplSeqRequest.
  ///
  /// In en, this message translates to:
  /// **'Open the list'**
  String get tplSeqRequest;

  /// No description provided for @tplSeqQuery.
  ///
  /// In en, this message translates to:
  /// **'Get items'**
  String get tplSeqQuery;

  /// No description provided for @tplSeqResult.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get tplSeqResult;

  /// No description provided for @tplSeqResponse.
  ///
  /// In en, this message translates to:
  /// **'Show the list'**
  String get tplSeqResponse;

  /// No description provided for @tplFlowStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get tplFlowStart;

  /// No description provided for @tplFlowStep.
  ///
  /// In en, this message translates to:
  /// **'Do the work'**
  String get tplFlowStep;

  /// No description provided for @tplFlowCheck.
  ///
  /// In en, this message translates to:
  /// **'Is it right?'**
  String get tplFlowCheck;

  /// No description provided for @tplFlowFix.
  ///
  /// In en, this message translates to:
  /// **'Fix it'**
  String get tplFlowFix;

  /// No description provided for @tplFlowEnd.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tplFlowEnd;

  /// No description provided for @tplYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get tplYes;

  /// No description provided for @tplNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get tplNo;

  /// No description provided for @tplCsClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get tplCsClient;

  /// No description provided for @tplCsBalancer.
  ///
  /// In en, this message translates to:
  /// **'Load balancer'**
  String get tplCsBalancer;

  /// No description provided for @tplCsServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get tplCsServer;

  /// No description provided for @tplCsCache.
  ///
  /// In en, this message translates to:
  /// **'Cache'**
  String get tplCsCache;

  /// No description provided for @tplCsDatabase.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get tplCsDatabase;

  /// No description provided for @tplErCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get tplErCustomer;

  /// No description provided for @tplErCustomerBody.
  ///
  /// In en, this message translates to:
  /// **'PK id\nname\nemail'**
  String get tplErCustomerBody;

  /// No description provided for @tplErOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get tplErOrder;

  /// No description provided for @tplErOrderBody.
  ///
  /// In en, this message translates to:
  /// **'PK id\nFK customer_id\ntotal'**
  String get tplErOrderBody;

  /// No description provided for @tplErPlaces.
  ///
  /// In en, this message translates to:
  /// **'places'**
  String get tplErPlaces;

  /// No description provided for @tplNetInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get tplNetInternet;

  /// No description provided for @tplNetFirewall.
  ///
  /// In en, this message translates to:
  /// **'Firewall'**
  String get tplNetFirewall;

  /// No description provided for @tplNetRouter.
  ///
  /// In en, this message translates to:
  /// **'Router'**
  String get tplNetRouter;

  /// No description provided for @tplNetSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get tplNetSwitch;

  /// No description provided for @tplNetServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get tplNetServer;

  /// No description provided for @tplNetLaptop.
  ///
  /// In en, this message translates to:
  /// **'Laptop'**
  String get tplNetLaptop;

  /// No description provided for @tplBrainTopic.
  ///
  /// In en, this message translates to:
  /// **'Main topic'**
  String get tplBrainTopic;

  /// No description provided for @tplBrainIdea.
  ///
  /// In en, this message translates to:
  /// **'Idea {n}'**
  String tplBrainIdea(int n);

  /// No description provided for @tplKanbanTodo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get tplKanbanTodo;

  /// No description provided for @tplKanbanDoing.
  ///
  /// In en, this message translates to:
  /// **'Doing'**
  String get tplKanbanDoing;

  /// No description provided for @tplKanbanDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tplKanbanDone;

  /// No description provided for @tplKanbanTask.
  ///
  /// In en, this message translates to:
  /// **'Task {n}'**
  String tplKanbanTask(int n);

  /// No description provided for @tplRetroWell.
  ///
  /// In en, this message translates to:
  /// **'Went well'**
  String get tplRetroWell;

  /// No description provided for @tplRetroImprove.
  ///
  /// In en, this message translates to:
  /// **'To improve'**
  String get tplRetroImprove;

  /// No description provided for @tplRetroActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get tplRetroActions;

  /// No description provided for @tplRetroNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get tplRetroNote;

  /// No description provided for @libManagerTitle.
  ///
  /// In en, this message translates to:
  /// **'Shape libraries'**
  String get libManagerTitle;

  /// No description provided for @libManagerShapes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 shape} other{{count} shapes}}'**
  String libManagerShapes(int count);

  /// No description provided for @libManagerIcons.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 icon} other{{count} icons}}'**
  String libManagerIcons(int count);

  /// No description provided for @libManagerRelease.
  ///
  /// In en, this message translates to:
  /// **'Release {release}'**
  String libManagerRelease(String release);

  /// No description provided for @libManagerAddHeading.
  ///
  /// In en, this message translates to:
  /// **'Add a library from the official download'**
  String get libManagerAddHeading;

  /// No description provided for @libManagerAddIntro.
  ///
  /// In en, this message translates to:
  /// **'These icon sets are built on this device from the zip their owner publishes.'**
  String get libManagerAddIntro;

  /// No description provided for @libManagerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add…'**
  String get libManagerAdd;

  /// No description provided for @libManagerUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update…'**
  String get libManagerUpdate;

  /// No description provided for @libManagerRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get libManagerRemove;

  /// No description provided for @libManagerRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String libManagerRemoveTitle(String name);

  /// No description provided for @libManagerRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'Its icons leave the shapes panel, and documents that use them show placeholders until you add it again.'**
  String get libManagerRemoveBody;

  /// No description provided for @libManagerRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'{name} could not be removed.'**
  String libManagerRemoveFailed(String name);

  /// No description provided for @packImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String packImportTitle(String name);

  /// No description provided for @packUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update {name}'**
  String packUpdateTitle(String name);

  /// No description provided for @packImportStepDownload.
  ///
  /// In en, this message translates to:
  /// **'Download the icon package from its owner\'s website.'**
  String get packImportStepDownload;

  /// No description provided for @packImportOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Open the download page'**
  String get packImportOpenPage;

  /// No description provided for @packImportCopyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get packImportCopyAddress;

  /// No description provided for @packImportCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied'**
  String get packImportCopied;

  /// No description provided for @packImportOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'The browser could not be opened. Copy the address and open it yourself.'**
  String get packImportOpenFailed;

  /// No description provided for @packImportStepChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose the zip file you downloaded. If the icons come in several zip files, choose them all at once.'**
  String get packImportStepChoose;

  /// No description provided for @packImportChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose zip files…'**
  String get packImportChoose;

  /// No description provided for @packImportBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building the library…'**
  String get packImportBuilding;

  /// No description provided for @packImportAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 icon to the shapes panel.} other{Added {count} icons to the shapes panel.}}'**
  String packImportAdded(int count);

  /// No description provided for @packImportNotThisDownload.
  ///
  /// In en, this message translates to:
  /// **'These files are not the {name} icon download. Choose the zip from the owner\'s page.'**
  String packImportNotThisDownload(String name);

  /// No description provided for @packImportUnreadable.
  ///
  /// In en, this message translates to:
  /// **'“{file}” is not a zip file that can be read.'**
  String packImportUnreadable(String file);

  /// No description provided for @packImportFailed.
  ///
  /// In en, this message translates to:
  /// **'The library could not be built or saved.'**
  String get packImportFailed;

  /// No description provided for @packImportLocal.
  ///
  /// In en, this message translates to:
  /// **'The library is built on this device. Nothing is uploaded.'**
  String get packImportLocal;

  /// No description provided for @packImportDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get packImportDone;

  /// No description provided for @packImportLocalWeb.
  ///
  /// In en, this message translates to:
  /// **'The library is built in this browser and stays in it. Nothing is uploaded.'**
  String get packImportLocalWeb;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get homeTitle;

  /// No description provided for @homeMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get homeMore;

  /// No description provided for @homeNewTooltip.
  ///
  /// In en, this message translates to:
  /// **'New document'**
  String get homeNewTooltip;

  /// No description provided for @homeAllTemplates.
  ///
  /// In en, this message translates to:
  /// **'All templates'**
  String get homeAllTemplates;

  /// No description provided for @menuOpenDocuments.
  ///
  /// In en, this message translates to:
  /// **'Open documents'**
  String get menuOpenDocuments;

  /// No description provided for @menuLibraries.
  ///
  /// In en, this message translates to:
  /// **'Shape libraries…'**
  String get menuLibraries;

  /// No description provided for @docActions.
  ///
  /// In en, this message translates to:
  /// **'Document actions'**
  String get docActions;

  /// No description provided for @dialogOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get dialogOk;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get aboutLicenses;

  /// No description provided for @licensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get licensesTitle;

  /// No description provided for @settingsPenSection.
  ///
  /// In en, this message translates to:
  /// **'Pen'**
  String get settingsPenSection;

  /// No description provided for @plusTitle.
  ///
  /// In en, this message translates to:
  /// **'{plan}'**
  String plusTitle(String plan);

  /// No description provided for @plusHeadline.
  ///
  /// In en, this message translates to:
  /// **'Everything, without limits'**
  String get plusHeadline;

  /// No description provided for @plusReasonPapers.
  ///
  /// In en, this message translates to:
  /// **'This paper is part of {plan}'**
  String plusReasonPapers(String plan);

  /// No description provided for @plusReasonCovers.
  ///
  /// In en, this message translates to:
  /// **'This cover is part of {plan}'**
  String plusReasonCovers(String plan);

  /// No description provided for @plusReasonTemplates.
  ///
  /// In en, this message translates to:
  /// **'Ready-made templates are part of {plan}'**
  String plusReasonTemplates(String plan);

  /// No description provided for @plusReasonLibraries.
  ///
  /// In en, this message translates to:
  /// **'Importing libraries is part of {plan}'**
  String plusReasonLibraries(String plan);

  /// No description provided for @plusReasonShapes.
  ///
  /// In en, this message translates to:
  /// **'Your own shapes are part of {plan}'**
  String plusReasonShapes(String plan);

  /// No description provided for @plusBenefitPapers.
  ///
  /// In en, this message translates to:
  /// **'Every paper and cover'**
  String get plusBenefitPapers;

  /// No description provided for @plusBenefitPapersDetail.
  ///
  /// In en, this message translates to:
  /// **'Cornell, planners, music, engineering and more'**
  String get plusBenefitPapersDetail;

  /// No description provided for @plusBenefitTemplates.
  ///
  /// In en, this message translates to:
  /// **'Ready-made templates'**
  String get plusBenefitTemplates;

  /// No description provided for @plusBenefitTemplatesDetail.
  ///
  /// In en, this message translates to:
  /// **'Class diagrams, flowcharts, networks, kanban and more'**
  String get plusBenefitTemplatesDetail;

  /// No description provided for @plusBenefitLibraries.
  ///
  /// In en, this message translates to:
  /// **'Import shape libraries'**
  String get plusBenefitLibraries;

  /// No description provided for @plusBenefitLibrariesDetail.
  ///
  /// In en, this message translates to:
  /// **'Bring in libraries made by others, or make your own shapes'**
  String get plusBenefitLibrariesDetail;

  /// No description provided for @plusOfferYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get plusOfferYearly;

  /// No description provided for @plusOfferMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get plusOfferMonthly;

  /// No description provided for @plusOfferLifetime.
  ///
  /// In en, this message translates to:
  /// **'Forever'**
  String get plusOfferLifetime;

  /// No description provided for @plusPriceYearly.
  ///
  /// In en, this message translates to:
  /// **'{price} a year'**
  String plusPriceYearly(String price);

  /// No description provided for @plusPriceMonthly.
  ///
  /// In en, this message translates to:
  /// **'{price} a month'**
  String plusPriceMonthly(String price);

  /// No description provided for @plusPriceLifetime.
  ///
  /// In en, this message translates to:
  /// **'{price}, paid once'**
  String plusPriceLifetime(String price);

  /// No description provided for @plusTrialBadge.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{{days} day free} other{{days} days free}}'**
  String plusTrialBadge(int days);

  /// No description provided for @plusBuy.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get plusBuy;

  /// No description provided for @plusRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get plusRestore;

  /// No description provided for @plusTerms.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew until you cancel.'**
  String get plusTerms;

  /// No description provided for @plusPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Preview: nothing is charged.'**
  String get plusPreviewNote;

  /// No description provided for @plusDodoNote.
  ///
  /// In en, this message translates to:
  /// **'Payments are processed by Dodo Payments, our reseller and merchant of record.'**
  String get plusDodoNote;

  /// No description provided for @plusManageEmailed.
  ///
  /// In en, this message translates to:
  /// **'We sent you an email with the link to manage your subscription.'**
  String get plusManageEmailed;

  /// No description provided for @plusManageFromReceipt.
  ///
  /// In en, this message translates to:
  /// **'Open the link in your Dodo Payments receipt email to manage your subscription, or write to support.'**
  String get plusManageFromReceipt;

  /// No description provided for @plusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The store cannot be reached right now. Try again in a moment.'**
  String get plusUnavailable;

  /// No description provided for @plusOpenCheckout.
  ///
  /// In en, this message translates to:
  /// **'Open the payment page'**
  String get plusOpenCheckout;

  /// No description provided for @plusRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get plusRetry;

  /// No description provided for @plusFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase could not be completed.'**
  String get plusFailed;

  /// No description provided for @plusNothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'There are no earlier purchases on this account.'**
  String get plusNothingToRestore;

  /// No description provided for @plusActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'{plan} is active'**
  String plusActiveTitle(String plan);

  /// No description provided for @plusActiveBody.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Everything is unlocked on this device.'**
  String get plusActiveBody;

  /// No description provided for @plusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get plusDone;

  /// No description provided for @settingsPlanFree.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get settingsPlanFree;

  /// No description provided for @settingsPlanSee.
  ///
  /// In en, this message translates to:
  /// **'See {plan}'**
  String settingsPlanSee(String plan);

  /// No description provided for @audioTitle.
  ///
  /// In en, this message translates to:
  /// **'Recordings'**
  String get audioTitle;

  /// No description provided for @audioRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get audioRecord;

  /// No description provided for @audioStop.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get audioStop;

  /// No description provided for @audioHint.
  ///
  /// In en, this message translates to:
  /// **'The sound is saved with this page.'**
  String get audioHint;

  /// No description provided for @audioEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded on this page yet.'**
  String get audioEmpty;

  /// No description provided for @audioPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get audioPlay;

  /// No description provided for @audioPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get audioPause;

  /// No description provided for @audioDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete recording'**
  String get audioDelete;

  /// No description provided for @audioPosition.
  ///
  /// In en, this message translates to:
  /// **'Position in the recording'**
  String get audioPosition;

  /// No description provided for @audioDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone in the system settings to record.'**
  String get audioDenied;

  /// No description provided for @audioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This device cannot record sound.'**
  String get audioUnavailable;

  /// No description provided for @audioSaved.
  ///
  /// In en, this message translates to:
  /// **'Recording saved to this page'**
  String get audioSaved;

  /// No description provided for @pageTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Text of this page'**
  String get pageTextTitle;

  /// No description provided for @pageTextReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the page…'**
  String get pageTextReading;

  /// No description provided for @pageTextEmpty.
  ///
  /// In en, this message translates to:
  /// **'No text was found on this page.'**
  String get pageTextEmpty;

  /// No description provided for @pageTextFailed.
  ///
  /// In en, this message translates to:
  /// **'The page could not be read.'**
  String get pageTextFailed;

  /// No description provided for @pageTextRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get pageTextRetry;

  /// No description provided for @pageTextHint.
  ///
  /// In en, this message translates to:
  /// **'Read on this device. Check it before you use it.'**
  String get pageTextHint;

  /// No description provided for @pageTextCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get pageTextCopy;

  /// No description provided for @pageTextCopied.
  ///
  /// In en, this message translates to:
  /// **'Text copied'**
  String get pageTextCopied;

  /// No description provided for @cmdAiCreate.
  ///
  /// In en, this message translates to:
  /// **'Create with AI…'**
  String get cmdAiCreate;

  /// No description provided for @cmdAiOrganize.
  ///
  /// In en, this message translates to:
  /// **'Organize with AI…'**
  String get cmdAiOrganize;

  /// No description provided for @cmdAiComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete with AI…'**
  String get cmdAiComplete;

  /// No description provided for @plusReasonAi.
  ///
  /// In en, this message translates to:
  /// **'AI in your documents is part of {plan}'**
  String plusReasonAi(String plan);

  /// No description provided for @aiDoneCreate.
  ///
  /// In en, this message translates to:
  /// **'Added. One Undo removes it.'**
  String get aiDoneCreate;

  /// No description provided for @aiDoneOrganize.
  ///
  /// In en, this message translates to:
  /// **'Page organized. One Undo puts it back.'**
  String get aiDoneOrganize;

  /// No description provided for @aiDoneComplete.
  ///
  /// In en, this message translates to:
  /// **'Text completed. One Undo removes it.'**
  String get aiDoneComplete;

  /// No description provided for @aiDoneShape.
  ///
  /// In en, this message translates to:
  /// **'Added to My shapes.'**
  String get aiDoneShape;

  /// No description provided for @aiShapeTitle.
  ///
  /// In en, this message translates to:
  /// **'Create shape with AI'**
  String get aiShapeTitle;

  /// No description provided for @aiShapeAction.
  ///
  /// In en, this message translates to:
  /// **'Create shape'**
  String get aiShapeAction;

  /// No description provided for @aiShapePromptLabel.
  ///
  /// In en, this message translates to:
  /// **'Describe the shape'**
  String get aiShapePromptLabel;

  /// No description provided for @aiShapePromptHint.
  ///
  /// In en, this message translates to:
  /// **'A centrifugal pump, a ball valve, a rack server, a simple lightning logo…'**
  String get aiShapePromptHint;

  /// No description provided for @aiShapeNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get aiShapeNameLabel;

  /// No description provided for @aiShapeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to My shapes'**
  String get aiShapeAdd;

  /// No description provided for @aiShapeAddInsert.
  ///
  /// In en, this message translates to:
  /// **'Add and insert'**
  String get aiShapeAddInsert;

  /// No description provided for @aiShapeAgain.
  ///
  /// In en, this message translates to:
  /// **'Try another'**
  String get aiShapeAgain;

  /// No description provided for @aiShapePreviewNote.
  ///
  /// In en, this message translates to:
  /// **'It follows your document\'s colours and connects like any shape.'**
  String get aiShapePreviewNote;

  /// No description provided for @shapesAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 shape added to My shapes.} other{{count} shapes added to My shapes.}}'**
  String shapesAdded(int count);

  /// No description provided for @shapesPartsLeftOut.
  ///
  /// In en, this message translates to:
  /// **'Text and pictures in the files were left out.'**
  String get shapesPartsLeftOut;

  /// No description provided for @shapeUploadNoDrawing.
  ///
  /// In en, this message translates to:
  /// **'“{name}” has no drawing to keep: only lines and filled areas become a shape.'**
  String shapeUploadNoDrawing(String name);

  /// No description provided for @shapeUploadTooLarge.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is too detailed to be a shape.'**
  String shapeUploadTooLarge(String name);

  /// No description provided for @shapeUploadUnreadable.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is not an SVG drawing.'**
  String shapeUploadUnreadable(String name);

  /// No description provided for @shapeUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'My shapes could not be saved.'**
  String get shapeUploadFailed;

  /// No description provided for @myShapesTitle.
  ///
  /// In en, this message translates to:
  /// **'My shapes'**
  String get myShapesTitle;

  /// No description provided for @myShapesRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get myShapesRename;

  /// No description provided for @myShapesRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get myShapesRemove;

  /// No description provided for @myShapesRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove “{name}”?'**
  String myShapesRemoveTitle(String name);

  /// No description provided for @myShapesRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'It leaves My shapes. Documents that use it keep it.'**
  String get myShapesRemoveBody;

  /// No description provided for @myShapesNone.
  ///
  /// In en, this message translates to:
  /// **'No shapes yet.'**
  String get myShapesNone;

  /// No description provided for @aiRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No AI actions left this month.} =1{1 AI action left this month.} other{{count} AI actions left this month.}}'**
  String aiRemaining(int count);

  /// No description provided for @aiSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to use the AI.'**
  String get aiSignedOut;

  /// No description provided for @aiNeedsPlus.
  ///
  /// In en, this message translates to:
  /// **'The AI needs {plan}.'**
  String aiNeedsPlus(String plan);

  /// No description provided for @aiLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You have used all of this month\'s AI actions. They renew next month.'**
  String get aiLimitReached;

  /// No description provided for @aiDeclined.
  ///
  /// In en, this message translates to:
  /// **'The AI declined this request. Try wording it differently.'**
  String get aiDeclined;

  /// No description provided for @aiIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The answer came back incomplete. Try a smaller request.'**
  String get aiIncomplete;

  /// No description provided for @aiTooLarge.
  ///
  /// In en, this message translates to:
  /// **'There is too much text to send. Try a shorter one.'**
  String get aiTooLarge;

  /// No description provided for @aiSlowDown.
  ///
  /// In en, this message translates to:
  /// **'Too many requests in a minute. Wait a moment and try again.'**
  String get aiSlowDown;

  /// No description provided for @aiBusy.
  ///
  /// In en, this message translates to:
  /// **'The AI is busy right now. Try again in a few minutes.'**
  String get aiBusy;

  /// No description provided for @aiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The AI is not available right now. Try again later.'**
  String get aiUnavailable;

  /// No description provided for @aiNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Check your internet and try again.'**
  String get aiNetwork;

  /// No description provided for @aiBadAnswer.
  ///
  /// In en, this message translates to:
  /// **'The AI\'s answer could not be used. Try again.'**
  String get aiBadAnswer;

  /// No description provided for @aiPlanPending.
  ///
  /// In en, this message translates to:
  /// **'Your {plan} purchase is still reaching your account. Try again in a minute.'**
  String aiPlanPending(String plan);

  /// No description provided for @aiNothingToOrganize.
  ///
  /// In en, this message translates to:
  /// **'There are no notes with text on this page to organize.'**
  String get aiNothingToOrganize;

  /// No description provided for @aiNothingToComplete.
  ///
  /// In en, this message translates to:
  /// **'Select one text to complete.'**
  String get aiNothingToComplete;

  /// No description provided for @aiCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create with AI'**
  String get aiCreateTitle;

  /// No description provided for @aiCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get aiCreateAction;

  /// No description provided for @aiOrganizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Organize with AI'**
  String get aiOrganizeTitle;

  /// No description provided for @aiOrganizeAction.
  ///
  /// In en, this message translates to:
  /// **'Organize'**
  String get aiOrganizeAction;

  /// No description provided for @aiCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete with AI'**
  String get aiCompleteTitle;

  /// No description provided for @aiCompleteAction.
  ///
  /// In en, this message translates to:
  /// **'Continue writing'**
  String get aiCompleteAction;

  /// No description provided for @aiCreatePromptLabel.
  ///
  /// In en, this message translates to:
  /// **'Describe what to draw'**
  String get aiCreatePromptLabel;

  /// No description provided for @aiCreatePromptHint.
  ///
  /// In en, this message translates to:
  /// **'A heart, a house with a tree, or a web app with a login and a database'**
  String get aiCreatePromptHint;

  /// No description provided for @aiPreparing.
  ///
  /// In en, this message translates to:
  /// **'Reading the page…'**
  String get aiPreparing;

  /// No description provided for @aiOrganizeSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 note of this page will be put in order with section titles. Nothing is deleted.} other{{count} notes of this page will be put in order with section titles. Nothing is deleted.}}'**
  String aiOrganizeSummary(int count);

  /// No description provided for @aiCompleteSummary.
  ///
  /// In en, this message translates to:
  /// **'The selected text will be continued after what it already says.'**
  String get aiCompleteSummary;

  /// No description provided for @aiWorking.
  ///
  /// In en, this message translates to:
  /// **'The AI is working on it…'**
  String get aiWorking;

  /// No description provided for @aiPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'What you send goes to {app}\'s AI service to be answered. Check what it writes.'**
  String aiPrivacyNote(String app);

  /// No description provided for @aiTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get aiTryAgain;

  /// No description provided for @accountProblemNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Check your internet and try again.'**
  String get accountProblemNetwork;

  /// No description provided for @accountProblemCredentials.
  ///
  /// In en, this message translates to:
  /// **'The e-mail or the password is not right.'**
  String get accountProblemCredentials;

  /// No description provided for @accountProblemEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'There is already an account with this e-mail. Sign in instead.'**
  String get accountProblemEmailTaken;

  /// No description provided for @accountProblemEmail.
  ///
  /// In en, this message translates to:
  /// **'This e-mail does not look right.'**
  String get accountProblemEmail;

  /// No description provided for @accountPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{At least {count} characters.}}'**
  String accountPasswordHint(int count);

  /// No description provided for @accountProblemSlowDown.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a moment and try again.'**
  String get accountProblemSlowDown;

  /// No description provided for @accountProblemSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Sign in again.'**
  String get accountProblemSignedOut;

  /// No description provided for @accountProblemUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The server could not do it right now. Try again later.'**
  String get accountProblemUnavailable;

  /// No description provided for @accountSignedInNotice.
  ///
  /// In en, this message translates to:
  /// **'You are signed in.'**
  String get accountSignedInNotice;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get accountName;

  /// No description provided for @accountEmail.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get accountEmail;

  /// No description provided for @accountPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get accountPassword;

  /// No description provided for @accountShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get accountShowPassword;

  /// No description provided for @accountHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get accountHidePassword;

  /// No description provided for @accountIntro.
  ///
  /// In en, this message translates to:
  /// **'An account lets you use the AI of {plan}. Your documents stay on this device.'**
  String accountIntro(String plan);

  /// No description provided for @accountSignInTab.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountSignInTab;

  /// No description provided for @accountCreateTab.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get accountCreateTab;

  /// No description provided for @accountSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountSignInTitle;

  /// No description provided for @accountCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get accountCreateTitle;

  /// No description provided for @accountSignInAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountSignInAction;

  /// No description provided for @accountCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get accountCreateAction;

  /// No description provided for @accountDeletedNotice.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get accountDeletedNotice;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The account {email}, your projects in the cloud, their files and your place in projects shared with you are deleted for good. Documents on this device are not touched.'**
  String accountDeleteBody(String email);

  /// No description provided for @accountDeleteStore.
  ///
  /// In en, this message translates to:
  /// **'Deleting the account does not cancel a {plan} subscription bought in the App Store or Google Play. Cancel it in the store\'s subscription settings:'**
  String accountDeleteStore(String plan);

  /// No description provided for @accountStoreApple.
  ///
  /// In en, this message translates to:
  /// **'App Store subscriptions'**
  String get accountStoreApple;

  /// No description provided for @accountStoreGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google Play subscriptions'**
  String get accountStoreGoogle;

  /// No description provided for @accountDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get accountDeleteAction;

  /// No description provided for @settingsAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccountSection;

  /// No description provided for @settingsAccountFooter.
  ///
  /// In en, this message translates to:
  /// **'An account is needed for the AI of {plan}. Your documents stay on this device.'**
  String settingsAccountFooter(String plan);

  /// No description provided for @settingsAccountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create an account'**
  String get settingsAccountSignIn;

  /// No description provided for @settingsAccountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsAccountSignOut;

  /// No description provided for @settingsAccountDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account…'**
  String get settingsAccountDelete;

  /// No description provided for @plusBenefitAi.
  ///
  /// In en, this message translates to:
  /// **'AI that draws and organizes for you'**
  String get plusBenefitAi;

  /// No description provided for @plusBenefitAiDetail.
  ///
  /// In en, this message translates to:
  /// **'Drawings and diagrams from a description, notes put in sections, texts continued'**
  String get plusBenefitAiDetail;

  /// No description provided for @cloudSection.
  ///
  /// In en, this message translates to:
  /// **'Cloud copy'**
  String get cloudSection;

  /// No description provided for @cloudStatusSynced.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get cloudStatusSynced;

  /// No description provided for @cloudStatusSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get cloudStatusSyncing;

  /// No description provided for @cloudStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get cloudStatusOffline;

  /// No description provided for @cloudStatusNeedsPlus.
  ///
  /// In en, this message translates to:
  /// **'Needs {plan}'**
  String cloudStatusNeedsPlus(String plan);

  /// No description provided for @cloudStatusTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cloud copy: {state}'**
  String cloudStatusTooltip(String state);

  /// No description provided for @cloudFooterOn.
  ///
  /// In en, this message translates to:
  /// **'Your documents are copied to the cloud and appear on your other devices signed in to this account. They stay on this device too, and you can keep working offline.'**
  String get cloudFooterOn;

  /// No description provided for @cloudFooterOffline.
  ///
  /// In en, this message translates to:
  /// **'Changes are kept on this device and go to the cloud when you are back online.'**
  String get cloudFooterOffline;

  /// No description provided for @cloudFooterNeedsPlus.
  ///
  /// In en, this message translates to:
  /// **'With {plan}, your documents are copied to the cloud and appear on your other devices. Projects others share with you stay in step without it.'**
  String cloudFooterNeedsPlus(String plan);

  /// No description provided for @cloudJoin.
  ///
  /// In en, this message translates to:
  /// **'Join a shared project…'**
  String get cloudJoin;

  /// No description provided for @cloudNoticeRefused.
  ///
  /// In en, this message translates to:
  /// **'A change to “{title}” could not be saved in the cloud and was undone.'**
  String cloudNoticeRefused(String title);

  /// No description provided for @cloudNoticeRemoved.
  ///
  /// In en, this message translates to:
  /// **'“{title}” is no longer shared with you. It stays on this device.'**
  String cloudNoticeRemoved(String title);

  /// No description provided for @cloudNoticeOwnerNeedsPlus.
  ///
  /// In en, this message translates to:
  /// **'Changes to “{title}” wait until its owner has {plan} again.'**
  String cloudNoticeOwnerNeedsPlus(String title, String plan);

  /// No description provided for @shareMenu.
  ///
  /// In en, this message translates to:
  /// **'Share link…'**
  String get shareMenu;

  /// No description provided for @sendPdf.
  ///
  /// In en, this message translates to:
  /// **'Send as PDF…'**
  String get sendPdf;

  /// No description provided for @savePdf.
  ///
  /// In en, this message translates to:
  /// **'Save as PDF…'**
  String get savePdf;

  /// No description provided for @sendCopy.
  ///
  /// In en, this message translates to:
  /// **'Send a copy…'**
  String get sendCopy;

  /// No description provided for @sendCopyDetail.
  ///
  /// In en, this message translates to:
  /// **'The whole document in a .formea file, to edit in Formea. No account needed.'**
  String get sendCopyDetail;

  /// No description provided for @shareIntro.
  ///
  /// In en, this message translates to:
  /// **'Send a link and work on the same document together. Everyone sees the changes.'**
  String get shareIntro;

  /// No description provided for @shareSendLink.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get shareSendLink;

  /// No description provided for @shareHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get shareHaveAccount;

  /// No description provided for @shareMe.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get shareMe;

  /// No description provided for @shareProblemPlanPending.
  ///
  /// In en, this message translates to:
  /// **'We are confirming your {plan} with the store. Try again in a minute: you will not be charged again.'**
  String shareProblemPlanPending(String plan);

  /// No description provided for @joinInvitedIntro.
  ///
  /// In en, this message translates to:
  /// **'You were invited to a shared document. Join to open it and see its changes as they happen.'**
  String get joinInvitedIntro;

  /// No description provided for @shareUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get shareUnnamed;

  /// No description provided for @shareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareTitle;

  /// No description provided for @shareNeedsPlus.
  ///
  /// In en, this message translates to:
  /// **'Sharing your documents needs {plan}. Projects others share with you are free to join.'**
  String shareNeedsPlus(String plan);

  /// No description provided for @shareRoleEdit.
  ///
  /// In en, this message translates to:
  /// **'Can edit'**
  String get shareRoleEdit;

  /// No description provided for @shareRoleView.
  ///
  /// In en, this message translates to:
  /// **'Can view'**
  String get shareRoleView;

  /// No description provided for @shareRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get shareRoleOwner;

  /// No description provided for @shareCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get shareCopyLink;

  /// No description provided for @shareLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied.'**
  String get shareLinkCopied;

  /// No description provided for @shareLinkFooter.
  ///
  /// In en, this message translates to:
  /// **'Anyone with the link can join, for free. It works for 7 days and up to 10 people.'**
  String get shareLinkFooter;

  /// No description provided for @shareRevoke.
  ///
  /// In en, this message translates to:
  /// **'Turn off links'**
  String get shareRevoke;

  /// No description provided for @shareRevoked.
  ///
  /// In en, this message translates to:
  /// **'Links turned off. People already in stay.'**
  String get shareRevoked;

  /// No description provided for @sharePeopleSection.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get sharePeopleSection;

  /// No description provided for @shareYou.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String shareYou(String name);

  /// No description provided for @shareRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String shareRemoveTitle(String name);

  /// No description provided for @shareRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'They keep the copy on their device but no longer see changes.'**
  String get shareRemoveBody;

  /// No description provided for @shareRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get shareRemoveAction;

  /// No description provided for @shareViewOnly.
  ///
  /// In en, this message translates to:
  /// **'You can view this project. Its owner can let you edit it.'**
  String get shareViewOnly;

  /// No description provided for @shareLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave project'**
  String get shareLeave;

  /// No description provided for @shareLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this project?'**
  String get shareLeaveTitle;

  /// No description provided for @shareLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'The document stays on this device, without the changes others make from now on.'**
  String get shareLeaveBody;

  /// No description provided for @shareDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete cloud copy'**
  String get shareDelete;

  /// No description provided for @shareDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the cloud copy?'**
  String get shareDeleteTitle;

  /// No description provided for @shareDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The project and its files leave the cloud for everyone in it. The document stays on this device, and on theirs.'**
  String get shareDeleteBody;

  /// No description provided for @shareDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get shareDeleteAction;

  /// No description provided for @shareProblemNetwork.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the cloud. Try again when you are online.'**
  String get shareProblemNetwork;

  /// No description provided for @shareProblemOwnerNeedsPlus.
  ///
  /// In en, this message translates to:
  /// **'Its owner needs {plan} for people to join.'**
  String shareProblemOwnerNeedsPlus(String plan);

  /// No description provided for @shareProblemNotOwner.
  ///
  /// In en, this message translates to:
  /// **'Only the project’s owner can do that.'**
  String get shareProblemNotOwner;

  /// No description provided for @shareProblemBadLink.
  ///
  /// In en, this message translates to:
  /// **'That is not an invitation link.'**
  String get shareProblemBadLink;

  /// No description provided for @shareProblemExpired.
  ///
  /// In en, this message translates to:
  /// **'That link has expired or was turned off.'**
  String get shareProblemExpired;

  /// No description provided for @shareProblemFull.
  ///
  /// In en, this message translates to:
  /// **'This project has reached its limit.'**
  String get shareProblemFull;

  /// No description provided for @joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a project'**
  String get joinTitle;

  /// No description provided for @joinIntro.
  ///
  /// In en, this message translates to:
  /// **'Paste the invitation link someone sent you.'**
  String get joinIntro;

  /// No description provided for @joinField.
  ///
  /// In en, this message translates to:
  /// **'Invitation link'**
  String get joinField;

  /// No description provided for @joinAction.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinAction;

  /// No description provided for @joinDone.
  ///
  /// In en, this message translates to:
  /// **'You joined. The document appears in your library in a moment.'**
  String get joinDone;

  /// No description provided for @plusBenefitCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud copy on all your devices'**
  String get plusBenefitCloud;

  /// No description provided for @plusBenefitCloudDetail.
  ///
  /// In en, this message translates to:
  /// **'Your documents, with their PDFs, pictures and recordings, in step everywhere'**
  String get plusBenefitCloudDetail;

  /// No description provided for @plusBenefitShare.
  ///
  /// In en, this message translates to:
  /// **'Share by link'**
  String get plusBenefitShare;

  /// No description provided for @plusBenefitShareDetail.
  ///
  /// In en, this message translates to:
  /// **'Invite people to view or edit; they join for free'**
  String get plusBenefitShareDetail;

  /// No description provided for @aiBarLabel.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get aiBarLabel;

  /// No description provided for @aiBarTooltip.
  ///
  /// In en, this message translates to:
  /// **'Ask the AI'**
  String get aiBarTooltip;

  /// No description provided for @plusGet.
  ///
  /// In en, this message translates to:
  /// **'Get {plan}'**
  String plusGet(String plan);

  /// No description provided for @settingsHelpSection.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelpSection;

  /// No description provided for @feedbackMenu.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackMenu;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackKindLabel.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get feedbackKindLabel;

  /// No description provided for @feedbackKindBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get feedbackKindBug;

  /// No description provided for @feedbackKindIdea.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get feedbackKindIdea;

  /// No description provided for @feedbackKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get feedbackKindOther;

  /// No description provided for @feedbackTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get feedbackTextLabel;

  /// No description provided for @feedbackPlaceholderBug.
  ///
  /// In en, this message translates to:
  /// **'What happened, and what did you expect?'**
  String get feedbackPlaceholderBug;

  /// No description provided for @feedbackPlaceholderIdea.
  ///
  /// In en, this message translates to:
  /// **'What would you like to be able to do?'**
  String get feedbackPlaceholderIdea;

  /// No description provided for @feedbackPlaceholderOther.
  ///
  /// In en, this message translates to:
  /// **'Tell us anything.'**
  String get feedbackPlaceholderOther;

  /// No description provided for @feedbackSentAlong.
  ///
  /// In en, this message translates to:
  /// **'Sent with your message: the app version, the platform and the language. Nothing else about you.'**
  String get feedbackSentAlong;

  /// No description provided for @feedbackSentAlongSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Sent with your message: the app version, the platform, the language and your account, so we know it is yours.'**
  String get feedbackSentAlongSignedIn;

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSend;

  /// No description provided for @feedbackRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get feedbackRetry;

  /// No description provided for @feedbackThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks! We read every message.'**
  String get feedbackThanks;

  /// No description provided for @feedbackErrorSlowDown.
  ///
  /// In en, this message translates to:
  /// **'You have sent several messages in a short time. Try again later.'**
  String get feedbackErrorSlowDown;

  /// No description provided for @feedbackErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and retry.'**
  String get feedbackErrorNetwork;

  /// No description provided for @feedbackErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The message could not be sent right now. Retry in a moment.'**
  String get feedbackErrorUnavailable;

  /// No description provided for @feedbackErrorText.
  ///
  /// In en, this message translates to:
  /// **'The message is empty or too long.'**
  String get feedbackErrorText;

  /// No description provided for @feedbackCount.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String feedbackCount(int count, int max);

  /// No description provided for @plusSaveBadge.
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String plusSaveBadge(int percent);

  /// No description provided for @plusPerMonthEquivalent.
  ///
  /// In en, this message translates to:
  /// **'Equals {price} a month'**
  String plusPerMonthEquivalent(String price);

  /// No description provided for @plusStartTrial.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Start {days}-day free trial} other{Start {days}-day free trial}}'**
  String plusStartTrial(int days);

  /// No description provided for @plusTrialThenYearly.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Free for {days} day, then {price} per year. Cancel anytime.} other{Free for {days} days, then {price} per year. Cancel anytime.}}'**
  String plusTrialThenYearly(int days, String price);

  /// No description provided for @plusTrialThenMonthly.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Free for {days} day, then {price} per month. Cancel anytime.} other{Free for {days} days, then {price} per month. Cancel anytime.}}'**
  String plusTrialThenMonthly(int days, String price);

  /// No description provided for @plusLifetimeNote.
  ///
  /// In en, this message translates to:
  /// **'One payment. Yours forever.'**
  String get plusLifetimeNote;

  /// No description provided for @plusTermsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get plusTermsOfUse;

  /// No description provided for @plusPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get plusPrivacyPolicy;

  /// No description provided for @plusReasonCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup is part of {plan}'**
  String plusReasonCloud(String plan);

  /// No description provided for @welcomeSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get welcomeSkip;

  /// No description provided for @welcomeNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get welcomeNext;

  /// No description provided for @welcomeStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get welcomeStart;

  /// No description provided for @welcomePageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {count}'**
  String welcomePageOf(int page, int count);

  /// No description provided for @welcomeToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes, whiteboard and diagrams in one place'**
  String get welcomeToolsTitle;

  /// No description provided for @welcomeToolsBody.
  ///
  /// In en, this message translates to:
  /// **'Handwritten notebooks, a free-form whiteboard and engineering diagrams, in the same app.'**
  String get welcomeToolsBody;

  /// No description provided for @welcomeYoursTitle.
  ///
  /// In en, this message translates to:
  /// **'Your documents are yours'**
  String get welcomeYoursTitle;

  /// No description provided for @welcomeYoursUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited and free on this device'**
  String get welcomeYoursUnlimited;

  /// No description provided for @welcomeYoursExport.
  ///
  /// In en, this message translates to:
  /// **'PDF and every export included'**
  String get welcomeYoursExport;

  /// No description provided for @welcomeYoursNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account needed'**
  String get welcomeYoursNoAccount;

  /// No description provided for @welcomePlusTitleTrial.
  ///
  /// In en, this message translates to:
  /// **'Try {plan} free'**
  String welcomePlusTitleTrial(String plan);

  /// No description provided for @welcomePlusTitle.
  ///
  /// In en, this message translates to:
  /// **'There is more with {plan}'**
  String welcomePlusTitle(String plan);

  /// No description provided for @welcomePlusTemplates.
  ///
  /// In en, this message translates to:
  /// **'Templates, papers and covers'**
  String get welcomePlusTemplates;

  /// No description provided for @welcomePlusNote.
  ///
  /// In en, this message translates to:
  /// **'It is optional. Everything else stays free.'**
  String get welcomePlusNote;

  /// No description provided for @welcomeSeePlan.
  ///
  /// In en, this message translates to:
  /// **'See the plan'**
  String get welcomeSeePlan;

  /// No description provided for @welcomeContinueFree.
  ///
  /// In en, this message translates to:
  /// **'Continue free'**
  String get welcomeContinueFree;

  /// No description provided for @backupNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Your {count} document lives only on this device} other{Your {count} documents live only on this device}}'**
  String backupNudgeTitle(int count);

  /// No description provided for @backupNudgeBody.
  ///
  /// In en, this message translates to:
  /// **'Keep a free copy of them all in one file, with no account.'**
  String get backupNudgeBody;

  /// No description provided for @backupNudgeCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud copy with {plan}'**
  String backupNudgeCloud(String plan);

  /// No description provided for @backupNudgeDismiss.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show this again'**
  String get backupNudgeDismiss;

  /// No description provided for @cmdExportVideo.
  ///
  /// In en, this message translates to:
  /// **'Video…'**
  String get cmdExportVideo;

  /// No description provided for @videoTitle.
  ///
  /// In en, this message translates to:
  /// **'Export video'**
  String get videoTitle;

  /// No description provided for @videoFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get videoFormat;

  /// No description provided for @videoFormatVertical.
  ///
  /// In en, this message translates to:
  /// **'Vertical'**
  String get videoFormatVertical;

  /// No description provided for @videoFormatHorizontal.
  ///
  /// In en, this message translates to:
  /// **'Horizontal'**
  String get videoFormatHorizontal;

  /// No description provided for @videoFormatSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get videoFormatSquare;

  /// No description provided for @videoLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get videoLength;

  /// No description provided for @videoSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count} s'**
  String videoSeconds(int count);

  /// No description provided for @videoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String videoMinutes(int count);

  /// No description provided for @videoHand.
  ///
  /// In en, this message translates to:
  /// **'Hand'**
  String get videoHand;

  /// No description provided for @videoHandHand.
  ///
  /// In en, this message translates to:
  /// **'Hand'**
  String get videoHandHand;

  /// No description provided for @videoHandPen.
  ///
  /// In en, this message translates to:
  /// **'Pen only'**
  String get videoHandPen;

  /// No description provided for @videoHandNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get videoHandNone;

  /// No description provided for @videoWatermark.
  ///
  /// In en, this message translates to:
  /// **'Made with {app}'**
  String videoWatermark(String app);

  /// No description provided for @videoFreeNote.
  ///
  /// In en, this message translates to:
  /// **'Free videos: up to {seconds} s in 720p, on the whiteboard, with a small “{mark}”. Try everything in the preview; {plan} makes it in 1080p without the mark.'**
  String videoFreeNote(int seconds, String mark, String plan);

  /// No description provided for @videoEmpty.
  ///
  /// In en, this message translates to:
  /// **'This page is empty, so there is nothing to draw yet.'**
  String get videoEmpty;

  /// No description provided for @videoMake.
  ///
  /// In en, this message translates to:
  /// **'Make video'**
  String get videoMake;

  /// No description provided for @videoWorking.
  ///
  /// In en, this message translates to:
  /// **'Making the video… {percent} %'**
  String videoWorking(int percent);

  /// No description provided for @videoDone.
  ///
  /// In en, this message translates to:
  /// **'Your video is ready.'**
  String get videoDone;

  /// No description provided for @videoShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get videoShare;

  /// No description provided for @videoSave.
  ///
  /// In en, this message translates to:
  /// **'Save…'**
  String get videoSave;

  /// No description provided for @videoSaveToPhotos.
  ///
  /// In en, this message translates to:
  /// **'Save to Photos'**
  String get videoSaveToPhotos;

  /// No description provided for @videoSavedToPhotos.
  ///
  /// In en, this message translates to:
  /// **'Saved to Photos.'**
  String get videoSavedToPhotos;

  /// No description provided for @videoPhotosFailed.
  ///
  /// In en, this message translates to:
  /// **'The video could not be saved to Photos. Check that the app may add photos in Settings.'**
  String get videoPhotosFailed;

  /// No description provided for @videoFailed.
  ///
  /// In en, this message translates to:
  /// **'The video could not be made on this device.'**
  String get videoFailed;

  /// No description provided for @videoRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get videoRetry;

  /// No description provided for @videoBoard.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get videoBoard;

  /// No description provided for @videoBoardWhite.
  ///
  /// In en, this message translates to:
  /// **'Whiteboard'**
  String get videoBoardWhite;

  /// No description provided for @videoBoardChalk.
  ///
  /// In en, this message translates to:
  /// **'Chalkboard'**
  String get videoBoardChalk;

  /// No description provided for @videoBoardGlass.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get videoBoardGlass;

  /// No description provided for @videoBoardGreen.
  ///
  /// In en, this message translates to:
  /// **'Green screen'**
  String get videoBoardGreen;

  /// No description provided for @videoBoardGreenHint.
  ///
  /// In en, this message translates to:
  /// **'A flat green background, to put the drawing over other footage in your editor.'**
  String get videoBoardGreenHint;

  /// No description provided for @videoTool.
  ///
  /// In en, this message translates to:
  /// **'Tool'**
  String get videoTool;

  /// No description provided for @videoToolPen.
  ///
  /// In en, this message translates to:
  /// **'Pen'**
  String get videoToolPen;

  /// No description provided for @videoToolMarker.
  ///
  /// In en, this message translates to:
  /// **'Marker'**
  String get videoToolMarker;

  /// No description provided for @videoToolChalk.
  ///
  /// In en, this message translates to:
  /// **'Chalk'**
  String get videoToolChalk;

  /// No description provided for @videoToolPencil.
  ///
  /// In en, this message translates to:
  /// **'Pencil'**
  String get videoToolPencil;

  /// No description provided for @videoSkin.
  ///
  /// In en, this message translates to:
  /// **'Skin tone'**
  String get videoSkin;

  /// No description provided for @videoSkinTone.
  ///
  /// In en, this message translates to:
  /// **'Skin tone {number}'**
  String videoSkinTone(int number);

  /// No description provided for @videoSleeve.
  ///
  /// In en, this message translates to:
  /// **'Sleeve'**
  String get videoSleeve;

  /// No description provided for @videoSleeveColor.
  ///
  /// In en, this message translates to:
  /// **'Sleeve {number}'**
  String videoSleeveColor(int number);

  /// No description provided for @videoSleeveNone.
  ///
  /// In en, this message translates to:
  /// **'No sleeve'**
  String get videoSleeveNone;

  /// No description provided for @videoLeftHanded.
  ///
  /// In en, this message translates to:
  /// **'Left hand'**
  String get videoLeftHanded;

  /// No description provided for @videoPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get videoPages;

  /// No description provided for @videoPagesCurrent.
  ///
  /// In en, this message translates to:
  /// **'This page'**
  String get videoPagesCurrent;

  /// No description provided for @videoPagesAll.
  ///
  /// In en, this message translates to:
  /// **'All pages'**
  String get videoPagesAll;

  /// No description provided for @videoClean.
  ///
  /// In en, this message translates to:
  /// **'Remove watermark'**
  String get videoClean;

  /// No description provided for @videoPlanChalk.
  ///
  /// In en, this message translates to:
  /// **'Your video with the chalkboard and no watermark'**
  String get videoPlanChalk;

  /// No description provided for @videoPlanGlass.
  ///
  /// In en, this message translates to:
  /// **'Your video with the glass board and no watermark'**
  String get videoPlanGlass;

  /// No description provided for @videoPlanGreen.
  ///
  /// In en, this message translates to:
  /// **'Your video with the green screen and no watermark'**
  String get videoPlanGreen;

  /// No description provided for @videoPlanHand.
  ///
  /// In en, this message translates to:
  /// **'Your video with the hand you chose and no watermark'**
  String get videoPlanHand;

  /// No description provided for @videoPlanPages.
  ///
  /// In en, this message translates to:
  /// **'Your video with all the pages and no watermark'**
  String get videoPlanPages;

  /// No description provided for @videoPlanLength.
  ///
  /// In en, this message translates to:
  /// **'Your {length} video with no watermark'**
  String videoPlanLength(String length);

  /// No description provided for @videoPlanClean.
  ///
  /// In en, this message translates to:
  /// **'Your video in 1080p with no watermark'**
  String get videoPlanClean;

  /// No description provided for @videoPlanFree.
  ///
  /// In en, this message translates to:
  /// **'Make it with the free options'**
  String get videoPlanFree;

  /// No description provided for @videoKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing in CapCut or any editor'**
  String get videoKeepEditing;

  /// No description provided for @videoAgain.
  ///
  /// In en, this message translates to:
  /// **'Change the options'**
  String get videoAgain;

  /// No description provided for @plusReasonVideo.
  ///
  /// In en, this message translates to:
  /// **'Every board and hand, longer videos and no watermark are part of {plan}'**
  String plusReasonVideo(String plan);

  /// No description provided for @plusBenefitVideo.
  ///
  /// In en, this message translates to:
  /// **'Videos your way, no watermark'**
  String get plusBenefitVideo;

  /// No description provided for @plusBenefitVideoDetail.
  ///
  /// In en, this message translates to:
  /// **'Chalkboard, glass and green screen, every hand, all pages, up to 3 min in 1080p'**
  String get plusBenefitVideoDetail;

  /// No description provided for @settingsDeviceAccount.
  ///
  /// In en, this message translates to:
  /// **'Account on this device'**
  String get settingsDeviceAccount;

  /// No description provided for @settingsDeviceAccountDetail.
  ///
  /// In en, this message translates to:
  /// **'Add your email to use {plan} on your other devices'**
  String settingsDeviceAccountDetail(String plan);

  /// No description provided for @settingsDeviceAccountAddEmail.
  ///
  /// In en, this message translates to:
  /// **'Add your email'**
  String get settingsDeviceAccountAddEmail;

  /// No description provided for @settingsDeviceAccountFooter.
  ///
  /// In en, this message translates to:
  /// **'If you sign in to an account you already have, tap Restore purchases there to bring {plan} with you.'**
  String settingsDeviceAccountFooter(String plan);

  /// No description provided for @accountDeleteBodyDevice.
  ///
  /// In en, this message translates to:
  /// **'The account on this device, your projects in the cloud, their files and your place in projects shared with you are deleted for good. Documents on this device are not touched.'**
  String get accountDeleteBodyDevice;

  /// No description provided for @settingsPlusDetailAi.
  ///
  /// In en, this message translates to:
  /// **'AI that draws, every paper and template, and more'**
  String get settingsPlusDetailAi;

  /// No description provided for @settingsPlusDetail.
  ///
  /// In en, this message translates to:
  /// **'Every paper, cover and template, and more'**
  String get settingsPlusDetail;

  /// No description provided for @plusWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to {plan}'**
  String plusWelcomeTitle(String plan);

  /// No description provided for @plusWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'All of this is open for you now.'**
  String get plusWelcomeBody;

  /// No description provided for @plusWelcomeStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get plusWelcomeStart;

  /// No description provided for @plusTryIt.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get plusTryIt;

  /// No description provided for @plusOwnedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your {plan}'**
  String plusOwnedTitle(String plan);

  /// No description provided for @plusOwnedManage.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get plusOwnedManage;

  /// No description provided for @plusOwnedOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Open the subscription page'**
  String get plusOwnedOpenPage;

  /// No description provided for @plusOwnedRenews.
  ///
  /// In en, this message translates to:
  /// **'Your subscription renews on its own. Change or cancel it anytime.'**
  String get plusOwnedRenews;

  /// No description provided for @plusOwnedLifetime.
  ///
  /// In en, this message translates to:
  /// **'Yours for life, with no renewals.'**
  String get plusOwnedLifetime;

  /// No description provided for @settingsPlusOwnedDetail.
  ///
  /// In en, this message translates to:
  /// **'Everything is unlocked'**
  String get settingsPlusOwnedDetail;

  /// No description provided for @packDownloadUsageBy.
  ///
  /// In en, this message translates to:
  /// **'What {owner} says about these icons'**
  String packDownloadUsageBy(String owner);

  /// No description provided for @packDownloadOwnerPage.
  ///
  /// In en, this message translates to:
  /// **'Open the {owner} page'**
  String packDownloadOwnerPage(String owner);

  /// No description provided for @packDownloadAdd.
  ///
  /// In en, this message translates to:
  /// **'Download and add'**
  String get packDownloadAdd;

  /// No description provided for @packDownloadUpdate.
  ///
  /// In en, this message translates to:
  /// **'Download and update'**
  String get packDownloadUpdate;

  /// No description provided for @packDownloadFrom.
  ///
  /// In en, this message translates to:
  /// **'The zip comes straight from {owner} to this device and is deleted once the library is built.'**
  String packDownloadFrom(String owner);

  /// No description provided for @packDownloadProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {done} of {total} MB'**
  String packDownloadProgress(double done, double total);

  /// No description provided for @packDownloadProgressFiles.
  ///
  /// In en, this message translates to:
  /// **'Downloading zip {file} of {files}… {done} of {total} MB'**
  String packDownloadProgressFiles(
    int file,
    int files,
    double done,
    double total,
  );

  /// No description provided for @packDownloadProgressNoSize.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {done} MB'**
  String packDownloadProgressNoSize(double done);

  /// No description provided for @packDownloadCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get packDownloadCancel;

  /// No description provided for @packDownloadCancelled.
  ///
  /// In en, this message translates to:
  /// **'Download stopped. Nothing was added.'**
  String get packDownloadCancelled;

  /// No description provided for @packDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download from {owner}, or the download was cut short. Check the connection and try again.'**
  String packDownloadFailed(String owner);

  /// No description provided for @packDownloadUnexpected.
  ///
  /// In en, this message translates to:
  /// **'What came from {owner} is not their icon download; they may have moved it. Open their page, download the zip and use “I already have the zip”.'**
  String packDownloadUnexpected(String owner);

  /// No description provided for @packDownloadHaveZip.
  ///
  /// In en, this message translates to:
  /// **'I already have the zip'**
  String get packDownloadHaveZip;

  /// No description provided for @accountContinueApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get accountContinueApple;

  /// No description provided for @accountContinueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get accountContinueGoogle;

  /// No description provided for @accountContinueEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get accountContinueEmail;

  /// No description provided for @accountSocialEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Continue with email and sign in with its password.'**
  String get accountSocialEmailTaken;

  /// No description provided for @accountSocialFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in with {provider}. Try again.'**
  String accountSocialFailed(String provider);

  /// No description provided for @plusWebBody.
  ///
  /// In en, this message translates to:
  /// **'{plan} is bought in the {app} app for phone, tablet or computer. Sign in here with the account you use there and it works in your browser too.'**
  String plusWebBody(String plan, String app);

  /// No description provided for @plusWebSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already subscribed? Sign in'**
  String get plusWebSignIn;

  /// No description provided for @plusWebCheck.
  ///
  /// In en, this message translates to:
  /// **'Check my plan again'**
  String get plusWebCheck;

  /// No description provided for @plusWebNotYet.
  ///
  /// In en, this message translates to:
  /// **'This account does not have {plan} yet.'**
  String plusWebNotYet(String plan);

  /// No description provided for @plusWebPricing.
  ///
  /// In en, this message translates to:
  /// **'Plans and prices'**
  String get plusWebPricing;

  /// No description provided for @plusWebDownload.
  ///
  /// In en, this message translates to:
  /// **'Get the app'**
  String get plusWebDownload;

  /// No description provided for @accountStaySignedIn.
  ///
  /// In en, this message translates to:
  /// **'Stay signed in on this browser'**
  String get accountStaySignedIn;

  /// No description provided for @accountStaySignedInHint.
  ///
  /// In en, this message translates to:
  /// **'Turn it off on a shared computer: closing the tab signs you out.'**
  String get accountStaySignedInHint;

  /// No description provided for @tabElsewhereTitle.
  ///
  /// In en, this message translates to:
  /// **'{app} is open in another tab'**
  String tabElsewhereTitle(String app);

  /// No description provided for @tabElsewhereBody.
  ///
  /// In en, this message translates to:
  /// **'Your documents are kept in this browser, and one tab at a time works on them so nothing is overwritten.'**
  String get tabElsewhereBody;

  /// No description provided for @tabElsewhereUseHere.
  ///
  /// In en, this message translates to:
  /// **'Use {app} here'**
  String tabElsewhereUseHere(String app);

  /// No description provided for @cmdInsertMermaid.
  ///
  /// In en, this message translates to:
  /// **'Diagram from Mermaid…'**
  String get cmdInsertMermaid;

  /// No description provided for @mermaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagram from Mermaid'**
  String get mermaidTitle;

  /// No description provided for @mermaidFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Mermaid text'**
  String get mermaidFieldLabel;

  /// No description provided for @mermaidFieldHint.
  ///
  /// In en, this message translates to:
  /// **'flowchart TD\n  A[Start] --> B(Check)\n  B -->|OK| C[Done]'**
  String get mermaidFieldHint;

  /// No description provided for @mermaidPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get mermaidPaste;

  /// No description provided for @mermaidInsert.
  ///
  /// In en, this message translates to:
  /// **'Insert diagram'**
  String get mermaidInsert;

  /// No description provided for @mermaidElements.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 element} other{{count} elements}}'**
  String mermaidElements(int count);

  /// No description provided for @mermaidLinks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no links} =1{1 link} other{{count} links}}'**
  String mermaidLinks(int count);

  /// No description provided for @mermaidReady.
  ///
  /// In en, this message translates to:
  /// **'{elements}, {links}. They become shapes you can move and edit.'**
  String mermaidReady(String elements, String links);

  /// No description provided for @mermaidNotDrawn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This line will not be in the drawing:} other{These {count} lines will not be in the drawing:}}'**
  String mermaidNotDrawn(int count);

  /// No description provided for @mermaidNotDrawnLine.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: {text}'**
  String mermaidNotDrawnLine(int line, String text);

  /// No description provided for @mermaidNotDrawnMore.
  ///
  /// In en, this message translates to:
  /// **'and {count} more'**
  String mermaidNotDrawnMore(int count);

  /// No description provided for @mermaidNote.
  ///
  /// In en, this message translates to:
  /// **'Read on this device: no account, no plan, no internet. Flowcharts, states, sequences, classes and entities.'**
  String get mermaidNote;

  /// No description provided for @mermaidTooLong.
  ///
  /// In en, this message translates to:
  /// **'The text is too long: the limit is {max} characters.'**
  String mermaidTooLong(int max);

  /// No description provided for @mermaidUnsupportedKind.
  ///
  /// In en, this message translates to:
  /// **'“{kind}” diagrams are not supported yet. Flowcharts, states, sequences, classes and entities are.'**
  String mermaidUnsupportedKind(String kind);

  /// No description provided for @mermaidNoHeader.
  ///
  /// In en, this message translates to:
  /// **'Start with the kind of diagram: “flowchart TD”, “stateDiagram-v2”, “sequenceDiagram”, “classDiagram” or “erDiagram”.'**
  String get mermaidNoHeader;

  /// No description provided for @mermaidSyntax.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: not understood: “{part}”.'**
  String mermaidSyntax(int line, String part);

  /// No description provided for @mermaidUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: this part of Mermaid is not supported yet.'**
  String mermaidUnsupported(int line);

  /// No description provided for @mermaidGroupLink.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: a link to “{name}” as a whole is not supported. Link to one of the elements inside it.'**
  String mermaidGroupLink(int line, String name);

  /// No description provided for @mermaidUnclosed.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: “{name}” is never closed.'**
  String mermaidUnclosed(int line, String name);

  /// No description provided for @mermaidTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too large: at most {nodes} elements and {links} links.'**
  String mermaidTooMany(int nodes, int links);

  /// No description provided for @mermaidNoNodes.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to draw yet.'**
  String get mermaidNoNodes;
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'id',
    'it',
    'ja',
    'ko',
    'nl',
    'pl',
    'pt',
    'tr',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppL10nZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppL10nDe();
    case 'en':
      return AppL10nEn();
    case 'es':
      return AppL10nEs();
    case 'fr':
      return AppL10nFr();
    case 'id':
      return AppL10nId();
    case 'it':
      return AppL10nIt();
    case 'ja':
      return AppL10nJa();
    case 'ko':
      return AppL10nKo();
    case 'nl':
      return AppL10nNl();
    case 'pl':
      return AppL10nPl();
    case 'pt':
      return AppL10nPt();
    case 'tr':
      return AppL10nTr();
    case 'vi':
      return AppL10nVi();
    case 'zh':
      return AppL10nZh();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
