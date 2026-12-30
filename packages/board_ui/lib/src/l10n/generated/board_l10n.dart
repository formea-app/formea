import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'board_l10n_de.dart';
import 'board_l10n_en.dart';
import 'board_l10n_es.dart';
import 'board_l10n_fr.dart';
import 'board_l10n_id.dart';
import 'board_l10n_it.dart';
import 'board_l10n_ja.dart';
import 'board_l10n_ko.dart';
import 'board_l10n_nl.dart';
import 'board_l10n_pl.dart';
import 'board_l10n_pt.dart';
import 'board_l10n_tr.dart';
import 'board_l10n_vi.dart';
import 'board_l10n_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of BoardL10n
/// returned by `BoardL10n.of(context)`.
///
/// Applications need to include `BoardL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/board_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: BoardL10n.localizationsDelegates,
///   supportedLocales: BoardL10n.supportedLocales,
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
/// be consistent with the languages listed in the BoardL10n.supportedLocales
/// property.
abstract class BoardL10n {
  BoardL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static BoardL10n of(BuildContext context) {
    return Localizations.of<BoardL10n>(context, BoardL10n)!;
  }

  static const LocalizationsDelegate<BoardL10n> delegate = _BoardL10nDelegate();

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

  /// No description provided for @toolsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get toolsLabel;

  /// No description provided for @allShapes.
  ///
  /// In en, this message translates to:
  /// **'All shapes…'**
  String get allShapes;

  /// No description provided for @searchShapesHint.
  ///
  /// In en, this message translates to:
  /// **'Search shapes'**
  String get searchShapesHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @noShapesFound.
  ///
  /// In en, this message translates to:
  /// **'No shapes match “{query}”'**
  String noShapesFound(String query);

  /// No description provided for @librarySectionShow.
  ///
  /// In en, this message translates to:
  /// **'Show {library}'**
  String librarySectionShow(String library);

  /// No description provided for @librarySectionHide.
  ///
  /// In en, this message translates to:
  /// **'Hide {library}'**
  String librarySectionHide(String library);

  /// No description provided for @brushPen.
  ///
  /// In en, this message translates to:
  /// **'Pen'**
  String get brushPen;

  /// No description provided for @brushMarker.
  ///
  /// In en, this message translates to:
  /// **'Marker'**
  String get brushMarker;

  /// No description provided for @brushHighlighter.
  ///
  /// In en, this message translates to:
  /// **'Highlighter'**
  String get brushHighlighter;

  /// No description provided for @brushPencil.
  ///
  /// In en, this message translates to:
  /// **'Pencil'**
  String get brushPencil;

  /// No description provided for @penSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Size {size}'**
  String penSizeLabel(String size);

  /// No description provided for @colorLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour {hex}'**
  String colorLabel(String hex);

  /// No description provided for @noColorLabel.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noColorLabel;

  /// No description provided for @mixedValue.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get mixedValue;

  /// No description provided for @fillLabel.
  ///
  /// In en, this message translates to:
  /// **'Fill'**
  String get fillLabel;

  /// No description provided for @fillTintsLabel.
  ///
  /// In en, this message translates to:
  /// **'Light tints'**
  String get fillTintsLabel;

  /// No description provided for @strokeLabel.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get strokeLabel;

  /// No description provided for @strokeStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Line style'**
  String get strokeStyleLabel;

  /// No description provided for @strokeNoneLabel.
  ///
  /// In en, this message translates to:
  /// **'No line'**
  String get strokeNoneLabel;

  /// No description provided for @dashSolid.
  ///
  /// In en, this message translates to:
  /// **'Solid'**
  String get dashSolid;

  /// No description provided for @dashDashed.
  ///
  /// In en, this message translates to:
  /// **'Dashed'**
  String get dashDashed;

  /// No description provided for @dashDotted.
  ///
  /// In en, this message translates to:
  /// **'Dotted'**
  String get dashDotted;

  /// No description provided for @dashDashDot.
  ///
  /// In en, this message translates to:
  /// **'Dash-dot'**
  String get dashDashDot;

  /// No description provided for @strokeWidthLabel.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get strokeWidthLabel;

  /// No description provided for @strokeColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Line colour'**
  String get strokeColorLabel;

  /// No description provided for @textLabel.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get textLabel;

  /// No description provided for @textColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Text colour'**
  String get textColorLabel;

  /// No description provided for @fontSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get fontSizeLabel;

  /// No description provided for @textAlignLabel.
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get textAlignLabel;

  /// No description provided for @moreLabel.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreLabel;

  /// No description provided for @routeLabel.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get routeLabel;

  /// No description provided for @startMarkerLabel.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startMarkerLabel;

  /// No description provided for @endMarkerLabel.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get endMarkerLabel;

  /// No description provided for @inkColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Ink colour'**
  String get inkColorLabel;

  /// No description provided for @inkSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Thickness'**
  String get inkSizeLabel;

  /// No description provided for @opacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Opacity'**
  String get opacityLabel;

  /// No description provided for @shadowLabel.
  ///
  /// In en, this message translates to:
  /// **'Shadow'**
  String get shadowLabel;

  /// No description provided for @markerNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get markerNone;

  /// No description provided for @markerArrow.
  ///
  /// In en, this message translates to:
  /// **'Arrow'**
  String get markerArrow;

  /// No description provided for @markerArrowOpen.
  ///
  /// In en, this message translates to:
  /// **'Open arrow'**
  String get markerArrowOpen;

  /// No description provided for @markerTriangle.
  ///
  /// In en, this message translates to:
  /// **'Triangle'**
  String get markerTriangle;

  /// No description provided for @markerTriangleOpen.
  ///
  /// In en, this message translates to:
  /// **'Hollow triangle'**
  String get markerTriangleOpen;

  /// No description provided for @markerDiamond.
  ///
  /// In en, this message translates to:
  /// **'Diamond'**
  String get markerDiamond;

  /// No description provided for @markerDiamondOpen.
  ///
  /// In en, this message translates to:
  /// **'Hollow diamond'**
  String get markerDiamondOpen;

  /// No description provided for @markerCircle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get markerCircle;

  /// No description provided for @markerCircleOpen.
  ///
  /// In en, this message translates to:
  /// **'Hollow circle'**
  String get markerCircleOpen;

  /// No description provided for @markerBar.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get markerBar;

  /// No description provided for @markerCrowOne.
  ///
  /// In en, this message translates to:
  /// **'Exactly one'**
  String get markerCrowOne;

  /// No description provided for @markerCrowMany.
  ///
  /// In en, this message translates to:
  /// **'Many'**
  String get markerCrowMany;

  /// No description provided for @markerCrowOneOrMany.
  ///
  /// In en, this message translates to:
  /// **'One or many'**
  String get markerCrowOneOrMany;

  /// No description provided for @markerCrowZeroOrOne.
  ///
  /// In en, this message translates to:
  /// **'Zero or one'**
  String get markerCrowZeroOrOne;

  /// No description provided for @markerCrowZeroOrMany.
  ///
  /// In en, this message translates to:
  /// **'Zero or many'**
  String get markerCrowZeroOrMany;

  /// No description provided for @markerSlash.
  ///
  /// In en, this message translates to:
  /// **'Default flow'**
  String get markerSlash;

  /// No description provided for @inspectorTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspector'**
  String get inspectorTitle;

  /// No description provided for @tabStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get tabStyle;

  /// No description provided for @tabText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get tabText;

  /// No description provided for @tabArrange.
  ///
  /// In en, this message translates to:
  /// **'Arrange'**
  String get tabArrange;

  /// No description provided for @pageSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get pageSettingsTitle;

  /// No description provided for @pageBackgroundLabel.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get pageBackgroundLabel;

  /// No description provided for @pageBackgroundPaper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get pageBackgroundPaper;

  /// No description provided for @gridStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get gridStyleLabel;

  /// No description provided for @gridDots.
  ///
  /// In en, this message translates to:
  /// **'Dots'**
  String get gridDots;

  /// No description provided for @gridLines.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get gridLines;

  /// No description provided for @gridNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get gridNone;

  /// No description provided for @gridSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Grid size'**
  String get gridSizeLabel;

  /// No description provided for @showGridLabel.
  ///
  /// In en, this message translates to:
  /// **'Show grid'**
  String get showGridLabel;

  /// No description provided for @snapLabel.
  ///
  /// In en, this message translates to:
  /// **'Snap to grid'**
  String get snapLabel;

  /// No description provided for @fontLabel.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get fontLabel;

  /// No description provided for @textStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get textStyleLabel;

  /// No description provided for @vAlignLabel.
  ///
  /// In en, this message translates to:
  /// **'Vertical position'**
  String get vAlignLabel;

  /// No description provided for @vAlignTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get vAlignTop;

  /// No description provided for @vAlignMiddle.
  ///
  /// In en, this message translates to:
  /// **'Middle'**
  String get vAlignMiddle;

  /// No description provided for @vAlignBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get vAlignBottom;

  /// No description provided for @paddingLabel.
  ///
  /// In en, this message translates to:
  /// **'Padding'**
  String get paddingLabel;

  /// No description provided for @textFitLabel.
  ///
  /// In en, this message translates to:
  /// **'Fit'**
  String get textFitLabel;

  /// No description provided for @fitNone.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get fitNone;

  /// No description provided for @fitGrow.
  ///
  /// In en, this message translates to:
  /// **'Grow'**
  String get fitGrow;

  /// No description provided for @fitShrink.
  ///
  /// In en, this message translates to:
  /// **'Shrink text'**
  String get fitShrink;

  /// No description provided for @fitFill.
  ///
  /// In en, this message translates to:
  /// **'Short text fills the note'**
  String get fitFill;

  /// No description provided for @positionLabel.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get positionLabel;

  /// No description provided for @sizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sizeLabel;

  /// No description provided for @fieldX.
  ///
  /// In en, this message translates to:
  /// **'X'**
  String get fieldX;

  /// No description provided for @fieldY.
  ///
  /// In en, this message translates to:
  /// **'Y'**
  String get fieldY;

  /// No description provided for @fieldWidth.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get fieldWidth;

  /// No description provided for @fieldHeight.
  ///
  /// In en, this message translates to:
  /// **'H'**
  String get fieldHeight;

  /// No description provided for @rotationLabel.
  ///
  /// In en, this message translates to:
  /// **'Rotation'**
  String get rotationLabel;

  /// No description provided for @alignLabel.
  ///
  /// In en, this message translates to:
  /// **'Align'**
  String get alignLabel;

  /// No description provided for @distributeLabel.
  ///
  /// In en, this message translates to:
  /// **'Distribute'**
  String get distributeLabel;

  /// No description provided for @orderLabel.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get orderLabel;

  /// No description provided for @transformLabel.
  ///
  /// In en, this message translates to:
  /// **'Flip and rotate'**
  String get transformLabel;

  /// No description provided for @groupingLabel.
  ///
  /// In en, this message translates to:
  /// **'Group and lock'**
  String get groupingLabel;

  /// No description provided for @editSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editSectionLabel;

  /// No description provided for @lockedSelectionHint.
  ///
  /// In en, this message translates to:
  /// **'The selection is locked. Unlock it to change its style.'**
  String get lockedSelectionHint;

  /// No description provided for @zoomMenuLabel.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get zoomMenuLabel;

  /// No description provided for @backToContent.
  ///
  /// In en, this message translates to:
  /// **'Back to content'**
  String get backToContent;

  /// No description provided for @profileLabel.
  ///
  /// In en, this message translates to:
  /// **'Work profile'**
  String get profileLabel;

  /// No description provided for @profileBoard.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get profileBoard;

  /// No description provided for @profileDiagram.
  ///
  /// In en, this message translates to:
  /// **'Diagram'**
  String get profileDiagram;

  /// No description provided for @profileSketch.
  ///
  /// In en, this message translates to:
  /// **'Sketch'**
  String get profileSketch;

  /// No description provided for @profileNotebook.
  ///
  /// In en, this message translates to:
  /// **'Notebook'**
  String get profileNotebook;

  /// No description provided for @librariesToggle.
  ///
  /// In en, this message translates to:
  /// **'Shape libraries'**
  String get librariesToggle;

  /// No description provided for @inspectorToggle.
  ///
  /// In en, this message translates to:
  /// **'Inspector'**
  String get inspectorToggle;

  /// No description provided for @menuLabel.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menuLabel;

  /// No description provided for @closeLabel.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeLabel;

  /// No description provided for @keyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get keyDelete;

  /// No description provided for @keyBackspace.
  ///
  /// In en, this message translates to:
  /// **'Backspace'**
  String get keyBackspace;

  /// No description provided for @keyEscape.
  ///
  /// In en, this message translates to:
  /// **'Esc'**
  String get keyEscape;

  /// No description provided for @keyEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get keyEnter;

  /// No description provided for @keySpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get keySpace;

  /// No description provided for @keyTab.
  ///
  /// In en, this message translates to:
  /// **'Tab'**
  String get keyTab;

  /// No description provided for @modCtrl.
  ///
  /// In en, this message translates to:
  /// **'Ctrl'**
  String get modCtrl;

  /// No description provided for @modShift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get modShift;

  /// No description provided for @modAlt.
  ///
  /// In en, this message translates to:
  /// **'Alt'**
  String get modAlt;

  /// No description provided for @tooltipWithShortcut.
  ///
  /// In en, this message translates to:
  /// **'{label} ({shortcut})'**
  String tooltipWithShortcut(String label, String shortcut);

  /// No description provided for @cmd_edit_undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get cmd_edit_undo;

  /// No description provided for @cmd_edit_redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get cmd_edit_redo;

  /// No description provided for @cmd_edit_cut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get cmd_edit_cut;

  /// No description provided for @cmd_edit_copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get cmd_edit_copy;

  /// No description provided for @cmd_edit_paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get cmd_edit_paste;

  /// No description provided for @cmd_edit_duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get cmd_edit_duplicate;

  /// No description provided for @cmd_edit_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get cmd_edit_delete;

  /// No description provided for @cmd_edit_selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get cmd_edit_selectAll;

  /// No description provided for @cmd_edit_deselect.
  ///
  /// In en, this message translates to:
  /// **'Deselect'**
  String get cmd_edit_deselect;

  /// No description provided for @cmd_edit_selectParent.
  ///
  /// In en, this message translates to:
  /// **'Select group'**
  String get cmd_edit_selectParent;

  /// No description provided for @cmd_edit_editText.
  ///
  /// In en, this message translates to:
  /// **'Edit text'**
  String get cmd_edit_editText;

  /// No description provided for @cmd_insert_shape.
  ///
  /// In en, this message translates to:
  /// **'Shapes'**
  String get cmd_insert_shape;

  /// No description provided for @cmd_insert_sticky.
  ///
  /// In en, this message translates to:
  /// **'Sticky note'**
  String get cmd_insert_sticky;

  /// No description provided for @cmd_insert_text.
  ///
  /// In en, this message translates to:
  /// **'Text box'**
  String get cmd_insert_text;

  /// No description provided for @cmd_insert_line.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get cmd_insert_line;

  /// No description provided for @cmd_insert_arrow.
  ///
  /// In en, this message translates to:
  /// **'Arrow'**
  String get cmd_insert_arrow;

  /// No description provided for @cmd_insert_connector.
  ///
  /// In en, this message translates to:
  /// **'Connector'**
  String get cmd_insert_connector;

  /// No description provided for @cmd_insert_image.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get cmd_insert_image;

  /// No description provided for @cmd_arrange_bringForward.
  ///
  /// In en, this message translates to:
  /// **'Bring forward'**
  String get cmd_arrange_bringForward;

  /// No description provided for @cmd_arrange_bringToFront.
  ///
  /// In en, this message translates to:
  /// **'Bring to front'**
  String get cmd_arrange_bringToFront;

  /// No description provided for @cmd_arrange_sendBackward.
  ///
  /// In en, this message translates to:
  /// **'Send backward'**
  String get cmd_arrange_sendBackward;

  /// No description provided for @cmd_arrange_sendToBack.
  ///
  /// In en, this message translates to:
  /// **'Send to back'**
  String get cmd_arrange_sendToBack;

  /// No description provided for @cmd_arrange_group.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get cmd_arrange_group;

  /// No description provided for @cmd_arrange_ungroup.
  ///
  /// In en, this message translates to:
  /// **'Ungroup'**
  String get cmd_arrange_ungroup;

  /// No description provided for @cmd_arrange_lock.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get cmd_arrange_lock;

  /// No description provided for @cmd_arrange_unlockAll.
  ///
  /// In en, this message translates to:
  /// **'Unlock all'**
  String get cmd_arrange_unlockAll;

  /// No description provided for @cmd_arrange_alignLeft.
  ///
  /// In en, this message translates to:
  /// **'Align left edges'**
  String get cmd_arrange_alignLeft;

  /// No description provided for @cmd_arrange_alignCenter.
  ///
  /// In en, this message translates to:
  /// **'Align centres horizontally'**
  String get cmd_arrange_alignCenter;

  /// No description provided for @cmd_arrange_alignRight.
  ///
  /// In en, this message translates to:
  /// **'Align right edges'**
  String get cmd_arrange_alignRight;

  /// No description provided for @cmd_arrange_alignTop.
  ///
  /// In en, this message translates to:
  /// **'Align top edges'**
  String get cmd_arrange_alignTop;

  /// No description provided for @cmd_arrange_alignMiddle.
  ///
  /// In en, this message translates to:
  /// **'Align centres vertically'**
  String get cmd_arrange_alignMiddle;

  /// No description provided for @cmd_arrange_alignBottom.
  ///
  /// In en, this message translates to:
  /// **'Align bottom edges'**
  String get cmd_arrange_alignBottom;

  /// No description provided for @cmd_arrange_distributeH.
  ///
  /// In en, this message translates to:
  /// **'Distribute horizontally'**
  String get cmd_arrange_distributeH;

  /// No description provided for @cmd_arrange_distributeV.
  ///
  /// In en, this message translates to:
  /// **'Distribute vertically'**
  String get cmd_arrange_distributeV;

  /// No description provided for @cmd_arrange_flipH.
  ///
  /// In en, this message translates to:
  /// **'Flip horizontally'**
  String get cmd_arrange_flipH;

  /// No description provided for @cmd_arrange_flipV.
  ///
  /// In en, this message translates to:
  /// **'Flip vertically'**
  String get cmd_arrange_flipV;

  /// No description provided for @cmd_arrange_rotateCW.
  ///
  /// In en, this message translates to:
  /// **'Rotate right'**
  String get cmd_arrange_rotateCW;

  /// No description provided for @cmd_arrange_rotateCCW.
  ///
  /// In en, this message translates to:
  /// **'Rotate left'**
  String get cmd_arrange_rotateCCW;

  /// No description provided for @cmd_format_bold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get cmd_format_bold;

  /// No description provided for @cmd_format_italic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get cmd_format_italic;

  /// No description provided for @cmd_format_underline.
  ///
  /// In en, this message translates to:
  /// **'Underline'**
  String get cmd_format_underline;

  /// No description provided for @cmd_format_strike.
  ///
  /// In en, this message translates to:
  /// **'Strikethrough'**
  String get cmd_format_strike;

  /// No description provided for @cmd_format_bigger.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get cmd_format_bigger;

  /// No description provided for @cmd_format_smaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get cmd_format_smaller;

  /// No description provided for @cmd_format_alignLeft.
  ///
  /// In en, this message translates to:
  /// **'Align text left'**
  String get cmd_format_alignLeft;

  /// No description provided for @cmd_format_alignCenter.
  ///
  /// In en, this message translates to:
  /// **'Centre text'**
  String get cmd_format_alignCenter;

  /// No description provided for @cmd_format_alignRight.
  ///
  /// In en, this message translates to:
  /// **'Align text right'**
  String get cmd_format_alignRight;

  /// No description provided for @cmd_format_copyStyle.
  ///
  /// In en, this message translates to:
  /// **'Copy style'**
  String get cmd_format_copyStyle;

  /// No description provided for @cmd_format_pasteStyle.
  ///
  /// In en, this message translates to:
  /// **'Paste style'**
  String get cmd_format_pasteStyle;

  /// No description provided for @cmd_connector_straight.
  ///
  /// In en, this message translates to:
  /// **'Straight'**
  String get cmd_connector_straight;

  /// No description provided for @cmd_connector_elbow.
  ///
  /// In en, this message translates to:
  /// **'Elbow'**
  String get cmd_connector_elbow;

  /// No description provided for @cmd_connector_curve.
  ///
  /// In en, this message translates to:
  /// **'Curved'**
  String get cmd_connector_curve;

  /// No description provided for @cmd_connector_cycleRoute.
  ///
  /// In en, this message translates to:
  /// **'Change route'**
  String get cmd_connector_cycleRoute;

  /// No description provided for @cmd_connector_reverse.
  ///
  /// In en, this message translates to:
  /// **'Reverse direction'**
  String get cmd_connector_reverse;

  /// No description provided for @cmd_connector_clearWaypoints.
  ///
  /// In en, this message translates to:
  /// **'Remove waypoints'**
  String get cmd_connector_clearWaypoints;

  /// No description provided for @cmd_view_zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get cmd_view_zoomIn;

  /// No description provided for @cmd_view_zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get cmd_view_zoomOut;

  /// No description provided for @cmd_view_actualSize.
  ///
  /// In en, this message translates to:
  /// **'Actual size'**
  String get cmd_view_actualSize;

  /// No description provided for @cmd_view_zoomToFit.
  ///
  /// In en, this message translates to:
  /// **'Zoom to fit'**
  String get cmd_view_zoomToFit;

  /// No description provided for @cmd_view_zoomToSelection.
  ///
  /// In en, this message translates to:
  /// **'Zoom to selection'**
  String get cmd_view_zoomToSelection;

  /// No description provided for @cmd_view_lockZoom.
  ///
  /// In en, this message translates to:
  /// **'Lock zoom'**
  String get cmd_view_lockZoom;

  /// No description provided for @cmd_view_toggleGrid.
  ///
  /// In en, this message translates to:
  /// **'Show grid'**
  String get cmd_view_toggleGrid;

  /// No description provided for @cmd_view_toggleSnap.
  ///
  /// In en, this message translates to:
  /// **'Snap to grid'**
  String get cmd_view_toggleSnap;

  /// No description provided for @cmd_view_toggleGuides.
  ///
  /// In en, this message translates to:
  /// **'Alignment guides'**
  String get cmd_view_toggleGuides;

  /// No description provided for @cmd_view_toggleConnectorMode.
  ///
  /// In en, this message translates to:
  /// **'Quick connect'**
  String get cmd_view_toggleConnectorMode;

  /// No description provided for @cmd_tool_select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get cmd_tool_select;

  /// No description provided for @cmd_tool_hand.
  ///
  /// In en, this message translates to:
  /// **'Hand'**
  String get cmd_tool_hand;

  /// No description provided for @cmd_tool_connector.
  ///
  /// In en, this message translates to:
  /// **'Connector'**
  String get cmd_tool_connector;

  /// No description provided for @cmd_tool_text.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get cmd_tool_text;

  /// No description provided for @cmd_tool_pen.
  ///
  /// In en, this message translates to:
  /// **'Pen'**
  String get cmd_tool_pen;

  /// No description provided for @cmd_tool_eraser.
  ///
  /// In en, this message translates to:
  /// **'Eraser'**
  String get cmd_tool_eraser;

  /// No description provided for @cmd_tool_shape.
  ///
  /// In en, this message translates to:
  /// **'Shape'**
  String get cmd_tool_shape;

  /// No description provided for @cmd_page_add.
  ///
  /// In en, this message translates to:
  /// **'Add page'**
  String get cmd_page_add;

  /// No description provided for @cmd_page_addFromPdf.
  ///
  /// In en, this message translates to:
  /// **'Pages from a PDF…'**
  String get cmd_page_addFromPdf;

  /// No description provided for @cmd_page_addFromPictures.
  ///
  /// In en, this message translates to:
  /// **'Pages from pictures…'**
  String get cmd_page_addFromPictures;

  /// No description provided for @cmd_page_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete page'**
  String get cmd_page_delete;

  /// No description provided for @cmd_page_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear page'**
  String get cmd_page_clear;

  /// No description provided for @clearPageConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear everything on this page?'**
  String get clearPageConfirmTitle;

  /// No description provided for @clearPageConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'You can bring it all back with Undo.'**
  String get clearPageConfirmMessage;

  /// No description provided for @pageClearedNotice.
  ///
  /// In en, this message translates to:
  /// **'Page cleared'**
  String get pageClearedNotice;

  /// No description provided for @elementsDeletedNotice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 element deleted} other{{count} elements deleted}}'**
  String elementsDeletedNotice(int count);

  /// No description provided for @cmd_page_goToLinked.
  ///
  /// In en, this message translates to:
  /// **'Go to the linked page'**
  String get cmd_page_goToLinked;

  /// No description provided for @cmd_page_next.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get cmd_page_next;

  /// No description provided for @cmd_page_previous.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get cmd_page_previous;

  /// No description provided for @cmd_layer_add.
  ///
  /// In en, this message translates to:
  /// **'Add layer'**
  String get cmd_layer_add;

  /// No description provided for @cmd_page_setBackground.
  ///
  /// In en, this message translates to:
  /// **'Page background'**
  String get cmd_page_setBackground;

  /// No description provided for @cmd_page_setGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid style'**
  String get cmd_page_setGrid;

  /// No description provided for @cmd_page_setGridSize.
  ///
  /// In en, this message translates to:
  /// **'Grid size'**
  String get cmd_page_setGridSize;

  /// No description provided for @cmd_page_duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate page'**
  String get cmd_page_duplicate;

  /// No description provided for @cmd_page_move.
  ///
  /// In en, this message translates to:
  /// **'Move page'**
  String get cmd_page_move;

  /// No description provided for @cmd_page_rename.
  ///
  /// In en, this message translates to:
  /// **'Rename page'**
  String get cmd_page_rename;

  /// No description provided for @cmd_page_setTitle.
  ///
  /// In en, this message translates to:
  /// **'Page title'**
  String get cmd_page_setTitle;

  /// No description provided for @pageDeletedNotice.
  ///
  /// In en, this message translates to:
  /// **'Page deleted'**
  String get pageDeletedNotice;

  /// No description provided for @findHint.
  ///
  /// In en, this message translates to:
  /// **'Find in this document'**
  String get findHint;

  /// No description provided for @findPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get findPrevious;

  /// No description provided for @findNext.
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get findNext;

  /// No description provided for @findClose.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get findClose;

  /// No description provided for @findNone.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get findNone;

  /// No description provided for @findSkipsHandwriting.
  ///
  /// In en, this message translates to:
  /// **'Handwriting is not searched.'**
  String get findSkipsHandwriting;

  /// No description provided for @findMayMissHandwriting.
  ///
  /// In en, this message translates to:
  /// **'Some handwriting may not have been recognized.'**
  String get findMayMissHandwriting;

  /// No description provided for @findInPageTitle.
  ///
  /// In en, this message translates to:
  /// **'In the title of page {number}'**
  String findInPageTitle(int number);

  /// No description provided for @findReading.
  ///
  /// In en, this message translates to:
  /// **'Searching the pages…'**
  String get findReading;

  /// No description provided for @findMatchOf.
  ///
  /// In en, this message translates to:
  /// **'Match {current} of {count}'**
  String findMatchOf(int current, int count);

  /// No description provided for @cmd_page_setPaper.
  ///
  /// In en, this message translates to:
  /// **'Change paper'**
  String get cmd_page_setPaper;

  /// No description provided for @cmd_page_goTo.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get cmd_page_goTo;

  /// No description provided for @cmd_view_fitWidth.
  ///
  /// In en, this message translates to:
  /// **'Fit to width'**
  String get cmd_view_fitWidth;

  /// No description provided for @cmd_view_fitPage.
  ///
  /// In en, this message translates to:
  /// **'Show the whole sheet'**
  String get cmd_view_fitPage;

  /// No description provided for @library_basic.
  ///
  /// In en, this message translates to:
  /// **'Basic shapes'**
  String get library_basic;

  /// No description provided for @library_note.
  ///
  /// In en, this message translates to:
  /// **'Sticky notes'**
  String get library_note;

  /// No description provided for @library_flow.
  ///
  /// In en, this message translates to:
  /// **'Flowchart'**
  String get library_flow;

  /// No description provided for @library_uml.
  ///
  /// In en, this message translates to:
  /// **'UML'**
  String get library_uml;

  /// No description provided for @library_er.
  ///
  /// In en, this message translates to:
  /// **'Entity relationship'**
  String get library_er;

  /// No description provided for @library_net.
  ///
  /// In en, this message translates to:
  /// **'Network and infrastructure'**
  String get library_net;

  /// No description provided for @library_c4.
  ///
  /// In en, this message translates to:
  /// **'C4 model'**
  String get library_c4;

  /// No description provided for @shape_basic_rect.
  ///
  /// In en, this message translates to:
  /// **'Rectangle'**
  String get shape_basic_rect;

  /// No description provided for @shape_basic_roundRect.
  ///
  /// In en, this message translates to:
  /// **'Rounded rectangle'**
  String get shape_basic_roundRect;

  /// No description provided for @shape_basic_ellipse.
  ///
  /// In en, this message translates to:
  /// **'Ellipse'**
  String get shape_basic_ellipse;

  /// No description provided for @shape_basic_triangle.
  ///
  /// In en, this message translates to:
  /// **'Triangle'**
  String get shape_basic_triangle;

  /// No description provided for @shape_basic_rightTriangle.
  ///
  /// In en, this message translates to:
  /// **'Right triangle'**
  String get shape_basic_rightTriangle;

  /// No description provided for @shape_basic_diamond.
  ///
  /// In en, this message translates to:
  /// **'Diamond'**
  String get shape_basic_diamond;

  /// No description provided for @shape_basic_parallelogram.
  ///
  /// In en, this message translates to:
  /// **'Parallelogram'**
  String get shape_basic_parallelogram;

  /// No description provided for @shape_basic_trapezoid.
  ///
  /// In en, this message translates to:
  /// **'Trapezoid'**
  String get shape_basic_trapezoid;

  /// No description provided for @shape_basic_pentagon.
  ///
  /// In en, this message translates to:
  /// **'Pentagon'**
  String get shape_basic_pentagon;

  /// No description provided for @shape_basic_hexagon.
  ///
  /// In en, this message translates to:
  /// **'Hexagon'**
  String get shape_basic_hexagon;

  /// No description provided for @shape_basic_octagon.
  ///
  /// In en, this message translates to:
  /// **'Octagon'**
  String get shape_basic_octagon;

  /// No description provided for @shape_basic_star.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get shape_basic_star;

  /// No description provided for @shape_basic_arrow.
  ///
  /// In en, this message translates to:
  /// **'Block arrow'**
  String get shape_basic_arrow;

  /// No description provided for @shape_basic_doubleArrow.
  ///
  /// In en, this message translates to:
  /// **'Double arrow'**
  String get shape_basic_doubleArrow;

  /// No description provided for @shape_basic_chevron.
  ///
  /// In en, this message translates to:
  /// **'Chevron'**
  String get shape_basic_chevron;

  /// No description provided for @shape_basic_cross.
  ///
  /// In en, this message translates to:
  /// **'Cross'**
  String get shape_basic_cross;

  /// No description provided for @shape_basic_callout.
  ///
  /// In en, this message translates to:
  /// **'Speech bubble'**
  String get shape_basic_callout;

  /// No description provided for @shape_basic_cloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get shape_basic_cloud;

  /// No description provided for @shape_basic_cylinder.
  ///
  /// In en, this message translates to:
  /// **'Cylinder'**
  String get shape_basic_cylinder;

  /// No description provided for @shape_basic_cube.
  ///
  /// In en, this message translates to:
  /// **'Cube'**
  String get shape_basic_cube;

  /// No description provided for @shape_basic_bracketLeft.
  ///
  /// In en, this message translates to:
  /// **'Left bracket'**
  String get shape_basic_bracketLeft;

  /// No description provided for @shape_basic_bracketRight.
  ///
  /// In en, this message translates to:
  /// **'Right bracket'**
  String get shape_basic_bracketRight;

  /// No description provided for @shape_basic_braceLeft.
  ///
  /// In en, this message translates to:
  /// **'Left brace'**
  String get shape_basic_braceLeft;

  /// No description provided for @shape_basic_braceRight.
  ///
  /// In en, this message translates to:
  /// **'Right brace'**
  String get shape_basic_braceRight;

  /// No description provided for @shape_basic_text.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get shape_basic_text;

  /// No description provided for @shape_note_sticky.
  ///
  /// In en, this message translates to:
  /// **'Sticky note'**
  String get shape_note_sticky;

  /// No description provided for @shape_flow_process.
  ///
  /// In en, this message translates to:
  /// **'Process'**
  String get shape_flow_process;

  /// No description provided for @shape_flow_decision.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get shape_flow_decision;

  /// No description provided for @shape_flow_terminator.
  ///
  /// In en, this message translates to:
  /// **'Terminator'**
  String get shape_flow_terminator;

  /// No description provided for @shape_flow_data.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get shape_flow_data;

  /// No description provided for @shape_flow_document.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get shape_flow_document;

  /// No description provided for @shape_flow_multiDocument.
  ///
  /// In en, this message translates to:
  /// **'Multiple documents'**
  String get shape_flow_multiDocument;

  /// No description provided for @shape_flow_predefinedProcess.
  ///
  /// In en, this message translates to:
  /// **'Predefined process'**
  String get shape_flow_predefinedProcess;

  /// No description provided for @shape_flow_manualInput.
  ///
  /// In en, this message translates to:
  /// **'Manual input'**
  String get shape_flow_manualInput;

  /// No description provided for @shape_flow_preparation.
  ///
  /// In en, this message translates to:
  /// **'Preparation'**
  String get shape_flow_preparation;

  /// No description provided for @shape_flow_database.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get shape_flow_database;

  /// No description provided for @shape_flow_storedData.
  ///
  /// In en, this message translates to:
  /// **'Stored data'**
  String get shape_flow_storedData;

  /// No description provided for @shape_flow_internalStorage.
  ///
  /// In en, this message translates to:
  /// **'Internal storage'**
  String get shape_flow_internalStorage;

  /// No description provided for @shape_flow_display.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get shape_flow_display;

  /// No description provided for @shape_flow_delay.
  ///
  /// In en, this message translates to:
  /// **'Delay'**
  String get shape_flow_delay;

  /// No description provided for @shape_flow_manualOperation.
  ///
  /// In en, this message translates to:
  /// **'Manual operation'**
  String get shape_flow_manualOperation;

  /// No description provided for @shape_flow_connector.
  ///
  /// In en, this message translates to:
  /// **'Connector'**
  String get shape_flow_connector;

  /// No description provided for @shape_flow_offPage.
  ///
  /// In en, this message translates to:
  /// **'Off-page reference'**
  String get shape_flow_offPage;

  /// No description provided for @shape_flow_merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get shape_flow_merge;

  /// No description provided for @shape_flow_or.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get shape_flow_or;

  /// No description provided for @shape_flow_summing.
  ///
  /// In en, this message translates to:
  /// **'Summing junction'**
  String get shape_flow_summing;

  /// No description provided for @shape_flow_card.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get shape_flow_card;

  /// No description provided for @shape_flow_annotation.
  ///
  /// In en, this message translates to:
  /// **'Annotation'**
  String get shape_flow_annotation;

  /// No description provided for @shape_uml_class.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get shape_uml_class;

  /// No description provided for @shape_uml_interface.
  ///
  /// In en, this message translates to:
  /// **'Interface'**
  String get shape_uml_interface;

  /// No description provided for @shape_uml_package.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get shape_uml_package;

  /// No description provided for @shape_uml_note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get shape_uml_note;

  /// No description provided for @shape_uml_actor.
  ///
  /// In en, this message translates to:
  /// **'Actor'**
  String get shape_uml_actor;

  /// No description provided for @shape_uml_useCase.
  ///
  /// In en, this message translates to:
  /// **'Use case'**
  String get shape_uml_useCase;

  /// No description provided for @shape_uml_component.
  ///
  /// In en, this message translates to:
  /// **'Component'**
  String get shape_uml_component;

  /// No description provided for @shape_uml_node.
  ///
  /// In en, this message translates to:
  /// **'Node'**
  String get shape_uml_node;

  /// No description provided for @shape_uml_artifact.
  ///
  /// In en, this message translates to:
  /// **'Artifact'**
  String get shape_uml_artifact;

  /// No description provided for @shape_uml_object.
  ///
  /// In en, this message translates to:
  /// **'Object'**
  String get shape_uml_object;

  /// No description provided for @shape_uml_lifeline.
  ///
  /// In en, this message translates to:
  /// **'Lifeline'**
  String get shape_uml_lifeline;

  /// No description provided for @shape_uml_activation.
  ///
  /// In en, this message translates to:
  /// **'Activation'**
  String get shape_uml_activation;

  /// No description provided for @shape_uml_state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get shape_uml_state;

  /// No description provided for @shape_uml_initial.
  ///
  /// In en, this message translates to:
  /// **'Initial state'**
  String get shape_uml_initial;

  /// No description provided for @shape_uml_final.
  ///
  /// In en, this message translates to:
  /// **'Final state'**
  String get shape_uml_final;

  /// No description provided for @shape_uml_choice.
  ///
  /// In en, this message translates to:
  /// **'Choice'**
  String get shape_uml_choice;

  /// No description provided for @shape_uml_fork.
  ///
  /// In en, this message translates to:
  /// **'Fork / join'**
  String get shape_uml_fork;

  /// No description provided for @shape_uml_frame.
  ///
  /// In en, this message translates to:
  /// **'Frame'**
  String get shape_uml_frame;

  /// No description provided for @shape_uml_boundary.
  ///
  /// In en, this message translates to:
  /// **'Boundary'**
  String get shape_uml_boundary;

  /// No description provided for @shape_uml_control.
  ///
  /// In en, this message translates to:
  /// **'Control'**
  String get shape_uml_control;

  /// No description provided for @shape_uml_entity.
  ///
  /// In en, this message translates to:
  /// **'Entity'**
  String get shape_uml_entity;

  /// No description provided for @shape_uml_providedInterface.
  ///
  /// In en, this message translates to:
  /// **'Provided interface'**
  String get shape_uml_providedInterface;

  /// No description provided for @shape_uml_requiredInterface.
  ///
  /// In en, this message translates to:
  /// **'Required interface'**
  String get shape_uml_requiredInterface;

  /// No description provided for @shape_er_entity.
  ///
  /// In en, this message translates to:
  /// **'Entity'**
  String get shape_er_entity;

  /// No description provided for @shape_er_weakEntity.
  ///
  /// In en, this message translates to:
  /// **'Weak entity'**
  String get shape_er_weakEntity;

  /// No description provided for @shape_er_attribute.
  ///
  /// In en, this message translates to:
  /// **'Attribute'**
  String get shape_er_attribute;

  /// No description provided for @shape_er_keyAttribute.
  ///
  /// In en, this message translates to:
  /// **'Key attribute'**
  String get shape_er_keyAttribute;

  /// No description provided for @shape_er_relationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get shape_er_relationship;

  /// No description provided for @shape_er_weakRelationship.
  ///
  /// In en, this message translates to:
  /// **'Weak relationship'**
  String get shape_er_weakRelationship;

  /// No description provided for @shape_er_associativeEntity.
  ///
  /// In en, this message translates to:
  /// **'Associative entity'**
  String get shape_er_associativeEntity;

  /// No description provided for @shape_er_multivaluedAttribute.
  ///
  /// In en, this message translates to:
  /// **'Multivalued attribute'**
  String get shape_er_multivaluedAttribute;

  /// No description provided for @shape_er_derivedAttribute.
  ///
  /// In en, this message translates to:
  /// **'Derived attribute'**
  String get shape_er_derivedAttribute;

  /// No description provided for @shape_er_specialization.
  ///
  /// In en, this message translates to:
  /// **'Specialization'**
  String get shape_er_specialization;

  /// No description provided for @shape_er_constraint.
  ///
  /// In en, this message translates to:
  /// **'Disjoint or overlap'**
  String get shape_er_constraint;

  /// No description provided for @shape_net_server.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get shape_net_server;

  /// No description provided for @shape_net_database.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get shape_net_database;

  /// No description provided for @shape_net_client.
  ///
  /// In en, this message translates to:
  /// **'Desktop'**
  String get shape_net_client;

  /// No description provided for @shape_net_laptop.
  ///
  /// In en, this message translates to:
  /// **'Laptop'**
  String get shape_net_laptop;

  /// No description provided for @shape_net_mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile phone'**
  String get shape_net_mobile;

  /// No description provided for @shape_net_tablet.
  ///
  /// In en, this message translates to:
  /// **'Tablet'**
  String get shape_net_tablet;

  /// No description provided for @shape_net_browser.
  ///
  /// In en, this message translates to:
  /// **'Browser'**
  String get shape_net_browser;

  /// No description provided for @shape_net_user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get shape_net_user;

  /// No description provided for @shape_net_users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get shape_net_users;

  /// No description provided for @shape_net_cloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get shape_net_cloud;

  /// No description provided for @shape_net_internet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get shape_net_internet;

  /// No description provided for @shape_net_router.
  ///
  /// In en, this message translates to:
  /// **'Router'**
  String get shape_net_router;

  /// No description provided for @shape_net_switch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get shape_net_switch;

  /// No description provided for @shape_net_firewall.
  ///
  /// In en, this message translates to:
  /// **'Firewall'**
  String get shape_net_firewall;

  /// No description provided for @shape_net_loadBalancer.
  ///
  /// In en, this message translates to:
  /// **'Load balancer'**
  String get shape_net_loadBalancer;

  /// No description provided for @shape_net_gateway.
  ///
  /// In en, this message translates to:
  /// **'API gateway'**
  String get shape_net_gateway;

  /// No description provided for @shape_net_queue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get shape_net_queue;

  /// No description provided for @shape_net_storage.
  ///
  /// In en, this message translates to:
  /// **'Storage bucket'**
  String get shape_net_storage;

  /// No description provided for @shape_net_cache.
  ///
  /// In en, this message translates to:
  /// **'Cache'**
  String get shape_net_cache;

  /// No description provided for @shape_net_function.
  ///
  /// In en, this message translates to:
  /// **'Function'**
  String get shape_net_function;

  /// No description provided for @shape_net_container.
  ///
  /// In en, this message translates to:
  /// **'Container'**
  String get shape_net_container;

  /// No description provided for @shape_net_service.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get shape_net_service;

  /// No description provided for @shape_net_cdn.
  ///
  /// In en, this message translates to:
  /// **'CDN'**
  String get shape_net_cdn;

  /// No description provided for @shape_net_dns.
  ///
  /// In en, this message translates to:
  /// **'DNS'**
  String get shape_net_dns;

  /// No description provided for @shape_net_vm.
  ///
  /// In en, this message translates to:
  /// **'Virtual machine'**
  String get shape_net_vm;

  /// No description provided for @shape_net_zone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get shape_net_zone;

  /// No description provided for @shape_c4_person.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get shape_c4_person;

  /// No description provided for @shape_c4_system.
  ///
  /// In en, this message translates to:
  /// **'Software system'**
  String get shape_c4_system;

  /// No description provided for @shape_c4_externalSystem.
  ///
  /// In en, this message translates to:
  /// **'External system'**
  String get shape_c4_externalSystem;

  /// No description provided for @shape_c4_container.
  ///
  /// In en, this message translates to:
  /// **'Container'**
  String get shape_c4_container;

  /// No description provided for @shape_c4_component.
  ///
  /// In en, this message translates to:
  /// **'Component'**
  String get shape_c4_component;

  /// No description provided for @shape_c4_database.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get shape_c4_database;

  /// No description provided for @shape_c4_boundary.
  ///
  /// In en, this message translates to:
  /// **'Boundary'**
  String get shape_c4_boundary;

  /// No description provided for @sheetHandleLabel.
  ///
  /// In en, this message translates to:
  /// **'Drag to resize, or down to close'**
  String get sheetHandleLabel;

  /// No description provided for @insertLabel.
  ///
  /// In en, this message translates to:
  /// **'Insert'**
  String get insertLabel;

  /// No description provided for @insertShapeLabel.
  ///
  /// In en, this message translates to:
  /// **'Shape…'**
  String get insertShapeLabel;

  /// No description provided for @insertPhotosLabel.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get insertPhotosLabel;

  /// No description provided for @insertPictureFileLabel.
  ///
  /// In en, this message translates to:
  /// **'Picture from files…'**
  String get insertPictureFileLabel;

  /// No description provided for @insertCameraLabel.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get insertCameraLabel;

  /// No description provided for @backLabel.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backLabel;

  /// No description provided for @formatTitle.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get formatTitle;

  /// No description provided for @styleClipboardLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy and paste style'**
  String get styleClipboardLabel;

  /// No description provided for @doneLabel.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneLabel;

  /// No description provided for @pagesAndLayersLabel.
  ///
  /// In en, this message translates to:
  /// **'Pages and layers'**
  String get pagesAndLayersLabel;

  /// No description provided for @drawWithFingerLabel.
  ///
  /// In en, this message translates to:
  /// **'Draw with finger'**
  String get drawWithFingerLabel;

  /// No description provided for @restHandLabel.
  ///
  /// In en, this message translates to:
  /// **'Rest your hand'**
  String get restHandLabel;

  /// No description provided for @restHandDetail.
  ///
  /// In en, this message translates to:
  /// **'To move the page, choose Select first.'**
  String get restHandDetail;

  /// No description provided for @cmd_edit_pasteHere.
  ///
  /// In en, this message translates to:
  /// **'Paste here'**
  String get cmd_edit_pasteHere;

  /// No description provided for @cmd_view_zoomTo50.
  ///
  /// In en, this message translates to:
  /// **'Zoom to 50%'**
  String get cmd_view_zoomTo50;

  /// No description provided for @cmd_view_zoomTo200.
  ///
  /// In en, this message translates to:
  /// **'Zoom to 200%'**
  String get cmd_view_zoomTo200;

  /// No description provided for @cmd_edit_selectSameKind.
  ///
  /// In en, this message translates to:
  /// **'Select all of this kind'**
  String get cmd_edit_selectSameKind;

  /// No description provided for @cmd_edit_addLink.
  ///
  /// In en, this message translates to:
  /// **'Add link…'**
  String get cmd_edit_addLink;

  /// No description provided for @cmd_edit_openLink.
  ///
  /// In en, this message translates to:
  /// **'Open link…'**
  String get cmd_edit_openLink;

  /// No description provided for @cmd_tool_lasso.
  ///
  /// In en, this message translates to:
  /// **'Lasso'**
  String get cmd_tool_lasso;

  /// No description provided for @moreShapes.
  ///
  /// In en, this message translates to:
  /// **'More shapes…'**
  String get moreShapes;

  /// No description provided for @moreShapesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add icon libraries and see every library'**
  String get moreShapesTooltip;

  /// No description provided for @addIconsOf.
  ///
  /// In en, this message translates to:
  /// **'Add {name} icons'**
  String addIconsOf(String name);

  /// No description provided for @library_custom.
  ///
  /// In en, this message translates to:
  /// **'My shapes'**
  String get library_custom;

  /// No description provided for @myShapesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your own shapes, drawn by the AI or uploaded, appear here.'**
  String get myShapesEmpty;

  /// No description provided for @myShapesCreateWithAi.
  ///
  /// In en, this message translates to:
  /// **'Create shape with AI'**
  String get myShapesCreateWithAi;

  /// No description provided for @myShapesUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload shape…'**
  String get myShapesUpload;

  /// No description provided for @myShapesManage.
  ///
  /// In en, this message translates to:
  /// **'Rename or remove…'**
  String get myShapesManage;

  /// No description provided for @libraryGroupGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get libraryGroupGeneral;

  /// No description provided for @libraryGroupSoftware.
  ///
  /// In en, this message translates to:
  /// **'Software'**
  String get libraryGroupSoftware;

  /// No description provided for @libraryGroupNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get libraryGroupNetwork;

  /// No description provided for @libraryGroupCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get libraryGroupCloud;

  /// No description provided for @paper_blank.
  ///
  /// In en, this message translates to:
  /// **'Blank'**
  String get paper_blank;

  /// No description provided for @paper_dots.
  ///
  /// In en, this message translates to:
  /// **'Dotted'**
  String get paper_dots;

  /// No description provided for @paper_grid_small.
  ///
  /// In en, this message translates to:
  /// **'Small grid'**
  String get paper_grid_small;

  /// No description provided for @paper_grid_large.
  ///
  /// In en, this message translates to:
  /// **'Large grid'**
  String get paper_grid_large;

  /// No description provided for @paper_ruled_narrow.
  ///
  /// In en, this message translates to:
  /// **'Narrow ruled'**
  String get paper_ruled_narrow;

  /// No description provided for @paper_ruled_wide.
  ///
  /// In en, this message translates to:
  /// **'Wide ruled'**
  String get paper_ruled_wide;

  /// No description provided for @paper_cornell.
  ///
  /// In en, this message translates to:
  /// **'Cornell notes'**
  String get paper_cornell;

  /// No description provided for @paper_legal.
  ///
  /// In en, this message translates to:
  /// **'Legal pad'**
  String get paper_legal;

  /// No description provided for @paper_column_one.
  ///
  /// In en, this message translates to:
  /// **'Ruled with margin'**
  String get paper_column_one;

  /// No description provided for @paper_column_two.
  ///
  /// In en, this message translates to:
  /// **'Two columns'**
  String get paper_column_two;

  /// No description provided for @paper_todo.
  ///
  /// In en, this message translates to:
  /// **'To-do list'**
  String get paper_todo;

  /// No description provided for @paper_day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get paper_day;

  /// No description provided for @paper_week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get paper_week;

  /// No description provided for @paper_month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get paper_month;

  /// No description provided for @paper_engineering.
  ///
  /// In en, this message translates to:
  /// **'Engineering'**
  String get paper_engineering;

  /// No description provided for @paper_isometric.
  ///
  /// In en, this message translates to:
  /// **'Isometric'**
  String get paper_isometric;

  /// No description provided for @paper_hex.
  ///
  /// In en, this message translates to:
  /// **'Hexagons'**
  String get paper_hex;

  /// No description provided for @paper_music_staff.
  ///
  /// In en, this message translates to:
  /// **'Music staff'**
  String get paper_music_staff;

  /// No description provided for @paper_music_tab.
  ///
  /// In en, this message translates to:
  /// **'Tablature'**
  String get paper_music_tab;

  /// No description provided for @paper_music_staffTab.
  ///
  /// In en, this message translates to:
  /// **'Staff and tab'**
  String get paper_music_staffTab;

  /// No description provided for @paperGroup_basic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get paperGroup_basic;

  /// No description provided for @paperGroup_writing.
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get paperGroup_writing;

  /// No description provided for @paperGroup_planner.
  ///
  /// In en, this message translates to:
  /// **'Planners'**
  String get paperGroup_planner;

  /// No description provided for @paperGroup_technical.
  ///
  /// In en, this message translates to:
  /// **'Technical'**
  String get paperGroup_technical;

  /// No description provided for @paperGroup_music.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get paperGroup_music;

  /// No description provided for @paperColor_white.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get paperColor_white;

  /// No description provided for @paperColor_cream.
  ///
  /// In en, this message translates to:
  /// **'Cream'**
  String get paperColor_cream;

  /// No description provided for @paperColor_yellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get paperColor_yellow;

  /// No description provided for @paperColor_dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get paperColor_dark;

  /// No description provided for @paperSize_a4.
  ///
  /// In en, this message translates to:
  /// **'A4'**
  String get paperSize_a4;

  /// No description provided for @paperSize_letter.
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get paperSize_letter;

  /// No description provided for @paperSize_a5.
  ///
  /// In en, this message translates to:
  /// **'A5'**
  String get paperSize_a5;

  /// No description provided for @paperSize_pocket.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get paperSize_pocket;

  /// No description provided for @cover_plain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get cover_plain;

  /// No description provided for @cover_linen.
  ///
  /// In en, this message translates to:
  /// **'Linen'**
  String get cover_linen;

  /// No description provided for @cover_ribbon.
  ///
  /// In en, this message translates to:
  /// **'Ribbon'**
  String get cover_ribbon;

  /// No description provided for @cover_marble.
  ///
  /// In en, this message translates to:
  /// **'Marble'**
  String get cover_marble;

  /// No description provided for @cover_bands.
  ///
  /// In en, this message translates to:
  /// **'Stripes'**
  String get cover_bands;

  /// No description provided for @cover_circles.
  ///
  /// In en, this message translates to:
  /// **'Circles'**
  String get cover_circles;

  /// No description provided for @cover_sunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get cover_sunrise;

  /// No description provided for @cover_mountains.
  ///
  /// In en, this message translates to:
  /// **'Mountains'**
  String get cover_mountains;

  /// No description provided for @cover_tiles.
  ///
  /// In en, this message translates to:
  /// **'Tiles'**
  String get cover_tiles;

  /// No description provided for @cover_terrazzo.
  ///
  /// In en, this message translates to:
  /// **'Terrazzo'**
  String get cover_terrazzo;

  /// No description provided for @cover_waves.
  ///
  /// In en, this message translates to:
  /// **'Waves'**
  String get cover_waves;

  /// No description provided for @cover_constellation.
  ///
  /// In en, this message translates to:
  /// **'Constellation'**
  String get cover_constellation;

  /// No description provided for @cover_halftone.
  ///
  /// In en, this message translates to:
  /// **'Dots'**
  String get cover_halftone;

  /// No description provided for @cover_chevron.
  ///
  /// In en, this message translates to:
  /// **'Zigzag'**
  String get cover_chevron;

  /// No description provided for @coverGroup_plain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get coverGroup_plain;

  /// No description provided for @coverGroup_geometric.
  ///
  /// In en, this message translates to:
  /// **'Geometric'**
  String get coverGroup_geometric;

  /// No description provided for @coverGroup_pattern.
  ///
  /// In en, this message translates to:
  /// **'Patterns'**
  String get coverGroup_pattern;

  /// No description provided for @notebookNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New notebook'**
  String get notebookNewTitle;

  /// No description provided for @notebookNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get notebookNameLabel;

  /// No description provided for @notebookCoverTab.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get notebookCoverTab;

  /// No description provided for @notebookPaperTab.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get notebookPaperTab;

  /// No description provided for @notebookCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get notebookCreate;

  /// No description provided for @notebookNoCover.
  ///
  /// In en, this message translates to:
  /// **'No cover'**
  String get notebookNoCover;

  /// No description provided for @notebookColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get notebookColorLabel;

  /// No description provided for @notebookSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get notebookSizeLabel;

  /// No description provided for @notebookOrientationLabel.
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get notebookOrientationLabel;

  /// No description provided for @notebookPortrait.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get notebookPortrait;

  /// No description provided for @notebookLandscape.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get notebookLandscape;

  /// No description provided for @notebookPaperColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Paper colour'**
  String get notebookPaperColorLabel;

  /// No description provided for @notebookPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Preview of the cover and the first page'**
  String get notebookPreviewLabel;

  /// No description provided for @notebookLikeThisPage.
  ///
  /// In en, this message translates to:
  /// **'Like this page'**
  String get notebookLikeThisPage;

  /// No description provided for @addPageFromPdf.
  ///
  /// In en, this message translates to:
  /// **'From a PDF'**
  String get addPageFromPdf;

  /// No description provided for @addPageFromPhotos.
  ///
  /// In en, this message translates to:
  /// **'From photos'**
  String get addPageFromPhotos;

  /// No description provided for @notebookPagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get notebookPagesTitle;

  /// No description provided for @notebookContentsTab.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get notebookContentsTab;

  /// No description provided for @notebookPageCounter.
  ///
  /// In en, this message translates to:
  /// **'{index} / {count}'**
  String notebookPageCounter(int index, int count);

  /// No description provided for @notebookPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {index} of {count}'**
  String notebookPageOf(int index, int count);

  /// No description provided for @notebookPageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String notebookPageNumber(int number);

  /// No description provided for @notebookCurrentPage.
  ///
  /// In en, this message translates to:
  /// **'Current page'**
  String get notebookCurrentPage;

  /// No description provided for @notebookPageMenuLabel.
  ///
  /// In en, this message translates to:
  /// **'Page options'**
  String get notebookPageMenuLabel;

  /// No description provided for @notebookPageTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Shown in the page list and found by the search. Leave it empty to remove it.'**
  String get notebookPageTitleHint;

  /// No description provided for @notebookMoveEarlier.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get notebookMoveEarlier;

  /// No description provided for @notebookMoveLater.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get notebookMoveLater;

  /// No description provided for @notebookReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get notebookReorderHint;

  /// No description provided for @cancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelLabel;

  /// No description provided for @okLabel.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okLabel;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// No description provided for @clearTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear text'**
  String get clearTextLabel;

  /// No description provided for @dismissNoticeLabel.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismissNoticeLabel;

  /// No description provided for @libraryFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get libraryFilterAll;

  /// No description provided for @libraryGroupBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get libraryGroupBusiness;

  /// No description provided for @libraryGroupEngineering.
  ///
  /// In en, this message translates to:
  /// **'Engineering'**
  String get libraryGroupEngineering;

  /// No description provided for @libraryGroupDesign.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get libraryGroupDesign;

  /// No description provided for @library_bpmn.
  ///
  /// In en, this message translates to:
  /// **'BPMN'**
  String get library_bpmn;

  /// No description provided for @library_ui.
  ///
  /// In en, this message translates to:
  /// **'Wireframes'**
  String get library_ui;

  /// No description provided for @library_elec.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get library_elec;

  /// No description provided for @library_logic.
  ///
  /// In en, this message translates to:
  /// **'Logic gates'**
  String get library_logic;

  /// No description provided for @library_pid.
  ///
  /// In en, this message translates to:
  /// **'Process (P&ID)'**
  String get library_pid;

  /// No description provided for @library_plan.
  ///
  /// In en, this message translates to:
  /// **'Floor plan'**
  String get library_plan;

  /// No description provided for @shape_bpmn_startEvent.
  ///
  /// In en, this message translates to:
  /// **'Start event'**
  String get shape_bpmn_startEvent;

  /// No description provided for @shape_bpmn_startMessage.
  ///
  /// In en, this message translates to:
  /// **'Message start event'**
  String get shape_bpmn_startMessage;

  /// No description provided for @shape_bpmn_startTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer start event'**
  String get shape_bpmn_startTimer;

  /// No description provided for @shape_bpmn_startError.
  ///
  /// In en, this message translates to:
  /// **'Error start event'**
  String get shape_bpmn_startError;

  /// No description provided for @shape_bpmn_intermediateEvent.
  ///
  /// In en, this message translates to:
  /// **'Intermediate event'**
  String get shape_bpmn_intermediateEvent;

  /// No description provided for @shape_bpmn_intermediateMessageCatch.
  ///
  /// In en, this message translates to:
  /// **'Message catch event'**
  String get shape_bpmn_intermediateMessageCatch;

  /// No description provided for @shape_bpmn_intermediateMessageThrow.
  ///
  /// In en, this message translates to:
  /// **'Message throw event'**
  String get shape_bpmn_intermediateMessageThrow;

  /// No description provided for @shape_bpmn_intermediateTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer event'**
  String get shape_bpmn_intermediateTimer;

  /// No description provided for @shape_bpmn_intermediateError.
  ///
  /// In en, this message translates to:
  /// **'Error boundary event'**
  String get shape_bpmn_intermediateError;

  /// No description provided for @shape_bpmn_endEvent.
  ///
  /// In en, this message translates to:
  /// **'End event'**
  String get shape_bpmn_endEvent;

  /// No description provided for @shape_bpmn_endMessage.
  ///
  /// In en, this message translates to:
  /// **'Message end event'**
  String get shape_bpmn_endMessage;

  /// No description provided for @shape_bpmn_endError.
  ///
  /// In en, this message translates to:
  /// **'Error end event'**
  String get shape_bpmn_endError;

  /// No description provided for @shape_bpmn_task.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get shape_bpmn_task;

  /// No description provided for @shape_bpmn_userTask.
  ///
  /// In en, this message translates to:
  /// **'User task'**
  String get shape_bpmn_userTask;

  /// No description provided for @shape_bpmn_serviceTask.
  ///
  /// In en, this message translates to:
  /// **'Service task'**
  String get shape_bpmn_serviceTask;

  /// No description provided for @shape_bpmn_subProcess.
  ///
  /// In en, this message translates to:
  /// **'Sub-process'**
  String get shape_bpmn_subProcess;

  /// No description provided for @shape_bpmn_exclusiveGateway.
  ///
  /// In en, this message translates to:
  /// **'Exclusive gateway'**
  String get shape_bpmn_exclusiveGateway;

  /// No description provided for @shape_bpmn_parallelGateway.
  ///
  /// In en, this message translates to:
  /// **'Parallel gateway'**
  String get shape_bpmn_parallelGateway;

  /// No description provided for @shape_bpmn_inclusiveGateway.
  ///
  /// In en, this message translates to:
  /// **'Inclusive gateway'**
  String get shape_bpmn_inclusiveGateway;

  /// No description provided for @shape_bpmn_eventGateway.
  ///
  /// In en, this message translates to:
  /// **'Event-based gateway'**
  String get shape_bpmn_eventGateway;

  /// No description provided for @shape_bpmn_dataObject.
  ///
  /// In en, this message translates to:
  /// **'Data object'**
  String get shape_bpmn_dataObject;

  /// No description provided for @shape_bpmn_dataStore.
  ///
  /// In en, this message translates to:
  /// **'Data store'**
  String get shape_bpmn_dataStore;

  /// No description provided for @shape_bpmn_pool.
  ///
  /// In en, this message translates to:
  /// **'Pool'**
  String get shape_bpmn_pool;

  /// No description provided for @shape_bpmn_lane.
  ///
  /// In en, this message translates to:
  /// **'Lane'**
  String get shape_bpmn_lane;

  /// No description provided for @shape_bpmn_annotation.
  ///
  /// In en, this message translates to:
  /// **'Text annotation'**
  String get shape_bpmn_annotation;

  /// No description provided for @shape_ui_phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get shape_ui_phone;

  /// No description provided for @shape_ui_browser.
  ///
  /// In en, this message translates to:
  /// **'Browser window'**
  String get shape_ui_browser;

  /// No description provided for @shape_ui_card.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get shape_ui_card;

  /// No description provided for @shape_ui_modal.
  ///
  /// In en, this message translates to:
  /// **'Modal dialog'**
  String get shape_ui_modal;

  /// No description provided for @shape_ui_button.
  ///
  /// In en, this message translates to:
  /// **'Button'**
  String get shape_ui_button;

  /// No description provided for @shape_ui_textField.
  ///
  /// In en, this message translates to:
  /// **'Text field'**
  String get shape_ui_textField;

  /// No description provided for @shape_ui_dropdown.
  ///
  /// In en, this message translates to:
  /// **'Dropdown'**
  String get shape_ui_dropdown;

  /// No description provided for @shape_ui_checkbox.
  ///
  /// In en, this message translates to:
  /// **'Checkbox'**
  String get shape_ui_checkbox;

  /// No description provided for @shape_ui_radio.
  ///
  /// In en, this message translates to:
  /// **'Radio button'**
  String get shape_ui_radio;

  /// No description provided for @shape_ui_toggle.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get shape_ui_toggle;

  /// No description provided for @shape_ui_slider.
  ///
  /// In en, this message translates to:
  /// **'Slider'**
  String get shape_ui_slider;

  /// No description provided for @shape_ui_image.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get shape_ui_image;

  /// No description provided for @shape_ui_icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get shape_ui_icon;

  /// No description provided for @shape_ui_navBar.
  ///
  /// In en, this message translates to:
  /// **'Navigation bar'**
  String get shape_ui_navBar;

  /// No description provided for @shape_ui_tabBar.
  ///
  /// In en, this message translates to:
  /// **'Tab bar'**
  String get shape_ui_tabBar;

  /// No description provided for @shape_ui_listItem.
  ///
  /// In en, this message translates to:
  /// **'List item'**
  String get shape_ui_listItem;

  /// No description provided for @shape_elec_resistor.
  ///
  /// In en, this message translates to:
  /// **'Resistor'**
  String get shape_elec_resistor;

  /// No description provided for @shape_elec_resistorAnsi.
  ///
  /// In en, this message translates to:
  /// **'Resistor (ANSI)'**
  String get shape_elec_resistorAnsi;

  /// No description provided for @shape_elec_variableResistor.
  ///
  /// In en, this message translates to:
  /// **'Variable resistor'**
  String get shape_elec_variableResistor;

  /// No description provided for @shape_elec_capacitor.
  ///
  /// In en, this message translates to:
  /// **'Capacitor'**
  String get shape_elec_capacitor;

  /// No description provided for @shape_elec_capacitorPolarized.
  ///
  /// In en, this message translates to:
  /// **'Polarized capacitor'**
  String get shape_elec_capacitorPolarized;

  /// No description provided for @shape_elec_inductor.
  ///
  /// In en, this message translates to:
  /// **'Inductor'**
  String get shape_elec_inductor;

  /// No description provided for @shape_elec_diode.
  ///
  /// In en, this message translates to:
  /// **'Diode'**
  String get shape_elec_diode;

  /// No description provided for @shape_elec_led.
  ///
  /// In en, this message translates to:
  /// **'LED'**
  String get shape_elec_led;

  /// No description provided for @shape_elec_zener.
  ///
  /// In en, this message translates to:
  /// **'Zener diode'**
  String get shape_elec_zener;

  /// No description provided for @shape_elec_npn.
  ///
  /// In en, this message translates to:
  /// **'NPN transistor'**
  String get shape_elec_npn;

  /// No description provided for @shape_elec_pnp.
  ///
  /// In en, this message translates to:
  /// **'PNP transistor'**
  String get shape_elec_pnp;

  /// No description provided for @shape_elec_nmos.
  ///
  /// In en, this message translates to:
  /// **'N-channel MOSFET'**
  String get shape_elec_nmos;

  /// No description provided for @shape_elec_pmos.
  ///
  /// In en, this message translates to:
  /// **'P-channel MOSFET'**
  String get shape_elec_pmos;

  /// No description provided for @shape_elec_opAmp.
  ///
  /// In en, this message translates to:
  /// **'Operational amplifier'**
  String get shape_elec_opAmp;

  /// No description provided for @shape_elec_ground.
  ///
  /// In en, this message translates to:
  /// **'Ground'**
  String get shape_elec_ground;

  /// No description provided for @shape_elec_chassisGround.
  ///
  /// In en, this message translates to:
  /// **'Chassis ground'**
  String get shape_elec_chassisGround;

  /// No description provided for @shape_elec_battery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get shape_elec_battery;

  /// No description provided for @shape_elec_dcSource.
  ///
  /// In en, this message translates to:
  /// **'DC voltage source'**
  String get shape_elec_dcSource;

  /// No description provided for @shape_elec_acSource.
  ///
  /// In en, this message translates to:
  /// **'AC source'**
  String get shape_elec_acSource;

  /// No description provided for @shape_elec_currentSource.
  ///
  /// In en, this message translates to:
  /// **'Current source'**
  String get shape_elec_currentSource;

  /// No description provided for @shape_elec_dependentVoltage.
  ///
  /// In en, this message translates to:
  /// **'Dependent voltage source'**
  String get shape_elec_dependentVoltage;

  /// No description provided for @shape_elec_dependentCurrent.
  ///
  /// In en, this message translates to:
  /// **'Dependent current source'**
  String get shape_elec_dependentCurrent;

  /// No description provided for @shape_elec_voltmeter.
  ///
  /// In en, this message translates to:
  /// **'Voltmeter'**
  String get shape_elec_voltmeter;

  /// No description provided for @shape_elec_ammeter.
  ///
  /// In en, this message translates to:
  /// **'Ammeter'**
  String get shape_elec_ammeter;

  /// No description provided for @shape_elec_switch.
  ///
  /// In en, this message translates to:
  /// **'Switch (SPST)'**
  String get shape_elec_switch;

  /// No description provided for @shape_elec_pushButton.
  ///
  /// In en, this message translates to:
  /// **'Push button'**
  String get shape_elec_pushButton;

  /// No description provided for @shape_elec_fuse.
  ///
  /// In en, this message translates to:
  /// **'Fuse'**
  String get shape_elec_fuse;

  /// No description provided for @shape_elec_lamp.
  ///
  /// In en, this message translates to:
  /// **'Lamp'**
  String get shape_elec_lamp;

  /// No description provided for @shape_elec_motor.
  ///
  /// In en, this message translates to:
  /// **'Motor'**
  String get shape_elec_motor;

  /// No description provided for @shape_elec_transformer.
  ///
  /// In en, this message translates to:
  /// **'Transformer'**
  String get shape_elec_transformer;

  /// No description provided for @shape_elec_speaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get shape_elec_speaker;

  /// No description provided for @shape_elec_microphone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get shape_elec_microphone;

  /// No description provided for @shape_elec_antenna.
  ///
  /// In en, this message translates to:
  /// **'Antenna'**
  String get shape_elec_antenna;

  /// No description provided for @shape_elec_junction.
  ///
  /// In en, this message translates to:
  /// **'Junction'**
  String get shape_elec_junction;

  /// No description provided for @shape_elec_terminal.
  ///
  /// In en, this message translates to:
  /// **'Terminal'**
  String get shape_elec_terminal;

  /// No description provided for @shape_logic_and.
  ///
  /// In en, this message translates to:
  /// **'AND gate'**
  String get shape_logic_and;

  /// No description provided for @shape_logic_or.
  ///
  /// In en, this message translates to:
  /// **'OR gate'**
  String get shape_logic_or;

  /// No description provided for @shape_logic_not.
  ///
  /// In en, this message translates to:
  /// **'NOT gate'**
  String get shape_logic_not;

  /// No description provided for @shape_logic_nand.
  ///
  /// In en, this message translates to:
  /// **'NAND gate'**
  String get shape_logic_nand;

  /// No description provided for @shape_logic_nor.
  ///
  /// In en, this message translates to:
  /// **'NOR gate'**
  String get shape_logic_nor;

  /// No description provided for @shape_logic_xor.
  ///
  /// In en, this message translates to:
  /// **'XOR gate'**
  String get shape_logic_xor;

  /// No description provided for @shape_logic_xnor.
  ///
  /// In en, this message translates to:
  /// **'XNOR gate'**
  String get shape_logic_xnor;

  /// No description provided for @shape_logic_buffer.
  ///
  /// In en, this message translates to:
  /// **'Buffer'**
  String get shape_logic_buffer;

  /// No description provided for @shape_logic_dFlipFlop.
  ///
  /// In en, this message translates to:
  /// **'D flip-flop'**
  String get shape_logic_dFlipFlop;

  /// No description provided for @shape_logic_jkFlipFlop.
  ///
  /// In en, this message translates to:
  /// **'JK flip-flop'**
  String get shape_logic_jkFlipFlop;

  /// No description provided for @shape_logic_mux2.
  ///
  /// In en, this message translates to:
  /// **'Multiplexer 2:1'**
  String get shape_logic_mux2;

  /// No description provided for @shape_logic_decoder.
  ///
  /// In en, this message translates to:
  /// **'Decoder'**
  String get shape_logic_decoder;

  /// No description provided for @shape_logic_clock.
  ///
  /// In en, this message translates to:
  /// **'Clock source'**
  String get shape_logic_clock;

  /// No description provided for @shape_logic_inputPin.
  ///
  /// In en, this message translates to:
  /// **'Input pin'**
  String get shape_logic_inputPin;

  /// No description provided for @shape_logic_outputPin.
  ///
  /// In en, this message translates to:
  /// **'Output pin'**
  String get shape_logic_outputPin;

  /// No description provided for @shape_pid_tank.
  ///
  /// In en, this message translates to:
  /// **'Tank'**
  String get shape_pid_tank;

  /// No description provided for @shape_pid_verticalDrum.
  ///
  /// In en, this message translates to:
  /// **'Vertical drum'**
  String get shape_pid_verticalDrum;

  /// No description provided for @shape_pid_horizontalDrum.
  ///
  /// In en, this message translates to:
  /// **'Horizontal drum'**
  String get shape_pid_horizontalDrum;

  /// No description provided for @shape_pid_column.
  ///
  /// In en, this message translates to:
  /// **'Column'**
  String get shape_pid_column;

  /// No description provided for @shape_pid_centrifugalPump.
  ///
  /// In en, this message translates to:
  /// **'Centrifugal pump'**
  String get shape_pid_centrifugalPump;

  /// No description provided for @shape_pid_compressor.
  ///
  /// In en, this message translates to:
  /// **'Compressor'**
  String get shape_pid_compressor;

  /// No description provided for @shape_pid_heatExchanger.
  ///
  /// In en, this message translates to:
  /// **'Shell and tube heat exchanger'**
  String get shape_pid_heatExchanger;

  /// No description provided for @shape_pid_filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get shape_pid_filter;

  /// No description provided for @shape_pid_agitator.
  ///
  /// In en, this message translates to:
  /// **'Mixer / agitator'**
  String get shape_pid_agitator;

  /// No description provided for @shape_pid_gateValve.
  ///
  /// In en, this message translates to:
  /// **'Gate valve'**
  String get shape_pid_gateValve;

  /// No description provided for @shape_pid_globeValve.
  ///
  /// In en, this message translates to:
  /// **'Globe valve'**
  String get shape_pid_globeValve;

  /// No description provided for @shape_pid_checkValve.
  ///
  /// In en, this message translates to:
  /// **'Check valve'**
  String get shape_pid_checkValve;

  /// No description provided for @shape_pid_ballValve.
  ///
  /// In en, this message translates to:
  /// **'Ball valve'**
  String get shape_pid_ballValve;

  /// No description provided for @shape_pid_controlValve.
  ///
  /// In en, this message translates to:
  /// **'Control valve'**
  String get shape_pid_controlValve;

  /// No description provided for @shape_pid_reliefValve.
  ///
  /// In en, this message translates to:
  /// **'Relief valve'**
  String get shape_pid_reliefValve;

  /// No description provided for @shape_pid_instrumentField.
  ///
  /// In en, this message translates to:
  /// **'Field instrument'**
  String get shape_pid_instrumentField;

  /// No description provided for @shape_pid_instrumentPanel.
  ///
  /// In en, this message translates to:
  /// **'Panel instrument'**
  String get shape_pid_instrumentPanel;

  /// No description provided for @shape_pid_instrumentDcs.
  ///
  /// In en, this message translates to:
  /// **'DCS function'**
  String get shape_pid_instrumentDcs;

  /// No description provided for @shape_plan_wall.
  ///
  /// In en, this message translates to:
  /// **'Wall'**
  String get shape_plan_wall;

  /// No description provided for @shape_plan_column.
  ///
  /// In en, this message translates to:
  /// **'Column'**
  String get shape_plan_column;

  /// No description provided for @shape_plan_door.
  ///
  /// In en, this message translates to:
  /// **'Door'**
  String get shape_plan_door;

  /// No description provided for @shape_plan_doubleDoor.
  ///
  /// In en, this message translates to:
  /// **'Double door'**
  String get shape_plan_doubleDoor;

  /// No description provided for @shape_plan_slidingDoor.
  ///
  /// In en, this message translates to:
  /// **'Sliding door'**
  String get shape_plan_slidingDoor;

  /// No description provided for @shape_plan_window.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get shape_plan_window;

  /// No description provided for @shape_plan_stairs.
  ///
  /// In en, this message translates to:
  /// **'Stairs'**
  String get shape_plan_stairs;

  /// No description provided for @shape_plan_table.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get shape_plan_table;

  /// No description provided for @shape_plan_chair.
  ///
  /// In en, this message translates to:
  /// **'Chair'**
  String get shape_plan_chair;

  /// No description provided for @shape_plan_bed.
  ///
  /// In en, this message translates to:
  /// **'Bed'**
  String get shape_plan_bed;

  /// No description provided for @shape_plan_sofa.
  ///
  /// In en, this message translates to:
  /// **'Sofa'**
  String get shape_plan_sofa;

  /// No description provided for @shape_plan_toilet.
  ///
  /// In en, this message translates to:
  /// **'Toilet'**
  String get shape_plan_toilet;

  /// No description provided for @shape_plan_sink.
  ///
  /// In en, this message translates to:
  /// **'Sink'**
  String get shape_plan_sink;

  /// No description provided for @shape_plan_bathtub.
  ///
  /// In en, this message translates to:
  /// **'Bathtub'**
  String get shape_plan_bathtub;

  /// No description provided for @shape_plan_counter.
  ///
  /// In en, this message translates to:
  /// **'Kitchen counter'**
  String get shape_plan_counter;

  /// No description provided for @shape_plan_dimension.
  ///
  /// In en, this message translates to:
  /// **'Dimension line'**
  String get shape_plan_dimension;

  /// No description provided for @notebookPageAdded.
  ///
  /// In en, this message translates to:
  /// **'Page {number} added'**
  String notebookPageAdded(int number);

  /// No description provided for @allInkColorsLabel.
  ///
  /// In en, this message translates to:
  /// **'All colours'**
  String get allInkColorsLabel;

  /// No description provided for @presentLeaveLabel.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get presentLeaveLabel;

  /// No description provided for @presentLeaveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Stop presenting'**
  String get presentLeaveTooltip;

  /// No description provided for @presentShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get presentShowAll;

  /// No description provided for @presentPointerLabel.
  ///
  /// In en, this message translates to:
  /// **'Pointer'**
  String get presentPointerLabel;

  /// No description provided for @savedPensLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved pens'**
  String get savedPensLabel;

  /// No description provided for @savePenLabel.
  ///
  /// In en, this message translates to:
  /// **'Save this pen'**
  String get savePenLabel;

  /// No description provided for @savedPensFullLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove one to save another.'**
  String get savedPensFullLabel;

  /// No description provided for @savedPenName.
  ///
  /// In en, this message translates to:
  /// **'{brush} {size}'**
  String savedPenName(String brush, String size);

  /// No description provided for @removeSavedPenLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove {pen}'**
  String removeSavedPenLabel(String pen);

  /// No description provided for @customColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom colour'**
  String get customColorLabel;

  /// No description provided for @colorHueLabel.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get colorHueLabel;

  /// No description provided for @colorShadeLabel.
  ///
  /// In en, this message translates to:
  /// **'Shade'**
  String get colorShadeLabel;

  /// No description provided for @colorCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour code'**
  String get colorCodeLabel;

  /// No description provided for @useColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get useColorLabel;

  /// No description provided for @eraserSmallLabel.
  ///
  /// In en, this message translates to:
  /// **'Small eraser'**
  String get eraserSmallLabel;

  /// No description provided for @eraserMediumLabel.
  ///
  /// In en, this message translates to:
  /// **'Medium eraser'**
  String get eraserMediumLabel;

  /// No description provided for @eraserLargeLabel.
  ///
  /// In en, this message translates to:
  /// **'Large eraser'**
  String get eraserLargeLabel;

  /// No description provided for @eraserModeLabel.
  ///
  /// In en, this message translates to:
  /// **'What it erases'**
  String get eraserModeLabel;

  /// No description provided for @eraserPartLabel.
  ///
  /// In en, this message translates to:
  /// **'Only what it touches'**
  String get eraserPartLabel;

  /// No description provided for @eraserWholeLabel.
  ///
  /// In en, this message translates to:
  /// **'Whole strokes'**
  String get eraserWholeLabel;

  /// No description provided for @eraserHighlighterLabel.
  ///
  /// In en, this message translates to:
  /// **'Highlighter only'**
  String get eraserHighlighterLabel;

  /// No description provided for @cmd_tool_wire.
  ///
  /// In en, this message translates to:
  /// **'Wire'**
  String get cmd_tool_wire;

  /// No description provided for @writingBoxLabel.
  ///
  /// In en, this message translates to:
  /// **'Writing box'**
  String get writingBoxLabel;

  /// No description provided for @writingBoxDetail.
  ///
  /// In en, this message translates to:
  /// **'Write large, it lands small'**
  String get writingBoxDetail;

  /// No description provided for @writingBoxCloseLabel.
  ///
  /// In en, this message translates to:
  /// **'Close writing box'**
  String get writingBoxCloseLabel;

  /// No description provided for @writingBackLabel.
  ///
  /// In en, this message translates to:
  /// **'Move left'**
  String get writingBackLabel;

  /// No description provided for @writingForwardLabel.
  ///
  /// In en, this message translates to:
  /// **'Move right'**
  String get writingForwardLabel;

  /// No description provided for @writingPreviousLineLabel.
  ///
  /// In en, this message translates to:
  /// **'Line above'**
  String get writingPreviousLineLabel;

  /// No description provided for @writingNextLineLabel.
  ///
  /// In en, this message translates to:
  /// **'Next line'**
  String get writingNextLineLabel;

  /// No description provided for @writingMoveLabel.
  ///
  /// In en, this message translates to:
  /// **'Move the writing box'**
  String get writingMoveLabel;
}

class _BoardL10nDelegate extends LocalizationsDelegate<BoardL10n> {
  const _BoardL10nDelegate();

  @override
  Future<BoardL10n> load(Locale locale) {
    return SynchronousFuture<BoardL10n>(lookupBoardL10n(locale));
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
  bool shouldReload(_BoardL10nDelegate old) => false;
}

BoardL10n lookupBoardL10n(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return BoardL10nZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return BoardL10nDe();
    case 'en':
      return BoardL10nEn();
    case 'es':
      return BoardL10nEs();
    case 'fr':
      return BoardL10nFr();
    case 'id':
      return BoardL10nId();
    case 'it':
      return BoardL10nIt();
    case 'ja':
      return BoardL10nJa();
    case 'ko':
      return BoardL10nKo();
    case 'nl':
      return BoardL10nNl();
    case 'pl':
      return BoardL10nPl();
    case 'pt':
      return BoardL10nPt();
    case 'tr':
      return BoardL10nTr();
    case 'vi':
      return BoardL10nVi();
    case 'zh':
      return BoardL10nZh();
  }

  throw FlutterError(
    'BoardL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
