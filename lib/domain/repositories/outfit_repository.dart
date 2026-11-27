import 'package:image_picker/image_picker.dart';
import '../../data/models/product_model.dart';
import '../../data/models/scan_response_model.dart';

abstract class OutfitRepository {
  Future<ScanResponseModel> scanOutfit(XFile imageFile, {String clothingType = 'Atasan', String gender = 'Wanita'});
  Future<ScanResponseModel> previewRecommendations(String hexCode);
  Future<List<ProductModel>> getProducts({String? category});
}
