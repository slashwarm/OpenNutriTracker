part of 'scanner_bloc.dart';

@immutable
abstract class ScannerEvent extends Equatable {
  const ScannerEvent();

  @override
  List<Object?> get props => [];
}

class ScannerLoadProductEvent extends ScannerEvent {
  final String barcode;

  const ScannerLoadProductEvent({required this.barcode});

  @override
  List<Object?> get props => [barcode];
}

class ScannerDetectFoodFromImageEvent extends ScannerEvent {
  final String imagePath;

  const ScannerDetectFoodFromImageEvent({required this.imagePath});

  @override
  List<Object?> get props => [imagePath];
}

class ScannerDetectFoodFromBytesEvent extends ScannerEvent {
  final Uint8List bytes;
  final String? imagePath;

  const ScannerDetectFoodFromBytesEvent({required this.bytes, this.imagePath});

  @override
  List<Object?> get props => [bytes, imagePath];
}
