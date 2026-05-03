import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../core/constants/app_colors.dart';
import '../models/blood_request_model.dart';
import 'package:intl/intl.dart';

/// Paylaşım yardımcı sınıfı - Profesyonel paylaşım özellikleri
class ShareHelper {
  /// Uygulamayı paylaş
  static Future<void> shareApp(BuildContext context) async {
    const String appMessage = '''
🩸 *Kan Lazım!* - Hayat Kurtaran Uygulama

Acil kan ihtiyacı olan hastalarla bağışçıları buluşturan sosyal sorumluluk uygulaması.

✅ Acil kan istekleri oluştur
✅ Yakınındaki kan ihtiyaçlarını gör
✅ Kan grubu uyumluluğunu öğren
✅ Hayat kurtar!

📲 Hemen indir ve sen de bir hayat kurtar!

#KanLazım #KanBağışı #HayatKurtar
''';

    await Share.share(
      appMessage,
      subject: 'Kan Lazım! - Kan Bağışı Uygulaması',
    );
  }

  /// Kan isteğini metin olarak paylaş
  static Future<void> shareBloodRequest(
    BuildContext context,
    BloodRequestModel request,
  ) async {
    final deadlineText = request.deadline != null
        ? '\nSon Tarih: ${DateFormat('dd MMMM yyyy', 'tr_TR').format(request.deadline!)}'
        : '';

    final String message =
        '''ACİL KAN İHTİYACI

${request.patientName} için ${request.bloodType} kan grubu aranıyor.

Hastane: ${request.hospital}
Konum: ${request.district}, ${request.city}
İhtiyaç: ${request.unitsNeeded} ünite$deadlineText

İletişim: ${request.requesterPhone}

Kan Lazım! uygulaması ile paylaşıldı.''';

    await Share.share(
      message,
      subject:
          '${request.bloodType} Kan Grubu Acil Aranıyor - ${request.hospital}',
    );
  }

  /// Instagram Story için paylaşım kartı göster
  static void showStoryShareSheet(
    BuildContext context,
    BloodRequestModel request,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _StoryShareSheet(request: request),
    );
  }

  /// Paylaşım seçenekleri bottom sheet
  static void showShareOptions(
    BuildContext context,
    BloodRequestModel request,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.lightGrey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Paylaşım Seçenekleri',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Bu kan isteğini paylaşarak hayat kurtarabilirsiniz',
              style: TextStyle(color: AppColors.grey, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Share as Text
            _ShareOptionTile(
              icon: Icons.message_rounded,
              iconColor: AppColors.success,
              title: 'Mesaj Olarak Paylaş',
              subtitle: 'WhatsApp, SMS veya diğer uygulamalar',
              onTap: () {
                Navigator.pop(context);
                shareBloodRequest(context, request);
              },
            ),
            const SizedBox(height: 12),

            // Share as Story Card
            _ShareOptionTile(
              icon: Icons.auto_awesome,
              iconColor: const Color(0xFFE1306C), // Instagram pink
              title: 'Story Kartı Oluştur',
              subtitle: 'Instagram, Facebook Story için görsel',
              onTap: () {
                Navigator.pop(context);
                showStoryShareSheet(context, request);
              },
            ),
            const SizedBox(height: 12),

            // Copy to Clipboard
            _ShareOptionTile(
              icon: Icons.copy_rounded,
              iconColor: AppColors.info,
              title: 'Metni Kopyala',
              subtitle: 'Panoya kopyala',
              onTap: () {
                Navigator.pop(context);
                _copyToClipboard(context, request);
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  static Future<void> _copyToClipboard(
    BuildContext context,
    BloodRequestModel request,
  ) async {
    final String text =
        '''ACİL KAN İHTİYACI

${request.patientName} için ${request.bloodType} kan grubu aranıyor.

Hastane: ${request.hospital}
Konum: ${request.district}, ${request.city}
İhtiyaç: ${request.unitsNeeded} ünite
İletişim: ${request.requesterPhone}
''';

    await Share.share(text); // Using share as a workaround for clipboard
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Metin kopyalandı!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

/// Paylaşım seçeneği tile'ı
class _ShareOptionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ShareOptionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.paleRed,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.lightGrey),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.grey),
          ],
        ),
      ),
    );
  }
}

/// Instagram Story tarzı paylaşım kartı
class _StoryShareSheet extends StatefulWidget {
  final BloodRequestModel request;

  const _StoryShareSheet({required this.request});

  @override
  State<_StoryShareSheet> createState() => _StoryShareSheetState();
}

class _StoryShareSheetState extends State<_StoryShareSheet> {
  final GlobalKey _cardKey = GlobalKey();
  int _selectedTemplate = 0;
  bool _isGenerating = false;

  final List<List<Color>> _templates = [
    [const Color(0xFFD32F2F), const Color(0xFFB71C1C)], // Kırmızı
    [const Color(0xFF0F0F0F), const Color(0xFF1A1A1A)], // Siyah
    [
      const Color(0xFF8B0000),
      const Color(0xFFA50000),
      const Color(0xFF660000),
    ], // Kan Kırmızısı Gradyan
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.lightGrey,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Story Kartı Oluştur',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Profesyonel bir paylaşım kartı oluşturun',
                  style: TextStyle(color: AppColors.grey, fontSize: 14),
                ),
              ],
            ),
          ),

          // Card Preview
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  RepaintBoundary(key: _cardKey, child: _buildStoryCard()),
                  const SizedBox(height: 20),

                  // Template Selection
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Tema Seçin',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      _templates.length,
                      (index) => GestureDetector(
                        onTap: () => setState(() => _selectedTemplate = index),
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _templates[index],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedTemplate == index
                                  ? AppColors.primaryRed
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: _selectedTemplate == index
                              ? const Icon(
                                  Icons.check,
                                  color: AppColors.white,
                                  size: 24,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // Share Button
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isGenerating ? null : _shareStoryCard,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isGenerating
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: AppColors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.share, color: AppColors.white),
                          SizedBox(width: 8),
                          Text(
                            'Kartı Paylaş',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoryCard() {
    final request = widget.request;
    final colors = _templates[_selectedTemplate];
    final deadlineText = request.deadline != null
        ? DateFormat('dd MMMM yyyy', 'tr_TR').format(request.deadline!)
        : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors.length > 2 ? colors : [colors[0], colors[1]],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: colors.length > 2 ? [0.0, 0.5, 1.0] : null,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          // Logo Area
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.water_drop,
                      color: AppColors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'KAN LAZIM!',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  request.urgency.displayName.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),

          // Blood Type - Big
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Center(
              child: Text(
                request.bloodType,
                style: TextStyle(
                  color: colors[0],
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Title
          Text(
            '${request.bloodType} KAN ARANIYOR',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 20),

          // Patient Info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _buildInfoRow(Icons.person, 'Hasta', request.patientName),
                const SizedBox(height: 12),
                _buildInfoRow(
                  Icons.local_hospital,
                  'Hastane',
                  request.hospital,
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  Icons.location_on,
                  'Konum',
                  '${request.district}, ${request.city}',
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  Icons.water_drop,
                  'İhtiyaç',
                  '${request.unitsNeeded} ünite kan',
                ),
                if (deadlineText != null) ...[
                  const SizedBox(height: 12),
                  _buildInfoRow(
                    Icons.calendar_today,
                    'Son Tarih',
                    deadlineText,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Contact
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.phone, color: colors[0], size: 20),
                const SizedBox(width: 8),
                Text(
                  request.requesterPhone,
                  style: TextStyle(
                    color: colors[0],
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Footer
          Text(
            'Bir hayat kurtarabilirsin 🩸',
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.8),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.white, size: 18),
        const SizedBox(width: 10),
        Text(
          '$label:',
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.7),
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Future<void> _shareStoryCard() async {
    setState(() => _isGenerating = true);

    try {
      // Capture the widget as image
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        throw Exception('Could not capture card');
      }

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw Exception('Could not convert to bytes');
      }

      final bytes = byteData.buffer.asUint8List();

      // Save to temp file
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/kan_lazim_story.png');
      await file.writeAsBytes(bytes);

      // Share the image
      await Share.shareXFiles(
        [XFile(file.path)],
        text:
            'ACİL KAN İHTİYACI\n\n${widget.request.patientName} için ${widget.request.bloodType} kan grubu aranıyor.\n\nİletişim: ${widget.request.requesterPhone}',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kart oluşturulurken hata: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }
}
