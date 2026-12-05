import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folderssok/core/data/billing_service.dart';
import 'package:folderssok/core/providers.dart';
import 'package:folderssok/features/settings/application/billing_controller.dart';
import 'package:folderssok/features/settings/application/settings_providers.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

PurchaseDetails _purchase(PurchaseStatus status, {bool pending = false}) {
  return PurchaseDetails(
    productID: kPremiumProductId,
    purchaseID: 'GPA.1',
    verificationData: PurchaseVerificationData(localVerificationData: '', serverVerificationData: '', source: 'test'),
    transactionDate: '0',
    status: status,
  )..pendingCompletePurchase = pending;
}

class _FakeBilling extends BillingService {
  final controller = StreamController<List<PurchaseDetails>>.broadcast();
  bool available = true;

  /// What Play says the account owns; null = Play unreachable.
  List<PurchaseDetails>? owned = const [];
  final completed = <PurchaseDetails>[];
  int buyCalls = 0;
  bool throwOnBuy = false;

  @override
  Stream<List<PurchaseDetails>> get purchases => controller.stream;
  @override
  Future<bool> isAvailable() async => available;
  @override
  Future<ProductDetails?> premiumProduct() async => ProductDetails(
        id: kPremiumProductId,
        title: 'Premium',
        description: '',
        price: '₩4,900',
        rawPrice: 4900,
        currencyCode: 'KRW',
      );
  @override
  Future<bool> buy(ProductDetails product) async {
    buyCalls++;
    if (throwOnBuy) throw Exception('itemAlreadyOwned');
    return true;
  }

  @override
  Future<void> complete(PurchaseDetails purchase) async => completed.add(purchase);
  @override
  Future<List<PurchaseDetails>?> ownedPurchases() async => owned;
}

void main() {
  late _FakeBilling billing;

  Future<ProviderContainer> start({Map<String, Object> prefs = const {}}) async {
    SharedPreferences.setMockInitialValues(prefs);
    final sp = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      billingServiceProvider.overrideWithValue(billing),
    ]);
    addTearDown(container.dispose);
    container.read(billingProvider);
    await pumpEventQueue();
    return container;
  }

  setUp(() => billing = _FakeBilling());

  test('loads the store price and stays free without a purchase', () async {
    final c = await start();
    expect(c.read(billingProvider).available, isTrue);
    expect(c.read(billingProvider).product?.price, '₩4,900');
    expect(c.read(premiumProvider), isFalse);
  });

  test('a purchase turns premium on, is acknowledged and is cached', () async {
    final c = await start();
    await c.read(billingProvider.notifier).buy();
    expect(c.read(billingProvider).busy, isTrue);
    final p = _purchase(PurchaseStatus.purchased, pending: true);
    billing.controller.add([p]);
    await pumpEventQueue();
    expect(c.read(premiumProvider), isTrue);
    expect(c.read(billingProvider).message, BillingMessage.purchased);
    expect(c.read(billingProvider).busy, isFalse);
    expect(billing.completed, [p]);
    expect(c.read(appPrefsProvider).premiumOwned, isTrue);
  });

  test('a pending payment does not unlock premium yet', () async {
    final c = await start();
    billing.controller.add([_purchase(PurchaseStatus.pending)]);
    await pumpEventQueue();
    expect(c.read(premiumProvider), isFalse);
    expect(c.read(billingProvider).message, BillingMessage.pending);
  });

  test('launch with an owned, unacknowledged purchase: premium on and acknowledged', () async {
    billing.owned = [_purchase(PurchaseStatus.purchased, pending: true)];
    final c = await start();
    expect(c.read(premiumProvider), isTrue);
    expect(billing.completed, hasLength(1));
  });

  test('a refund (purchase no longer owned) takes premium away on launch', () async {
    billing.owned = const [];
    final c = await start(prefs: {'v2.premiumOwned': true});
    expect(c.read(premiumProvider), isFalse);
  });

  test('offline launch keeps the cached premium', () async {
    billing.owned = null;
    final c = await start(prefs: {'v2.premiumOwned': true});
    expect(c.read(premiumProvider), isTrue);
  });

  test('restore reports what Play says', () async {
    final c = await start();
    await c.read(billingProvider.notifier).restore();
    expect(c.read(billingProvider).message, BillingMessage.nothingToRestore);

    billing.owned = [_purchase(PurchaseStatus.purchased)];
    await c.read(billingProvider.notifier).restore();
    expect(c.read(billingProvider).message, BillingMessage.restored);
    expect(c.read(premiumProvider), isTrue);

    billing.owned = null;
    await c.read(billingProvider.notifier).restore();
    expect(c.read(billingProvider).message, BillingMessage.storeUnavailable);
  });

  test('buying an item already owned (other phone) restores it', () async {
    billing.throwOnBuy = true;
    billing.owned = [_purchase(PurchaseStatus.purchased)];
    final c = await start();
    await c.read(premiumProvider.notifier).setOwned(false);
    await c.read(billingProvider.notifier).buy();
    expect(c.read(premiumProvider), isTrue);
    expect(c.read(billingProvider).message, BillingMessage.restored);
  });

  test('without the Play Store nothing can be bought', () async {
    billing.available = false;
    final c = await start();
    expect(c.read(billingProvider).available, isFalse);
    await c.read(billingProvider.notifier).buy();
    expect(billing.buyCalls, 0);
    expect(c.read(billingProvider).message, BillingMessage.storeUnavailable);
  });
}
