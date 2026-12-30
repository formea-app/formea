// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'board_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class BoardL10nPt extends BoardL10n {
  BoardL10nPt([String locale = 'pt']) : super(locale);

  @override
  String get toolsLabel => 'Ferramentas';

  @override
  String get allShapes => 'Todas as formas…';

  @override
  String get searchShapesHint => 'Buscar formas';

  @override
  String get clearSearch => 'Limpar busca';

  @override
  String noShapesFound(String query) {
    return 'Nenhuma forma para “$query”';
  }

  @override
  String librarySectionShow(String library) {
    return 'Mostrar $library';
  }

  @override
  String librarySectionHide(String library) {
    return 'Ocultar $library';
  }

  @override
  String get brushPen => 'Caneta';

  @override
  String get brushMarker => 'Marcador';

  @override
  String get brushHighlighter => 'Marca-texto';

  @override
  String get brushPencil => 'Lápis';

  @override
  String penSizeLabel(String size) {
    return 'Tamanho $size';
  }

  @override
  String colorLabel(String hex) {
    return 'Cor $hex';
  }

  @override
  String get noColorLabel => 'Nenhuma';

  @override
  String get mixedValue => 'Vários';

  @override
  String get fillLabel => 'Preenchimento';

  @override
  String get fillTintsLabel => 'Tons claros';

  @override
  String get strokeLabel => 'Linha';

  @override
  String get strokeStyleLabel => 'Estilo de linha';

  @override
  String get strokeNoneLabel => 'Sem linha';

  @override
  String get dashSolid => 'Contínua';

  @override
  String get dashDashed => 'Tracejada';

  @override
  String get dashDotted => 'Pontilhada';

  @override
  String get dashDashDot => 'Traço e ponto';

  @override
  String get strokeWidthLabel => 'Espessura';

  @override
  String get strokeColorLabel => 'Cor da linha';

  @override
  String get textLabel => 'Texto';

  @override
  String get textColorLabel => 'Cor do texto';

  @override
  String get fontSizeLabel => 'Tamanho da fonte';

  @override
  String get textAlignLabel => 'Alinhamento';

  @override
  String get moreLabel => 'Mais';

  @override
  String get routeLabel => 'Rota';

  @override
  String get startMarkerLabel => 'Início';

  @override
  String get endMarkerLabel => 'Fim';

  @override
  String get inkColorLabel => 'Cor da tinta';

  @override
  String get inkSizeLabel => 'Espessura';

  @override
  String get opacityLabel => 'Opacidade';

  @override
  String get shadowLabel => 'Sombra';

  @override
  String get markerNone => 'Nenhuma';

  @override
  String get markerArrow => 'Seta';

  @override
  String get markerArrowOpen => 'Seta aberta';

  @override
  String get markerTriangle => 'Triângulo';

  @override
  String get markerTriangleOpen => 'Triângulo vazado';

  @override
  String get markerDiamond => 'Losango';

  @override
  String get markerDiamondOpen => 'Losango vazado';

  @override
  String get markerCircle => 'Círculo';

  @override
  String get markerCircleOpen => 'Círculo vazado';

  @override
  String get markerBar => 'Barra';

  @override
  String get markerCrowOne => 'Exatamente um';

  @override
  String get markerCrowMany => 'Muitos';

  @override
  String get markerCrowOneOrMany => 'Um ou muitos';

  @override
  String get markerCrowZeroOrOne => 'Zero ou um';

  @override
  String get markerCrowZeroOrMany => 'Zero ou muitos';

  @override
  String get markerSlash => 'Fluxo padrão';

  @override
  String get inspectorTitle => 'Inspetor';

  @override
  String get tabStyle => 'Estilo';

  @override
  String get tabText => 'Texto';

  @override
  String get tabArrange => 'Organizar';

  @override
  String get pageSettingsTitle => 'Página';

  @override
  String get pageBackgroundLabel => 'Fundo';

  @override
  String get pageBackgroundPaper => 'Papel';

  @override
  String get gridStyleLabel => 'Grade';

  @override
  String get gridDots => 'Pontos';

  @override
  String get gridLines => 'Linhas';

  @override
  String get gridNone => 'Nenhuma';

  @override
  String get gridSizeLabel => 'Tamanho da grade';

  @override
  String get showGridLabel => 'Mostrar grade';

  @override
  String get snapLabel => 'Ajustar à grade';

  @override
  String get fontLabel => 'Fonte';

  @override
  String get textStyleLabel => 'Estilo';

  @override
  String get vAlignLabel => 'Posição vertical';

  @override
  String get vAlignTop => 'Acima';

  @override
  String get vAlignMiddle => 'No meio';

  @override
  String get vAlignBottom => 'Abaixo';

  @override
  String get paddingLabel => 'Margem interna';

  @override
  String get textFitLabel => 'Ajuste';

  @override
  String get fitNone => 'Fixo';

  @override
  String get fitGrow => 'Crescer';

  @override
  String get fitShrink => 'Reduzir texto';

  @override
  String get fitFill => 'Texto curto preenche a nota';

  @override
  String get positionLabel => 'Posição';

  @override
  String get sizeLabel => 'Tamanho';

  @override
  String get fieldX => 'X';

  @override
  String get fieldY => 'Y';

  @override
  String get fieldWidth => 'L';

  @override
  String get fieldHeight => 'A';

  @override
  String get rotationLabel => 'Rotação';

  @override
  String get alignLabel => 'Alinhar';

  @override
  String get distributeLabel => 'Distribuir';

  @override
  String get orderLabel => 'Ordem';

  @override
  String get transformLabel => 'Virar e girar';

  @override
  String get groupingLabel => 'Agrupar e bloquear';

  @override
  String get editSectionLabel => 'Editar';

  @override
  String get lockedSelectionHint =>
      'A seleção está bloqueada. Desbloqueie para mudar o estilo.';

  @override
  String get zoomMenuLabel => 'Zoom';

  @override
  String get backToContent => 'Voltar ao conteúdo';

  @override
  String get profileLabel => 'Modo de trabalho';

  @override
  String get profileBoard => 'Quadro';

  @override
  String get profileDiagram => 'Diagrama';

  @override
  String get profileSketch => 'Esboço';

  @override
  String get profileNotebook => 'Caderno';

  @override
  String get librariesToggle => 'Bibliotecas de formas';

  @override
  String get inspectorToggle => 'Inspetor';

  @override
  String get menuLabel => 'Menu';

  @override
  String get closeLabel => 'Fechar';

  @override
  String get keyDelete => 'Delete';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keySpace => 'Espaço';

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
  String get cmd_edit_undo => 'Desfazer';

  @override
  String get cmd_edit_redo => 'Refazer';

  @override
  String get cmd_edit_cut => 'Recortar';

  @override
  String get cmd_edit_copy => 'Copiar';

  @override
  String get cmd_edit_paste => 'Colar';

  @override
  String get cmd_edit_duplicate => 'Duplicar';

  @override
  String get cmd_edit_delete => 'Excluir';

  @override
  String get cmd_edit_selectAll => 'Selecionar tudo';

  @override
  String get cmd_edit_deselect => 'Desmarcar';

  @override
  String get cmd_edit_selectParent => 'Selecionar grupo';

  @override
  String get cmd_edit_editText => 'Editar texto';

  @override
  String get cmd_insert_shape => 'Formas';

  @override
  String get cmd_insert_sticky => 'Nota adesiva';

  @override
  String get cmd_insert_text => 'Caixa de texto';

  @override
  String get cmd_insert_line => 'Linha';

  @override
  String get cmd_insert_arrow => 'Seta';

  @override
  String get cmd_insert_connector => 'Conector';

  @override
  String get cmd_insert_image => 'Imagem';

  @override
  String get cmd_arrange_bringForward => 'Avançar';

  @override
  String get cmd_arrange_bringToFront => 'Trazer para a frente';

  @override
  String get cmd_arrange_sendBackward => 'Recuar';

  @override
  String get cmd_arrange_sendToBack => 'Enviar para trás';

  @override
  String get cmd_arrange_group => 'Agrupar';

  @override
  String get cmd_arrange_ungroup => 'Desagrupar';

  @override
  String get cmd_arrange_lock => 'Bloquear';

  @override
  String get cmd_arrange_unlockAll => 'Desbloquear tudo';

  @override
  String get cmd_arrange_alignLeft => 'Alinhar à esquerda';

  @override
  String get cmd_arrange_alignCenter => 'Centralizar na horizontal';

  @override
  String get cmd_arrange_alignRight => 'Alinhar à direita';

  @override
  String get cmd_arrange_alignTop => 'Alinhar acima';

  @override
  String get cmd_arrange_alignMiddle => 'Centralizar na vertical';

  @override
  String get cmd_arrange_alignBottom => 'Alinhar abaixo';

  @override
  String get cmd_arrange_distributeH => 'Distribuir na horizontal';

  @override
  String get cmd_arrange_distributeV => 'Distribuir na vertical';

  @override
  String get cmd_arrange_flipH => 'Virar na horizontal';

  @override
  String get cmd_arrange_flipV => 'Virar na vertical';

  @override
  String get cmd_arrange_rotateCW => 'Girar à direita';

  @override
  String get cmd_arrange_rotateCCW => 'Girar à esquerda';

  @override
  String get cmd_format_bold => 'Negrito';

  @override
  String get cmd_format_italic => 'Itálico';

  @override
  String get cmd_format_underline => 'Sublinhado';

  @override
  String get cmd_format_strike => 'Tachado';

  @override
  String get cmd_format_bigger => 'Texto maior';

  @override
  String get cmd_format_smaller => 'Texto menor';

  @override
  String get cmd_format_alignLeft => 'Texto à esquerda';

  @override
  String get cmd_format_alignCenter => 'Centralizar texto';

  @override
  String get cmd_format_alignRight => 'Texto à direita';

  @override
  String get cmd_format_copyStyle => 'Copiar estilo';

  @override
  String get cmd_format_pasteStyle => 'Colar estilo';

  @override
  String get cmd_connector_straight => 'Reto';

  @override
  String get cmd_connector_elbow => 'Em ângulo';

  @override
  String get cmd_connector_curve => 'Curvo';

  @override
  String get cmd_connector_cycleRoute => 'Mudar rota';

  @override
  String get cmd_connector_reverse => 'Inverter direção';

  @override
  String get cmd_connector_clearWaypoints => 'Remover pontos da rota';

  @override
  String get cmd_view_zoomIn => 'Aumentar zoom';

  @override
  String get cmd_view_zoomOut => 'Diminuir zoom';

  @override
  String get cmd_view_actualSize => 'Tamanho real';

  @override
  String get cmd_view_zoomToFit => 'Ajustar à tela';

  @override
  String get cmd_view_zoomToSelection => 'Zoom na seleção';

  @override
  String get cmd_view_lockZoom => 'Bloquear zoom';

  @override
  String get cmd_view_toggleGrid => 'Mostrar grade';

  @override
  String get cmd_view_toggleSnap => 'Ajustar à grade';

  @override
  String get cmd_view_toggleGuides => 'Guias de alinhamento';

  @override
  String get cmd_view_toggleConnectorMode => 'Conexão rápida';

  @override
  String get cmd_tool_select => 'Selecionar';

  @override
  String get cmd_tool_hand => 'Mão';

  @override
  String get cmd_tool_connector => 'Conector';

  @override
  String get cmd_tool_text => 'Texto';

  @override
  String get cmd_tool_pen => 'Caneta';

  @override
  String get cmd_tool_eraser => 'Borracha';

  @override
  String get cmd_tool_shape => 'Forma';

  @override
  String get cmd_page_add => 'Adicionar página';

  @override
  String get cmd_page_addFromPdf => 'Páginas de um PDF…';

  @override
  String get cmd_page_addFromPictures => 'Páginas a partir de imagens…';

  @override
  String get cmd_page_delete => 'Excluir página';

  @override
  String get cmd_page_clear => 'Limpar página';

  @override
  String get clearPageConfirmTitle => 'Limpar tudo nesta página?';

  @override
  String get clearPageConfirmMessage =>
      'Você pode trazer tudo de volta com Desfazer.';

  @override
  String get pageClearedNotice => 'Página limpa';

  @override
  String elementsDeletedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos excluídos',
      one: '1 elemento excluído',
    );
    return '$_temp0';
  }

  @override
  String get cmd_page_goToLinked => 'Ir para a página vinculada';

  @override
  String get cmd_page_next => 'Próxima página';

  @override
  String get cmd_page_previous => 'Página anterior';

  @override
  String get cmd_layer_add => 'Adicionar camada';

  @override
  String get cmd_page_setBackground => 'Fundo da página';

  @override
  String get cmd_page_setGrid => 'Estilo da grade';

  @override
  String get cmd_page_setGridSize => 'Tamanho da grade';

  @override
  String get cmd_page_duplicate => 'Duplicar página';

  @override
  String get cmd_page_move => 'Mover página';

  @override
  String get cmd_page_rename => 'Renomear página';

  @override
  String get cmd_page_setTitle => 'Título da página';

  @override
  String get pageDeletedNotice => 'Página excluída';

  @override
  String get findHint => 'Buscar neste documento';

  @override
  String get findPrevious => 'Resultado anterior';

  @override
  String get findNext => 'Próximo resultado';

  @override
  String get findClose => 'Fechar busca';

  @override
  String get findNone => 'Sem resultados';

  @override
  String get findSkipsHandwriting => 'A escrita à mão não é pesquisada.';

  @override
  String get findMayMissHandwriting =>
      'Parte da escrita à mão pode não ter sido reconhecida.';

  @override
  String findInPageTitle(int number) {
    return 'No título da página $number';
  }

  @override
  String get findReading => 'Buscando nas páginas…';

  @override
  String findMatchOf(int current, int count) {
    return 'Resultado $current de $count';
  }

  @override
  String get cmd_page_setPaper => 'Trocar papel';

  @override
  String get cmd_page_goTo => 'Ir para a página';

  @override
  String get cmd_view_fitWidth => 'Ajustar à largura';

  @override
  String get cmd_view_fitPage => 'Mostrar a folha inteira';

  @override
  String get library_basic => 'Formas básicas';

  @override
  String get library_note => 'Notas adesivas';

  @override
  String get library_flow => 'Fluxograma';

  @override
  String get library_uml => 'UML';

  @override
  String get library_er => 'Entidade-relacionamento';

  @override
  String get library_net => 'Rede e infraestrutura';

  @override
  String get library_c4 => 'Modelo C4';

  @override
  String get shape_basic_rect => 'Retângulo';

  @override
  String get shape_basic_roundRect => 'Retângulo arredondado';

  @override
  String get shape_basic_ellipse => 'Elipse';

  @override
  String get shape_basic_triangle => 'Triângulo';

  @override
  String get shape_basic_rightTriangle => 'Triângulo retângulo';

  @override
  String get shape_basic_diamond => 'Losango';

  @override
  String get shape_basic_parallelogram => 'Paralelogramo';

  @override
  String get shape_basic_trapezoid => 'Trapézio';

  @override
  String get shape_basic_pentagon => 'Pentágono';

  @override
  String get shape_basic_hexagon => 'Hexágono';

  @override
  String get shape_basic_octagon => 'Octógono';

  @override
  String get shape_basic_star => 'Estrela';

  @override
  String get shape_basic_arrow => 'Seta em bloco';

  @override
  String get shape_basic_doubleArrow => 'Seta dupla';

  @override
  String get shape_basic_chevron => 'Divisa';

  @override
  String get shape_basic_cross => 'Cruz';

  @override
  String get shape_basic_callout => 'Balão de fala';

  @override
  String get shape_basic_cloud => 'Nuvem';

  @override
  String get shape_basic_cylinder => 'Cilindro';

  @override
  String get shape_basic_cube => 'Cubo';

  @override
  String get shape_basic_bracketLeft => 'Colchete esquerdo';

  @override
  String get shape_basic_bracketRight => 'Colchete direito';

  @override
  String get shape_basic_braceLeft => 'Chave esquerda';

  @override
  String get shape_basic_braceRight => 'Chave direita';

  @override
  String get shape_basic_text => 'Texto';

  @override
  String get shape_note_sticky => 'Nota adesiva';

  @override
  String get shape_flow_process => 'Processo';

  @override
  String get shape_flow_decision => 'Decisão';

  @override
  String get shape_flow_terminator => 'Terminador';

  @override
  String get shape_flow_data => 'Dados';

  @override
  String get shape_flow_document => 'Documento';

  @override
  String get shape_flow_multiDocument => 'Vários documentos';

  @override
  String get shape_flow_predefinedProcess => 'Processo predefinido';

  @override
  String get shape_flow_manualInput => 'Entrada manual';

  @override
  String get shape_flow_preparation => 'Preparação';

  @override
  String get shape_flow_database => 'Banco de dados';

  @override
  String get shape_flow_storedData => 'Dados armazenados';

  @override
  String get shape_flow_internalStorage => 'Armazenamento interno';

  @override
  String get shape_flow_display => 'Exibição';

  @override
  String get shape_flow_delay => 'Espera';

  @override
  String get shape_flow_manualOperation => 'Operação manual';

  @override
  String get shape_flow_connector => 'Conector';

  @override
  String get shape_flow_offPage => 'Conector fora da página';

  @override
  String get shape_flow_merge => 'Mesclar';

  @override
  String get shape_flow_or => 'Ou';

  @override
  String get shape_flow_summing => 'Junção de soma';

  @override
  String get shape_flow_card => 'Cartão';

  @override
  String get shape_flow_annotation => 'Anotação';

  @override
  String get shape_uml_class => 'Classe';

  @override
  String get shape_uml_interface => 'Interface';

  @override
  String get shape_uml_package => 'Pacote';

  @override
  String get shape_uml_note => 'Nota';

  @override
  String get shape_uml_actor => 'Ator';

  @override
  String get shape_uml_useCase => 'Caso de uso';

  @override
  String get shape_uml_component => 'Componente';

  @override
  String get shape_uml_node => 'Nó';

  @override
  String get shape_uml_artifact => 'Artefato';

  @override
  String get shape_uml_object => 'Objeto';

  @override
  String get shape_uml_lifeline => 'Linha de vida';

  @override
  String get shape_uml_activation => 'Ativação';

  @override
  String get shape_uml_state => 'Estado';

  @override
  String get shape_uml_initial => 'Estado inicial';

  @override
  String get shape_uml_final => 'Estado final';

  @override
  String get shape_uml_choice => 'Escolha';

  @override
  String get shape_uml_fork => 'Bifurcação / junção';

  @override
  String get shape_uml_frame => 'Quadro (frame)';

  @override
  String get shape_uml_boundary => 'Fronteira';

  @override
  String get shape_uml_control => 'Controle';

  @override
  String get shape_uml_entity => 'Entidade';

  @override
  String get shape_uml_providedInterface => 'Interface fornecida';

  @override
  String get shape_uml_requiredInterface => 'Interface requerida';

  @override
  String get shape_er_entity => 'Entidade';

  @override
  String get shape_er_weakEntity => 'Entidade fraca';

  @override
  String get shape_er_attribute => 'Atributo';

  @override
  String get shape_er_keyAttribute => 'Atributo-chave';

  @override
  String get shape_er_relationship => 'Relacionamento';

  @override
  String get shape_er_weakRelationship => 'Relacionamento fraco';

  @override
  String get shape_er_associativeEntity => 'Entidade associativa';

  @override
  String get shape_er_multivaluedAttribute => 'Atributo multivalorado';

  @override
  String get shape_er_derivedAttribute => 'Atributo derivado';

  @override
  String get shape_er_specialization => 'Especialização';

  @override
  String get shape_er_constraint => 'Disjunção ou sobreposição';

  @override
  String get shape_net_server => 'Servidor';

  @override
  String get shape_net_database => 'Banco de dados';

  @override
  String get shape_net_client => 'Computador';

  @override
  String get shape_net_laptop => 'Notebook';

  @override
  String get shape_net_mobile => 'Celular';

  @override
  String get shape_net_tablet => 'Tablet';

  @override
  String get shape_net_browser => 'Navegador';

  @override
  String get shape_net_user => 'Usuário';

  @override
  String get shape_net_users => 'Usuários';

  @override
  String get shape_net_cloud => 'Nuvem';

  @override
  String get shape_net_internet => 'Internet';

  @override
  String get shape_net_router => 'Roteador';

  @override
  String get shape_net_switch => 'Switch';

  @override
  String get shape_net_firewall => 'Firewall';

  @override
  String get shape_net_loadBalancer => 'Balanceador de carga';

  @override
  String get shape_net_gateway => 'Gateway de API';

  @override
  String get shape_net_queue => 'Fila';

  @override
  String get shape_net_storage => 'Bucket de armazenamento';

  @override
  String get shape_net_cache => 'Cache';

  @override
  String get shape_net_function => 'Função';

  @override
  String get shape_net_container => 'Contêiner';

  @override
  String get shape_net_service => 'Serviço';

  @override
  String get shape_net_cdn => 'CDN';

  @override
  String get shape_net_dns => 'DNS';

  @override
  String get shape_net_vm => 'Máquina virtual';

  @override
  String get shape_net_zone => 'Zona';

  @override
  String get shape_c4_person => 'Pessoa';

  @override
  String get shape_c4_system => 'Sistema de software';

  @override
  String get shape_c4_externalSystem => 'Sistema externo';

  @override
  String get shape_c4_container => 'Contêiner';

  @override
  String get shape_c4_component => 'Componente';

  @override
  String get shape_c4_database => 'Banco de dados';

  @override
  String get shape_c4_boundary => 'Limite';

  @override
  String get sheetHandleLabel =>
      'Arraste para redimensionar ou para baixo para fechar';

  @override
  String get insertLabel => 'Inserir';

  @override
  String get insertShapeLabel => 'Forma…';

  @override
  String get insertPhotosLabel => 'Fotos';

  @override
  String get insertPictureFileLabel => 'Imagem dos arquivos…';

  @override
  String get insertCameraLabel => 'Tirar foto';

  @override
  String get backLabel => 'Voltar';

  @override
  String get formatTitle => 'Formato';

  @override
  String get styleClipboardLabel => 'Copiar e colar estilo';

  @override
  String get doneLabel => 'OK';

  @override
  String get pagesAndLayersLabel => 'Páginas e camadas';

  @override
  String get drawWithFingerLabel => 'Desenhar com o dedo';

  @override
  String get restHandLabel => 'Apoiar a mão';

  @override
  String get restHandDetail => 'Para mover a página, escolha antes Selecionar.';

  @override
  String get cmd_edit_pasteHere => 'Colar aqui';

  @override
  String get cmd_view_zoomTo50 => 'Zoom em 50%';

  @override
  String get cmd_view_zoomTo200 => 'Zoom em 200%';

  @override
  String get cmd_edit_selectSameKind => 'Selecionar todos deste tipo';

  @override
  String get cmd_edit_addLink => 'Adicionar link…';

  @override
  String get cmd_edit_openLink => 'Abrir link…';

  @override
  String get cmd_tool_lasso => 'Laço';

  @override
  String get moreShapes => 'Mais formas…';

  @override
  String get moreShapesTooltip =>
      'Adicionar bibliotecas de ícones e ver todas as bibliotecas';

  @override
  String addIconsOf(String name) {
    return 'Adicionar ícones $name';
  }

  @override
  String get library_custom => 'Minhas formas';

  @override
  String get myShapesEmpty =>
      'Suas próprias formas, desenhadas pela IA ou enviadas por você, aparecem aqui.';

  @override
  String get myShapesCreateWithAi => 'Criar forma com IA';

  @override
  String get myShapesUpload => 'Enviar forma…';

  @override
  String get myShapesManage => 'Renomear ou remover…';

  @override
  String get libraryGroupGeneral => 'Geral';

  @override
  String get libraryGroupSoftware => 'Software';

  @override
  String get libraryGroupNetwork => 'Rede';

  @override
  String get libraryGroupCloud => 'Nuvem';

  @override
  String get paper_blank => 'Em branco';

  @override
  String get paper_dots => 'Pontilhado';

  @override
  String get paper_grid_small => 'Quadriculado pequeno';

  @override
  String get paper_grid_large => 'Quadriculado grande';

  @override
  String get paper_ruled_narrow => 'Pauta estreita';

  @override
  String get paper_ruled_wide => 'Pauta larga';

  @override
  String get paper_cornell => 'Método Cornell';

  @override
  String get paper_legal => 'Bloco amarelo';

  @override
  String get paper_column_one => 'Pautado com margem';

  @override
  String get paper_column_two => 'Duas colunas';

  @override
  String get paper_todo => 'Lista de tarefas';

  @override
  String get paper_day => 'Dia';

  @override
  String get paper_week => 'Semana';

  @override
  String get paper_month => 'Mês';

  @override
  String get paper_engineering => 'Milimetrado';

  @override
  String get paper_isometric => 'Isométrico';

  @override
  String get paper_hex => 'Hexágonos';

  @override
  String get paper_music_staff => 'Pauta musical';

  @override
  String get paper_music_tab => 'Tablatura';

  @override
  String get paper_music_staffTab => 'Pauta e tablatura';

  @override
  String get paperGroup_basic => 'Básicos';

  @override
  String get paperGroup_writing => 'Escrita';

  @override
  String get paperGroup_planner => 'Planners';

  @override
  String get paperGroup_technical => 'Técnicos';

  @override
  String get paperGroup_music => 'Música';

  @override
  String get paperColor_white => 'Branco';

  @override
  String get paperColor_cream => 'Creme';

  @override
  String get paperColor_yellow => 'Amarelo';

  @override
  String get paperColor_dark => 'Escuro';

  @override
  String get paperSize_a4 => 'A4';

  @override
  String get paperSize_letter => 'Carta';

  @override
  String get paperSize_a5 => 'A5';

  @override
  String get paperSize_pocket => 'Celular';

  @override
  String get cover_plain => 'Lisa';

  @override
  String get cover_linen => 'Linho';

  @override
  String get cover_ribbon => 'Fita';

  @override
  String get cover_marble => 'Mármore';

  @override
  String get cover_bands => 'Listras';

  @override
  String get cover_circles => 'Círculos';

  @override
  String get cover_sunrise => 'Nascer do sol';

  @override
  String get cover_mountains => 'Montanhas';

  @override
  String get cover_tiles => 'Azulejos';

  @override
  String get cover_terrazzo => 'Granilite';

  @override
  String get cover_waves => 'Ondas';

  @override
  String get cover_constellation => 'Constelação';

  @override
  String get cover_halftone => 'Pontos';

  @override
  String get cover_chevron => 'Zigue-zague';

  @override
  String get coverGroup_plain => 'Lisas';

  @override
  String get coverGroup_geometric => 'Geométricas';

  @override
  String get coverGroup_pattern => 'Estampas';

  @override
  String get notebookNewTitle => 'Novo caderno';

  @override
  String get notebookNameLabel => 'Nome';

  @override
  String get notebookCoverTab => 'Capa';

  @override
  String get notebookPaperTab => 'Papel';

  @override
  String get notebookCreate => 'Criar';

  @override
  String get notebookNoCover => 'Sem capa';

  @override
  String get notebookColorLabel => 'Cor';

  @override
  String get notebookSizeLabel => 'Tamanho';

  @override
  String get notebookOrientationLabel => 'Orientação';

  @override
  String get notebookPortrait => 'Retrato';

  @override
  String get notebookLandscape => 'Paisagem';

  @override
  String get notebookPaperColorLabel => 'Cor do papel';

  @override
  String get notebookPreviewLabel => 'Prévia da capa e da primeira página';

  @override
  String get notebookLikeThisPage => 'Igual a esta página';

  @override
  String get addPageFromPdf => 'De um PDF';

  @override
  String get addPageFromPhotos => 'De fotos';

  @override
  String get notebookPagesTitle => 'Páginas';

  @override
  String get notebookContentsTab => 'Sumário';

  @override
  String notebookPageCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String notebookPageOf(int index, int count) {
    return 'Página $index de $count';
  }

  @override
  String notebookPageNumber(int number) {
    return 'Página $number';
  }

  @override
  String get notebookCurrentPage => 'Página atual';

  @override
  String get notebookPageMenuLabel => 'Opções da página';

  @override
  String get notebookPageTitleHint =>
      'Aparece na lista de páginas e é encontrado pela busca. Deixe vazio para removê-lo.';

  @override
  String get notebookMoveEarlier => 'Mover para antes';

  @override
  String get notebookMoveLater => 'Mover para depois';

  @override
  String get notebookReorderHint => 'Arraste para reordenar';

  @override
  String get cancelLabel => 'Cancelar';

  @override
  String get okLabel => 'OK';

  @override
  String get searchHint => 'Buscar';

  @override
  String get clearTextLabel => 'Limpar texto';

  @override
  String get dismissNoticeLabel => 'Dispensar';

  @override
  String get libraryFilterAll => 'Todas';

  @override
  String get libraryGroupBusiness => 'Negócios';

  @override
  String get libraryGroupEngineering => 'Engenharia';

  @override
  String get libraryGroupDesign => 'Design';

  @override
  String get library_bpmn => 'BPMN';

  @override
  String get library_ui => 'Wireframes';

  @override
  String get library_elec => 'Elétrica';

  @override
  String get library_logic => 'Portas lógicas';

  @override
  String get library_pid => 'Processos (P&ID)';

  @override
  String get library_plan => 'Planta baixa';

  @override
  String get shape_bpmn_startEvent => 'Evento de início';

  @override
  String get shape_bpmn_startMessage => 'Início por mensagem';

  @override
  String get shape_bpmn_startTimer => 'Início por temporizador';

  @override
  String get shape_bpmn_startError => 'Início por erro';

  @override
  String get shape_bpmn_intermediateEvent => 'Evento intermediário';

  @override
  String get shape_bpmn_intermediateMessageCatch => 'Recebimento de mensagem';

  @override
  String get shape_bpmn_intermediateMessageThrow => 'Envio de mensagem';

  @override
  String get shape_bpmn_intermediateTimer => 'Evento de temporizador';

  @override
  String get shape_bpmn_intermediateError => 'Evento de borda de erro';

  @override
  String get shape_bpmn_endEvent => 'Evento de fim';

  @override
  String get shape_bpmn_endMessage => 'Fim com mensagem';

  @override
  String get shape_bpmn_endError => 'Fim com erro';

  @override
  String get shape_bpmn_task => 'Tarefa';

  @override
  String get shape_bpmn_userTask => 'Tarefa de usuário';

  @override
  String get shape_bpmn_serviceTask => 'Tarefa de serviço';

  @override
  String get shape_bpmn_subProcess => 'Subprocesso';

  @override
  String get shape_bpmn_exclusiveGateway => 'Gateway exclusivo';

  @override
  String get shape_bpmn_parallelGateway => 'Gateway paralelo';

  @override
  String get shape_bpmn_inclusiveGateway => 'Gateway inclusivo';

  @override
  String get shape_bpmn_eventGateway => 'Gateway baseado em eventos';

  @override
  String get shape_bpmn_dataObject => 'Objeto de dados';

  @override
  String get shape_bpmn_dataStore => 'Depósito de dados';

  @override
  String get shape_bpmn_pool => 'Piscina';

  @override
  String get shape_bpmn_lane => 'Raia';

  @override
  String get shape_bpmn_annotation => 'Anotação de texto';

  @override
  String get shape_ui_phone => 'Celular';

  @override
  String get shape_ui_browser => 'Janela do navegador';

  @override
  String get shape_ui_card => 'Cartão';

  @override
  String get shape_ui_modal => 'Janela modal';

  @override
  String get shape_ui_button => 'Botão';

  @override
  String get shape_ui_textField => 'Campo de texto';

  @override
  String get shape_ui_dropdown => 'Lista suspensa';

  @override
  String get shape_ui_checkbox => 'Caixa de seleção';

  @override
  String get shape_ui_radio => 'Botão de opção';

  @override
  String get shape_ui_toggle => 'Interruptor';

  @override
  String get shape_ui_slider => 'Controle deslizante';

  @override
  String get shape_ui_image => 'Imagem';

  @override
  String get shape_ui_icon => 'Ícone';

  @override
  String get shape_ui_navBar => 'Barra de navegação';

  @override
  String get shape_ui_tabBar => 'Barra de abas';

  @override
  String get shape_ui_listItem => 'Item de lista';

  @override
  String get shape_elec_resistor => 'Resistor';

  @override
  String get shape_elec_resistorAnsi => 'Resistor (ANSI)';

  @override
  String get shape_elec_variableResistor => 'Resistor variável';

  @override
  String get shape_elec_capacitor => 'Capacitor';

  @override
  String get shape_elec_capacitorPolarized => 'Capacitor polarizado';

  @override
  String get shape_elec_inductor => 'Indutor';

  @override
  String get shape_elec_diode => 'Diodo';

  @override
  String get shape_elec_led => 'LED';

  @override
  String get shape_elec_zener => 'Diodo Zener';

  @override
  String get shape_elec_npn => 'Transistor NPN';

  @override
  String get shape_elec_pnp => 'Transistor PNP';

  @override
  String get shape_elec_nmos => 'MOSFET canal N';

  @override
  String get shape_elec_pmos => 'MOSFET canal P';

  @override
  String get shape_elec_opAmp => 'Amplificador operacional';

  @override
  String get shape_elec_ground => 'Terra';

  @override
  String get shape_elec_chassisGround => 'Massa (chassi)';

  @override
  String get shape_elec_battery => 'Bateria';

  @override
  String get shape_elec_dcSource => 'Fonte de tensão CC';

  @override
  String get shape_elec_acSource => 'Fonte CA';

  @override
  String get shape_elec_currentSource => 'Fonte de corrente';

  @override
  String get shape_elec_dependentVoltage => 'Fonte de tensão dependente';

  @override
  String get shape_elec_dependentCurrent => 'Fonte de corrente dependente';

  @override
  String get shape_elec_voltmeter => 'Voltímetro';

  @override
  String get shape_elec_ammeter => 'Amperímetro';

  @override
  String get shape_elec_switch => 'Interruptor (SPST)';

  @override
  String get shape_elec_pushButton => 'Botão de pressão';

  @override
  String get shape_elec_fuse => 'Fusível';

  @override
  String get shape_elec_lamp => 'Lâmpada';

  @override
  String get shape_elec_motor => 'Motor';

  @override
  String get shape_elec_transformer => 'Transformador';

  @override
  String get shape_elec_speaker => 'Alto-falante';

  @override
  String get shape_elec_microphone => 'Microfone';

  @override
  String get shape_elec_antenna => 'Antena';

  @override
  String get shape_elec_junction => 'Junção';

  @override
  String get shape_elec_terminal => 'Terminal';

  @override
  String get shape_logic_and => 'Porta AND (E)';

  @override
  String get shape_logic_or => 'Porta OR (OU)';

  @override
  String get shape_logic_not => 'Porta NOT (NÃO)';

  @override
  String get shape_logic_nand => 'Porta NAND';

  @override
  String get shape_logic_nor => 'Porta NOR';

  @override
  String get shape_logic_xor => 'Porta XOR';

  @override
  String get shape_logic_xnor => 'Porta XNOR';

  @override
  String get shape_logic_buffer => 'Buffer';

  @override
  String get shape_logic_dFlipFlop => 'Flip-flop D';

  @override
  String get shape_logic_jkFlipFlop => 'Flip-flop JK';

  @override
  String get shape_logic_mux2 => 'Multiplexador 2:1';

  @override
  String get shape_logic_decoder => 'Decodificador';

  @override
  String get shape_logic_clock => 'Fonte de clock';

  @override
  String get shape_logic_inputPin => 'Pino de entrada';

  @override
  String get shape_logic_outputPin => 'Pino de saída';

  @override
  String get shape_pid_tank => 'Tanque';

  @override
  String get shape_pid_verticalDrum => 'Vaso vertical';

  @override
  String get shape_pid_horizontalDrum => 'Vaso horizontal';

  @override
  String get shape_pid_column => 'Coluna';

  @override
  String get shape_pid_centrifugalPump => 'Bomba centrífuga';

  @override
  String get shape_pid_compressor => 'Compressor';

  @override
  String get shape_pid_heatExchanger => 'Trocador de calor casco e tubos';

  @override
  String get shape_pid_filter => 'Filtro';

  @override
  String get shape_pid_agitator => 'Misturador / agitador';

  @override
  String get shape_pid_gateValve => 'Válvula gaveta';

  @override
  String get shape_pid_globeValve => 'Válvula globo';

  @override
  String get shape_pid_checkValve => 'Válvula de retenção';

  @override
  String get shape_pid_ballValve => 'Válvula esfera';

  @override
  String get shape_pid_controlValve => 'Válvula de controle';

  @override
  String get shape_pid_reliefValve => 'Válvula de alívio';

  @override
  String get shape_pid_instrumentField => 'Instrumento de campo';

  @override
  String get shape_pid_instrumentPanel => 'Instrumento de painel';

  @override
  String get shape_pid_instrumentDcs => 'Função no SDCD';

  @override
  String get shape_plan_wall => 'Parede';

  @override
  String get shape_plan_column => 'Pilar';

  @override
  String get shape_plan_door => 'Porta';

  @override
  String get shape_plan_doubleDoor => 'Porta dupla';

  @override
  String get shape_plan_slidingDoor => 'Porta de correr';

  @override
  String get shape_plan_window => 'Janela';

  @override
  String get shape_plan_stairs => 'Escada';

  @override
  String get shape_plan_table => 'Mesa';

  @override
  String get shape_plan_chair => 'Cadeira';

  @override
  String get shape_plan_bed => 'Cama';

  @override
  String get shape_plan_sofa => 'Sofá';

  @override
  String get shape_plan_toilet => 'Vaso sanitário';

  @override
  String get shape_plan_sink => 'Pia';

  @override
  String get shape_plan_bathtub => 'Banheira';

  @override
  String get shape_plan_counter => 'Bancada de cozinha';

  @override
  String get shape_plan_dimension => 'Linha de cota';

  @override
  String notebookPageAdded(int number) {
    return 'Página $number adicionada';
  }

  @override
  String get allInkColorsLabel => 'Todas as cores';

  @override
  String get presentLeaveLabel => 'Sair';

  @override
  String get presentLeaveTooltip => 'Parar de apresentar';

  @override
  String get presentShowAll => 'Mostrar tudo';

  @override
  String get presentPointerLabel => 'Ponteiro';

  @override
  String get savedPensLabel => 'Canetas salvas';

  @override
  String get savePenLabel => 'Salvar esta caneta';

  @override
  String get savedPensFullLabel => 'Remova uma para salvar outra.';

  @override
  String savedPenName(String brush, String size) {
    return '$brush $size';
  }

  @override
  String removeSavedPenLabel(String pen) {
    return 'Remover $pen';
  }

  @override
  String get customColorLabel => 'Cor personalizada';

  @override
  String get colorHueLabel => 'Matiz';

  @override
  String get colorShadeLabel => 'Saturação e brilho';

  @override
  String get colorCodeLabel => 'Código da cor';

  @override
  String get useColorLabel => 'Usar';

  @override
  String get eraserSmallLabel => 'Borracha pequena';

  @override
  String get eraserMediumLabel => 'Borracha média';

  @override
  String get eraserLargeLabel => 'Borracha grande';

  @override
  String get eraserModeLabel => 'O que apaga';

  @override
  String get eraserPartLabel => 'Só o que toca';

  @override
  String get eraserWholeLabel => 'Traços inteiros';

  @override
  String get eraserHighlighterLabel => 'Só marca-texto';

  @override
  String get cmd_tool_wire => 'Fio';

  @override
  String get writingBoxLabel => 'Caixa de escrita';

  @override
  String get writingBoxDetail => 'Escreva grande, fica pequeno';

  @override
  String get writingBoxCloseLabel => 'Fechar a caixa de escrita';

  @override
  String get writingBackLabel => 'Mover para a esquerda';

  @override
  String get writingForwardLabel => 'Mover para a direita';

  @override
  String get writingPreviousLineLabel => 'Linha anterior';

  @override
  String get writingNextLineLabel => 'Próxima linha';

  @override
  String get writingMoveLabel => 'Mover a caixa de escrita';
}
