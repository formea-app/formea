library;

import 'package:board_io/board_io.dart';

import '../ai/ai_client.dart';
import '../brand.dart';
import '../l10n/generated/app_l10n.dart';
import '../pdf/pdf_engine.dart';
import '../platform/file_dialogs.dart';
import '../sync/cloud_sync.dart' show CloudNotice, CloudNoticeKind;

enum OpenProblem { notABoardFile, corrupt, needsNewerApp, unreadable }

sealed class ShellNotice {
  const ShellNotice();
}

final class SaveFailedNotice extends ShellNotice {
  const SaveFailedNotice(this.title);

  final String title;
}

final class OpenFailedNotice extends ShellNotice {
  const OpenFailedNotice(this.problem, this.name);

  final OpenProblem problem;

  final String name;
}

final class ImportFailedNotice extends ShellNotice {
  const ImportFailedNotice(this.error, this.name);

  final DrawioImportError error;

  final String name;
}

final class PdfImportFailedNotice extends ShellNotice {
  const PdfImportFailedNotice(this.problem, this.name);

  final PdfProblem problem;

  final String name;
}

final class CloudCopyNotice extends ShellNotice {
  const CloudCopyNotice(this.notice);

  final CloudNotice notice;
}

final class OutsideNoticesNotice extends ShellNotice {
  const OutsideNoticesNotice(this.notices);

  final List<OutsideNotice> notices;
}

final class ExportedNotice extends ShellNotice {
  const ExportedNotice(this.kind);

  final FileKind kind;
}

final class ExportFailedNotice extends ShellNotice {
  const ExportFailedNotice(this.kind);

  final FileKind kind;
}

final class HistoryNotice extends ShellNotice {
  const HistoryNotice({required this.isUndo});

  final bool isUndo;
}

final class RestHandNotice extends ShellNotice {
  const RestHandNotice();
}

final class AiDoneNotice extends ShellNotice {
  const AiDoneNotice(this.kind, {this.remaining});

  final AiKind kind;

  final int? remaining;
}

final class AiProblemNotice extends ShellNotice {
  const AiProblemNotice(this.problem);

  final AiProblem problem;
}

final class AiPlanPendingNotice extends ShellNotice {
  const AiPlanPendingNotice();
}

final class ShapesAddedNotice extends ShellNotice {
  const ShapesAddedNotice(this.count, {this.partsLeftOut = false});

  final int count;

  final bool partsLeftOut;
}

final class ShapeUploadFailedNotice extends ShellNotice {
  const ShapeUploadFailedNotice(this.name, this.problem);

  final String name;

  final SvgShapeProblem problem;
}

final class ShapeSaveFailedNotice extends ShellNotice {
  const ShapeSaveFailedNotice();
}

final class VersionFailedNotice extends ShellNotice {
  const VersionFailedNotice();
}

bool _isPicture(String name) =>
    RegExp(r'\.(svg|png)$', caseSensitive: false).hasMatch(name);

String describeNotice(AppL10n l, ShellNotice notice) => switch (notice) {
  SaveFailedNotice(:final title) => l.noticeSaveFailed(title),
  OpenFailedNotice(:final problem, :final name) => switch (problem) {
    OpenProblem.notABoardFile => l.noticeNotABoardFile(name),
    OpenProblem.corrupt => l.noticeCorruptFile(name),
    OpenProblem.needsNewerApp => l.noticeNeedsNewerApp(name),
    OpenProblem.unreadable => l.noticeUnreadableFile(name),
  },
  ImportFailedNotice(:final error, :final name) => switch (error) {
    DrawioImportError.notDrawio when _isPicture(name) => l.noticePictureOnly(
      name,
    ),
    DrawioImportError.notDrawio => l.noticeNotDrawio(name),
    DrawioImportError.malformed => l.noticeMalformedDrawio(name),
    DrawioImportError.tooLarge => l.noticeDrawioTooLarge(name),
  },
  PdfImportFailedNotice(:final problem, :final name) => switch (problem) {
    PdfProblem.password => l.noticePdfPassword(name),
    PdfProblem.broken => l.noticePdfUnreadable(name),
    PdfProblem.tooLarge => l.noticePdfTooLarge(name),
  },
  OutsideNoticesNotice(:final notices) => [
    for (final n in notices) describeOutsideNotice(l, n),
  ].join(' '),
  ExportedNotice() => l.noticeExported,
  ExportFailedNotice() => l.noticeExportFailed,
  HistoryNotice(:final isUndo) =>
    isUndo ? l.noticeUndoPartial : l.noticeRedoPartial,
  RestHandNotice() => l.noticeRestHand,
  AiDoneNotice(:final kind, :final remaining) => [
    switch (kind) {
      AiKind.create => l.aiDoneCreate,
      AiKind.organize => l.aiDoneOrganize,
      AiKind.complete => l.aiDoneComplete,
      AiKind.shape => l.aiDoneShape,
    },
    if (remaining != null) l.aiRemaining(remaining),
  ].join(' '),
  AiProblemNotice(:final problem) => describeAiProblem(l, problem),
  AiPlanPendingNotice() => l.aiPlanPending(AppBrand.plusName),
  ShapesAddedNotice(:final count, :final partsLeftOut) => [
    l.shapesAdded(count),
    if (partsLeftOut) l.shapesPartsLeftOut,
  ].join(' '),
  ShapeUploadFailedNotice(:final name, :final problem) => switch (problem) {
    SvgShapeProblem.unreadable => l.shapeUploadUnreadable(name),
    SvgShapeProblem.noDrawing => l.shapeUploadNoDrawing(name),
    SvgShapeProblem.tooLarge => l.shapeUploadTooLarge(name),
  },
  ShapeSaveFailedNotice() => l.shapeUploadFailed,
  VersionFailedNotice() => l.versionFailed,
  CloudCopyNotice(:final notice) => describeCloudNotice(l, notice),
};

String describeCloudNotice(AppL10n l, CloudNotice n) {
  final title = n.title.isEmpty ? l.untitled : n.title;
  return switch (n.kind) {
    CloudNoticeKind.refused => l.cloudNoticeRefused(title),
    CloudNoticeKind.removed => l.cloudNoticeRemoved(title),
    CloudNoticeKind.ownerNeedsPlus => l.cloudNoticeOwnerNeedsPlus(
      title,
      AppBrand.plusName,
    ),
  };
}

String describeAiProblem(AppL10n l, AiProblem p) => switch (p) {
  AiProblem.signedOut => l.aiSignedOut,
  AiProblem.needsPlus => l.aiNeedsPlus(AppBrand.plusName),
  AiProblem.limitReached => l.aiLimitReached,
  AiProblem.declined => l.aiDeclined,
  AiProblem.incomplete => l.aiIncomplete,
  AiProblem.tooLarge => l.aiTooLarge,
  AiProblem.slowDown => l.aiSlowDown,
  AiProblem.busy => l.aiBusy,
  AiProblem.unavailable => l.aiUnavailable,
  AiProblem.network => l.aiNetwork,
  AiProblem.badAnswer => l.aiBadAnswer,
};

String describeOutsideNotice(AppL10n l, OutsideNotice n) {
  final d = n.detail;
  final text = switch (n.kind) {
    OutsideNoticeKind.unsupported => l.outsideUnsupported(n.count, d),
    OutsideNoticeKind.unreadableImage => l.outsideUnreadableImage(n.count, d),
    OutsideNoticeKind.unconvertedImage => l.outsideUnconvertedImage(n.count, d),
    OutsideNoticeKind.imageTooLarge => l.outsideImageTooLarge(n.count),
    OutsideNoticeKind.pasteTooLarge => l.outsidePasteTooLarge,
    OutsideNoticeKind.tooManyPictures => l.outsideTooManyPictures(n.count),
    OutsideNoticeKind.textTruncated => l.outsideTextTruncated,
    OutsideNoticeKind.newerClipboard => l.outsideNewerClipboard,
    OutsideNoticeKind.failed => l.outsideFailed(n.count, d),
  };
  return text.trim();
}
