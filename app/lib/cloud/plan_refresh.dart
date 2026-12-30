library;

import 'dart:convert';

import 'package:http/http.dart' as http;

import 'cloud_account.dart';

enum PlanRefresh { plus, free, failed }

Future<PlanRefresh> refreshServerPlan(CloudAccount account) async {
  if (!account.isSignedIn) return PlanRefresh.failed;
  final http.Response r;
  try {
    r = await account.authorizedSend(
      (bearer) =>
          http.Request('POST', account.config.site.resolve('/api/plan/refresh'))
            ..headers.addAll(account.siteHeaders(bearer))
            ..body = '{}',
    );
  } on CloudException {
    return PlanRefresh.failed;
  }
  if (r.statusCode != 200) return PlanRefresh.failed;
  try {
    if (jsonDecode(r.body) case {'plus': final bool plus}) {
      return plus ? PlanRefresh.plus : PlanRefresh.free;
    }
  } on FormatException {}
  return PlanRefresh.failed;
}
