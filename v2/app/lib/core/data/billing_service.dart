import 'dart:async';
import 'dart:io';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

/// Play Console in-app product (one-time, non-consumable). See
/// sdd_v2/scope.md O4 and the billing plan.
const String kPremiumProductId = 'premium_lifetime';

/// Thin wrapper over `in_app_purchase` (Google Play Billing). No server:
/// Play keeps the purchase on the user's Google account, so the app asks Play
/// what the account owns. Overridden with a fake in tests.
class BillingService {
  InAppPurchase get _iap => InAppPurchase.instance;

  /// Purchase updates from Play (new purchases, pending ones finishing,
  /// restores).
  Stream<List<PurchaseDetails>> get purchases => _iap.purchaseStream;

  /// False without the Play Store (emulator image without Play, sideloaded
  /// builds on some devices, other platforms).
  Future<bool> isAvailable() => _iap.isAvailable();

  /// The premium product with its store price (e.g. "₩4,900"), or null when
  /// Play does not know it (not published yet, wrong id).
  Future<ProductDetails?> premiumProduct() async {
    final response = await _iap.queryProductDetails({kPremiumProductId});
    if (response.productDetails.isEmpty) return null;
    return response.productDetails.first;
  }

  /// Opens the Play purchase sheet. The result arrives on [purchases].
  Future<bool> buy(ProductDetails product) =>
      _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));

  /// Acknowledges a purchase. Play refunds purchases that are not
  /// acknowledged within 3 days.
  Future<void> complete(PurchaseDetails purchase) => _iap.completePurchase(purchase);

  /// What this Google account owns right now. Refunded or revoked purchases
  /// are no longer listed, so this also takes premium away after a refund.
  /// Null when Play could not be asked (offline, no Play Store).
  Future<List<PurchaseDetails>?> ownedPurchases() async {
    if (!Platform.isAndroid) return null;
    final android = _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
    final response = await android.queryPastPurchases();
    if (response.error != null) return null;
    return response.pastPurchases;
  }

  /// StoreKit sends restored purchases through [purchases].
  Future<void> restorePurchases() => _iap.restorePurchases();
}
