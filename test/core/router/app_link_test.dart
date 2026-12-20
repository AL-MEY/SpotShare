import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/router/app_link.dart';
import 'package:spotshare/core/router/app_router.dart';

void main() {
  test('builds the hosting link of the flavor for a spot', () {
    expect(
      appLink('spotshare-dev-b6185', AppRoutes.spotDetail('abc')).toString(),
      'https://spotshare-dev-b6185.web.app/spots/abc',
    );
  });

  test('builds the hosting link of the flavor for a profile', () {
    expect(
      appLink('spotshare-b7f94', AppRoutes.userProfile('u1')).toString(),
      'https://spotshare-b7f94.web.app/users/u1',
    );
  });
}
