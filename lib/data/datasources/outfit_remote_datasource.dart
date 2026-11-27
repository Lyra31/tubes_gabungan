import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../models/product_model.dart';
import '../models/scan_response_model.dart';

abstract class OutfitRemoteDataSource {
  Future<ScanResponseModel> scanOutfit(XFile imageFile, {String clothingType = 'Atasan', String gender = 'Wanita'});
  Future<ScanResponseModel> previewRecommendations(String hexCode);
  Future<List<ProductModel>> getProducts({String? category});
}

class OutfitRemoteDataSourceImpl implements OutfitRemoteDataSource {
  final ApiClient apiClient;

  OutfitRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<ScanResponseModel> scanOutfit(XFile imageFile, {String clothingType = 'Atasan', String gender = 'Wanita'}) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final fileName = imageFile.name.isNotEmpty ? imageFile.name : 'upload_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(
          bytes,
          filename: fileName,
        ),
        'clothing_type': clothingType,
        'gender': gender,
      });

      final response = await apiClient.dio.post(
        ApiEndpoints.scanOutfit,
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        return ScanResponseModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Gagal memproses gambar: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      final errorMsg = e.response?.data?['message'] ?? e.message ?? 'Koneksi ke server bermasalah';
      throw Exception('Server Error ($errorMsg)');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  @override
  Future<ScanResponseModel> previewRecommendations(String hexCode) async {
    try {
      final response = await apiClient.dio.get(
        ApiEndpoints.previewRecommendations,
        queryParameters: {
          'hex': hexCode,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        return ScanResponseModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Gagal memuat rekomendasi warna');
      }
    } on DioException catch (e) {
      final errorMsg = e.response?.data?['message'] ?? e.message ?? 'Gagal memuat data';
      throw Exception('Server Error ($errorMsg)');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  @override
  Future<List<ProductModel>> getProducts({String? category}) async {
    try {
      final response = await apiClient.dio.get(
        ApiEndpoints.products,
        queryParameters: category != null ? {'category': category} : null,
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((json) => ProductModel.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Gagal memuat katalog pakaian');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan saat memuat katalog: $e');
    }
  }
}
