import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/credit_store.dart';
import 'auth_service.dart';

enum IapEventType { purchased, restored, pending, error }

class IapEvent {
  final IapEventType type;
  final String? productId;
  final int? newBalance;
  final String? detail;

  const IapEvent({
    required this.type,
    this.productId,
    this.newBalance,
    this.detail,
  });
}

class IapRestoreResult {
  final int restoredCount;
  final int pendingCount;
  final bool storeAvailable;

  const IapRestoreResult({
    required this.restoredCount,
    required this.pendingCount,
    required this.storeAvailable,
  });
}

/// Layanan IAP terpusat untuk Google Play Billing:
/// - Satu listener tunggal pada `purchaseStream` (mencegah konsumsi ganda lintas layar).
/// - `autoConsume: false` di Android sehingga `consumePurchase` hanya dipanggil SETELAH
///   kredit berhasil ditulis ke `CreditStore` dan token pembelian dicatat.
/// - Pemulihan otomatis transaksi tertunda (QRIS/E-Wallet/aplikasi tertutup) saat
///   inisialisasi, app resume, maupun lewat tombol Cek & Pulihkan manual.
class IapService {
  IapService._();

  static final IapService instance = IapService._();

  static const String iqProProductId = 'iq_pro_10_kredit';
  static const String warteggProductId = 'wartegg_premium_01';
  static const String eqSqProductId = 'premium_credits_eq_sq_5';

  static const String _processedTokensKey = 'processed_purchase_tokens';
  static const int _maxStoredTokens = 200;

  static const Map<String, ({String creditKey, int amount})> creditCatalog = {
    iqProProductId: (creditKey: CreditStore.kIqPro, amount: 10),
    warteggProductId: (creditKey: CreditStore.kWartegg, amount: 5),
    eqSqProductId: (creditKey: CreditStore.kEqSq, amount: 5),
  };

  final StreamController<IapEvent> _eventsController =
      StreamController<IapEvent>.broadcast();

  Stream<IapEvent> get events => _eventsController.stream;

  final ValueNotifier<int> productsRevision = ValueNotifier<int>(0);

  final Map<String, ProductDetails> _productsById = <String, ProductDetails>{};
  final Set<String> _inFlightTokens = <String>{};

  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  Future<void>? _initFuture;
  bool _isStoreAvailable = false;
  DateTime? _lastSilentRestoreAt;

  ProductDetails? getProduct(String productId) => _productsById[productId];

  bool get isStoreAvailable => _isStoreAvailable;

  /// Menginisialisasi listener tunggal IAP, memuat katalog 3 SKU, dan memeriksa
  /// pembelian yang belum dikonsumsi secara idempoten.
  Future<void> initialize() {
    if (_initFuture != null) {
      return _initFuture!;
    }
    _initFuture = _performInitialize();
    return _initFuture!;
  }

  Future<void> _performInitialize() async {
    final iap = InAppPurchase.instance;
    _purchaseSubscription ??= iap.purchaseStream.listen(
      _handlePurchaseUpdates,
      onDone: () {
        _purchaseSubscription = null;
      },
      onError: (Object error) {
        debugPrint('Error IAP purchaseStream: $error');
        _eventsController.add(
          IapEvent(type: IapEventType.error, detail: error.toString()),
        );
      },
    );

    await ensureProductsLoaded();
    await restorePendingPurchases(silent: true);
  }

  Future<bool> ensureProductsLoaded() async {
    try {
      final iap = InAppPurchase.instance;
      _isStoreAvailable = await iap.isAvailable();
      if (!_isStoreAvailable) {
        return false;
      }

      final response = await iap.queryProductDetails(
        creditCatalog.keys.toSet(),
      );
      for (final prod in response.productDetails) {
        _productsById[prod.id] = prod;
      }
      productsRevision.value++;
      return response.productDetails.isNotEmpty;
    } catch (e) {
      debugPrint('Gagal memuat produk IAP: $e');
      return false;
    }
  }

  /// Memulai pembelian produk consumable dengan `autoConsume: false` pada Android
  /// supaya Google Play tidak mengonsumsi transaksi sebelum kredit tercatat aman.
  Future<bool> buyProduct(String productId) async {
    await initialize();
    ProductDetails? prod = _productsById[productId];
    if (prod == null) {
      await ensureProductsLoaded();
      prod = _productsById[productId];
    }
    if (prod == null) {
      return false;
    }

    // Pulihkan transaksi tertunda (mis. SKU sama yang sempat nyangkut)
    // sebelum membuka sheet pembayaran Google Play yang baru.
    await restorePendingPurchases(silent: true);

    final iap = InAppPurchase.instance;
    final param = PurchaseParam(productDetails: prod);
    final bool autoConsume = kIsWeb || !Platform.isAndroid;
    return iap.buyConsumable(purchaseParam: param, autoConsume: autoConsume);
  }

  /// Memberikan kredit secara atomik dan idempoten untuk sebuah token pembelian.
  /// - Menolak SKU yang tidak dikenal tanpa menelannya.
  /// - Menolak status belum lunas (`isPurchased == false`, mis. QRIS pending).
  /// - Mencegah kredit ganda jika token yang sama diproses ulang saat retry consume.
  @visibleForTesting
  static Future<({bool credited, bool alreadyProcessed, int? newBalance})>
      deliverCreditForToken({
    required String productId,
    required String token,
    required bool isPurchased,
    SharedPreferences? prefsOverride,
  }) async {
    final entry = creditCatalog[productId];
    if (entry == null) {
      return (credited: false, alreadyProcessed: false, newBalance: null);
    }

    if (!isPurchased) {
      return (credited: false, alreadyProcessed: false, newBalance: null);
    }

    final prefs = prefsOverride ?? await SharedPreferences.getInstance();
    final List<String> processed = List<String>.from(
      prefs.getStringList(_processedTokensKey) ?? const <String>[],
    );

    if (token.isNotEmpty && processed.contains(token)) {
      return (credited: false, alreadyProcessed: true, newBalance: null);
    }

    final int newBalance = await CreditStore.beri(entry.creditKey, entry.amount);

    if (token.isNotEmpty) {
      processed.add(token);
      if (processed.length > _maxStoredTokens) {
        processed.removeRange(0, processed.length - _maxStoredTokens);
      }
      await prefs.setStringList(_processedTokensKey, processed);
    }

    return (credited: true, alreadyProcessed: false, newBalance: newBalance);
  }

  Future<void> _handlePurchaseUpdates(
    List<PurchaseDetails> purchaseDetailsList,
  ) async {
    for (final purchase in purchaseDetailsList) {
      await _processSinglePurchase(purchase, isRestoreFlow: false);
    }
  }

  Future<bool> _processSinglePurchase(
    PurchaseDetails purchase, {
    required bool isRestoreFlow,
  }) async {
    if (!creditCatalog.containsKey(purchase.productID)) {
      debugPrint('Abaikan SKU IAP tidak dikenal: ${purchase.productID}');
      return false;
    }

    if (purchase.status == PurchaseStatus.pending) {
      if (!isRestoreFlow) {
        _eventsController.add(
          IapEvent(type: IapEventType.pending, productId: purchase.productID),
        );
      }
      return false;
    }

    if (purchase.status == PurchaseStatus.error) {
      if (!isRestoreFlow) {
        _eventsController.add(
          IapEvent(
            type: IapEventType.error,
            productId: purchase.productID,
            detail: purchase.error?.message,
          ),
        );
      }
      return false;
    }

    if (purchase.status == PurchaseStatus.canceled) {
      return false;
    }

    if (purchase.status != PurchaseStatus.purchased &&
        purchase.status != PurchaseStatus.restored) {
      return false;
    }

    bool isActuallyPurchased = true;
    if (!kIsWeb && Platform.isAndroid && purchase is GooglePlayPurchaseDetails) {
      final state = purchase.billingClientPurchase.purchaseState;
      if (state == PurchaseStateWrapper.pending) {
        if (!isRestoreFlow) {
          _eventsController.add(
            IapEvent(type: IapEventType.pending, productId: purchase.productID),
          );
        }
        return false;
      }
      if (state != PurchaseStateWrapper.purchased) {
        isActuallyPurchased = false;
      }
    }

    final String serverToken =
        purchase.verificationData.serverVerificationData.trim();
    final String fallbackId = (purchase.purchaseID ?? '').trim();
    final String token = serverToken.isNotEmpty ? serverToken : fallbackId;

    if (token.isNotEmpty && !_inFlightTokens.add(token)) {
      return false;
    }

    try {
      final result = await deliverCreditForToken(
        productId: purchase.productID,
        token: token,
        isPurchased: isActuallyPurchased,
      );

      if (result.credited) {
        AuthService.refreshTrigger.value++;
        unawaited(AuthService().syncDataNow().catchError((Object _) {}));
        _eventsController.add(
          IapEvent(
            type: isRestoreFlow ? IapEventType.restored : IapEventType.purchased,
            productId: purchase.productID,
            newBalance: result.newBalance,
          ),
        );
      }

      // Hanya konsumsi / akui transaksi SETELAH kredit dipastikan masuk atau
      // token sudah pernah dikreditkan sebelumnya.
      if (result.credited || result.alreadyProcessed) {
        await _consumeOrCompletePurchase(purchase);
      }

      return result.credited;
    } finally {
      if (token.isNotEmpty) {
        _inFlightTokens.remove(token);
      }
    }
  }

  Future<void> _consumeOrCompletePurchase(PurchaseDetails purchase) async {
    final iap = InAppPurchase.instance;
    try {
      if (!kIsWeb && Platform.isAndroid) {
        final addition = iap
            .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
        final BillingResultWrapper billingRes =
            await addition.consumePurchase(purchase);
        if (billingRes.responseCode != BillingResponse.ok) {
          debugPrint(
            'Consume IAP gagal (${billingRes.responseCode}): ${billingRes.debugMessage}',
          );
        }
      } else if (purchase.pendingCompletePurchase) {
        await iap.completePurchase(purchase);
      }
    } catch (e) {
      debugPrint('Error saat consume/complete purchase: $e');
    }
  }

  /// Memeriksa transaksi Google Play yang belum dikonsumsi (misalnya akibat QRIS
  /// selesai setelah user keluar aplikasi atau crash sebelum kredit tercatat).
  Future<IapRestoreResult> restorePendingPurchases({bool silent = true}) async {
    if (silent && _lastSilentRestoreAt != null) {
      final elapsed = DateTime.now().difference(_lastSilentRestoreAt!);
      if (elapsed < const Duration(seconds: 5)) {
        return IapRestoreResult(
          restoredCount: 0,
          pendingCount: 0,
          storeAvailable: _isStoreAvailable,
        );
      }
    }
    if (silent) {
      _lastSilentRestoreAt = DateTime.now();
    }

    try {
      final iap = InAppPurchase.instance;
      _isStoreAvailable = await iap.isAvailable();
      if (!_isStoreAvailable) {
        return const IapRestoreResult(
          restoredCount: 0,
          pendingCount: 0,
          storeAvailable: false,
        );
      }

      if (!kIsWeb && Platform.isAndroid) {
        final addition = iap
            .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
        final response = await addition.queryPastPurchases();
        int restoredCount = 0;
        int pendingCount = 0;

        for (final purchase in response.pastPurchases) {
          if (!creditCatalog.containsKey(purchase.productID)) {
            continue;
          }
          final state = purchase.billingClientPurchase.purchaseState;
          if (state == PurchaseStateWrapper.pending) {
            pendingCount++;
          } else if (state == PurchaseStateWrapper.purchased) {
            final bool credited = await _processSinglePurchase(
              purchase,
              isRestoreFlow: true,
            );
            if (credited) {
              restoredCount++;
            }
          }
        }

        return IapRestoreResult(
          restoredCount: restoredCount,
          pendingCount: pendingCount,
          storeAvailable: true,
        );
      }

      await iap.restorePurchases();
      return const IapRestoreResult(
        restoredCount: 0,
        pendingCount: 0,
        storeAvailable: true,
      );
    } catch (e) {
      debugPrint('Gagal memulihkan pembelian tertunda: $e');
      return IapRestoreResult(
        restoredCount: 0,
        pendingCount: 0,
        storeAvailable: _isStoreAvailable,
      );
    }
  }
}
