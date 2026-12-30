library;

import 'dart:collection';

final Expando<bool> _frozen = Expando<bool>('jsonFrozen');

T markFrozen<T extends Object>(T v) {
  _frozen[v] = true;
  return v;
}

bool isJsonFrozen(Object v) => _frozen[v] == true;

Map<String, Object?> adoptFrozenMap(Map<String, Object?> freshMap) =>
    markFrozen(UnmodifiableMapView<String, Object?>(freshMap));
