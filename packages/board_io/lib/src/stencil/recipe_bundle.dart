library;

import 'dart:convert';

import 'ids_lock.dart';
import 'stencil_recipe.dart';

final class StencilRecipeBundle {
  StencilRecipeBundle(this.recipe, this.lock) {
    if (lock.pack != recipe.id) {
      throw FormatException(
        'recipe "${recipe.id}" paired with the ids.lock of "${lock.pack}"',
      );
    }
  }

  final StencilRecipe recipe;

  final IdsLock lock;

  static StencilRecipeBundle decode(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException catch (e) {
      throw FormatException('recipe bundle: ${e.message}');
    }
    if (json is! Map) {
      throw const FormatException('recipe bundle: not an object');
    }
    final recipe = StencilRecipe.fromJson(json['recipe']);
    final lock = json['lock'] == null
        ? IdsLock.empty(recipe.id)
        : IdsLock.fromJson(json['lock']);
    return StencilRecipeBundle(recipe, lock);
  }

  String encode() =>
      '${const JsonEncoder.withIndent('  ').convert({'recipe': recipe.toJson(), 'lock': lock.toJson()})}\n';
}
