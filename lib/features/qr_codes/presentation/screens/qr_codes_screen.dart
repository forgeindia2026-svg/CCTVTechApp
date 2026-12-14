import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../shared/widgets/technician_bottom_navigation.dart';

class QrCodesScreen extends StatefulWidget {
  const QrCodesScreen({super.key});

  @override
  State<QrCodesScreen> createState() => _QrCodesScreenState();
}

class _QrCodesScreenState extends State<QrCodesScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _qrList = [];
  String _selectedCategory = 'ALL';

  @override
  void initState() {
    super.initState();
    _fetchQrCodes();
  }

  Future<void> _fetchQrCodes() async {
    setState(() => _isLoading = true);

    try {
      final apiClient = sl<ApiClient>();
      List<Map<String, dynamic>> loaded = [];

      // 1. Fetch from /dashboard which stores Admin Portal uploaded QRs
      try {
        final dashRes = await apiClient.get('/dashboard');
        if (dashRes.statusCode == 200 && dashRes.data != null) {
          final dash = dashRes.data['data'] ?? dashRes.data;
          final rawQrCodes = dash['qrCodes'] as List<dynamic>? ?? [];
          for (final q in rawQrCodes) {
            final m = Map<String, dynamic>.from(q as Map);
            final title = m['title']?.toString() ?? 'QR Code';
            final titleLower = title.toLowerCase();
            String cat = 'GENERAL';
            if (titleLower.contains('pay') || titleLower.contains('upi') || titleLower.contains('phonepe') || titleLower.contains('gpay')) {
              cat = 'PAYMENT';
            } else if (titleLower.contains('review') || titleLower.contains('google')) {
              cat = 'REVIEW';
            } else if (titleLower.contains('cam') || titleLower.contains('ip') || titleLower.contains('hik') || titleLower.contains('cp plus')) {
              cat = 'CAMERA';
            }

            loaded.add({
              '_id': m['id'] ?? m['_id'] ?? 'qr_${loaded.length}',
              'title': title,
              'category': cat,
              'description': 'Admin Uploaded QR Code',
              'image': m['image'] ?? '',
              'code': m['code'] ?? m['title'] ?? '',
            });
          }
        }
      } catch (_) {}

      // 2. Fallback to /qrcodes if dashboard has no QRs
      if (loaded.isEmpty) {
        try {
          final res = await apiClient.get('/qrcodes');
          if (res.statusCode == 200 && res.data != null && res.data is List) {
            loaded = (res.data as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
          }
        } catch (_) {}
      }

      if (mounted) {
        setState(() {
          _qrList = loaded;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<Map<String, dynamic>> get _filteredList {
    if (_selectedCategory == 'ALL') return _qrList;
    return _qrList.where((item) {
      final cat = (item['category']?.toString() ?? '').toUpperCase();
      return cat.contains(_selectedCategory);
    }).toList();
  }

  void _showZoomDialog(BuildContext context, Map<String, dynamic> item) {
    final title = item['title'] ?? 'QR Code';
    final imgUrl = item['image'] ?? '';
    final code = item['code'] ?? '';

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.6),
                blurRadius: 25,
                spreadRadius: 4,
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white70),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const Divider(color: Colors.white10),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: InteractiveViewer(
                  maxScale: 4.0,
                  child: Image.network(
                    imgUrl,
                    width: 240,
                    height: 240,
                    fit: BoxFit.contain,
                    errorBuilder: (c, e, s) => Container(
                      width: 240,
                      height: 240,
                      color: Colors.grey[200],
                      child: const Center(
                        child: Icon(Icons.qr_code_2_rounded, size: 80, color: Colors.black54),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (code.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: SelectableText(
                    code,
                    style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 12, fontFamily: 'monospace'),
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('QR Code shared with Customer'),
                            backgroundColor: SkColors.success,
                          ),
                        );
                      },
                      icon: const Icon(Icons.share_rounded, size: 18, color: Colors.white),
                      label: const Text('Share Code', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0284C7),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final appBarBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = isDark ? Colors.white60 : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarBg,
        elevation: isDark ? 0 : 0.5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 20),
          onPressed: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go(AppRoutes.home),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'QR & Barcodes Repository',
              style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Admin Uploaded Equipment & Payment Codes',
              style: TextStyle(color: textMuted, fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF38BDF8)),
            onPressed: _fetchQrCodes,
          ),
        ],
      ),
      bottomNavigationBar: TechnicianBottomNavigation(
        currentIndex: 4,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go(AppRoutes.home);
              break;
            case 1:
              context.go(AppRoutes.jobs);
              break;
            case 2:
              context.go(AppRoutes.chat);
              break;
            case 3:
              context.go(AppRoutes.reports);
              break;
            case 4:
              context.go(AppRoutes.profile);
              break;
          }
        },
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8)))
          : RefreshIndicator(
              onRefresh: _fetchQrCodes,
              color: const Color(0xFF38BDF8),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Categories Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildCatChip('ALL', 'All QRs (${_qrList.length})', isDark),
                        const SizedBox(width: 8),
                        _buildCatChip('PAYMENT', 'UPI & Payments', isDark),
                        const SizedBox(width: 8),
                        _buildCatChip('CAMERA', 'Camera Setup', isDark),
                        const SizedBox(width: 8),
                        _buildCatChip('BARCODE', 'Equipment Barcodes', isDark),
                        const SizedBox(width: 8),
                        _buildCatChip('AUTH', 'Official Badges', isDark),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Cards Grid
                  if (_filteredList.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 50),
                      alignment: Alignment.center,
                      child: Column(
                        children: [
                          Icon(Icons.qr_code_2_rounded, size: 48, color: isDark ? Colors.white24 : const Color(0xFF94A3B8)),
                          const SizedBox(height: 12),
                          Text(
                            'No QR codes available in this category',
                            style: TextStyle(color: isDark ? Colors.white54 : const Color(0xFF64748B), fontSize: 14),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._filteredList.map((item) => _buildQrCard(item, isDark)),

                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _buildCatChip(String key, String label, bool isDark) {
    final isSelected = _selectedCategory == key;
    final unselectedBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final unselectedBorder = isDark ? Colors.white12 : const Color(0xFFCBD5E1);
    final unselectedText = isDark ? Colors.white70 : const Color(0xFF475569);

    return InkWell(
      onTap: () => setState(() => _selectedCategory = key),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF38BDF8) : unselectedBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? const Color(0xFF38BDF8) : unselectedBorder),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF0F172A) : unselectedText,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildQrCard(Map<String, dynamic> item, bool isDark) {
    final title = item['title'] ?? 'QR Code';
    final cat = (item['category'] ?? 'GENERAL').toString().toUpperCase();
    final desc = item['description'] ?? 'Uploaded by Administrator';
    final imgUrl = item['image'] ?? '';

    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final cardBorder = isDark ? Colors.white10 : const Color(0xFFE2E8F0);
    final titleText = isDark ? Colors.white : const Color(0xFF0F172A);
    final descText = isDark ? Colors.white54 : const Color(0xFF64748B);

    Color catColor = const Color(0xFF38BDF8);
    if (cat.contains('PAYMENT')) catColor = const Color(0xFF10B981);
    if (cat.contains('BARCODE')) catColor = const Color(0xFFF59E0B);
    if (cat.contains('AUTH')) catColor = const Color(0xFFEC4899);

    return InkWell(
      onTap: () => _showZoomDialog(context, item),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cardBorder),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            // Thumbnail
            Container(
              width: 72,
              height: 72,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Image.network(
                imgUrl,
                fit: BoxFit.contain,
                errorBuilder: (c, e, s) => const Center(
                  child: Icon(Icons.qr_code_2_rounded, color: Colors.black87, size: 36),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: catColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: catColor.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(color: catColor, fontSize: 9.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.fullscreen_rounded, color: Color(0xFF38BDF8), size: 18),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: TextStyle(
                      color: titleText,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: TextStyle(color: descText, fontSize: 11.5),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
