import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/outfit_remote_datasource.dart';
import 'data/repositories/outfit_repository_impl.dart';
import 'presentation/bloc/outfit_bloc.dart';
import 'presentation/pages/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final apiClient = ApiClient();
  final remoteDataSource =
      OutfitRemoteDataSourceImpl(apiClient: apiClient);
  final outfitRepository =
      OutfitRepositoryImpl(remoteDataSource: remoteDataSource);
  runApp(OutfitKuApp(outfitRepository: outfitRepository));
}

class OutfitKuApp extends StatelessWidget {
  final OutfitRepositoryImpl outfitRepository;
  const OutfitKuApp({super.key, required this.outfitRepository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OutfitBloc(repository: outfitRepository),
      child: MaterialApp(
        title: 'OutfitKu',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
