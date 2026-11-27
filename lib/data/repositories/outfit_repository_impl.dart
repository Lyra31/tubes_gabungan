import 'package:image_picker/image_picker.dart';
import '../../domain/repositories/outfit_repository.dart';
import '../datasources/outfit_remote_datasource.dart';
import '../models/product_model.dart';
import '../models/scan_response_model.dart';

class OutfitRepositoryImpl implements OutfitRepository {
  final OutfitRemoteDataSource remoteDataSource;

  OutfitRepositoryImpl({required this.remoteDataSource});

  @override
  Future<ScanResponseModel> scanOutfit(XFile imageFile, {String clothingType = 'Atasan', String gender = 'Wanita'}) {
    return remoteDataSource.scanOutfit(imageFile, clothingType: clothingType, gender: gender);
  }

  @override
  Future<ScanResponseModel> previewRecommendations(String hexCode) {
    return remoteDataSource.previewRecommendations(hexCode);
  }

  @override
  Future<List<ProductModel>> getProducts({String? category}) {
    return remoteDataSource.getProducts(category: category);
  }
}
