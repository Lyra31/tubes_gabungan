import 'package:flutter_test/flutter_test.dart';
import 'package:tubes_gabungan/core/constants/api_endpoints.dart';
import 'package:tubes_gabungan/core/constants/app_colors.dart';

void main() {
  test('OutfitKu API endpoints & color helpers smoke test', () {
    expect(ApiEndpoints.scanOutfit, contains('/scan-outfit'));
    expect(ApiEndpoints.login, contains('/login'));
    expect(AppColors.fromHex('#1A365D').value, 0xFF1A365D);
  });
}
