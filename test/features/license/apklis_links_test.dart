import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/features/license/apklis_links.dart';

void main() {
  test('Paga Aquí listing is not mixed into Apklis-app fallbacks', () {
    expect(ApklisLinks.apklisPackageName, 'cu.uci.android.apklis');
    expect(
      ApklisLinks.storePageUri,
      Uri.parse('https://www.apklis.cu/application/com.asddev.paga_aqui'),
    );
    expect(ApklisLinks.apklisFallbackUris, [
      Uri.parse('https://apklis.cu/application/cu.uci.android.apklis'),
    ]);
    expect(
      ApklisLinks.apklisFallbackUris,
      isNot(contains(ApklisLinks.storePageUri)),
    );
  });

  test('store page stays on Paga Aquí listing, not the Apklis app listing', () {
    expect(
      ApklisLinks.storePageUri.toString(),
      isNot(contains(ApklisLinks.apklisPackageName)),
    );
    expect(
      ApklisLinks.apklisAppStoreUri.toString(),
      isNot(contains(ApklisLinks.packageId)),
    );
  });
}
