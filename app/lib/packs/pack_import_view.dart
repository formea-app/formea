library;

import 'dart:async';

import 'package:board_io/board_io.dart' show StencilRecipe;
import 'package:board_ui/board_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show SelectableText;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app/app_services.dart';
import '../l10n/generated/app_l10n.dart';
import '../platform/url_opener.dart';
import 'manager_parts.dart';
import 'pack_store.dart';

class PackImportView extends StatefulWidget {
  const PackImportView({
    super.key,
    required this.services,
    required this.id,
    required this.onClose,
    this.onDone,
    required this.mayImport,
  });

  final AppServices services;

  final String id;

  final VoidCallback onClose;

  final VoidCallback? onDone;

  final Future<bool> Function() mayImport;

  @override
  State<PackImportView> createState() => _PackImportViewState();
}

class _PackImportViewState extends State<PackImportView> {
  late final Future<StencilRecipe?> _recipe = widget.services.packs
      .recipe(widget.id)
      .then((b) => b?.recipe);

  late final bool _updating = widget.services.packs.isImported(widget.id);

  bool _busy = false;

  PackDownloadCancel? _download;

  PackDownloadProgress? _progress;

  PackImportOutcome? _outcome;
  bool _copied = false;
  bool _openFailed = false;

  AppServices get _services => widget.services;

  bool get _locked => !_updating && _services.plan.librariesLocked;

  Future<void> _open(Uri url) async {
    final ok = await _services.links.open(url);
    if (mounted) setState(() => _openFailed = !ok);
  }

  Future<void> _copy(String address) async {
    await Clipboard.setData(ClipboardData(text: address));
    if (mounted) setState(() => _copied = true);
  }

  Future<void> _choose() async {
    if (!_updating && !await widget.mayImport()) return;
    if (!mounted) return;
    final picked = await _services.dialogs.openZips();
    if (picked.isEmpty || !mounted) return;
    setState(() {
      _busy = true;
      _outcome = null;
    });
    final outcome = await _services.packs.import(widget.id, [
      for (final f in picked) PackSourceZip(f.name, f.bytes),
    ]);
    if (outcome.ok) ShapeThumbnailCache.shared.clear();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _outcome = outcome;
    });
  }

  Future<void> _downloadAndAdd() async {
    if (!_updating && !await widget.mayImport()) return;
    if (!mounted) return;
    final cancel = PackDownloadCancel();
    setState(() {
      _download = cancel;
      _progress = null;
      _outcome = null;
    });
    final outcome = await _services.packs.download(
      widget.id,
      cancel: cancel,
      onProgress: (p) {
        if (mounted && identical(_download, cancel)) {
          setState(() => _progress = p);
        }
      },
      onBuilding: () {
        if (mounted) {
          setState(() {
            _download = null;
            _busy = true;
          });
        }
      },
    );
    if (outcome.ok) ShapeThumbnailCache.shared.clear();
    if (!mounted) return;
    setState(() {
      _download = null;
      _progress = null;
      _busy = false;
      _outcome = outcome;
    });
  }

  void _back() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _recipe,
    builder: (context, snap) {
      final recipe = snap.data;
      final l = AppL10n.of(context);
      final name = recipe?.name ?? '';
      return PopScope(
        canPop: !_busy && _download == null,
        child: BoardPushedScreen(
          title: _updating ? l.packUpdateTitle(name) : l.packImportTitle(name),
          background: BoardTheme.of(context).raised,
          actions: [ManagerCloseButton(onClose: widget.onClose)],
          body: ListenableBuilder(
            listenable: _services.plan,
            builder: (context, _) => Column(
              children: [
                Expanded(
                  child: recipe == null
                      ? const SizedBox.shrink()
                      : _body(context, recipe),
                ),
                _Footer(
                  done: _outcome?.ok ?? false,
                  onDone: widget.onDone ?? _back,
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _body(BuildContext context, StencilRecipe recipe) =>
      recipe.directDownloads.isNotEmpty && !kIsWeb
      ? _directBody(context, recipe)
      : _stepsBody(context, recipe);

  List<Widget> _ownerPage(BuildContext context, Uri? web, String label) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final canOpen = _services.links.canOpen;
    return [
      if (web != null && canOpen)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: BoardButton(
            key: const ValueKey('pack:openPage'),
            label: label,
            icon: LucideIcons.externalLink,
            style: BoardButtonStyle.tinted,
            size: BoardButtonSize.medium,
            onPressed: () => unawaited(_open(web)),
          ),
        ),
      if (web != null)
        _Address(
          address: web.toString(),
          copied: _copied,
          onCopy: () => unawaited(_copy(web.toString())),
        ),
      if (_openFailed)
        Text(
          l.packImportOpenFailed,
          style: managerMutedStyle(context).copyWith(color: t.danger),
        ),
    ];
  }

  Widget _directBody(BuildContext context, StencilRecipe recipe) {
    final l = AppL10n.of(context);
    final muted = managerMutedStyle(context);
    final owner = recipe.name;
    final usage = recipe.usage;
    final notice = recipe.notice;
    final address = recipe.sourceUrl;
    final url = address == null ? null : Uri.tryParse(address);
    final web = url != null && isWebAddress(url) ? url : null;
    final added = _outcome?.ok ?? false;
    final download = _download;
    final working = download != null || _busy;
    return ListView(
      padding: managerListPadding(context),
      children: [
        if (notice != null) ...[
          Text(notice, style: muted),
          const SizedBox(height: BoardSpace.xl),
        ],
        if (usage != null) ...[
          _Usage(heading: l.packDownloadUsageBy(owner), words: usage),
          const SizedBox(height: BoardSpace.m),
        ],
        ..._gap(_ownerPage(context, web, l.packDownloadOwnerPage(owner))),
        const SizedBox(height: BoardSpace.xl),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: BoardButton(
            key: const ValueKey('pack:download'),
            label: _updating ? l.packDownloadUpdate : l.packDownloadAdd,
            icon: LucideIcons.download,
            locked: _locked && !added,
            style: added ? BoardButtonStyle.tinted : BoardButtonStyle.prominent,
            size: BoardButtonSize.medium,
            busy: _busy,
            onPressed: working ? null : () => unawaited(_downloadAndAdd()),
          ),
        ),
        const SizedBox(height: BoardSpace.s),
        if (download != null)
          _DownloadProgress(progress: _progress, onCancel: download.cancel)
        else if (_busy)
          Text(l.packImportBuilding, style: muted)
        else
          Text(l.packDownloadFrom(owner), style: muted),
        if (_outcome case final outcome?) ...[
          const SizedBox(height: BoardSpace.s),
          _Result(outcome: outcome, name: owner),
        ],
        const SizedBox(height: BoardSpace.xl),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: BoardButton(
            key: const ValueKey('pack:choose'),
            label: l.packDownloadHaveZip,
            icon: LucideIcons.folderOpen,
            locked: _locked && !added,
            style: BoardButtonStyle.tinted,
            size: BoardButtonSize.medium,
            onPressed: working ? null : () => unawaited(_choose()),
          ),
        ),
      ],
    );
  }

  static List<Widget> _gap(List<Widget> children) => [
    for (var i = 0; i < children.length; i++) ...[
      if (i > 0) const SizedBox(height: BoardSpace.s),
      children[i],
    ],
  ];

  Widget _stepsBody(BuildContext context, StencilRecipe recipe) {
    final l = AppL10n.of(context);
    final muted = managerMutedStyle(context);
    final notice = recipe.notice;
    final address = recipe.sourceUrl;
    final url = address == null ? null : Uri.tryParse(address);
    final web = url != null && isWebAddress(url) ? url : null;
    final added = _outcome?.ok ?? false;
    return ListView(
      padding: managerListPadding(context),
      children: [
        if (notice != null) ...[
          Text(notice, style: muted),
          const SizedBox(height: BoardSpace.xl),
        ],
        ManagerStep(
          number: 1,
          text: l.packImportStepDownload,
          children: _ownerPage(context, web, l.packImportOpenPage),
        ),
        const SizedBox(height: BoardSpace.xl),
        ManagerStep(
          number: 2,
          text: l.packImportStepChoose,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: BoardButton(
                key: const ValueKey('pack:choose'),
                label: l.packImportChoose,
                icon: LucideIcons.folderOpen,
                locked: _locked && !added,
                style: added
                    ? BoardButtonStyle.tinted
                    : BoardButtonStyle.prominent,
                size: BoardButtonSize.medium,
                busy: _busy,
                onPressed: () => unawaited(_choose()),
              ),
            ),
            if (_busy) Text(l.packImportBuilding, style: muted),
            if (_outcome case final outcome?)
              _Result(outcome: outcome, name: recipe.name),
          ],
        ),
      ],
    );
  }
}

class _Usage extends StatelessWidget {
  const _Usage({required this.heading, required this.words});

  final String heading;
  final String words;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    return Column(
      key: const ValueKey('pack:usage'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(heading, style: managerMutedStyle(context)),
        const SizedBox(height: BoardSpace.s),
        DecoratedBox(
          decoration: BoardShape.decoration(
            radius: BoardRadii.of(context).field,
            color: t.fill,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BoardSpace.m,
              vertical: BoardSpace.s + 2,
            ),
            child: Text(
              '“$words”',
              style: type.subhead.copyWith(
                color: t.text,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DownloadProgress extends StatelessWidget {
  const _DownloadProgress({required this.progress, required this.onCancel});

  final PackDownloadProgress? progress;
  final VoidCallback onCancel;

  static double _mb(int bytes) => bytes / 1000000;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final p = progress;
    final total = p?.total;
    final done = _mb(p?.received ?? 0);
    final text = switch (p) {
      PackDownloadProgress(files: > 1) when total != null =>
        l.packDownloadProgressFiles(p.file + 1, p.files, done, _mb(total)),
      _ when total != null => l.packDownloadProgress(done, _mb(total)),
      _ => l.packDownloadProgressNoSize(done),
    };
    final fraction = p?.fraction;
    return Column(
      key: const ValueKey('pack:progress'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: SizedBox(
            height: 6,
            child: DecoratedBox(
              decoration: BoxDecoration(color: t.fill),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: (fraction ?? 0.04).clamp(0.04, 1.0),
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: t.accent),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: BoardSpace.s),
        Row(
          children: [
            Expanded(
              child: Text(
                text,
                key: const ValueKey('pack:progressText'),
                style: managerMutedStyle(context),
              ),
            ),
            const SizedBox(width: BoardSpace.s),
            BoardButton(
              key: const ValueKey('pack:cancel'),
              label: l.packDownloadCancel,
              style: BoardButtonStyle.plain,
              size: BoardButtonSize.small,
              onPressed: onCancel,
            ),
          ],
        ),
      ],
    );
  }
}

class _Address extends StatelessWidget {
  const _Address({
    required this.address,
    required this.copied,
    required this.onCopy,
  });

  final String address;
  final bool copied;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final l = AppL10n.of(context);
    return DecoratedBox(
      decoration: BoardShape.decoration(
        radius: BoardRadii.of(context).field,
        color: t.fill,
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: BoardSpace.m),
              child: SelectableText(
                address,
                maxLines: 1,
                style: managerMutedStyle(context).copyWith(color: t.text),
              ),
            ),
          ),
          ChromeButton(
            key: const ValueKey('pack:copy'),
            tooltip: copied ? l.packImportCopied : l.packImportCopyAddress,
            icon: copied ? LucideIcons.check : LucideIcons.copy,
            onPressed: onCopy,
          ),
        ],
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.outcome, required this.name});

  final PackImportOutcome outcome;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final ok = outcome.ok;
    final text = switch (outcome.problem) {
      null => l.packImportAdded(outcome.icons),
      PackImportProblem.notThisDownload => l.packImportNotThisDownload(name),
      PackImportProblem.unreadableZip => l.packImportUnreadable(
        outcome.file ?? '',
      ),
      PackImportProblem.failed => l.packImportFailed,
      PackImportProblem.downloadFailed => l.packDownloadFailed(name),
      PackImportProblem.unexpectedDownload => l.packDownloadUnexpected(name),
      PackImportProblem.cancelled => l.packDownloadCancelled,
    };
    if (outcome.problem == PackImportProblem.cancelled) {
      return Text(
        text,
        key: const ValueKey('pack:cancelled'),
        style: managerMutedStyle(context),
      );
    }
    final color = ok ? t.text : t.danger;
    return Row(
      key: ValueKey(ok ? 'pack:added' : 'pack:problem'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            ok ? LucideIcons.circleCheck : LucideIcons.circleAlert,
            size: BoardMetrics.of(context).glyph * 0.8,
            color: ok ? t.accent : t.danger,
          ),
        ),
        const SizedBox(width: BoardSpace.s),
        Expanded(
          child: Text(
            text,
            style: managerMutedStyle(context).copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.done, required this.onDone});

  final bool done;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: t.border, width: BoardShape.hairline(context)),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: BoardMetrics.screenMargin(
            MediaQuery.sizeOf(context).width,
          ),
          vertical: BoardSpace.s + 2,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                kIsWeb ? l.packImportLocalWeb : l.packImportLocal,
                style: managerMutedStyle(context),
              ),
            ),
            if (done) ...[
              const SizedBox(width: BoardSpace.m),
              BoardButton(
                key: const ValueKey('pack:done'),
                label: l.packImportDone,
                size: BoardButtonSize.medium,
                onPressed: onDone,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
