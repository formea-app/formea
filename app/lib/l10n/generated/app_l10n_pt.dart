// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppL10nPt extends AppL10n {
  AppL10nPt([String locale = 'pt']) : super(locale);

  @override
  String get homeBoardHint => 'Notas adesivas';

  @override
  String get homeDiagramHint => 'Fluxogramas, UML';

  @override
  String get homeSketchHint => 'Desenho livre';

  @override
  String get homeNotebookHint => 'Notas à mão';

  @override
  String get homeTemplates => 'Comece com um modelo';

  @override
  String get homeRecent => 'Recentes';

  @override
  String get homeFavorites => 'Favoritos';

  @override
  String get homeTrash => 'Lixeira';

  @override
  String get homeEmpty =>
      'Escolha um cartão acima para criar seu primeiro documento.';

  @override
  String get homeSearch => 'Buscar documentos';

  @override
  String homeNoMatch(String query) {
    return 'Nada encontrado para “$query”.';
  }

  @override
  String get homeInside => 'Dentro dos seus documentos';

  @override
  String get homeInsideReading => 'Buscando dentro dos seus documentos…';

  @override
  String get homeInsideHandwriting => 'Ainda lendo a escrita à mão…';

  @override
  String homeInsideMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count páginas',
      one: 'Mais 1 página',
    );
    return '$_temp0';
  }

  @override
  String homeTrashNote(int days) {
    return 'Os documentos na lixeira são excluídos após $days dias.';
  }

  @override
  String get homeTrashEmpty => 'A lixeira está vazia.';

  @override
  String get homeBack => 'Voltar aos documentos';

  @override
  String get homeQuickPage => 'Página rápida';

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
    return 'Crie algo agora e vai direto para $name.';
  }

  @override
  String get homeSubjects => 'Matérias';

  @override
  String get homeAllDocuments => 'Tudo';

  @override
  String get subjectAdd => 'Nova matéria';

  @override
  String get subjectNewTitle => 'Nova matéria';

  @override
  String get subjectEditTitle => 'Editar matéria';

  @override
  String get subjectNameLabel => 'Nome';

  @override
  String get subjectNameHint => 'Matemática, História, Química…';

  @override
  String get subjectColorLabel => 'Cor';

  @override
  String get subjectIconLabel => 'Ícone';

  @override
  String get subjectCreate => 'Adicionar';

  @override
  String get subjectSave => 'Salvar';

  @override
  String get subjectRename => 'Renomear…';

  @override
  String get subjectRecolor => 'Mudar cor…';

  @override
  String get subjectChangeIcon => 'Mudar ícone…';

  @override
  String get subjectDelete => 'Excluir matéria…';

  @override
  String subjectDeleteTitle(String name) {
    return 'Excluir “$name”?';
  }

  @override
  String get subjectDeleteBody =>
      'Os documentos dela são mantidos e continuam em Tudo.';

  @override
  String get subjectDeleteAction => 'Excluir';

  @override
  String get subjectIconBook => 'Leitura';

  @override
  String get subjectIconCalculator => 'Matemática';

  @override
  String get subjectIconFlask => 'Química';

  @override
  String get subjectIconAtom => 'Física';

  @override
  String get subjectIconLeaf => 'Biologia';

  @override
  String get subjectIconGlobe => 'Geografia';

  @override
  String get subjectIconLandmark => 'História';

  @override
  String get subjectIconLanguages => 'Idiomas';

  @override
  String get subjectIconPalette => 'Arte';

  @override
  String get subjectIconMusic => 'Música';

  @override
  String get subjectIconCode => 'Computação';

  @override
  String get subjectIconDumbbell => 'Esporte';

  @override
  String get entryMoveToSubject => 'Mover para matéria';

  @override
  String get entryNoSubject => 'Sem matéria';

  @override
  String get entryNewSubject => 'Nova matéria…';

  @override
  String get entryOpen => 'Abrir';

  @override
  String get entryRename => 'Renomear…';

  @override
  String get entryDuplicate => 'Duplicar';

  @override
  String get entryFavorite => 'Adicionar aos favoritos';

  @override
  String get entryUnfavorite => 'Remover dos favoritos';

  @override
  String get entryTrash => 'Mover para a lixeira';

  @override
  String get entryRestore => 'Restaurar';

  @override
  String get entryDelete => 'Excluir para sempre';

  @override
  String get entryActions => 'Mais ações';

  @override
  String get editedJustNow => 'Editado agora há pouco';

  @override
  String editedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count minutos',
      one: 'há 1 minuto',
    );
    return 'Editado $_temp0';
  }

  @override
  String editedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count horas',
      one: 'há 1 hora',
    );
    return 'Editado $_temp0';
  }

  @override
  String get editedYesterday => 'Editado ontem';

  @override
  String editedOn(String date) {
    return 'Editado em $date';
  }

  @override
  String get untitled => 'Sem título';

  @override
  String copyOf(String title) {
    return '$title (cópia)';
  }

  @override
  String get defaultPageName => 'Página 1';

  @override
  String get defaultLayerName => 'Camada 1';

  @override
  String get cmdNew => 'Novo';

  @override
  String get cmdOpen => 'Abrir…';

  @override
  String get cmdSave => 'Salvar';

  @override
  String get cmdSaveAs => 'Salvar como…';

  @override
  String get cmdClose => 'Fechar';

  @override
  String get cmdImportDrawio => 'Importar draw.io…';

  @override
  String get cmdImportPdf => 'Importar PDF…';

  @override
  String get cmdVersions => 'Versões anteriores';

  @override
  String get versionsEmpty =>
      'As versões anteriores deste documento aparecem aqui conforme você trabalha.';

  @override
  String get versionsFooter =>
      'Guardadas só neste dispositivo. Quando falta espaço, as mais antigas saem primeiro.';

  @override
  String versionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '1 página',
    );
    return '$_temp0';
  }

  @override
  String get versionRestoreMessage =>
      'Ao voltar, o documento como está agora fica nesta lista.';

  @override
  String get versionRestore => 'Voltar a esta versão';

  @override
  String get versionOpenCopy => 'Abrir como cópia';

  @override
  String get versionFailed =>
      'Não foi possível abrir essa versão. O documento não mudou.';

  @override
  String get cmdFind => 'Buscar…';

  @override
  String get cmdPresent => 'Apresentar';

  @override
  String importedPageName(int number) {
    return 'Página $number';
  }

  @override
  String get cmdInsertImage => 'Imagem…';

  @override
  String get cmdHome => 'Início';

  @override
  String get cmdSettings => 'Ajustes…';

  @override
  String cmdAbout(String appName) {
    return 'Sobre o $appName';
  }

  @override
  String get menuFile => 'Arquivo';

  @override
  String get menuEdit => 'Editar';

  @override
  String get menuInsert => 'Inserir';

  @override
  String get menuArrange => 'Organizar';

  @override
  String get menuView => 'Visualizar';

  @override
  String get menuWindow => 'Janela';

  @override
  String get menuHelp => 'Ajuda';

  @override
  String get menuOpenRecent => 'Abrir recente';

  @override
  String get menuNoRecent => 'Nenhum arquivo recente';

  @override
  String get menuExport => 'Exportar';

  @override
  String get exportEditable => 'Editável no Formea';

  @override
  String get exportEditableDetail =>
      'Guarda também o documento dentro da imagem, até o que está coberto.';

  @override
  String get exportDrawioDetail =>
      'Todas as páginas, para continuar editando lá. A escrita à mão vai como imagem.';

  @override
  String get menuButton => 'Menu';

  @override
  String tabClose(String title) {
    return 'Fechar $title';
  }

  @override
  String get tabUnsaved => 'Ainda não salvo';

  @override
  String get statusSaving => 'Salvando…';

  @override
  String bannerSaveFailed(String title) {
    return 'Não foi possível salvar “$title”. Suas alterações continuam aqui.';
  }

  @override
  String get bannerRetry => 'Tentar de novo';

  @override
  String get bannerSaveCopy => 'Salvar uma cópia…';

  @override
  String get renameTitle => 'Renomear';

  @override
  String get renameLabel => 'Título';

  @override
  String get renameConfirm => 'Renomear';

  @override
  String get dialogCancel => 'Cancelar';

  @override
  String get deleteForeverTitle => 'Excluir para sempre?';

  @override
  String deleteForeverBody(String name) {
    return '“$name” será excluído e não poderá ser recuperado.';
  }

  @override
  String get deleteForeverAction => 'Excluir';

  @override
  String get importTitle => 'Importar um arquivo draw.io?';

  @override
  String importBody(String name) {
    return '“$name” é um diagrama do draw.io. Importar como um novo documento?';
  }

  @override
  String get importAction => 'Importar';

  @override
  String get importWarningsTitle => 'Importado com diferenças';

  @override
  String get importKeptNote =>
      'O que você não mudar volta para o draw.io como estava, até o que não aparece aqui.';

  @override
  String get importWarningsIntro =>
      'Algumas coisas ficaram diferentes do original:';

  @override
  String get importWarningsOk => 'OK';

  @override
  String importSummaryTitle(int imported, int total) {
    return '$imported de $total arquivos importados';
  }

  @override
  String get importSummaryWhere =>
      'O que foi importado está na sua biblioteca.';

  @override
  String get warnUnknownShape =>
      'Formas sem equivalente, desenhadas como retângulos';

  @override
  String get warnApproximatedShape =>
      'Formas desenhadas com o equivalente mais próximo';

  @override
  String get warnUnsupportedStyle =>
      'Ajustes de estilo que foram simplificados';

  @override
  String get warnUnsupportedArrow =>
      'Pontas de seta trocadas pela mais parecida';

  @override
  String get warnUnresolvedEndpoint =>
      'Pontas de conectores que ficaram soltas';

  @override
  String get warnDroppedLink =>
      'Links que não são endereços da web e não abrem aqui';

  @override
  String get warnExternalImage =>
      'Imagens da web, mantidas como espaço reservado';

  @override
  String get warnUnreadableImage => 'Imagens que não puderam ser lidas';

  @override
  String get warnMisplacedCell => 'Elementos movidos para a primeira camada';

  @override
  String get warnDroppedContent => 'Conteúdo que não aparece aqui';

  @override
  String get warnHiddenContent =>
      'Ocultos no original: continuam ocultos, mas vão nas cópias que você enviar';

  @override
  String get warnUnreadablePage =>
      'Páginas que não puderam ser lidas, importadas vazias';

  @override
  String openLinkTitle(String site) {
    return 'Abrir $site no navegador?';
  }

  @override
  String get openLinkAction => 'Abrir';

  @override
  String get warnMissingIcons =>
      'Ícones mostrados como caixas até você adicionar a biblioteca deles';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get themeSystem => 'Igual ao sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystem => 'Igual ao sistema';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get settingsNewDocuments => 'Novos documentos começam como';

  @override
  String get settingsPen => 'Desenhar só com a caneta';

  @override
  String get settingsPenHint =>
      'Quando você usa uma caneta, os dedos movem o quadro e selecionam em vez de desenhar.';

  @override
  String get settingsRest => 'Apoiar a mão ao escrever';

  @override
  String get settingsRestHint =>
      'Para o dedo ou uma caneta sem bateria. Com a caneta ou a borracha na mão só conta um toque, então você pode apoiar a mão na tela. Para mover a página, escolha antes Selecionar.';

  @override
  String get settingsHold => 'Desenhar e segurar';

  @override
  String get settingsHoldHint =>
      'Pare um instante no fim do traço e a linha ou a forma feita à mão fica reta e bem desenhada.';

  @override
  String get settingsScribble => 'Rabiscar para apagar';

  @override
  String get settingsScribbleHint =>
      'Passe a caneta de um lado para o outro sobre o que escreveu e some. O lápis e o marca-texto nunca apagam.';

  @override
  String get backupSection => 'Cópia de segurança';

  @override
  String get backupAll => 'Fazer cópia de tudo…';

  @override
  String get backupRestore => 'Restaurar uma cópia…';

  @override
  String get backupHint =>
      'Todos os seus documentos em um só arquivo, que você guarda onde quiser. Grátis e sem conta. Restaurar só adiciona: nada do que você tem aqui é substituído ou apagado. Não inclui as versões anteriores.';

  @override
  String get backupBusy => 'Em andamento…';

  @override
  String get backupDone => 'Cópia guardada';

  @override
  String backupCount(int count) {
    return 'Documentos na cópia: $count';
  }

  @override
  String backupLeftOut(int count) {
    return 'Não puderam ser lidos e não estão nela: $count';
  }

  @override
  String get restoreDone => 'Cópia restaurada';

  @override
  String restoreAdded(int count) {
    return 'Documentos adicionados: $count';
  }

  @override
  String restoreAlready(int count) {
    return 'Já estavam aqui, iguais: $count';
  }

  @override
  String restoreLeftOut(int count) {
    return 'Não puderam ser adicionados: $count';
  }

  @override
  String restoreNotABackup(String name) {
    return 'Não há documentos do Formea em “$name”.';
  }

  @override
  String get backupFailed =>
      'Não deu certo. Verifique se há espaço livre e tente de novo.';

  @override
  String get settingsDone => 'OK';

  @override
  String get aboutBody =>
      'Quadros e diagramas em uma tela sem fim. Não precisa de conta: seus documentos ficam neste dispositivo.';

  @override
  String noticeSaveFailed(String title) {
    return 'Não foi possível salvar “$title”.';
  }

  @override
  String noticeNotABoardFile(String name) {
    return '“$name” não é um documento que este app consiga abrir.';
  }

  @override
  String noticeCorruptFile(String name) {
    return '“$name” está danificado e não pôde ser aberto.';
  }

  @override
  String noticeNeedsNewerApp(String name) {
    return '“$name” foi criado em uma versão mais nova. Atualize o app para abrir.';
  }

  @override
  String noticeUnreadableFile(String name) {
    return 'Não foi possível ler “$name”. O arquivo pode ter sido movido ou excluído.';
  }

  @override
  String noticeNotDrawio(String name) {
    return '“$name” não é um diagrama do draw.io.';
  }

  @override
  String noticePictureOnly(String name) {
    return '“$name” é só uma imagem: foi salva sem o documento dentro.';
  }

  @override
  String noticeMalformedDrawio(String name) {
    return '“$name” está danificado e não pôde ser importado.';
  }

  @override
  String noticeDrawioTooLarge(String name) {
    return '“$name” é grande demais para importar.';
  }

  @override
  String noticePdfUnreadable(String name) {
    return 'Não foi possível abrir o PDF “$name”.';
  }

  @override
  String noticePdfPassword(String name) {
    return 'O PDF “$name” tem senha. Remova a senha e importe de novo.';
  }

  @override
  String noticePdfTooLarge(String name) {
    return 'O PDF “$name” é grande demais para importar.';
  }

  @override
  String get noticeExported => 'Exportado.';

  @override
  String get noticeExportFailed => 'Não foi possível exportar.';

  @override
  String get noticeUndoPartial =>
      'Algumas alterações não puderam ser desfeitas.';

  @override
  String get noticeRedoPartial =>
      'Algumas alterações não puderam ser refeitas.';

  @override
  String get noticeRestHand => 'Você pode apoiar a mão na tela ao escrever.';

  @override
  String get noticeRestHandAction => 'Ativar';

  @override
  String get presentKeepTitle => 'Manter o que você escreveu?';

  @override
  String get presentKeepVersions =>
      'Se você descartar, fica em “Versões anteriores”.';

  @override
  String get presentKeepUndo => 'Se você descartar, Desfazer traz de volta.';

  @override
  String get presentKeep => 'Manter';

  @override
  String get presentDiscard => 'Descartar o que escrevi';

  @override
  String outsideUnsupported(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens não puderam ser adicionados.',
      one: '1 item não pôde ser adicionado.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnreadableImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imagens não puderam ser lidas.',
      one: '1 imagem não pôde ser lida.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideUnconvertedImage(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count imagens estão em um formato que este dispositivo não converte.',
      one: '1 imagem está em um formato que este dispositivo não converte.',
    );
    return '$_temp0 $detail';
  }

  @override
  String outsideImageTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imagens são grandes demais.',
      one: '1 imagem é grande demais.',
    );
    return '$_temp0';
  }

  @override
  String get outsidePasteTooLarge =>
      'Era conteúdo demais de uma vez; uma parte ficou de fora.';

  @override
  String outsideTooManyPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imagens ficaram de fora: eram muitas de uma vez.',
      one: '1 imagem ficou de fora: eram muitas de uma vez.',
    );
    return '$_temp0';
  }

  @override
  String get outsideTextTruncated => 'O texto era longo demais e foi cortado.';

  @override
  String get outsideNewerClipboard =>
      'Isto foi copiado de uma versão mais nova e não pode ser colado aqui.';

  @override
  String outsideFailed(int count, String detail) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens não puderam ser adicionados por um problema no app.',
      one: '1 item não pôde ser adicionado por um problema no app.',
    );
    return '$_temp0 $detail';
  }

  @override
  String get tplClassDiagram => 'Diagrama de classes';

  @override
  String get tplSequence => 'Sequência';

  @override
  String get tplFlowchart => 'Fluxograma';

  @override
  String get tplClientServer => 'Cliente e servidor';

  @override
  String get tplErModel => 'Modelo de dados';

  @override
  String get tplNetwork => 'Rede';

  @override
  String get tplCircuit => 'Circuito';

  @override
  String get tplBrainstorm => 'Brainstorm';

  @override
  String get tplKanban => 'Quadro de tarefas';

  @override
  String get tplRetrospective => 'Retrospectiva';

  @override
  String get tplClassEntity => 'Entidade';

  @override
  String get tplClassEntityBody => '+ id: Id\n+ criado: Data';

  @override
  String get tplClassUser => 'Usuário';

  @override
  String get tplClassUserBody =>
      '+ nome: Texto\n+ email: Texto\n---\n+ fazerPedido()';

  @override
  String get tplClassOrder => 'Pedido';

  @override
  String get tplClassOrderBody =>
      '+ total: Número\n+ status: Texto\n---\n+ pagar()';

  @override
  String get tplClassPlaces => 'faz';

  @override
  String get tplSeqUser => 'Usuário';

  @override
  String get tplSeqApp => 'App';

  @override
  String get tplSeqServer => 'Servidor';

  @override
  String get tplSeqRequest => 'Abrir a lista';

  @override
  String get tplSeqQuery => 'Buscar itens';

  @override
  String get tplSeqResult => 'Itens';

  @override
  String get tplSeqResponse => 'Mostrar a lista';

  @override
  String get tplFlowStart => 'Início';

  @override
  String get tplFlowStep => 'Fazer o trabalho';

  @override
  String get tplFlowCheck => 'Está certo?';

  @override
  String get tplFlowFix => 'Corrigir';

  @override
  String get tplFlowEnd => 'Fim';

  @override
  String get tplYes => 'Sim';

  @override
  String get tplNo => 'Não';

  @override
  String get tplCsClient => 'Cliente';

  @override
  String get tplCsBalancer => 'Balanceador de carga';

  @override
  String get tplCsServer => 'Servidor';

  @override
  String get tplCsCache => 'Cache';

  @override
  String get tplCsDatabase => 'Banco de dados';

  @override
  String get tplErCustomer => 'Cliente';

  @override
  String get tplErCustomerBody => 'PK id\nnome\nemail';

  @override
  String get tplErOrder => 'Pedido';

  @override
  String get tplErOrderBody => 'PK id\nFK cliente_id\ntotal';

  @override
  String get tplErPlaces => 'faz';

  @override
  String get tplNetInternet => 'Internet';

  @override
  String get tplNetFirewall => 'Firewall';

  @override
  String get tplNetRouter => 'Roteador';

  @override
  String get tplNetSwitch => 'Switch';

  @override
  String get tplNetServer => 'Servidor';

  @override
  String get tplNetLaptop => 'Notebook';

  @override
  String get tplBrainTopic => 'Tema principal';

  @override
  String tplBrainIdea(int n) {
    return 'Ideia $n';
  }

  @override
  String get tplKanbanTodo => 'A fazer';

  @override
  String get tplKanbanDoing => 'Fazendo';

  @override
  String get tplKanbanDone => 'Feito';

  @override
  String tplKanbanTask(int n) {
    return 'Tarefa $n';
  }

  @override
  String get tplRetroWell => 'Foi bem';

  @override
  String get tplRetroImprove => 'A melhorar';

  @override
  String get tplRetroActions => 'Ações';

  @override
  String get tplRetroNote => 'Adicione uma nota';

  @override
  String get libManagerTitle => 'Bibliotecas de formas';

  @override
  String libManagerShapes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString formas',
      one: '1 forma',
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
      other: '$countString ícones',
      one: '1 ícone',
    );
    return '$_temp0';
  }

  @override
  String libManagerRelease(String release) {
    return 'Versão $release';
  }

  @override
  String get libManagerAddHeading =>
      'Adicione uma biblioteca do download oficial';

  @override
  String get libManagerAddIntro =>
      'Estes conjuntos de ícones são montados neste dispositivo a partir do zip que o dono deles publica.';

  @override
  String get libManagerAdd => 'Adicionar…';

  @override
  String get libManagerUpdate => 'Atualizar…';

  @override
  String get libManagerRemove => 'Remover';

  @override
  String libManagerRemoveTitle(String name) {
    return 'Remover $name?';
  }

  @override
  String get libManagerRemoveBody =>
      'Os ícones saem do painel de formas, e os documentos que os usam mostram espaços reservados até você adicionar a biblioteca de novo.';

  @override
  String libManagerRemoveFailed(String name) {
    return 'Não foi possível remover $name.';
  }

  @override
  String packImportTitle(String name) {
    return 'Adicionar $name';
  }

  @override
  String packUpdateTitle(String name) {
    return 'Atualizar $name';
  }

  @override
  String get packImportStepDownload =>
      'Baixe o pacote de ícones no site do dono.';

  @override
  String get packImportOpenPage => 'Abrir a página de download';

  @override
  String get packImportCopyAddress => 'Copiar endereço';

  @override
  String get packImportCopied => 'Endereço copiado';

  @override
  String get packImportOpenFailed =>
      'Não foi possível abrir o navegador. Copie o endereço e abra você mesmo.';

  @override
  String get packImportStepChoose =>
      'Escolha o arquivo zip que você baixou. Se os ícones vierem em vários zips, escolha todos de uma vez.';

  @override
  String get packImportChoose => 'Escolher arquivos zip…';

  @override
  String get packImportBuilding => 'Montando a biblioteca…';

  @override
  String packImportAdded(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ícones adicionados ao painel de formas.',
      one: '1 ícone adicionado ao painel de formas.',
    );
    return '$_temp0';
  }

  @override
  String packImportNotThisDownload(String name) {
    return 'Estes arquivos não são o download de ícones de $name. Escolha o zip da página do dono.';
  }

  @override
  String packImportUnreadable(String file) {
    return '“$file” não é um arquivo zip que possa ser lido.';
  }

  @override
  String get packImportFailed =>
      'Não foi possível montar ou salvar a biblioteca.';

  @override
  String get packImportLocal =>
      'A biblioteca é montada neste dispositivo. Nada é enviado.';

  @override
  String get packImportDone => 'OK';

  @override
  String get packImportLocalWeb =>
      'A biblioteca é montada neste navegador e fica nele. Nada é enviado.';

  @override
  String get homeTitle => 'Documentos';

  @override
  String get homeMore => 'Mais';

  @override
  String get homeNewTooltip => 'Novo documento';

  @override
  String get homeAllTemplates => 'Todos os modelos';

  @override
  String get menuOpenDocuments => 'Documentos abertos';

  @override
  String get menuLibraries => 'Bibliotecas de formas…';

  @override
  String get docActions => 'Ações do documento';

  @override
  String get dialogOk => 'OK';

  @override
  String get aboutLicenses => 'Licenças';

  @override
  String get licensesTitle => 'Licenças';

  @override
  String get settingsPenSection => 'Caneta';

  @override
  String plusTitle(String plan) {
    return '$plan';
  }

  @override
  String get plusHeadline => 'Tudo, sem limites';

  @override
  String plusReasonPapers(String plan) {
    return 'Este papel faz parte do $plan';
  }

  @override
  String plusReasonCovers(String plan) {
    return 'Esta capa faz parte do $plan';
  }

  @override
  String plusReasonTemplates(String plan) {
    return 'Os modelos prontos fazem parte do $plan';
  }

  @override
  String plusReasonLibraries(String plan) {
    return 'Importar bibliotecas faz parte do $plan';
  }

  @override
  String plusReasonShapes(String plan) {
    return 'Suas próprias formas fazem parte do $plan';
  }

  @override
  String get plusBenefitPapers => 'Todos os papéis e capas';

  @override
  String get plusBenefitPapersDetail =>
      'Cornell, planners, música, engenharia e mais';

  @override
  String get plusBenefitTemplates => 'Modelos prontos';

  @override
  String get plusBenefitTemplatesDetail =>
      'Diagramas de classes, fluxogramas, redes, kanban e mais';

  @override
  String get plusBenefitLibraries => 'Importar bibliotecas de formas';

  @override
  String get plusBenefitLibrariesDetail =>
      'Traga bibliotecas feitas por outras pessoas ou crie suas próprias formas';

  @override
  String get plusOfferYearly => 'Anual';

  @override
  String get plusOfferMonthly => 'Mensal';

  @override
  String get plusOfferLifetime => 'Para sempre';

  @override
  String plusPriceYearly(String price) {
    return '$price por ano';
  }

  @override
  String plusPriceMonthly(String price) {
    return '$price por mês';
  }

  @override
  String plusPriceLifetime(String price) {
    return '$price, pago uma vez';
  }

  @override
  String plusTrialBadge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias grátis',
      one: '$days dia grátis',
    );
    return '$_temp0';
  }

  @override
  String get plusBuy => 'Continuar';

  @override
  String get plusRestore => 'Restaurar compras';

  @override
  String get plusTerms => 'As assinaturas são renovadas até você cancelar.';

  @override
  String get plusPreviewNote => 'Prévia: nada é cobrado.';

  @override
  String get plusDodoNote =>
      'Os pagamentos são processados pela Dodo Payments, nossa revendedora e responsável pela venda.';

  @override
  String get plusManageEmailed =>
      'Enviamos um e-mail com o link para gerenciar sua assinatura.';

  @override
  String get plusManageFromReceipt =>
      'Abra o link no e-mail do recibo da Dodo Payments para gerenciar sua assinatura ou escreva para o suporte.';

  @override
  String get plusUnavailable =>
      'Não foi possível acessar a loja agora. Tente de novo em instantes.';

  @override
  String get plusOpenCheckout => 'Abrir a página de pagamento';

  @override
  String get plusRetry => 'Tentar de novo';

  @override
  String get plusFailed => 'Não foi possível concluir a compra.';

  @override
  String get plusNothingToRestore => 'Não há compras anteriores nesta conta.';

  @override
  String plusActiveTitle(String plan) {
    return '$plan está ativo';
  }

  @override
  String get plusActiveBody =>
      'Obrigado. Tudo está liberado neste dispositivo.';

  @override
  String get plusDone => 'OK';

  @override
  String get settingsPlanFree => 'Plano grátis';

  @override
  String settingsPlanSee(String plan) {
    return 'Ver $plan';
  }

  @override
  String get audioTitle => 'Gravações';

  @override
  String get audioRecord => 'Gravar';

  @override
  String get audioStop => 'Parar gravação';

  @override
  String get audioHint => 'O áudio é salvo com esta página.';

  @override
  String get audioEmpty => 'Nada gravado nesta página ainda.';

  @override
  String get audioPlay => 'Reproduzir';

  @override
  String get audioPause => 'Pausar';

  @override
  String get audioDelete => 'Excluir gravação';

  @override
  String get audioPosition => 'Posição na gravação';

  @override
  String get audioDenied =>
      'Permita o microfone nos ajustes do sistema para gravar.';

  @override
  String get audioUnavailable => 'Este dispositivo não consegue gravar áudio.';

  @override
  String get audioSaved => 'Gravação salva nesta página';

  @override
  String get pageTextTitle => 'Texto desta página';

  @override
  String get pageTextReading => 'Lendo a página…';

  @override
  String get pageTextEmpty => 'Nenhum texto encontrado nesta página.';

  @override
  String get pageTextFailed => 'Não foi possível ler a página.';

  @override
  String get pageTextRetry => 'Tentar de novo';

  @override
  String get pageTextHint => 'Lido neste dispositivo. Confira antes de usar.';

  @override
  String get pageTextCopy => 'Copiar texto';

  @override
  String get pageTextCopied => 'Texto copiado';

  @override
  String get cmdAiCreate => 'Criar com IA…';

  @override
  String get cmdAiOrganize => 'Organizar com IA…';

  @override
  String get cmdAiComplete => 'Completar com IA…';

  @override
  String plusReasonAi(String plan) {
    return 'A IA nos seus documentos faz parte do $plan';
  }

  @override
  String get aiDoneCreate => 'Adicionado. Um Desfazer remove tudo.';

  @override
  String get aiDoneOrganize =>
      'Página organizada. Um Desfazer volta como estava.';

  @override
  String get aiDoneComplete => 'Texto completado. Um Desfazer remove tudo.';

  @override
  String get aiDoneShape => 'Adicionada a Minhas formas.';

  @override
  String get aiShapeTitle => 'Criar forma com IA';

  @override
  String get aiShapeAction => 'Criar forma';

  @override
  String get aiShapePromptLabel => 'Descreva a forma';

  @override
  String get aiShapePromptHint =>
      'Uma bomba centrífuga, uma válvula esfera, um servidor de rack, um logo simples de raio…';

  @override
  String get aiShapeNameLabel => 'Nome';

  @override
  String get aiShapeAdd => 'Adicionar a Minhas formas';

  @override
  String get aiShapeAddInsert => 'Adicionar e inserir';

  @override
  String get aiShapeAgain => 'Tentar outra';

  @override
  String get aiShapePreviewNote =>
      'Ela segue as cores do seu documento e se conecta como qualquer forma.';

  @override
  String shapesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count formas adicionadas a Minhas formas.',
      one: '1 forma adicionada a Minhas formas.',
    );
    return '$_temp0';
  }

  @override
  String get shapesPartsLeftOut =>
      'Os textos e as imagens dos arquivos ficaram de fora.';

  @override
  String shapeUploadNoDrawing(String name) {
    return '“$name” não tem um desenho para aproveitar: só linhas e áreas preenchidas viram forma.';
  }

  @override
  String shapeUploadTooLarge(String name) {
    return '“$name” tem detalhes demais para ser uma forma.';
  }

  @override
  String shapeUploadUnreadable(String name) {
    return '“$name” não é um desenho SVG.';
  }

  @override
  String get shapeUploadFailed => 'Não foi possível salvar Minhas formas.';

  @override
  String get myShapesTitle => 'Minhas formas';

  @override
  String get myShapesRename => 'Renomear';

  @override
  String get myShapesRemove => 'Remover';

  @override
  String myShapesRemoveTitle(String name) {
    return 'Remover “$name”?';
  }

  @override
  String get myShapesRemoveBody =>
      'Ela sai de Minhas formas. Os documentos que a usam continuam com ela.';

  @override
  String get myShapesNone => 'Nenhuma forma ainda.';

  @override
  String aiRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restam $count ações de IA neste mês.',
      one: 'Resta 1 ação de IA neste mês.',
      zero: 'Você não tem mais ações de IA neste mês.',
    );
    return '$_temp0';
  }

  @override
  String get aiSignedOut => 'Entre de novo para usar a IA.';

  @override
  String aiNeedsPlus(String plan) {
    return 'A IA precisa do $plan.';
  }

  @override
  String get aiLimitReached =>
      'Você já usou todas as ações de IA deste mês. Elas se renovam no mês que vem.';

  @override
  String get aiDeclined =>
      'A IA recusou este pedido. Tente escrever de outro jeito.';

  @override
  String get aiIncomplete =>
      'A resposta veio incompleta. Tente um pedido menor.';

  @override
  String get aiTooLarge => 'Há texto demais para enviar. Tente um mais curto.';

  @override
  String get aiSlowDown =>
      'Muitos pedidos em um minuto. Espere um momento e tente de novo.';

  @override
  String get aiBusy =>
      'A IA está ocupada agora. Tente de novo em alguns minutos.';

  @override
  String get aiUnavailable =>
      'A IA não está disponível agora. Tente de novo mais tarde.';

  @override
  String get aiNetwork =>
      'Sem conexão com o servidor. Confira sua internet e tente de novo.';

  @override
  String get aiBadAnswer =>
      'Não foi possível usar a resposta da IA. Tente de novo.';

  @override
  String aiPlanPending(String plan) {
    return 'Sua compra do $plan ainda está chegando à sua conta. Tente de novo em um minuto.';
  }

  @override
  String get aiNothingToOrganize =>
      'Não há notas com texto nesta página para organizar.';

  @override
  String get aiNothingToComplete => 'Selecione um texto para completar.';

  @override
  String get aiCreateTitle => 'Criar com IA';

  @override
  String get aiCreateAction => 'Criar';

  @override
  String get aiOrganizeTitle => 'Organizar com IA';

  @override
  String get aiOrganizeAction => 'Organizar';

  @override
  String get aiCompleteTitle => 'Completar com IA';

  @override
  String get aiCompleteAction => 'Continuar o texto';

  @override
  String get aiCreatePromptLabel => 'Descreva o que desenhar';

  @override
  String get aiCreatePromptHint =>
      'Um coração, uma casa com uma árvore ou um app web com login e banco de dados';

  @override
  String get aiPreparing => 'Lendo a página…';

  @override
  String aiOrganizeSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count notas desta página serão postas em ordem, com títulos de seção. Nada é excluído.',
      one:
          '1 nota desta página será posta em ordem, com títulos de seção. Nada é excluído.',
    );
    return '$_temp0';
  }

  @override
  String get aiCompleteSummary =>
      'O texto selecionado vai continuar a partir do que já diz.';

  @override
  String get aiWorking => 'A IA está trabalhando nisso…';

  @override
  String aiPrivacyNote(String app) {
    return 'O que você envia vai para o serviço de IA do $app para ser respondido. Confira o que ela escreve.';
  }

  @override
  String get aiTryAgain => 'Tentar de novo';

  @override
  String get accountProblemNetwork =>
      'Sem conexão com o servidor. Confira sua internet e tente de novo.';

  @override
  String get accountProblemCredentials =>
      'O e-mail ou a senha não estão certos.';

  @override
  String get accountProblemEmailTaken =>
      'Já existe uma conta com este e-mail. Entre nela.';

  @override
  String get accountProblemEmail => 'Este e-mail não parece certo.';

  @override
  String accountPasswordHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pelo menos $count caracteres.',
    );
    return '$_temp0';
  }

  @override
  String get accountProblemSlowDown =>
      'Muitas tentativas. Espere um momento e tente de novo.';

  @override
  String get accountProblemSignedOut => 'Sua sessão terminou. Entre de novo.';

  @override
  String get accountProblemUnavailable =>
      'O servidor não conseguiu fazer isso agora. Tente de novo mais tarde.';

  @override
  String get accountSignedInNotice => 'Você entrou na sua conta.';

  @override
  String get accountName => 'Nome';

  @override
  String get accountEmail => 'E-mail';

  @override
  String get accountPassword => 'Senha';

  @override
  String get accountShowPassword => 'Mostrar senha';

  @override
  String get accountHidePassword => 'Ocultar senha';

  @override
  String accountIntro(String plan) {
    return 'Com uma conta você usa a IA do $plan. Seus documentos ficam neste dispositivo.';
  }

  @override
  String get accountSignInTab => 'Entrar';

  @override
  String get accountCreateTab => 'Criar conta';

  @override
  String get accountSignInTitle => 'Entrar';

  @override
  String get accountCreateTitle => 'Criar uma conta';

  @override
  String get accountSignInAction => 'Entrar';

  @override
  String get accountCreateAction => 'Criar conta';

  @override
  String get accountDeletedNotice => 'Sua conta foi excluída.';

  @override
  String get accountDeleteTitle => 'Excluir conta';

  @override
  String accountDeleteBody(String email) {
    return 'A conta $email, seus projetos na nuvem, os arquivos deles e seu lugar nos projetos compartilhados com você são excluídos de vez. Os documentos neste dispositivo não são alterados.';
  }

  @override
  String accountDeleteStore(String plan) {
    return 'Excluir a conta não cancela uma assinatura do $plan comprada na App Store ou no Google Play. Cancele nos ajustes de assinaturas da loja:';
  }

  @override
  String get accountStoreApple => 'Assinaturas da App Store';

  @override
  String get accountStoreGoogle => 'Assinaturas do Google Play';

  @override
  String get accountDeleteAction => 'Excluir minha conta';

  @override
  String get settingsAccountSection => 'Conta';

  @override
  String settingsAccountFooter(String plan) {
    return 'É preciso uma conta para usar a IA do $plan. Seus documentos ficam neste dispositivo.';
  }

  @override
  String get settingsAccountSignIn => 'Entrar ou criar conta';

  @override
  String get settingsAccountSignOut => 'Sair da conta';

  @override
  String get settingsAccountDelete => 'Excluir conta…';

  @override
  String get plusBenefitAi => 'IA que desenha e organiza para você';

  @override
  String get plusBenefitAiDetail =>
      'Desenhos e diagramas a partir de uma descrição, notas em seções, textos continuados';

  @override
  String get cloudSection => 'Cópia na nuvem';

  @override
  String get cloudStatusSynced => 'Em dia';

  @override
  String get cloudStatusSyncing => 'Sincronizando…';

  @override
  String get cloudStatusOffline => 'Sem conexão';

  @override
  String cloudStatusNeedsPlus(String plan) {
    return 'Precisa do $plan';
  }

  @override
  String cloudStatusTooltip(String state) {
    return 'Cópia na nuvem: $state';
  }

  @override
  String get cloudFooterOn =>
      'Seus documentos são copiados para a nuvem e aparecem nos seus outros dispositivos conectados a esta conta. Eles também ficam neste dispositivo, e você pode continuar trabalhando sem internet.';

  @override
  String get cloudFooterOffline =>
      'As alterações ficam neste dispositivo e vão para a nuvem quando a conexão voltar.';

  @override
  String cloudFooterNeedsPlus(String plan) {
    return 'Com o $plan, seus documentos são copiados para a nuvem e aparecem nos seus outros dispositivos. Os projetos que compartilham com você continuam em dia sem ele.';
  }

  @override
  String get cloudJoin => 'Entrar em um projeto…';

  @override
  String cloudNoticeRefused(String title) {
    return 'Uma alteração em “$title” não pôde ser salva na nuvem e foi desfeita.';
  }

  @override
  String cloudNoticeRemoved(String title) {
    return '“$title” não está mais compartilhado com você. Ele continua neste dispositivo.';
  }

  @override
  String cloudNoticeOwnerNeedsPlus(String title, String plan) {
    return 'As alterações em “$title” esperam até o dono ter o $plan de novo.';
  }

  @override
  String get shareMenu => 'Compartilhar link…';

  @override
  String get sendPdf => 'Enviar como PDF…';

  @override
  String get savePdf => 'Salvar como PDF…';

  @override
  String get sendCopy => 'Enviar uma cópia…';

  @override
  String get sendCopyDetail =>
      'O documento inteiro em um arquivo .formea, para editar no Formea. Sem conta.';

  @override
  String get shareIntro =>
      'Envie um link e trabalhem juntos no mesmo documento. Todos veem as alterações.';

  @override
  String get shareSendLink => 'Compartilhar link';

  @override
  String get shareHaveAccount => 'Já tenho uma conta';

  @override
  String get shareMe => 'Você';

  @override
  String shareProblemPlanPending(String plan) {
    return 'Estamos confirmando seu $plan com a loja. Tente de novo em um minuto: você não será cobrado outra vez.';
  }

  @override
  String get joinInvitedIntro =>
      'Convidaram você para um documento compartilhado. Entre para abrir e ver as alterações na hora.';

  @override
  String get shareUnnamed => 'Alguém';

  @override
  String get shareTitle => 'Compartilhar';

  @override
  String shareNeedsPlus(String plan) {
    return 'Compartilhar seus documentos precisa do $plan. Entrar nos projetos que compartilham com você é grátis.';
  }

  @override
  String get shareRoleEdit => 'Pode editar';

  @override
  String get shareRoleView => 'Pode ver';

  @override
  String get shareRoleOwner => 'Dono';

  @override
  String get shareCopyLink => 'Copiar link';

  @override
  String get shareLinkCopied => 'Link copiado.';

  @override
  String get shareLinkFooter =>
      'Qualquer pessoa com o link pode entrar, de graça. Ele vale por 7 dias e para até 10 pessoas.';

  @override
  String get shareRevoke => 'Desativar links';

  @override
  String get shareRevoked => 'Links desativados. Quem já entrou continua.';

  @override
  String get sharePeopleSection => 'Pessoas';

  @override
  String shareYou(String name) {
    return '$name (você)';
  }

  @override
  String shareRemoveTitle(String name) {
    return 'Remover $name?';
  }

  @override
  String get shareRemoveBody =>
      'Essa pessoa fica com a cópia no dispositivo dela, mas não vê mais as alterações.';

  @override
  String get shareRemoveAction => 'Remover';

  @override
  String get shareViewOnly =>
      'Você pode ver este projeto. O dono pode liberar a edição.';

  @override
  String get shareLeave => 'Sair do projeto';

  @override
  String get shareLeaveTitle => 'Sair deste projeto?';

  @override
  String get shareLeaveBody =>
      'O documento fica neste dispositivo, sem as alterações que os outros fizerem daqui em diante.';

  @override
  String get shareDelete => 'Excluir cópia na nuvem';

  @override
  String get shareDeleteTitle => 'Excluir a cópia na nuvem?';

  @override
  String get shareDeleteBody =>
      'O projeto e seus arquivos saem da nuvem para todos os participantes. O documento fica neste dispositivo e no de cada pessoa.';

  @override
  String get shareDeleteAction => 'Excluir';

  @override
  String get shareProblemNetwork =>
      'Não foi possível acessar a nuvem. Tente de novo quando houver conexão.';

  @override
  String shareProblemOwnerNeedsPlus(String plan) {
    return 'O dono precisa do $plan para outras pessoas entrarem.';
  }

  @override
  String get shareProblemNotOwner => 'Só o dono do projeto pode fazer isso.';

  @override
  String get shareProblemBadLink => 'Este não é um link de convite.';

  @override
  String get shareProblemExpired => 'Este link venceu ou foi desativado.';

  @override
  String get shareProblemFull => 'Este projeto chegou ao limite.';

  @override
  String get joinTitle => 'Entrar em um projeto';

  @override
  String get joinIntro => 'Cole o link de convite que enviaram para você.';

  @override
  String get joinField => 'Link de convite';

  @override
  String get joinAction => 'Entrar';

  @override
  String get joinDone =>
      'Você entrou. O documento aparece na sua biblioteca em instantes.';

  @override
  String get plusBenefitCloud => 'Cópia na nuvem em todos os seus dispositivos';

  @override
  String get plusBenefitCloudDetail =>
      'Seus documentos, com PDFs, imagens e gravações, em dia em todo lugar';

  @override
  String get plusBenefitShare => 'Compartilhar por link';

  @override
  String get plusBenefitShareDetail =>
      'Convide pessoas para ver ou editar; elas entram de graça';

  @override
  String get aiBarLabel => 'IA';

  @override
  String get aiBarTooltip => 'Pedir à IA';

  @override
  String plusGet(String plan) {
    return 'Obter $plan';
  }

  @override
  String get settingsHelpSection => 'Ajuda';

  @override
  String get feedbackMenu => 'Enviar feedback';

  @override
  String get feedbackTitle => 'Enviar feedback';

  @override
  String get feedbackKindLabel => 'Sobre o que é?';

  @override
  String get feedbackKindBug => 'Erro';

  @override
  String get feedbackKindIdea => 'Ideia';

  @override
  String get feedbackKindOther => 'Outro';

  @override
  String get feedbackTextLabel => 'Sua mensagem';

  @override
  String get feedbackPlaceholderBug => 'O que aconteceu e o que você esperava?';

  @override
  String get feedbackPlaceholderIdea => 'O que você gostaria de poder fazer?';

  @override
  String get feedbackPlaceholderOther => 'Conte o que quiser.';

  @override
  String get feedbackSentAlong =>
      'Vai junto com sua mensagem: a versão do app, a plataforma e o idioma. Nada mais sobre você.';

  @override
  String get feedbackSentAlongSignedIn =>
      'Vai junto com sua mensagem: a versão do app, a plataforma, o idioma e sua conta, para sabermos que é sua.';

  @override
  String get feedbackSend => 'Enviar';

  @override
  String get feedbackRetry => 'Tentar de novo';

  @override
  String get feedbackThanks => 'Obrigado! Lemos todas as mensagens.';

  @override
  String get feedbackErrorSlowDown =>
      'Você enviou várias mensagens em pouco tempo. Tente de novo mais tarde.';

  @override
  String get feedbackErrorNetwork =>
      'Não foi possível acessar o servidor. Confira sua conexão e tente de novo.';

  @override
  String get feedbackErrorUnavailable =>
      'Não foi possível enviar a mensagem agora. Tente de novo em instantes.';

  @override
  String get feedbackErrorText => 'A mensagem está vazia ou é longa demais.';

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
    return 'Economize $percent%';
  }

  @override
  String plusPerMonthEquivalent(String price) {
    return 'Equivale a $price por mês';
  }

  @override
  String plusStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Começar $days dias grátis',
      one: 'Começar $days dia grátis',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenYearly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Grátis por $days dias, depois $price por ano. Cancele quando quiser.',
      one:
          'Grátis por $days dia, depois $price por ano. Cancele quando quiser.',
    );
    return '$_temp0';
  }

  @override
  String plusTrialThenMonthly(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Grátis por $days dias, depois $price por mês. Cancele quando quiser.',
      one:
          'Grátis por $days dia, depois $price por mês. Cancele quando quiser.',
    );
    return '$_temp0';
  }

  @override
  String get plusLifetimeNote => 'Um único pagamento. Seu para sempre.';

  @override
  String get plusTermsOfUse => 'Termos de uso';

  @override
  String get plusPrivacyPolicy => 'Política de privacidade';

  @override
  String plusReasonCloud(String plan) {
    return 'A cópia na nuvem faz parte do $plan';
  }

  @override
  String get welcomeSkip => 'Pular';

  @override
  String get welcomeNext => 'Avançar';

  @override
  String get welcomeStart => 'Começar';

  @override
  String welcomePageOf(int page, int count) {
    return 'Página $page de $count';
  }

  @override
  String get welcomeToolsTitle =>
      'Notas, quadro branco e diagramas em um só lugar';

  @override
  String get welcomeToolsBody =>
      'Cadernos escritos à mão, um quadro branco livre e diagramas de engenharia, no mesmo app.';

  @override
  String get welcomeYoursTitle => 'Seus documentos são seus';

  @override
  String get welcomeYoursUnlimited => 'Ilimitados e grátis neste dispositivo';

  @override
  String get welcomeYoursExport => 'PDF e todas as exportações incluídos';

  @override
  String get welcomeYoursNoAccount => 'Não precisa de conta';

  @override
  String welcomePlusTitleTrial(String plan) {
    return 'Experimente o $plan grátis';
  }

  @override
  String welcomePlusTitle(String plan) {
    return 'Tem mais com o $plan';
  }

  @override
  String get welcomePlusTemplates => 'Modelos, papéis e capas';

  @override
  String get welcomePlusNote => 'É opcional. Todo o resto continua grátis.';

  @override
  String get welcomeSeePlan => 'Ver o plano';

  @override
  String get welcomeContinueFree => 'Continuar grátis';

  @override
  String backupNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seus $count documentos estão só neste dispositivo',
      one: '$count documento seu está só neste dispositivo',
    );
    return '$_temp0';
  }

  @override
  String get backupNudgeBody =>
      'Guarde de graça uma cópia de todos em um só arquivo, sem conta.';

  @override
  String backupNudgeCloud(String plan) {
    return 'Cópia na nuvem com o $plan';
  }

  @override
  String get backupNudgeDismiss => 'Não mostrar de novo';

  @override
  String get cmdExportVideo => 'Vídeo…';

  @override
  String get videoTitle => 'Exportar vídeo';

  @override
  String get videoFormat => 'Formato';

  @override
  String get videoFormatVertical => 'Vertical';

  @override
  String get videoFormatHorizontal => 'Horizontal';

  @override
  String get videoFormatSquare => 'Quadrado';

  @override
  String get videoLength => 'Duração';

  @override
  String videoSeconds(int count) {
    return '$count s';
  }

  @override
  String videoMinutes(int count) {
    return '$count min';
  }

  @override
  String get videoHand => 'Mão';

  @override
  String get videoHandHand => 'Mão';

  @override
  String get videoHandPen => 'Só caneta';

  @override
  String get videoHandNone => 'Nada';

  @override
  String videoWatermark(String app) {
    return 'Feito com $app';
  }

  @override
  String videoFreeNote(int seconds, String mark, String plan) {
    return 'Vídeos grátis: até $seconds s em 720p, no quadro branco, com um pequeno “$mark”. Teste tudo na prévia; o $plan faz em 1080p sem a marca.';
  }

  @override
  String get videoEmpty =>
      'Esta página está vazia, então ainda não há nada para desenhar.';

  @override
  String get videoMake => 'Criar vídeo';

  @override
  String videoWorking(int percent) {
    return 'Criando o vídeo… $percent %';
  }

  @override
  String get videoDone => 'Seu vídeo está pronto.';

  @override
  String get videoShare => 'Compartilhar';

  @override
  String get videoSave => 'Salvar…';

  @override
  String get videoSaveToPhotos => 'Salvar em Fotos';

  @override
  String get videoSavedToPhotos => 'Salvo em Fotos.';

  @override
  String get videoPhotosFailed =>
      'Não foi possível salvar o vídeo em Fotos. Veja em Ajustes se o app pode adicionar fotos.';

  @override
  String get videoFailed => 'Não foi possível criar o vídeo neste dispositivo.';

  @override
  String get videoRetry => 'Tentar de novo';

  @override
  String get videoBoard => 'Quadro';

  @override
  String get videoBoardWhite => 'Quadro branco';

  @override
  String get videoBoardChalk => 'Quadro-negro';

  @override
  String get videoBoardGlass => 'Vidro';

  @override
  String get videoBoardGreen => 'Tela verde';

  @override
  String get videoBoardGreenHint =>
      'Um fundo verde liso, para pôr o desenho sobre outro vídeo no seu editor.';

  @override
  String get videoTool => 'Ferramenta';

  @override
  String get videoToolPen => 'Caneta';

  @override
  String get videoToolMarker => 'Marcador';

  @override
  String get videoToolChalk => 'Giz';

  @override
  String get videoToolPencil => 'Lápis';

  @override
  String get videoSkin => 'Tom de pele';

  @override
  String videoSkinTone(int number) {
    return 'Tom de pele $number';
  }

  @override
  String get videoSleeve => 'Manga';

  @override
  String videoSleeveColor(int number) {
    return 'Manga $number';
  }

  @override
  String get videoSleeveNone => 'Sem manga';

  @override
  String get videoLeftHanded => 'Mão esquerda';

  @override
  String get videoPages => 'Páginas';

  @override
  String get videoPagesCurrent => 'Esta página';

  @override
  String get videoPagesAll => 'Todas as páginas';

  @override
  String get videoClean => 'Remover marca d’água';

  @override
  String get videoPlanChalk =>
      'Seu vídeo com o quadro-negro e sem marca d’água';

  @override
  String get videoPlanGlass =>
      'Seu vídeo com o quadro de vidro e sem marca d’água';

  @override
  String get videoPlanGreen => 'Seu vídeo com a tela verde e sem marca d’água';

  @override
  String get videoPlanHand =>
      'Seu vídeo com a mão que você escolheu e sem marca d’água';

  @override
  String get videoPlanPages =>
      'Seu vídeo com todas as páginas e sem marca d’água';

  @override
  String videoPlanLength(String length) {
    return 'Seu vídeo de $length sem marca d’água';
  }

  @override
  String get videoPlanClean => 'Seu vídeo em 1080p sem marca d’água';

  @override
  String get videoPlanFree => 'Criar com as opções grátis';

  @override
  String get videoKeepEditing =>
      'Continue editando no CapCut ou em qualquer editor';

  @override
  String get videoAgain => 'Mudar as opções';

  @override
  String plusReasonVideo(String plan) {
    return 'Todos os quadros e mãos, vídeos mais longos e sem marca d’água fazem parte do $plan';
  }

  @override
  String get plusBenefitVideo => 'Vídeos do seu jeito, sem marca d’água';

  @override
  String get plusBenefitVideoDetail =>
      'Quadro-negro, vidro e tela verde, todas as mãos, todas as páginas, até 3 min em 1080p';

  @override
  String get settingsDeviceAccount => 'Conta neste dispositivo';

  @override
  String settingsDeviceAccountDetail(String plan) {
    return 'Adicione seu e-mail para usar o $plan nos seus outros dispositivos';
  }

  @override
  String get settingsDeviceAccountAddEmail => 'Adicionar seu e-mail';

  @override
  String settingsDeviceAccountFooter(String plan) {
    return 'Se você entrar em uma conta que já tem, toque em Restaurar compras lá para levar o $plan com você.';
  }

  @override
  String get accountDeleteBodyDevice =>
      'A conta neste dispositivo, seus projetos na nuvem, os arquivos deles e seu lugar nos projetos compartilhados com você são excluídos de vez. Os documentos neste dispositivo não são alterados.';

  @override
  String get settingsPlusDetailAi =>
      'IA que desenha, todos os papéis e modelos, e mais';

  @override
  String get settingsPlusDetail => 'Todos os papéis, capas e modelos, e mais';

  @override
  String plusWelcomeTitle(String plan) {
    return 'Boas-vindas ao $plan';
  }

  @override
  String get plusWelcomeBody => 'Tudo isto agora está liberado para você.';

  @override
  String get plusWelcomeStart => 'Começar';

  @override
  String get plusTryIt => 'Testar';

  @override
  String plusOwnedTitle(String plan) {
    return 'Seu $plan';
  }

  @override
  String get plusOwnedManage => 'Gerenciar assinatura';

  @override
  String get plusOwnedOpenPage => 'Abrir a página da assinatura';

  @override
  String get plusOwnedRenews =>
      'Sua assinatura é renovada automaticamente. Mude ou cancele quando quiser.';

  @override
  String get plusOwnedLifetime => 'Seu para sempre, sem renovações.';

  @override
  String get settingsPlusOwnedDetail => 'Tudo está liberado';

  @override
  String packDownloadUsageBy(String owner) {
    return 'O que $owner diz sobre estes ícones';
  }

  @override
  String packDownloadOwnerPage(String owner) {
    return 'Abrir a página de $owner';
  }

  @override
  String get packDownloadAdd => 'Baixar e adicionar';

  @override
  String get packDownloadUpdate => 'Baixar e atualizar';

  @override
  String packDownloadFrom(String owner) {
    return 'O zip vem direto de $owner para este dispositivo e é excluído assim que a biblioteca fica pronta.';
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

    return 'Baixando… $doneString de $totalString MB';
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

    return 'Baixando zip $file de $files… $doneString de $totalString MB';
  }

  @override
  String packDownloadProgressNoSize(double done) {
    final intl.NumberFormat doneNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String doneString = doneNumberFormat.format(done);

    return 'Baixando… $doneString MB';
  }

  @override
  String get packDownloadCancel => 'Cancelar';

  @override
  String get packDownloadCancelled =>
      'Download interrompido. Nada foi adicionado.';

  @override
  String packDownloadFailed(String owner) {
    return 'Não foi possível baixar de $owner, ou o download foi interrompido. Confira a conexão e tente de novo.';
  }

  @override
  String packDownloadUnexpected(String owner) {
    return 'O que veio de $owner não é o download de ícones; talvez tenha mudado de lugar. Abra a página, baixe o zip e use “Já tenho o zip”.';
  }

  @override
  String get packDownloadHaveZip => 'Já tenho o zip';

  @override
  String get accountContinueApple => 'Continuar com a Apple';

  @override
  String get accountContinueGoogle => 'Continuar com o Google';

  @override
  String get accountContinueEmail => 'Continuar com e-mail';

  @override
  String get accountSocialEmailTaken =>
      'Este e-mail já tem uma conta. Continue com e-mail e entre com a senha dela.';

  @override
  String accountSocialFailed(String provider) {
    return 'Não foi possível entrar com $provider. Tente de novo.';
  }

  @override
  String plusWebBody(String plan, String app) {
    return 'O $plan é comprado no app $app para celular, tablet ou computador. Entre aqui com a conta que você usa lá e ele também funciona no navegador.';
  }

  @override
  String get plusWebSignIn => 'Já é assinante? Entre';

  @override
  String get plusWebCheck => 'Verificar meu plano de novo';

  @override
  String plusWebNotYet(String plan) {
    return 'Esta conta ainda não tem o $plan.';
  }

  @override
  String get plusWebPricing => 'Planos e preços';

  @override
  String get plusWebDownload => 'Baixar o app';

  @override
  String get accountStaySignedIn => 'Continuar conectado neste navegador';

  @override
  String get accountStaySignedInHint =>
      'Desative em um computador compartilhado: fechar a aba encerra a sessão.';

  @override
  String tabElsewhereTitle(String app) {
    return 'O $app está aberto em outra aba';
  }

  @override
  String get tabElsewhereBody =>
      'Seus documentos ficam neste navegador, e só uma aba por vez trabalha neles, para nada ser sobrescrito.';

  @override
  String tabElsewhereUseHere(String app) {
    return 'Usar o $app aqui';
  }

  @override
  String get cmdInsertMermaid => 'Diagrama de Mermaid…';

  @override
  String get mermaidTitle => 'Diagrama de Mermaid';

  @override
  String get mermaidFieldLabel => 'Texto Mermaid';

  @override
  String get mermaidFieldHint =>
      'flowchart TD\n  A[Início] --> B(Verificar)\n  B -->|OK| C[Fim]';

  @override
  String get mermaidPaste => 'Colar';

  @override
  String get mermaidInsert => 'Inserir diagrama';

  @override
  String mermaidElements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String mermaidLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ligações',
      one: '1 ligação',
      zero: 'nenhuma ligação',
    );
    return '$_temp0';
  }

  @override
  String mermaidReady(String elements, String links) {
    return '$elements, $links. Viram formas que você pode mover e editar.';
  }

  @override
  String mermaidNotDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Estas $count linhas não vão aparecer no desenho:',
      one: 'Esta linha não vai aparecer no desenho:',
    );
    return '$_temp0';
  }

  @override
  String mermaidNotDrawnLine(int line, String text) {
    return 'Linha $line: $text';
  }

  @override
  String mermaidNotDrawnMore(int count) {
    return 'e mais $count';
  }

  @override
  String get mermaidNote =>
      'Lido neste dispositivo: sem conta, sem plano, sem internet. Fluxogramas e diagramas de estados, de sequência, de classes e de entidades.';

  @override
  String mermaidTooLong(int max) {
    return 'O texto é longo demais: o limite é de $max caracteres.';
  }

  @override
  String mermaidUnsupportedKind(String kind) {
    return 'Diagramas “$kind” ainda não são compatíveis. Fluxogramas e diagramas de estados, de sequência, de classes e de entidades são.';
  }

  @override
  String get mermaidNoHeader =>
      'Comece com o tipo de diagrama: “flowchart TD”, “stateDiagram-v2”, “sequenceDiagram”, “classDiagram” ou “erDiagram”.';

  @override
  String mermaidSyntax(int line, String part) {
    return 'Linha $line: não foi possível entender “$part”.';
  }

  @override
  String mermaidUnsupported(int line) {
    return 'Linha $line: esta parte do Mermaid ainda não é compatível.';
  }

  @override
  String mermaidGroupLink(int line, String name) {
    return 'Linha $line: não dá para ligar a “$name” como um todo. Ligue a um dos elementos de dentro.';
  }

  @override
  String mermaidUnclosed(int line, String name) {
    return 'Linha $line: “$name” não foi fechado.';
  }

  @override
  String mermaidTooMany(int nodes, int links) {
    return 'Grande demais: no máximo $nodes elementos e $links ligações.';
  }

  @override
  String get mermaidNoNodes => 'Ainda não há nada para desenhar.';
}
