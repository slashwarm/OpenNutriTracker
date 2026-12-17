import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logging/logging.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/presentation/widgets/error_dialog.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/features/meal_detail/meal_detail_screen.dart';
import 'package:opennutritracker/features/scanner/presentation/scanner_bloc.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/core/utils/platform_checker.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with WidgetsBindingObserver {
  final log = Logger('ScannerScreen');

  String? _scannedBarcode;
  late IntakeTypeEntity _intakeTypeEntity;
  late DateTime _day;

  late ScannerBloc _scannerBloc;
  bool _initialDetectionStarted = false;
  bool _webScannerLaunched = false;

  late MobileScannerController _cameraController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scannerBloc = locator<ScannerBloc>();

    if (isAndroidWeb()) {
      // Logic for web scanner handled in didChangeDependencies
    } else {
      _cameraController = MobileScannerController(
        detectionSpeed: DetectionSpeed.normal,
        detectionTimeoutMs: 500,
        formats: [
          BarcodeFormat.ean13,
          BarcodeFormat.ean8,
          BarcodeFormat.upcA,
          BarcodeFormat.upcE,
          BarcodeFormat.code128,
        ],
        returnImage: false,
        autoZoom: false,
        facing: CameraFacing.back,
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (isAndroidWeb()) return;
    if (!_cameraController.value.isInitialized) {
      return;
    }
    switch (state) {
      case AppLifecycleState.resumed:
        _cameraController.start();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        _cameraController.stop();
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (!isAndroidWeb()) {
      _cameraController.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    final args =
        ModalRoute.of(context)?.settings.arguments as ScannerScreenArguments;
    _intakeTypeEntity = args.intakeTypeEntity;
    _day = args.day;

    if (args.initialImagePath != null && !_initialDetectionStarted) {
      _initialDetectionStarted = true;
      _scannerBloc.add(
          ScannerDetectFoodFromImageEvent(imagePath: args.initialImagePath!));
    }

    if (isAndroidWeb() &&
        args.initialImagePath == null &&
        !_webScannerLaunched) {
      _webScannerLaunched = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _launchWebScanner();
      });
    }
    super.didChangeDependencies();
  }

  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ScannerBloc, ScannerState>(
      bloc: _scannerBloc,
      listener: (context, state) {
        if (state is ScannerLoadingState) {
          _isLoading = true;
        } else if (state is ScannerLoadedState || state is ScannerFailedState) {
          _isLoading = false;
        }
      },
      builder: (context, state) {
        if (state is ScannerInitial) {
          return _getScannerContent(context);
        } else if (state is ScannerLoadingState) {
          return Scaffold(
              appBar: AppBar(),
              body: const Center(child: CircularProgressIndicator()));
        } else if (state is ScannerLoadedState) {
          // Push new route after build
          Future.microtask(() {
            if (context.mounted) {
              return Navigator.of(context).pushReplacementNamed(
                  NavigationOptions.mealDetailRoute,
                  arguments: MealDetailScreenArguments(state.product,
                      _intakeTypeEntity, _day, state.usesImperialUnits));
            }
          });
        } else if (state is ScannerFailedState) {
          return Scaffold(
              appBar: AppBar(),
              body: Center(
                child: ErrorDialog(
                  errorText:
                      state.type == ScannerFailedStateType.productNotFound
                          ? S.of(context).errorProductNotFound
                          : S.of(context).errorFetchingProductData,
                  onRefreshPressed: _onRefreshButtonPressed,
                ),
              ));
        }
        return const SizedBox();
      },
    );
  }

  Widget _getScannerContent(BuildContext context) {
    if (isAndroidWeb()) {
      // Use SimpleBarcodeScanner for Android Web (PWA)
      // Show black screen/loading while the scanner is launching/active
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).scanProductLabel),
        actions: [
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: _cameraController,
              builder: (context, state, child) {
                switch (state.torchState) {
                  case TorchState.off || TorchState.unavailable:
                    return const Icon(Icons.flash_off_outlined,
                        color: Colors.grey);
                  case TorchState.on || TorchState.auto:
                    return const Icon(Icons.flash_on_outlined);
                }
              },
            ),
            onPressed: () => _cameraController.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_android_outlined),
            onPressed: () => _cameraController.switchCamera(),
          ),
          IconButton(
            icon: const Icon(Icons.photo_camera_outlined),
            onPressed: _onImageCapturePressed,
          ),
        ],
      ),
      body: MobileScanner(
        controller: _cameraController,
        fit: BoxFit.cover,
        errorBuilder: (context, error) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                '${S.of(context).errorFetchingProductData}: ${error.errorCode}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        },
        overlayBuilder: (context, constraints) {
          return Stack(
            children: [
              // Semi-transparent background with a hole
              ColorFiltered(
                colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(0.5),
                  BlendMode.srcOut,
                ),
                child: Stack(
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        backgroundBlendMode: BlendMode.dstOut,
                      ),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: 250,
                        height: 250,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // White border for the scan window
              Center(
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          );
        },
        onDetect: (capture) {
          if (_isLoading) return;
          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            if (barcode.rawValue != null) {
              final barcodeResult = barcode.rawValue;
              if (barcodeResult != null) {
                final trimmedBarcode = barcodeResult.trim();
                _scannedBarcode = trimmedBarcode;
                log.fine('Barcode found: $trimmedBarcode');
                _scannerBloc
                    .add(ScannerLoadProductEvent(barcode: trimmedBarcode));
              }
            }
          }
        },
      ),
    );
  }

  void _onImageCapturePressed() async {
    final ImagePicker picker = ImagePicker();

    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: Text(S.of(context).camera),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(S.of(context).gallery),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );

    if (source != null) {
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          _scannerBloc.add(ScannerDetectFoodFromBytesEvent(
              bytes: bytes, imagePath: image.path));
        } else {
          // On native, try to scan the image for a barcode first
          final BarcodeCapture? capture =
              await _cameraController.analyzeImage(image.path);
          if (capture != null && capture.barcodes.isNotEmpty) {
            final barcode = capture.barcodes.first.rawValue;
            if (barcode != null) {
              log.fine('Barcode found in captured image: $barcode');
              _scannedBarcode = barcode;
              _scannerBloc.add(ScannerLoadProductEvent(barcode: barcode));
              return;
            }
          }

          // If no barcode found, fall back to Gemini detection
          _scannerBloc
              .add(ScannerDetectFoodFromImageEvent(imagePath: image.path));
        }
      }
    }
  }

  void _onRefreshButtonPressed() {
    final barcode = _scannedBarcode;
    if (barcode != null) {
      _scannerBloc.add(ScannerLoadProductEvent(barcode: barcode));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).errorFetchingProductData)));
    }
  }

  Future<void> _launchWebScanner() async {
    if (!mounted) return;
    var result = await SimpleBarcodeScanner.scanBarcode(
      context,
      barcodeAppBar: const BarcodeAppBar(
        appBarTitle: 'Scan Barcode',
        centerTitle: false,
        enableBackButton: true,
        backButtonIcon: Icon(Icons.arrow_back_ios),
      ),
      isShowFlashIcon: true,
      delayMillis: 2000,
      cameraFace: CameraFace.back,
    );
    if (result != null &&
        result.isNotEmpty &&
        result != '-1' &&
        result != 'null') {
      log.fine('Web Barcode found: $result');
      _scannedBarcode = result;
      _scannerBloc.add(ScannerLoadProductEvent(barcode: result));
    } else {
      // If cancelled or failed, return to previous screen
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }
}

class ScannerScreenArguments {
  final DateTime day;
  final IntakeTypeEntity intakeTypeEntity;
  final String? initialImagePath;

  ScannerScreenArguments(this.day, this.intakeTypeEntity,
      {this.initialImagePath});
}
