import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/errors/app_error.dart';
import 'package:paga_aqui/core/errors/app_error_mapper.dart';
import 'package:paga_aqui/data/models/license/apklis_license_result.dart';

void main() {
  group('appErrorFromApklisLicenseResult', () {
    test('maps status codes to license AppErrors', () {
      expect(
        appErrorFromApklisLicenseResult(
          const ApklisLicenseResult(paid: false, statusCode: 402),
        ),
        AppError.licenseUnpaid,
      );
      expect(
        appErrorFromApklisLicenseResult(
          const ApklisLicenseResult(paid: false, statusCode: 403),
        ),
        AppError.licenseNeedsApklisAuth,
      );
      expect(
        appErrorFromApklisLicenseResult(
          const ApklisLicenseResult(paid: false, statusCode: 404),
        ),
        AppError.licenseUnpublished,
      );
      expect(
        appErrorFromApklisLicenseResult(
          const ApklisLicenseResult(paid: false, statusCode: 400),
        ),
        AppError.licensePurchaseTimeout,
      );
    });

    test('never returns raw JSON detail as a code', () {
      final error = appErrorFromApklisLicenseResult(
        const ApklisLicenseResult(
          paid: false,
          statusCode: 402,
          error: '{"detail":"Descripcion del error"}',
        ),
      );
      expect(error, AppError.licenseUnpaid);
      expect(error.code, isNot(contains('detail')));
      expect(error.code, isNot(contains('{')));
    });

    test('plugin network-like failures map to networkFailed', () {
      expect(
        appErrorFromApklisLicenseResult(
          const ApklisLicenseResult(
            paid: false,
            isPluginFailure: true,
            error: 'SocketException: Failed host lookup',
          ),
        ),
        AppError.networkFailed,
      );
    });

    test('other plugin failures map to licensePluginError', () {
      expect(
        appErrorFromApklisLicenseResult(
          const ApklisLicenseResult(
            paid: false,
            isPluginFailure: true,
            error: '{"detail":"Missing Apklis"}',
          ),
        ),
        AppError.licensePluginError,
      );
    });

    test('unknown status falls back to licensePluginError', () {
      expect(
        appErrorFromApklisLicenseResult(
          const ApklisLicenseResult(paid: false, statusCode: 500),
        ),
        AppError.licensePluginError,
      );
    });
  });
}
