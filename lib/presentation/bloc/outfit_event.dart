import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:equatable/equatable.dart';

abstract class OutfitEvent extends Equatable {
  const OutfitEvent();

  @override
  List<Object?> get props => [];
}

class ScanOutfitSubmitted extends OutfitEvent {
  final XFile imageFile;
  final Uint8List? imageBytes;
  final String clothingType;
  final String gender;

  const ScanOutfitSubmitted({
    required this.imageFile,
    this.imageBytes,
    this.clothingType = 'Atasan',
    this.gender = 'Wanita',
  });

  @override
  List<Object?> get props => [imageFile.name, imageFile.path, clothingType, gender];
}

class PreviewColorSubmitted extends OutfitEvent {
  final String hexCode;

  const PreviewColorSubmitted({required this.hexCode});

  @override
  List<Object?> get props => [hexCode];
}

class FetchCatalogRequested extends OutfitEvent {
  final String? category;

  const FetchCatalogRequested({this.category});

  @override
  List<Object?> get props => [category];
}

class ResetScanRequested extends OutfitEvent {}
