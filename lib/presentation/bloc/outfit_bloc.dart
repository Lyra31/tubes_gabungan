import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/outfit_repository.dart';
import 'outfit_event.dart';
import 'outfit_state.dart';

class OutfitBloc extends Bloc<OutfitEvent, OutfitState> {
  final OutfitRepository repository;

  OutfitBloc({required this.repository}) : super(OutfitInitial()) {
    on<ScanOutfitSubmitted>(_onScanOutfitSubmitted);
    on<PreviewColorSubmitted>(_onPreviewColorSubmitted);
    on<FetchCatalogRequested>(_onFetchCatalogRequested);
    on<ResetScanRequested>(_onResetScanRequested);
  }

  Future<void> _onScanOutfitSubmitted(
    ScanOutfitSubmitted event,
    Emitter<OutfitState> emit,
  ) async {
    emit(const OutfitScanLoading(message: 'Mengekstrak warna baju (K-Means) & menghitung harmoni warna...'));
    try {
      final result = await repository.scanOutfit(
        event.imageFile,
        clothingType: event.clothingType,
        gender: event.gender,
      );
      final bytes = event.imageBytes ?? await event.imageFile.readAsBytes();
      emit(OutfitScanSuccess(
        result: result,
        localImageBytes: bytes,
        localImagePath: event.imageFile.path,
      ));
    } catch (e) {
      emit(OutfitScanFailure(errorMessage: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _onPreviewColorSubmitted(
    PreviewColorSubmitted event,
    Emitter<OutfitState> emit,
  ) async {
    emit(const OutfitScanLoading(message: 'Menghitung rekomendasi harmoni warna...'));
    try {
      final result = await repository.previewRecommendations(event.hexCode);
      emit(OutfitScanSuccess(result: result));
    } catch (e) {
      emit(OutfitScanFailure(errorMessage: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _onFetchCatalogRequested(
    FetchCatalogRequested event,
    Emitter<OutfitState> emit,
  ) async {
    emit(const OutfitScanLoading(message: 'Memuat katalog pakaian...'));
    try {
      final products = await repository.getProducts(category: event.category);
      emit(CatalogLoaded(products: products));
    } catch (e) {
      emit(OutfitScanFailure(errorMessage: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  void _onResetScanRequested(
    ResetScanRequested event,
    Emitter<OutfitState> emit,
  ) {
    emit(OutfitInitial());
  }
}
