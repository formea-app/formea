// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'board_l10n.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class BoardL10nFr extends BoardL10n {
  BoardL10nFr([String locale = 'fr']) : super(locale);

  @override
  String get toolsLabel => 'Outils';

  @override
  String get allShapes => 'Toutes les formes…';

  @override
  String get searchShapesHint => 'Rechercher une forme';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String noShapesFound(String query) {
    return 'Aucune forme pour « $query »';
  }

  @override
  String librarySectionShow(String library) {
    return 'Afficher $library';
  }

  @override
  String librarySectionHide(String library) {
    return 'Masquer $library';
  }

  @override
  String get brushPen => 'Stylo';

  @override
  String get brushMarker => 'Feutre';

  @override
  String get brushHighlighter => 'Surligneur';

  @override
  String get brushPencil => 'Crayon';

  @override
  String penSizeLabel(String size) {
    return 'Taille $size';
  }

  @override
  String colorLabel(String hex) {
    return 'Couleur $hex';
  }

  @override
  String get noColorLabel => 'Aucune';

  @override
  String get mixedValue => 'Mixte';

  @override
  String get fillLabel => 'Remplissage';

  @override
  String get fillTintsLabel => 'Teintes claires';

  @override
  String get strokeLabel => 'Trait';

  @override
  String get strokeStyleLabel => 'Style de trait';

  @override
  String get strokeNoneLabel => 'Sans trait';

  @override
  String get dashSolid => 'Continu';

  @override
  String get dashDashed => 'Tirets';

  @override
  String get dashDotted => 'Pointillés';

  @override
  String get dashDashDot => 'Tiret-point';

  @override
  String get strokeWidthLabel => 'Épaisseur';

  @override
  String get strokeColorLabel => 'Couleur du trait';

  @override
  String get textLabel => 'Texte';

  @override
  String get textColorLabel => 'Couleur du texte';

  @override
  String get fontSizeLabel => 'Taille du texte';

  @override
  String get textAlignLabel => 'Alignement';

  @override
  String get moreLabel => 'Plus';

  @override
  String get routeLabel => 'Tracé';

  @override
  String get startMarkerLabel => 'Début';

  @override
  String get endMarkerLabel => 'Fin';

  @override
  String get inkColorLabel => 'Couleur de l’encre';

  @override
  String get inkSizeLabel => 'Épaisseur';

  @override
  String get opacityLabel => 'Opacité';

  @override
  String get shadowLabel => 'Ombre';

  @override
  String get markerNone => 'Aucune';

  @override
  String get markerArrow => 'Flèche';

  @override
  String get markerArrowOpen => 'Flèche ouverte';

  @override
  String get markerTriangle => 'Triangle';

  @override
  String get markerTriangleOpen => 'Triangle vide';

  @override
  String get markerDiamond => 'Losange';

  @override
  String get markerDiamondOpen => 'Losange vide';

  @override
  String get markerCircle => 'Cercle';

  @override
  String get markerCircleOpen => 'Cercle vide';

  @override
  String get markerBar => 'Barre';

  @override
  String get markerCrowOne => 'Un et un seul';

  @override
  String get markerCrowMany => 'Plusieurs';

  @override
  String get markerCrowOneOrMany => 'Un ou plusieurs';

  @override
  String get markerCrowZeroOrOne => 'Zéro ou un';

  @override
  String get markerCrowZeroOrMany => 'Zéro ou plusieurs';

  @override
  String get markerSlash => 'Flux par défaut';

  @override
  String get inspectorTitle => 'Inspecteur';

  @override
  String get tabStyle => 'Style';

  @override
  String get tabText => 'Texte';

  @override
  String get tabArrange => 'Disposition';

  @override
  String get pageSettingsTitle => 'Page';

  @override
  String get pageBackgroundLabel => 'Fond';

  @override
  String get pageBackgroundPaper => 'Papier';

  @override
  String get gridStyleLabel => 'Grille';

  @override
  String get gridDots => 'Points';

  @override
  String get gridLines => 'Lignes';

  @override
  String get gridNone => 'Aucune';

  @override
  String get gridSizeLabel => 'Taille de la grille';

  @override
  String get showGridLabel => 'Afficher la grille';

  @override
  String get snapLabel => 'Aligner sur la grille';

  @override
  String get fontLabel => 'Police';

  @override
  String get textStyleLabel => 'Style';

  @override
  String get vAlignLabel => 'Position verticale';

  @override
  String get vAlignTop => 'Haut';

  @override
  String get vAlignMiddle => 'Milieu';

  @override
  String get vAlignBottom => 'Bas';

  @override
  String get paddingLabel => 'Marge interne';

  @override
  String get textFitLabel => 'Ajustement';

  @override
  String get fitNone => 'Fixe';

  @override
  String get fitGrow => 'Agrandir';

  @override
  String get fitShrink => 'Réduire le texte';

  @override
  String get fitFill => 'Un texte court remplit la note';

  @override
  String get positionLabel => 'Position';

  @override
  String get sizeLabel => 'Taille';

  @override
  String get fieldX => 'X';

  @override
  String get fieldY => 'Y';

  @override
  String get fieldWidth => 'L';

  @override
  String get fieldHeight => 'H';

  @override
  String get rotationLabel => 'Rotation';

  @override
  String get alignLabel => 'Aligner';

  @override
  String get distributeLabel => 'Répartir';

  @override
  String get orderLabel => 'Ordre';

  @override
  String get transformLabel => 'Retourner et pivoter';

  @override
  String get groupingLabel => 'Grouper et verrouiller';

  @override
  String get editSectionLabel => 'Édition';

  @override
  String get lockedSelectionHint =>
      'La sélection est verrouillée. Déverrouillez-la pour changer son style.';

  @override
  String get zoomMenuLabel => 'Zoom';

  @override
  String get backToContent => 'Revenir au contenu';

  @override
  String get profileLabel => 'Mode de travail';

  @override
  String get profileBoard => 'Tableau';

  @override
  String get profileDiagram => 'Diagramme';

  @override
  String get profileSketch => 'Croquis';

  @override
  String get profileNotebook => 'Cahier';

  @override
  String get librariesToggle => 'Bibliothèques de formes';

  @override
  String get inspectorToggle => 'Inspecteur';

  @override
  String get menuLabel => 'Menu';

  @override
  String get closeLabel => 'Fermer';

  @override
  String get keyDelete => 'Suppr';

  @override
  String get keyBackspace => 'Retour arrière';

  @override
  String get keyEscape => 'Échap';

  @override
  String get keyEnter => 'Entrée';

  @override
  String get keySpace => 'Espace';

  @override
  String get keyTab => 'Tab';

  @override
  String get modCtrl => 'Ctrl';

  @override
  String get modShift => 'Maj';

  @override
  String get modAlt => 'Alt';

  @override
  String tooltipWithShortcut(String label, String shortcut) {
    return '$label ($shortcut)';
  }

  @override
  String get cmd_edit_undo => 'Annuler';

  @override
  String get cmd_edit_redo => 'Rétablir';

  @override
  String get cmd_edit_cut => 'Couper';

  @override
  String get cmd_edit_copy => 'Copier';

  @override
  String get cmd_edit_paste => 'Coller';

  @override
  String get cmd_edit_duplicate => 'Dupliquer';

  @override
  String get cmd_edit_delete => 'Supprimer';

  @override
  String get cmd_edit_selectAll => 'Tout sélectionner';

  @override
  String get cmd_edit_deselect => 'Désélectionner';

  @override
  String get cmd_edit_selectParent => 'Sélectionner le groupe';

  @override
  String get cmd_edit_editText => 'Modifier le texte';

  @override
  String get cmd_insert_shape => 'Formes';

  @override
  String get cmd_insert_sticky => 'Pense-bête';

  @override
  String get cmd_insert_text => 'Zone de texte';

  @override
  String get cmd_insert_line => 'Ligne';

  @override
  String get cmd_insert_arrow => 'Flèche';

  @override
  String get cmd_insert_connector => 'Connecteur';

  @override
  String get cmd_insert_image => 'Image';

  @override
  String get cmd_arrange_bringForward => 'Avancer';

  @override
  String get cmd_arrange_bringToFront => 'Mettre au premier plan';

  @override
  String get cmd_arrange_sendBackward => 'Reculer';

  @override
  String get cmd_arrange_sendToBack => 'Mettre à l’arrière-plan';

  @override
  String get cmd_arrange_group => 'Grouper';

  @override
  String get cmd_arrange_ungroup => 'Dégrouper';

  @override
  String get cmd_arrange_lock => 'Verrouiller';

  @override
  String get cmd_arrange_unlockAll => 'Tout déverrouiller';

  @override
  String get cmd_arrange_alignLeft => 'Aligner à gauche';

  @override
  String get cmd_arrange_alignCenter => 'Centrer horizontalement';

  @override
  String get cmd_arrange_alignRight => 'Aligner à droite';

  @override
  String get cmd_arrange_alignTop => 'Aligner en haut';

  @override
  String get cmd_arrange_alignMiddle => 'Centrer verticalement';

  @override
  String get cmd_arrange_alignBottom => 'Aligner en bas';

  @override
  String get cmd_arrange_distributeH => 'Répartir horizontalement';

  @override
  String get cmd_arrange_distributeV => 'Répartir verticalement';

  @override
  String get cmd_arrange_flipH => 'Retourner horizontalement';

  @override
  String get cmd_arrange_flipV => 'Retourner verticalement';

  @override
  String get cmd_arrange_rotateCW => 'Pivoter à droite';

  @override
  String get cmd_arrange_rotateCCW => 'Pivoter à gauche';

  @override
  String get cmd_format_bold => 'Gras';

  @override
  String get cmd_format_italic => 'Italique';

  @override
  String get cmd_format_underline => 'Souligné';

  @override
  String get cmd_format_strike => 'Barré';

  @override
  String get cmd_format_bigger => 'Texte plus grand';

  @override
  String get cmd_format_smaller => 'Texte plus petit';

  @override
  String get cmd_format_alignLeft => 'Texte à gauche';

  @override
  String get cmd_format_alignCenter => 'Centrer le texte';

  @override
  String get cmd_format_alignRight => 'Texte à droite';

  @override
  String get cmd_format_copyStyle => 'Copier le style';

  @override
  String get cmd_format_pasteStyle => 'Coller le style';

  @override
  String get cmd_connector_straight => 'Droit';

  @override
  String get cmd_connector_elbow => 'Coudé';

  @override
  String get cmd_connector_curve => 'Courbe';

  @override
  String get cmd_connector_cycleRoute => 'Changer le tracé';

  @override
  String get cmd_connector_reverse => 'Inverser le sens';

  @override
  String get cmd_connector_clearWaypoints => 'Retirer les points de passage';

  @override
  String get cmd_view_zoomIn => 'Zoom avant';

  @override
  String get cmd_view_zoomOut => 'Zoom arrière';

  @override
  String get cmd_view_actualSize => 'Taille réelle';

  @override
  String get cmd_view_zoomToFit => 'Ajuster à l’écran';

  @override
  String get cmd_view_zoomToSelection => 'Zoom sur la sélection';

  @override
  String get cmd_view_lockZoom => 'Verrouiller le zoom';

  @override
  String get cmd_view_toggleGrid => 'Afficher la grille';

  @override
  String get cmd_view_toggleSnap => 'Aligner sur la grille';

  @override
  String get cmd_view_toggleGuides => 'Repères d’alignement';

  @override
  String get cmd_view_toggleConnectorMode => 'Connexion rapide';

  @override
  String get cmd_tool_select => 'Sélection';

  @override
  String get cmd_tool_hand => 'Main';

  @override
  String get cmd_tool_connector => 'Connecteur';

  @override
  String get cmd_tool_text => 'Texte';

  @override
  String get cmd_tool_pen => 'Stylo';

  @override
  String get cmd_tool_eraser => 'Gomme';

  @override
  String get cmd_tool_shape => 'Forme';

  @override
  String get cmd_page_add => 'Ajouter une page';

  @override
  String get cmd_page_addFromPdf => 'Pages d’un PDF…';

  @override
  String get cmd_page_addFromPictures => 'Pages à partir d’images…';

  @override
  String get cmd_page_delete => 'Supprimer la page';

  @override
  String get cmd_page_clear => 'Effacer la page';

  @override
  String get clearPageConfirmTitle => 'Tout effacer sur cette page ?';

  @override
  String get clearPageConfirmMessage =>
      'Vous pouvez tout récupérer avec Annuler.';

  @override
  String get pageClearedNotice => 'Page effacée';

  @override
  String elementsDeletedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments supprimés',
      one: '1 élément supprimé',
    );
    return '$_temp0';
  }

  @override
  String get cmd_page_goToLinked => 'Aller à la page liée';

  @override
  String get cmd_page_next => 'Page suivante';

  @override
  String get cmd_page_previous => 'Page précédente';

  @override
  String get cmd_layer_add => 'Ajouter un calque';

  @override
  String get cmd_page_setBackground => 'Fond de la page';

  @override
  String get cmd_page_setGrid => 'Style de grille';

  @override
  String get cmd_page_setGridSize => 'Taille de la grille';

  @override
  String get cmd_page_duplicate => 'Dupliquer la page';

  @override
  String get cmd_page_move => 'Déplacer la page';

  @override
  String get cmd_page_rename => 'Renommer la page';

  @override
  String get cmd_page_setTitle => 'Titre de la page';

  @override
  String get pageDeletedNotice => 'Page supprimée';

  @override
  String get findHint => 'Rechercher dans ce document';

  @override
  String get findPrevious => 'Résultat précédent';

  @override
  String get findNext => 'Résultat suivant';

  @override
  String get findClose => 'Fermer la recherche';

  @override
  String get findNone => 'Aucun résultat';

  @override
  String get findSkipsHandwriting =>
      'L’écriture manuscrite n’est pas prise en compte.';

  @override
  String get findMayMissHandwriting =>
      'Une partie de l’écriture manuscrite n’a peut-être pas été reconnue.';

  @override
  String findInPageTitle(int number) {
    return 'Dans le titre de la page $number';
  }

  @override
  String get findReading => 'Recherche dans les pages…';

  @override
  String findMatchOf(int current, int count) {
    return 'Résultat $current sur $count';
  }

  @override
  String get cmd_page_setPaper => 'Changer de papier';

  @override
  String get cmd_page_goTo => 'Aller à la page';

  @override
  String get cmd_view_fitWidth => 'Ajuster à la largeur';

  @override
  String get cmd_view_fitPage => 'Afficher toute la feuille';

  @override
  String get library_basic => 'Formes de base';

  @override
  String get library_note => 'Pense-bêtes';

  @override
  String get library_flow => 'Logigramme';

  @override
  String get library_uml => 'UML';

  @override
  String get library_er => 'Entité-association';

  @override
  String get library_net => 'Réseau et infrastructure';

  @override
  String get library_c4 => 'Modèle C4';

  @override
  String get shape_basic_rect => 'Rectangle';

  @override
  String get shape_basic_roundRect => 'Rectangle arrondi';

  @override
  String get shape_basic_ellipse => 'Ellipse';

  @override
  String get shape_basic_triangle => 'Triangle';

  @override
  String get shape_basic_rightTriangle => 'Triangle rectangle';

  @override
  String get shape_basic_diamond => 'Losange';

  @override
  String get shape_basic_parallelogram => 'Parallélogramme';

  @override
  String get shape_basic_trapezoid => 'Trapèze';

  @override
  String get shape_basic_pentagon => 'Pentagone';

  @override
  String get shape_basic_hexagon => 'Hexagone';

  @override
  String get shape_basic_octagon => 'Octogone';

  @override
  String get shape_basic_star => 'Étoile';

  @override
  String get shape_basic_arrow => 'Flèche pleine';

  @override
  String get shape_basic_doubleArrow => 'Double flèche';

  @override
  String get shape_basic_chevron => 'Chevron';

  @override
  String get shape_basic_cross => 'Croix';

  @override
  String get shape_basic_callout => 'Bulle';

  @override
  String get shape_basic_cloud => 'Nuage';

  @override
  String get shape_basic_cylinder => 'Cylindre';

  @override
  String get shape_basic_cube => 'Cube';

  @override
  String get shape_basic_bracketLeft => 'Crochet gauche';

  @override
  String get shape_basic_bracketRight => 'Crochet droit';

  @override
  String get shape_basic_braceLeft => 'Accolade gauche';

  @override
  String get shape_basic_braceRight => 'Accolade droite';

  @override
  String get shape_basic_text => 'Texte';

  @override
  String get shape_note_sticky => 'Pense-bête';

  @override
  String get shape_flow_process => 'Processus';

  @override
  String get shape_flow_decision => 'Décision';

  @override
  String get shape_flow_terminator => 'Début / fin';

  @override
  String get shape_flow_data => 'Données';

  @override
  String get shape_flow_document => 'Document';

  @override
  String get shape_flow_multiDocument => 'Documents multiples';

  @override
  String get shape_flow_predefinedProcess => 'Processus prédéfini';

  @override
  String get shape_flow_manualInput => 'Saisie manuelle';

  @override
  String get shape_flow_preparation => 'Préparation';

  @override
  String get shape_flow_database => 'Base de données';

  @override
  String get shape_flow_storedData => 'Données stockées';

  @override
  String get shape_flow_internalStorage => 'Stockage interne';

  @override
  String get shape_flow_display => 'Affichage';

  @override
  String get shape_flow_delay => 'Délai';

  @override
  String get shape_flow_manualOperation => 'Opération manuelle';

  @override
  String get shape_flow_connector => 'Connecteur';

  @override
  String get shape_flow_offPage => 'Renvoi hors page';

  @override
  String get shape_flow_merge => 'Fusion';

  @override
  String get shape_flow_or => 'Ou';

  @override
  String get shape_flow_summing => 'Jonction de sommation';

  @override
  String get shape_flow_card => 'Carte';

  @override
  String get shape_flow_annotation => 'Annotation';

  @override
  String get shape_uml_class => 'Classe';

  @override
  String get shape_uml_interface => 'Interface';

  @override
  String get shape_uml_package => 'Paquetage';

  @override
  String get shape_uml_note => 'Note';

  @override
  String get shape_uml_actor => 'Acteur';

  @override
  String get shape_uml_useCase => 'Cas d’utilisation';

  @override
  String get shape_uml_component => 'Composant';

  @override
  String get shape_uml_node => 'Nœud';

  @override
  String get shape_uml_artifact => 'Artefact';

  @override
  String get shape_uml_object => 'Objet';

  @override
  String get shape_uml_lifeline => 'Ligne de vie';

  @override
  String get shape_uml_activation => 'Activation';

  @override
  String get shape_uml_state => 'État';

  @override
  String get shape_uml_initial => 'État initial';

  @override
  String get shape_uml_final => 'État final';

  @override
  String get shape_uml_choice => 'Choix';

  @override
  String get shape_uml_fork => 'Bifurcation / jonction';

  @override
  String get shape_uml_frame => 'Cadre';

  @override
  String get shape_uml_boundary => 'Frontière';

  @override
  String get shape_uml_control => 'Contrôle';

  @override
  String get shape_uml_entity => 'Entité';

  @override
  String get shape_uml_providedInterface => 'Interface fournie';

  @override
  String get shape_uml_requiredInterface => 'Interface requise';

  @override
  String get shape_er_entity => 'Entité';

  @override
  String get shape_er_weakEntity => 'Entité faible';

  @override
  String get shape_er_attribute => 'Attribut';

  @override
  String get shape_er_keyAttribute => 'Attribut clé';

  @override
  String get shape_er_relationship => 'Association';

  @override
  String get shape_er_weakRelationship => 'Association faible';

  @override
  String get shape_er_associativeEntity => 'Entité associative';

  @override
  String get shape_er_multivaluedAttribute => 'Attribut multivalué';

  @override
  String get shape_er_derivedAttribute => 'Attribut dérivé';

  @override
  String get shape_er_specialization => 'Spécialisation';

  @override
  String get shape_er_constraint => 'Disjonction ou recouvrement';

  @override
  String get shape_net_server => 'Serveur';

  @override
  String get shape_net_database => 'Base de données';

  @override
  String get shape_net_client => 'Ordinateur';

  @override
  String get shape_net_laptop => 'Ordinateur portable';

  @override
  String get shape_net_mobile => 'Téléphone mobile';

  @override
  String get shape_net_tablet => 'Tablette';

  @override
  String get shape_net_browser => 'Navigateur';

  @override
  String get shape_net_user => 'Utilisateur';

  @override
  String get shape_net_users => 'Utilisateurs';

  @override
  String get shape_net_cloud => 'Nuage';

  @override
  String get shape_net_internet => 'Internet';

  @override
  String get shape_net_router => 'Routeur';

  @override
  String get shape_net_switch => 'Commutateur';

  @override
  String get shape_net_firewall => 'Pare-feu';

  @override
  String get shape_net_loadBalancer => 'Répartiteur de charge';

  @override
  String get shape_net_gateway => 'Passerelle d’API';

  @override
  String get shape_net_queue => 'File d’attente';

  @override
  String get shape_net_storage => 'Bucket de stockage';

  @override
  String get shape_net_cache => 'Cache';

  @override
  String get shape_net_function => 'Fonction';

  @override
  String get shape_net_container => 'Conteneur';

  @override
  String get shape_net_service => 'Service';

  @override
  String get shape_net_cdn => 'CDN';

  @override
  String get shape_net_dns => 'DNS';

  @override
  String get shape_net_vm => 'Machine virtuelle';

  @override
  String get shape_net_zone => 'Zone';

  @override
  String get shape_c4_person => 'Personne';

  @override
  String get shape_c4_system => 'Système logiciel';

  @override
  String get shape_c4_externalSystem => 'Système externe';

  @override
  String get shape_c4_container => 'Conteneur';

  @override
  String get shape_c4_component => 'Composant';

  @override
  String get shape_c4_database => 'Base de données';

  @override
  String get shape_c4_boundary => 'Limite';

  @override
  String get sheetHandleLabel =>
      'Faire glisser pour redimensionner, ou vers le bas pour fermer';

  @override
  String get insertLabel => 'Insérer';

  @override
  String get insertShapeLabel => 'Forme…';

  @override
  String get insertPhotosLabel => 'Photos';

  @override
  String get insertPictureFileLabel => 'Image depuis les fichiers…';

  @override
  String get insertCameraLabel => 'Prendre une photo';

  @override
  String get backLabel => 'Retour';

  @override
  String get formatTitle => 'Format';

  @override
  String get styleClipboardLabel => 'Copier et coller le style';

  @override
  String get doneLabel => 'OK';

  @override
  String get pagesAndLayersLabel => 'Pages et calques';

  @override
  String get drawWithFingerLabel => 'Dessiner avec le doigt';

  @override
  String get restHandLabel => 'Poser la main';

  @override
  String get restHandDetail =>
      'Pour déplacer la page, choisissez d’abord Sélection.';

  @override
  String get cmd_edit_pasteHere => 'Coller ici';

  @override
  String get cmd_view_zoomTo50 => 'Zoom à 50 %';

  @override
  String get cmd_view_zoomTo200 => 'Zoom à 200 %';

  @override
  String get cmd_edit_selectSameKind => 'Sélectionner tous ceux de ce type';

  @override
  String get cmd_edit_addLink => 'Ajouter un lien…';

  @override
  String get cmd_edit_openLink => 'Ouvrir le lien…';

  @override
  String get cmd_tool_lasso => 'Lasso';

  @override
  String get moreShapes => 'Plus de formes…';

  @override
  String get moreShapesTooltip =>
      'Ajouter des bibliothèques d’icônes et voir toutes les bibliothèques';

  @override
  String addIconsOf(String name) {
    return 'Ajouter les icônes $name';
  }

  @override
  String get library_custom => 'Mes formes';

  @override
  String get myShapesEmpty =>
      'Vos propres formes, dessinées par l’IA ou importées, apparaissent ici.';

  @override
  String get myShapesCreateWithAi => 'Créer une forme avec l’IA';

  @override
  String get myShapesUpload => 'Importer une forme…';

  @override
  String get myShapesManage => 'Renommer ou retirer…';

  @override
  String get libraryGroupGeneral => 'Général';

  @override
  String get libraryGroupSoftware => 'Logiciel';

  @override
  String get libraryGroupNetwork => 'Réseau';

  @override
  String get libraryGroupCloud => 'Cloud';

  @override
  String get paper_blank => 'Uni';

  @override
  String get paper_dots => 'Pointillé';

  @override
  String get paper_grid_small => 'Petits carreaux';

  @override
  String get paper_grid_large => 'Grands carreaux';

  @override
  String get paper_ruled_narrow => 'Lignes serrées';

  @override
  String get paper_ruled_wide => 'Lignes larges';

  @override
  String get paper_cornell => 'Notes Cornell';

  @override
  String get paper_legal => 'Bloc jaune';

  @override
  String get paper_column_one => 'Ligné avec marge';

  @override
  String get paper_column_two => 'Deux colonnes';

  @override
  String get paper_todo => 'Liste de tâches';

  @override
  String get paper_day => 'Jour';

  @override
  String get paper_week => 'Semaine';

  @override
  String get paper_month => 'Mois';

  @override
  String get paper_engineering => 'Millimétré';

  @override
  String get paper_isometric => 'Isométrique';

  @override
  String get paper_hex => 'Hexagones';

  @override
  String get paper_music_staff => 'Portée';

  @override
  String get paper_music_tab => 'Tablature';

  @override
  String get paper_music_staffTab => 'Portée et tablature';

  @override
  String get paperGroup_basic => 'De base';

  @override
  String get paperGroup_writing => 'Écriture';

  @override
  String get paperGroup_planner => 'Agendas';

  @override
  String get paperGroup_technical => 'Technique';

  @override
  String get paperGroup_music => 'Musique';

  @override
  String get paperColor_white => 'Blanc';

  @override
  String get paperColor_cream => 'Crème';

  @override
  String get paperColor_yellow => 'Jaune';

  @override
  String get paperColor_dark => 'Sombre';

  @override
  String get paperSize_a4 => 'A4';

  @override
  String get paperSize_letter => 'Lettre US';

  @override
  String get paperSize_a5 => 'A5';

  @override
  String get paperSize_pocket => 'Téléphone';

  @override
  String get cover_plain => 'Unie';

  @override
  String get cover_linen => 'Lin';

  @override
  String get cover_ribbon => 'Ruban';

  @override
  String get cover_marble => 'Marbre';

  @override
  String get cover_bands => 'Rayures';

  @override
  String get cover_circles => 'Cercles';

  @override
  String get cover_sunrise => 'Lever de soleil';

  @override
  String get cover_mountains => 'Montagnes';

  @override
  String get cover_tiles => 'Carreaux';

  @override
  String get cover_terrazzo => 'Terrazzo';

  @override
  String get cover_waves => 'Vagues';

  @override
  String get cover_constellation => 'Constellation';

  @override
  String get cover_halftone => 'Points';

  @override
  String get cover_chevron => 'Zigzag';

  @override
  String get coverGroup_plain => 'Unies';

  @override
  String get coverGroup_geometric => 'Géométriques';

  @override
  String get coverGroup_pattern => 'Motifs';

  @override
  String get notebookNewTitle => 'Nouveau cahier';

  @override
  String get notebookNameLabel => 'Nom';

  @override
  String get notebookCoverTab => 'Couverture';

  @override
  String get notebookPaperTab => 'Papier';

  @override
  String get notebookCreate => 'Créer';

  @override
  String get notebookNoCover => 'Sans couverture';

  @override
  String get notebookColorLabel => 'Couleur';

  @override
  String get notebookSizeLabel => 'Taille';

  @override
  String get notebookOrientationLabel => 'Orientation';

  @override
  String get notebookPortrait => 'Portrait';

  @override
  String get notebookLandscape => 'Paysage';

  @override
  String get notebookPaperColorLabel => 'Couleur du papier';

  @override
  String get notebookPreviewLabel =>
      'Aperçu de la couverture et de la première page';

  @override
  String get notebookLikeThisPage => 'Comme cette page';

  @override
  String get addPageFromPdf => 'Depuis un PDF';

  @override
  String get addPageFromPhotos => 'Depuis des photos';

  @override
  String get notebookPagesTitle => 'Pages';

  @override
  String get notebookContentsTab => 'Sommaire';

  @override
  String notebookPageCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String notebookPageOf(int index, int count) {
    return 'Page $index sur $count';
  }

  @override
  String notebookPageNumber(int number) {
    return 'Page $number';
  }

  @override
  String get notebookCurrentPage => 'Page actuelle';

  @override
  String get notebookPageMenuLabel => 'Options de la page';

  @override
  String get notebookPageTitleHint =>
      'Visible dans la liste des pages et trouvé par la recherche. Laissez vide pour le supprimer.';

  @override
  String get notebookMoveEarlier => 'Déplacer avant';

  @override
  String get notebookMoveLater => 'Déplacer après';

  @override
  String get notebookReorderHint => 'Faire glisser pour réorganiser';

  @override
  String get cancelLabel => 'Annuler';

  @override
  String get okLabel => 'OK';

  @override
  String get searchHint => 'Rechercher';

  @override
  String get clearTextLabel => 'Effacer le texte';

  @override
  String get dismissNoticeLabel => 'Ignorer';

  @override
  String get libraryFilterAll => 'Toutes';

  @override
  String get libraryGroupBusiness => 'Entreprise';

  @override
  String get libraryGroupEngineering => 'Ingénierie';

  @override
  String get libraryGroupDesign => 'Design';

  @override
  String get library_bpmn => 'BPMN';

  @override
  String get library_ui => 'Wireframes';

  @override
  String get library_elec => 'Électricité';

  @override
  String get library_logic => 'Portes logiques';

  @override
  String get library_pid => 'Procédés (P&ID)';

  @override
  String get library_plan => 'Plan d’étage';

  @override
  String get shape_bpmn_startEvent => 'Événement de début';

  @override
  String get shape_bpmn_startMessage => 'Début par message';

  @override
  String get shape_bpmn_startTimer => 'Début par minuterie';

  @override
  String get shape_bpmn_startError => 'Début par erreur';

  @override
  String get shape_bpmn_intermediateEvent => 'Événement intermédiaire';

  @override
  String get shape_bpmn_intermediateMessageCatch => 'Réception de message';

  @override
  String get shape_bpmn_intermediateMessageThrow => 'Envoi de message';

  @override
  String get shape_bpmn_intermediateTimer => 'Événement minuterie';

  @override
  String get shape_bpmn_intermediateError => 'Erreur en bordure';

  @override
  String get shape_bpmn_endEvent => 'Événement de fin';

  @override
  String get shape_bpmn_endMessage => 'Fin avec message';

  @override
  String get shape_bpmn_endError => 'Fin avec erreur';

  @override
  String get shape_bpmn_task => 'Tâche';

  @override
  String get shape_bpmn_userTask => 'Tâche utilisateur';

  @override
  String get shape_bpmn_serviceTask => 'Tâche de service';

  @override
  String get shape_bpmn_subProcess => 'Sous-processus';

  @override
  String get shape_bpmn_exclusiveGateway => 'Passerelle exclusive';

  @override
  String get shape_bpmn_parallelGateway => 'Passerelle parallèle';

  @override
  String get shape_bpmn_inclusiveGateway => 'Passerelle inclusive';

  @override
  String get shape_bpmn_eventGateway => 'Passerelle événementielle';

  @override
  String get shape_bpmn_dataObject => 'Objet de données';

  @override
  String get shape_bpmn_dataStore => 'Magasin de données';

  @override
  String get shape_bpmn_pool => 'Piscine';

  @override
  String get shape_bpmn_lane => 'Couloir';

  @override
  String get shape_bpmn_annotation => 'Annotation de texte';

  @override
  String get shape_ui_phone => 'Téléphone';

  @override
  String get shape_ui_browser => 'Fenêtre de navigateur';

  @override
  String get shape_ui_card => 'Carte';

  @override
  String get shape_ui_modal => 'Fenêtre modale';

  @override
  String get shape_ui_button => 'Bouton';

  @override
  String get shape_ui_textField => 'Champ de texte';

  @override
  String get shape_ui_dropdown => 'Liste déroulante';

  @override
  String get shape_ui_checkbox => 'Case à cocher';

  @override
  String get shape_ui_radio => 'Bouton radio';

  @override
  String get shape_ui_toggle => 'Interrupteur';

  @override
  String get shape_ui_slider => 'Curseur';

  @override
  String get shape_ui_image => 'Image';

  @override
  String get shape_ui_icon => 'Icône';

  @override
  String get shape_ui_navBar => 'Barre de navigation';

  @override
  String get shape_ui_tabBar => 'Barre d’onglets';

  @override
  String get shape_ui_listItem => 'Élément de liste';

  @override
  String get shape_elec_resistor => 'Résistance';

  @override
  String get shape_elec_resistorAnsi => 'Résistance (ANSI)';

  @override
  String get shape_elec_variableResistor => 'Résistance variable';

  @override
  String get shape_elec_capacitor => 'Condensateur';

  @override
  String get shape_elec_capacitorPolarized => 'Condensateur polarisé';

  @override
  String get shape_elec_inductor => 'Bobine';

  @override
  String get shape_elec_diode => 'Diode';

  @override
  String get shape_elec_led => 'LED';

  @override
  String get shape_elec_zener => 'Diode Zener';

  @override
  String get shape_elec_npn => 'Transistor NPN';

  @override
  String get shape_elec_pnp => 'Transistor PNP';

  @override
  String get shape_elec_nmos => 'MOSFET canal N';

  @override
  String get shape_elec_pmos => 'MOSFET canal P';

  @override
  String get shape_elec_opAmp => 'Amplificateur opérationnel';

  @override
  String get shape_elec_ground => 'Terre';

  @override
  String get shape_elec_chassisGround => 'Masse (châssis)';

  @override
  String get shape_elec_battery => 'Batterie';

  @override
  String get shape_elec_dcSource => 'Source de tension continue';

  @override
  String get shape_elec_acSource => 'Source alternative';

  @override
  String get shape_elec_currentSource => 'Source de courant';

  @override
  String get shape_elec_dependentVoltage => 'Source de tension commandée';

  @override
  String get shape_elec_dependentCurrent => 'Source de courant commandée';

  @override
  String get shape_elec_voltmeter => 'Voltmètre';

  @override
  String get shape_elec_ammeter => 'Ampèremètre';

  @override
  String get shape_elec_switch => 'Interrupteur (SPST)';

  @override
  String get shape_elec_pushButton => 'Bouton-poussoir';

  @override
  String get shape_elec_fuse => 'Fusible';

  @override
  String get shape_elec_lamp => 'Lampe';

  @override
  String get shape_elec_motor => 'Moteur';

  @override
  String get shape_elec_transformer => 'Transformateur';

  @override
  String get shape_elec_speaker => 'Haut-parleur';

  @override
  String get shape_elec_microphone => 'Microphone';

  @override
  String get shape_elec_antenna => 'Antenne';

  @override
  String get shape_elec_junction => 'Jonction';

  @override
  String get shape_elec_terminal => 'Borne';

  @override
  String get shape_logic_and => 'Porte ET (AND)';

  @override
  String get shape_logic_or => 'Porte OU (OR)';

  @override
  String get shape_logic_not => 'Porte NON (NOT)';

  @override
  String get shape_logic_nand => 'Porte NON-ET (NAND)';

  @override
  String get shape_logic_nor => 'Porte NON-OU (NOR)';

  @override
  String get shape_logic_xor => 'Porte OU exclusif (XOR)';

  @override
  String get shape_logic_xnor => 'Porte NON-OU exclusif (XNOR)';

  @override
  String get shape_logic_buffer => 'Tampon';

  @override
  String get shape_logic_dFlipFlop => 'Bascule D';

  @override
  String get shape_logic_jkFlipFlop => 'Bascule JK';

  @override
  String get shape_logic_mux2 => 'Multiplexeur 2:1';

  @override
  String get shape_logic_decoder => 'Décodeur';

  @override
  String get shape_logic_clock => 'Source d’horloge';

  @override
  String get shape_logic_inputPin => 'Broche d’entrée';

  @override
  String get shape_logic_outputPin => 'Broche de sortie';

  @override
  String get shape_pid_tank => 'Réservoir';

  @override
  String get shape_pid_verticalDrum => 'Ballon vertical';

  @override
  String get shape_pid_horizontalDrum => 'Ballon horizontal';

  @override
  String get shape_pid_column => 'Colonne';

  @override
  String get shape_pid_centrifugalPump => 'Pompe centrifuge';

  @override
  String get shape_pid_compressor => 'Compresseur';

  @override
  String get shape_pid_heatExchanger => 'Échangeur à tubes et calandre';

  @override
  String get shape_pid_filter => 'Filtre';

  @override
  String get shape_pid_agitator => 'Mélangeur / agitateur';

  @override
  String get shape_pid_gateValve => 'Robinet-vanne';

  @override
  String get shape_pid_globeValve => 'Robinet à soupape';

  @override
  String get shape_pid_checkValve => 'Clapet anti-retour';

  @override
  String get shape_pid_ballValve => 'Robinet à boisseau sphérique';

  @override
  String get shape_pid_controlValve => 'Vanne de régulation';

  @override
  String get shape_pid_reliefValve => 'Soupape de sûreté';

  @override
  String get shape_pid_instrumentField => 'Instrument local';

  @override
  String get shape_pid_instrumentPanel => 'Instrument en tableau';

  @override
  String get shape_pid_instrumentDcs => 'Fonction SNCC';

  @override
  String get shape_plan_wall => 'Mur';

  @override
  String get shape_plan_column => 'Poteau';

  @override
  String get shape_plan_door => 'Porte';

  @override
  String get shape_plan_doubleDoor => 'Porte double';

  @override
  String get shape_plan_slidingDoor => 'Porte coulissante';

  @override
  String get shape_plan_window => 'Fenêtre';

  @override
  String get shape_plan_stairs => 'Escalier';

  @override
  String get shape_plan_table => 'Table';

  @override
  String get shape_plan_chair => 'Chaise';

  @override
  String get shape_plan_bed => 'Lit';

  @override
  String get shape_plan_sofa => 'Canapé';

  @override
  String get shape_plan_toilet => 'Toilettes';

  @override
  String get shape_plan_sink => 'Lavabo';

  @override
  String get shape_plan_bathtub => 'Baignoire';

  @override
  String get shape_plan_counter => 'Plan de travail';

  @override
  String get shape_plan_dimension => 'Ligne de cote';

  @override
  String notebookPageAdded(int number) {
    return 'Page $number ajoutée';
  }

  @override
  String get allInkColorsLabel => 'Toutes les couleurs';

  @override
  String get presentLeaveLabel => 'Quitter';

  @override
  String get presentLeaveTooltip => 'Arrêter la présentation';

  @override
  String get presentShowAll => 'Tout afficher';

  @override
  String get presentPointerLabel => 'Pointeur';

  @override
  String get savedPensLabel => 'Stylos enregistrés';

  @override
  String get savePenLabel => 'Enregistrer ce stylo';

  @override
  String get savedPensFullLabel =>
      'Retirez-en un pour en enregistrer un autre.';

  @override
  String savedPenName(String brush, String size) {
    return '$brush $size';
  }

  @override
  String removeSavedPenLabel(String pen) {
    return 'Retirer $pen';
  }

  @override
  String get customColorLabel => 'Couleur personnalisée';

  @override
  String get colorHueLabel => 'Teinte';

  @override
  String get colorShadeLabel => 'Saturation et luminosité';

  @override
  String get colorCodeLabel => 'Code couleur';

  @override
  String get useColorLabel => 'Utiliser';

  @override
  String get eraserSmallLabel => 'Petite gomme';

  @override
  String get eraserMediumLabel => 'Gomme moyenne';

  @override
  String get eraserLargeLabel => 'Grande gomme';

  @override
  String get eraserModeLabel => 'Ce qu’elle efface';

  @override
  String get eraserPartLabel => 'Seulement ce qu’elle touche';

  @override
  String get eraserWholeLabel => 'Traits entiers';

  @override
  String get eraserHighlighterLabel => 'Surligneur seulement';

  @override
  String get cmd_tool_wire => 'Fil';

  @override
  String get writingBoxLabel => 'Zone d’écriture';

  @override
  String get writingBoxDetail => 'Écrivez en grand, c’est petit sur la page';

  @override
  String get writingBoxCloseLabel => 'Fermer la zone d’écriture';

  @override
  String get writingBackLabel => 'Vers la gauche';

  @override
  String get writingForwardLabel => 'Vers la droite';

  @override
  String get writingPreviousLineLabel => 'Ligne précédente';

  @override
  String get writingNextLineLabel => 'Ligne suivante';

  @override
  String get writingMoveLabel => 'Déplacer la zone d’écriture';
}
