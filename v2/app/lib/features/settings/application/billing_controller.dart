import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../../core/data/billing_service.dart';
import '../../../core/providers.dart';
import 'settings_providers.dart';

/// What the payment dialog shows after an action; the UI picks the text.
enum BillingMessage { purchased, pending, failed, restored, nothingToRestore, storeUnavailable }

class BillingState {
  const BillingState({this.available = false, this.product, this.busy = false, this.message, this.messageTick = 0});

  /// Play Store reachable and the product is known.
  final bool available;

  /// Premium product with its store price; null until loaded.
  final ProductDetails? product;

  /// A purchase or restore is in progress.
  final bool busy;

  /// Last result to show once (a toast); [messageTick] changes each time.
  final BillingMessage? message;
  final int messageTick;

  BillingState copyWith({bool? available, ProductDetails? product, bool? busy, BillingMessage? message}) {
    return BillingState(
      available: available ?? this.available,
      product: product ?? this.product,
      busy: busy ?? this.busy,
      message: message ?? this.message,
      messageTick: message == null ? messageTick : messageTick + 1,
    );
  }
}

/// Google Play purchase of premium (billing plan, scope.md O4). Started once
/// from the home shell: it listens to Play, re-checks ownership on every
/// launch and keeps [premiumProvider] in sync. No server.
class BillingController extends Notifier<BillingState> {
  StreamSubscription<List<PurchaseDetails>>? _sub;

  BillingService get _service => ref.read(billingServiceProvider);

  @override
  BillingState build() {
    ref.onDispose(() => _sub?.cancel());
    Future.microtask(_start);
    return const BillingState();
  }

  Future<void> _start() async {
    try {
      _sub = _service.purchases.listen(_onPurchases, onError: (_) {});
      if (!await _service.isAvailable()) return;
      final product = await _service.premiumProduct();
      state = state.copyWith(available: product != null, product: product);
      await _syncOwnership();
    } catch (_) {
      // No Play Store / plugin (tests, other platforms): stay unavailable and
      // keep the cached entitlement.
    }
  }

  /// Asks Play what the account owns; turns premium on or off accordingly.
  /// Returns whether premium is owned, or null when Play could not be asked
  /// (the cached value is kept then, so premium survives offline launches).
  Future<bool?> _syncOwnership() async {
    final owned = await _service.ownedPurchases();
    if (owned == null) return null;
    var hasPremium = false;
    for (final p in owned) {
      if (p.productID != kPremiumProductId) continue;
      if (p.status == PurchaseStatus.purchased || p.status == PurchaseStatus.restored) {
        hasPremium = true;
        if (p.pendingCompletePurchase) await _service.complete(p);
      }
    }
    await ref.read(premiumProvider.notifier).setOwned(hasPremium);
    return hasPremium;
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.productID != kPremiumProductId) continue;
      switch (p.status) {
        case PurchaseStatus.pending:
          // e.g. paying in cash at a store: premium turns on when Play
          // reports the payment (next update or next launch).
          state = state.copyWith(busy: false, message: BillingMessage.pending);
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await ref.read(premiumProvider.notifier).setOwned(true);
          state = state.copyWith(busy: false, message: p.status == PurchaseStatus.restored
              ? BillingMessage.restored : BillingMessage.purchased);
        case PurchaseStatus.error:
          state = state.copyWith(busy: false, message: BillingMessage.failed);
        case PurchaseStatus.canceled:
          state = state.copyWith(busy: false);
      }
      if (p.pendingCompletePurchase) {
        try {
          await _service.complete(p);
        } catch (_) {
          // Retried on the next launch by _syncOwnership.
        }
      }
    }
  }

  /// "결제하기": opens the Play purchase sheet.
  Future<void> buy() async {
    final product = state.product;
    if (product == null) {
      state = state.copyWith(message: BillingMessage.storeUnavailable);
      return;
    }
    if (state.busy) return;
    state = state.copyWith(busy: true);
    try {
      final started = await _service.buy(product);
      if (!started) state = state.copyWith(busy: false, message: BillingMessage.failed);
    } catch (_) {
      // Most often "already owned" (bought on another phone): restore instead.
      state = state.copyWith(busy: false);
      await restore();
    }
  }

  /// "구매 복원": same Google account → premium back.
  Future<void> restore() async {
    if (state.busy) return;
    state = state.copyWith(busy: true);
    if (Platform.isIOS) {
      try {
        await _service.restorePurchases();
        // StoreKit reports restored transactions through the purchase stream.
        // It does not reliably report an empty restore result here.
        state = state.copyWith(busy: false);
      } catch (_) {
        state = state.copyWith(busy: false, message: BillingMessage.failed);
      }
      return;
    }
    bool? owned;
    try {
      owned = await _syncOwnership();
    } catch (_) {
      owned = null;
    }
    state = state.copyWith(
      busy: false,
      message: switch (owned) {
        true => BillingMessage.restored,
        false => BillingMessage.nothingToRestore,
        null => BillingMessage.storeUnavailable,
      },
    );
  }
}

final billingProvider = NotifierProvider<BillingController, BillingState>(BillingController.new);
