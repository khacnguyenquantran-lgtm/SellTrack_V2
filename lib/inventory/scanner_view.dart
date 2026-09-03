import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:selltrack/widgets/scanner/scan_overlay.dart';

class ScannerView extends StatelessWidget {
  final MobileScannerController? controller;
  final Function(String barcode)? onBarcodeDetected;

  const ScannerView({
    super.key,
    this.controller,
    this.onBarcodeDetected,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: controller,

          onDetect: (capture) {
            if (capture.barcodes.isEmpty) {
              return;
            }

            final barcode = capture.barcodes.first.rawValue;

            if (barcode == null || barcode.isEmpty) {
              return;
            }

            debugPrint(
              'BARCODE DETECTED: $barcode',
            );

            onBarcodeDetected?.call(barcode);
          },

          errorBuilder: (
            BuildContext context,
            MobileScannerException error,
            Widget? child,
          ) {
            debugPrint(
              '========================================',
            );
            debugPrint('MOBILE SCANNER ERROR');
            debugPrint('Error: $error');
            debugPrint(
              'Error Code: ${error.errorCode}',
            );
            debugPrint(
              '========================================',
            );

            return Container(
              color: Colors.black,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.camera_alt_outlined,
                    color: Colors.white70,
                    size: 52,
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Không thể mở camera',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    _errorCodeText(error.errorCode),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.orange,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    _errorMessage(error.errorCode),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          },
        ),

        const ScanOverlay(),
      ],
    );
  }

  String _errorCodeText(MobileScannerErrorCode code) {
    switch (code) {
      case MobileScannerErrorCode.permissionDenied:
        return 'permissionDenied';

      case MobileScannerErrorCode.controllerAlreadyInitialized:
        return 'controllerAlreadyInitialized';

      case MobileScannerErrorCode.controllerDisposed:
        return 'controllerDisposed';

      case MobileScannerErrorCode.controllerUninitialized:
        return 'controllerUninitialized';

      case MobileScannerErrorCode.genericError:
        return 'genericError';

      case MobileScannerErrorCode.unsupported:
        return 'unsupported';
    }
  }

  String _errorMessage(MobileScannerErrorCode code) {
    switch (code) {
      case MobileScannerErrorCode.permissionDenied:
        return 'Ứng dụng chưa được cấp quyền sử dụng camera.';

      case MobileScannerErrorCode.controllerAlreadyInitialized:
        return 'Camera đã được khởi tạo trước đó.';

      case MobileScannerErrorCode.controllerDisposed:
        return 'Camera controller đã bị đóng.';

      case MobileScannerErrorCode.controllerUninitialized:
        return 'Camera chưa được khởi tạo.';

      case MobileScannerErrorCode.genericError:
        return 'Có lỗi khi khởi tạo camera.';

      case MobileScannerErrorCode.unsupported:
        return 'Thiết bị này không hỗ trợ chức năng quét camera.';
    }
  }
}