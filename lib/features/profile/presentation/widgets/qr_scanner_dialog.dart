import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';

class QrScannerDialog extends StatefulWidget {
  const QrScannerDialog({super.key});

  @override
  State<QrScannerDialog> createState() => _QrScannerDialogState();
}

class _QrScannerDialogState extends State<QrScannerDialog> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _animation;
  bool _isFlashOn = false;
  final TextEditingController _serialController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.1, end: 0.9).animate(_animController);
  }

  @override
  void dispose() {
    _animController.dispose();
    _serialController.dispose();
    super.dispose();
  }

  void _onCodeDetected(String code) {
    Navigator.of(context).pop();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SkColors.surface,
        shape: RoundedRectangleBorder(borderRadius: SkRadius.borderLg),
        title: Row(
          children: const [
            Icon(Icons.check_circle_rounded, color: SkColors.success),
            SizedBox(width: 8),
            Text('QR Code Scanned', style: TextStyle(color: Colors.white, fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Equipment / Job Detected:', style: TextStyle(color: SkColors.secondary, fontSize: 12)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: SkColors.surfaceVariant,
                borderRadius: SkRadius.borderSm,
                border: Border.all(color: SkColors.primary.withValues(alpha: 0.4)),
              ),
              child: Text(
                code,
                style: const TextStyle(color: SkColors.primary, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            const SizedBox(height: 10),
            const Text('Type: Hikvision IP Camera 4MP (H.265+)', style: TextStyle(color: Colors.white, fontSize: 13)),
            const Text('Status: Ready for installation binding', style: TextStyle(color: SkColors.success, fontSize: 12)),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ElevatedButton.styleFrom(backgroundColor: SkColors.primary),
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        padding: SkSpacing.paddingMd,
        decoration: BoxDecoration(
          color: const Color(0xFF111723),
          borderRadius: SkRadius.borderLg,
          border: Border.all(color: SkColors.outline),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 20,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.qr_code_scanner_rounded, color: SkColors.primary),
                    SizedBox(width: 8),
                    Text(
                      'QR & Barcode Scanner',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white70),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Align CCTV camera QR, DVR barcode, or job code within frame',
              style: TextStyle(color: SkColors.secondary, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Scanner Viewport
            ClipRRect(
              borderRadius: SkRadius.borderMd,
              child: Container(
                height: 220,
                width: double.infinity,
                color: const Color(0xFF0F172A),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Grid background
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white10),
                      ),
                    ),
                    // Viewfinder Corners Box
                    Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        border: Border.all(color: SkColors.primary, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    // Animated Laser line
                    AnimatedBuilder(
                      animation: _animation,
                      builder: (context, child) {
                        return Positioned(
                          top: 25 + (_animation.value * 160),
                          child: Container(
                            width: 160,
                            height: 2,
                            decoration: BoxDecoration(
                              color: SkColors.primary,
                              boxShadow: [
                                BoxShadow(
                                  color: SkColors.primary.withValues(alpha: 0.8),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    // Camera simulation watermark
                    const Positioned(
                      bottom: 8,
                      child: Text(
                        'CAMERA VIEWFINDER ACTIVE',
                        style: TextStyle(
                          color: Colors.white30,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Controls Row (Flash, Simulate scan)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      _isFlashOn = !_isFlashOn;
                    });
                  },
                  icon: Icon(
                    _isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                    color: _isFlashOn ? SkColors.warning : Colors.white60,
                  ),
                  tooltip: 'Flashlight',
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => _onCodeDetected('HK-DS-2CD2347G2-LU #SN88392'),
                  icon: const Icon(Icons.center_focus_strong_rounded, size: 16, color: Colors.white),
                  label: const Text('Simulate Scan', style: TextStyle(color: Colors.white, fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SkColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                ),
              ],
            ),
            const Divider(color: Colors.white12, height: 20),

            // Manual Code Input
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _serialController,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Or enter serial number...',
                      hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                      filled: true,
                      fillColor: SkColors.surfaceVariant,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: SkRadius.borderSm,
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () {
                    if (_serialController.text.trim().isNotEmpty) {
                      _onCodeDetected(_serialController.text.trim());
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: SkColors.primary),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                  child: const Text('Verify', style: TextStyle(color: SkColors.primary, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
