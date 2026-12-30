library;

import 'package:flutter/foundation.dart';

import '../cloud/cloud_account.dart';
import 'account_plan_bridge.dart';
import 'purchase_bridge.dart';

PurchaseBridge choosePurchaseBridge({
  required bool web,
  required TargetPlatform platform,
  required CloudAccount? cloud,
  required bool dodo,
  required PurchaseBridge Function(CloudAccount cloud) dodoBridge,
  required PurchaseBridge Function(String key) revenueCat,
  String appleKey = '',
  String googleKey = '',
  bool preview = false,
}) {
  if (web) {
    if (cloud == null) return const NoStoreBridge();
    return dodo ? dodoBridge(cloud) : AccountPlanBridge(cloud);
  }
  final key = switch (platform) {
    TargetPlatform.iOS || TargetPlatform.macOS => appleKey,
    TargetPlatform.android => googleKey,
    _ => '',
  };
  if (key.isNotEmpty) return revenueCat(key);
  final desktop =
      platform == TargetPlatform.windows || platform == TargetPlatform.linux;
  if (desktop && cloud != null && dodo) return dodoBridge(cloud);
  return preview ? PreviewPurchaseBridge() : const NoStoreBridge();
}
