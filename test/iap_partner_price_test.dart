import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:runbike_app/iap/iap_config.dart';
import 'package:runbike_app/iap/iap_manager.dart';
import 'package:runbike_app/iap/iap_unlock_sheet.dart';
import 'package:runbike_app/iap/referral_tracker.dart';
import 'package:runbike_app/l10n/app_localizations.dart';
import 'package:runbike_app/theme.dart';

ProductDetails _product(String id, String price, double raw) => ProductDetails(
      id: id,
      title: id,
      description: '',
      price: price,
      rawPrice: raw,
      currencyCode: 'JPY',
    );

PurchaseDetails _purchase(String productId, PurchaseStatus status) =>
    PurchaseDetails(
      productID: productId,
      purchaseID: 'tx_$productId',
      transactionDate: '0',
      status: status,
      verificationData: PurchaseVerificationData(
        localVerificationData: '',
        serverVerificationData: '',
        source: 'app_store',
      ),
    );

/// 紹介コードを入れた人だけ、値引き版の商品と価格になるか
void main() {
  const partnerId = 'runbike_full_unlock_bigshifu';
  final normal = _product(kFullUnlockProductId, '¥500', 500);
  final partner = _product(partnerId, '¥300', 300);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    IapManager.resetForTest();
    ReferralTracker.resetForTest();
    ReferralTracker.httpPostOverride =
        (_, _, _) async => http.Response('{"ok":true}', 200);
    IapManager.isActiveOverride = true;
  });
  tearDown(() {
    ReferralTracker.httpPostOverride = null;
    ReferralTracker.resetForTest();
    IapManager.resetForTest();
  });

  test('コードが合っているときだけ値引き価格になる', () {
    IapManager.setProductsForTest([normal, partner]);
    expect(IapManager.localizedPrice, '¥500');
    expect(IapManager.partnerPrice('bigshifu'), '¥300');
    expect(IapManager.partnerPrice(' Ｂｉｇ Shifu '), '¥300');
    expect(IapManager.partnerPrice(''), isNull);
    expect(IapManager.partnerPrice(null), isNull);
    expect(IapManager.partnerPrice('bigshif'), isNull);
    expect(IapManager.partnerPrice('other'), isNull);
  });

  test('値引き版の商品がまだストアにないときは、通常価格のまま', () {
    IapManager.setProductsForTest([normal]);
    expect(IapManager.localizedPrice, '¥500');
    expect(IapManager.partnerPrice('bigshifu'), isNull);
  });

  test('値引き版を買っても復元しても、フル版になる', () async {
    for (final status in [PurchaseStatus.purchased, PurchaseStatus.restored]) {
      IapManager.resetForTest();
      IapManager.isActiveOverride = true;
      expect(IapManager.isUnlocked, isFalse);
      await IapManager.handlePurchasesForTest([_purchase(partnerId, status)]);
      expect(IapManager.isUnlocked, isTrue, reason: '$status');
    }
  });

  test('知らない商品ではフル版にならない', () async {
    await IapManager.handlePurchasesForTest(
        [_purchase('something_else', PurchaseStatus.purchased)]);
    expect(IapManager.isUnlocked, isFalse);
  });

  test('カウント送信には、実際に買った商品IDが入る', () async {
    final bodies = <Map<String, dynamic>>[];
    ReferralTracker.httpPostOverride = (_, _, body) async {
      bodies.add(jsonDecode(body) as Map<String, dynamic>);
      return http.Response('{"ok":true}', 200);
    };
    await ReferralTracker.setManualCode('bigshifu');
    await IapManager.handlePurchasesForTest(
        [_purchase(partnerId, PurchaseStatus.purchased)]);
    await pumpEventQueue();
    expect(bodies.single['product'], partnerId);
    expect(bodies.single['ref'], 'bigshifu');
  });

  Future<void> openSheet(WidgetTester tester, {Locale? locale}) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: locale ?? const Locale('ja'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: const Scaffold(body: IapUnlockSheet(trialEnded: true)),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('コードを打つと、ボタンの価格が ¥500 から ¥300 に変わる', (tester) async {
    IapManager.setProductsForTest([normal, partner]);
    await openSheet(tester);
    expect(find.text('フル版を購入する（¥500）'), findsOneWidget);

    await tester.tap(find.text('紹介コードをお持ちの方（任意）'));
    await tester.pumpAndSettle();
    // だれでも値引きになってしまうので、コードの見本は出さない
    expect(find.textContaining('bigshifu', findRichText: true), findsNothing);

    await tester.enterText(find.byType(TextField), 'bigshif');
    await tester.pumpAndSettle();
    expect(find.text('フル版を購入する（¥500）'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNothing);

    await tester.enterText(find.byType(TextField), 'BigShifu');
    await tester.pumpAndSettle();
    expect(find.text('フル版を購入する（¥500 ¥300）', findRichText: true),
        findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Android の紹介リンクから来た人は、開いたときから値引き価格', (tester) async {
    await ReferralTracker.setManualCode('bigshifu');
    IapManager.setProductsForTest([normal, partner]);
    for (final lang in ['ja', 'en', 'zh', 'ko', 'th', 'de']) {
      await openSheet(tester, locale: Locale(lang));
      expect(find.textContaining('¥300', findRichText: true), findsOneWidget,
          reason: lang);
      expect(tester.takeException(), isNull, reason: lang);
    }
  });
}
