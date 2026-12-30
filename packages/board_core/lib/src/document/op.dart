library;

import '../model/props.dart';
import '../util/frozen.dart';
import '../util/ids.dart';
import '../util/json.dart';

const String _kOp = 'op';
const String _kId = 'id';
const String _kKind = 'kind';
const String _kProps = 'props';
const String _kCreate = 'create';
const String _kUpdate = 'update';
const String _kDelete = 'delete';

sealed class Op {
  const Op(this.id);

  final NodeId id;

  Json toJson();

  static Op fromJson(Json json) {
    final id = json[_kId];
    if (id is! String) throw FormatException('op without a string id', json);
    final props = json[_kProps];
    switch (json[_kOp]) {
      case _kCreate:
        final kind = json[_kKind];
        if (kind is! String) {
          throw FormatException('create op without a string kind', json);
        }
        if (props != null && props is! Map<String, Object?>) {
          throw FormatException('create op props must be an object', json);
        }
        return CreateOp(
          NodeId(id),
          kind,
          props == null ? Props.empty : Props(props as Map<String, Object?>),
        );
      case _kUpdate:
        if (props is! Map<String, Object?>) {
          throw FormatException('update op props must be an object', json);
        }
        return UpdateOp(NodeId(id), props);
      case _kDelete:
        return DeleteOp(NodeId(id));
      default:
        throw FormatException('unknown op', json);
    }
  }

  @override
  bool operator ==(Object other) =>
      other is Op &&
      other.runtimeType == runtimeType &&
      jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => jsonHash(toJson());

  @override
  String toString() => 'Op(${toJson()})';
}

final class CreateOp extends Op {
  const CreateOp(super.id, this.kind, this.props);

  final String kind;

  final Props props;

  @override
  Json toJson() => {
    _kOp: _kCreate,
    _kId: id.value,
    _kKind: kind,
    _kProps: props.toJson(),
  };
}

final class UpdateOp extends Op {
  UpdateOp(super.id, Map<String, Object?> patch) : patch = _freezePatch(patch);

  final Map<String, Object?> patch;

  @override
  Json toJson() => {_kOp: _kUpdate, _kId: id.value, _kProps: patch};

  static Map<String, Object?> _freezePatch(Map<String, Object?> patch) {
    if (isJsonFrozen(patch)) return patch;
    return adoptFrozenMap({
      for (final e in patch.entries) e.key: jsonFreeze(e.value),
    });
  }
}

final class DeleteOp extends Op {
  const DeleteOp(super.id);

  @override
  Json toJson() => {_kOp: _kDelete, _kId: id.value};
}
