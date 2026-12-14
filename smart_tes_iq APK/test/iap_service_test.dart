import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_tes_iq/helpers/credit_store.dart';
import 'package:smart_tes_iq/services/iap_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('deliverCreditForToken memberikan jumlah kredit sesuai katalog SKU', () async {
    final pro = await IapService.deliverCreditForToken(
      productId: IapService.iqProProductId,
      token: 'tok-pro-1',
      isPurchased: true,
    );
    expect(pro.credited, isTrue);
    expect(pro.alreadyProcessed, isFalse);
    expect(pro.newBalance, 10);
    expect(await CreditStore.saldo(CreditStore.kIqPro), 10);

    final wartegg = await IapService.deliverCreditForToken(
      productId: IapService.warteggProductId,
      token: 'tok-wartegg-1',
      isPurchased: true,
    );
    expect(wartegg.credited, isTrue);
    expect(wartegg.newBalance, 5);
    expect(await CreditStore.saldo(CreditStore.kWartegg), 5);

    final eqSq = await IapService.deliverCreditForToken(
      productId: IapService.eqSqProductId,
      token: 'tok-eqsq-1',
      isPurchased: true,
    );
    expect(eqSq.credited, isTrue);
    expect(eqSq.newBalance, 5);
    expect(await CreditStore.saldo(CreditStore.kEqSq), 5);
  });

  test('token pembelian yang sama hanya dikreditkan satu kali (idempoten)', () async {
    final first = await IapService.deliverCreditForToken(
      productId: IapService.iqProProductId,
      token: 'tok-dup-123',
      isPurchased: true,
    );
    expect(first.credited, isTrue);
    expect(first.newBalance, 10);

    final second = await IapService.deliverCreditForToken(
      productId: IapService.iqProProductId,
      token: 'tok-dup-123',
      isPurchased: true,
    );
    expect(second.credited, isFalse);
    expect(second.alreadyProcessed, isTrue);
    expect(second.newBalance, isNull);
    expect(await CreditStore.saldo(CreditStore.kIqPro), 10);
  });

  test('pembelian status pending tidak memberi kredit dan bisa diklaim saat lunas', () async {
    final pendingRes = await IapService.deliverCreditForToken(
      productId: IapService.iqProProductId,
      token: 'tok-qris-999',
      isPurchased: false,
    );
    expect(pendingRes.credited, isFalse);
    expect(pendingRes.alreadyProcessed, isFalse);
    expect(await CreditStore.saldo(CreditStore.kIqPro), 0);

    final paidRes = await IapService.deliverCreditForToken(
      productId: IapService.iqProProductId,
      token: 'tok-qris-999',
      isPurchased: true,
    );
    expect(paidRes.credited, isTrue);
    expect(paidRes.alreadyProcessed, isFalse);
    expect(paidRes.newBalance, 10);
    expect(await CreditStore.saldo(CreditStore.kIqPro), 10);
  });

  test('SKU tidak dikenal ditolak tanpa mengubah saldo atau mencatat token', () async {
    final unknown = await IapService.deliverCreditForToken(
      productId: 'unknown_sku_xyz',
      token: 'tok-unknown-1',
      isPurchased: true,
    );
    expect(unknown.credited, isFalse);
    expect(unknown.alreadyProcessed, isFalse);
    expect(unknown.newBalance, isNull);
    expect(await CreditStore.saldo(CreditStore.kIqPro), 0);
    expect(await CreditStore.saldo(CreditStore.kWartegg), 0);
    expect(await CreditStore.saldo(CreditStore.kEqSq), 0);
  });

  test('dua token berbeda untuk SKU yang sama menambah kredit secara akumulatif', () async {
    final first = await IapService.deliverCreditForToken(
      productId: IapService.iqProProductId,
      token: 'tok-pro-a',
      isPurchased: true,
    );
    final second = await IapService.deliverCreditForToken(
      productId: IapService.iqProProductId,
      token: 'tok-pro-b',
      isPurchased: true,
    );
    expect(first.credited, isTrue);
    expect(first.newBalance, 10);
    expect(second.credited, isTrue);
    expect(second.newBalance, 20);
    expect(await CreditStore.saldo(CreditStore.kIqPro), 20);
  });
}
