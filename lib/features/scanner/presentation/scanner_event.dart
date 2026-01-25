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
