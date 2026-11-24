import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import '../../data/models/product_model.dart';
import '../../data/models/scan_response_model.dart';

abstract class OutfitState extends Equatable {
  const OutfitState();

  @override
  List<Object?> get props => [];
}

class OutfitInitial extends OutfitState {}

class OutfitScanLoading extends OutfitState {
  final String message;

  const OutfitScanLoading({this.message = 'Memproses foto & menganalisis harmoni warna...'});

  @override
  List<Object?> get props => [message];
}

class OutfitScanSuccess extends OutfitState {
  final ScanResponseModel result;
  final Uint8List? localImageBytes;
  final String? localImagePath;

  const OutfitScanSuccess({
    required this.result,
    this.localImageBytes,
    this.localImagePath,
  });

  @override
  List<Object?> get props => [result, localImagePath];
}

class OutfitScanFailure extends OutfitState {
  final String errorMessage;

  const OutfitScanFailure({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}

class CatalogLoaded extends OutfitState {
  final List<ProductModel> products;

  const CatalogLoaded({required this.products});

  @override
  List<Object?> get props => [products];
}
