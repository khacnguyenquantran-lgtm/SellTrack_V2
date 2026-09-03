import 'package:flutter/material.dart';
import 'scan_corner.dart';
class ScanOverlay extends StatelessWidget {
  const ScanOverlay({
    super.key,
    this.showHint = true,
  });

  final bool showHint;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [

          // Làm tối xung quanh
          Container(
            color: Colors.black.withValues(alpha: 0.5),
          ),

          // Khung scan
          const Center(
            child: ScanFrame(),
          ),

          // Hướng dẫn
          if (showHint)
            const Positioned(
              bottom: 140,
              left: 0,
              right: 0,
              child: Text(
                "Đưa mã vạch vào khung để bắt đầu",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}