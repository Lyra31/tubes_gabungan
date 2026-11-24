import 'package:flutter_test/flutter_test.dart';
import 'package:tubes_gabungan/main.dart';
import 'package:tubes_gabungan/core/network/api_client.dart';
import 'package:tubes_gabungan/data/datasources/outfit_remote_datasource.dart';
import 'package:tubes_gabungan/data/repositories/outfit_repository_impl.dart';

void main() {
  testWidgets('OutfitKu app smoke test', (WidgetTester tester) async {
    final apiClient = ApiClient();
    final remoteDataSource =
        OutfitRemoteDataSourceImpl(apiClient: apiClient);
    final outfitRepository =
        OutfitRepositoryImpl(remoteDataSource: remoteDataSource);

    await tester.pumpWidget(OutfitKuApp(outfitRepository: outfitRepository));
    // Initial frame renders splash screen
    expect(find.text('OutfitKu'), findsOneWidget);

    // Let the timer and animations complete to navigate to Login
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });
}
