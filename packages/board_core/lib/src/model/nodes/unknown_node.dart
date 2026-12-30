part of '../node.dart';

final class UnknownNode extends Node {
  UnknownNode(super.id, this.kind, super.props) : super._();

  @override
  final String kind;
}
