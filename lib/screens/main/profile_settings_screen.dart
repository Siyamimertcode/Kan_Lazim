import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/blood_request_model.dart';
import '../../providers/app_provider.dart';
import '../../utils/blood_type_helper.dart';
import '../../utils/share_helper.dart';
import '../auth/welcome_screen.dart';

/// Profil ve Ayarlar ekranı - Birleştirilmiş
class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  double _sliderValue = 50;
  bool _sliderInitialized = false;

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final user = appProvider.currentUser;

    // Slider değerini ilk kez veya kullanıcı değiştiğinde başlat
    if (!_sliderInitialized && user != null) {
      final distance = user.distanceFilter ?? 50;
      _sliderValue = distance == -1 ? 200 : distance.toDouble();
      _sliderInitialized = true;
    }

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final myRequests = appProvider.bloodRequests
        .where((r) => r.requesterId == user.id)
        .toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.softGradient),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                pinned: true,
                leading: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_rounded,
                      color: AppColors.primaryRed,
                      size: 20,
                    ),
                  ),
                ),
                title: const Text(
                  'Profil & Ayarlar',
                  style: TextStyle(
                    color: AppColors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                centerTitle: true,
              ),

              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      // Profile Card
                      _buildProfileCard(user, appProvider),
                      const SizedBox(height: 20),

                      // Blood Type Info Card
                      _buildBloodTypeCard(user.bloodType),
                      const SizedBox(height: 20),

                      // Donation Status Card
                      _buildDonationStatusCard(user),
                      const SizedBox(height: 20),

                      // My Requests
                      if (myRequests.isNotEmpty) ...[
                        _buildMyRequestsSection(myRequests),
                        const SizedBox(height: 20),
                      ],

                      // Settings Section
                      _buildSettingsSection(appProvider),
                      const SizedBox(height: 20),

                      // Logout Button
                      _buildLogoutButton(appProvider),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(user, AppProvider appProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar and Blood Type
          Row(
            children: [
              // Avatar
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    user.fullName.split(' ').map((e) => e[0]).take(2).join(),
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 14,
                          color: AppColors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${user.district}, ${user.city}',
                          style: TextStyle(fontSize: 13, color: AppColors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.phone, size: 14, color: AppColors.grey),
                        const SizedBox(width: 4),
                        Text(
                          user.phone,
                          style: TextStyle(fontSize: 13, color: AppColors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Blood Type Badge
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.paleRed,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primaryRed, width: 2),
                ),
                child: Center(
                  child: Text(
                    user.bloodType,
                    style: const TextStyle(
                      color: AppColors.primaryRed,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Stats Row
          Row(
            children: [
              _buildStatItem(
                icon: Icons.volunteer_activism,
                value: '${user.totalDonations}',
                label: 'Bağış',
              ),
              Container(width: 1, height: 40, color: AppColors.lightGrey),
              _buildStatItem(
                icon: Icons.cake,
                value: '${user.age}',
                label: 'Yaş',
              ),
              Container(width: 1, height: 40, color: AppColors.lightGrey),
              _buildStatItem(
                icon: Icons.person,
                value: user.gender == 'Erkek' ? '♂' : '♀',
                label: user.gender,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryRed,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 12, color: AppColors.grey)),
        ],
      ),
    );
  }

  Widget _buildBloodTypeCard(String bloodType) {
    final canDonateTo = BloodTypeHelper.getCompatibleRecipients(bloodType);
    final canReceiveFrom = BloodTypeHelper.getCompatibleDonors(bloodType);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.softRed),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.water_drop, color: AppColors.primaryRed),
              const SizedBox(width: 8),
              const Text(
                'Kan Grubu Bilgisi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Can Donate To
          const Text(
            'Bağış Yapabilirsiniz:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.darkGrey,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: canDonateTo
                .map(
                  (type) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryRed.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.primaryRed.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      type,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryRed,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),

          const SizedBox(height: 16),

          // Can Receive From
          const Text(
            'Bağış Alabilirsiniz:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.darkGrey,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: canReceiveFrom
                .map(
                  (type) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.darkGrey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.darkGrey.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      type,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGrey,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDonationStatusCard(user) {
    final canDonate = user.canDonate;
    final daysLeft = user.daysUntilCanDonate;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: canDonate
            ? AppColors.success.withValues(alpha: 0.1)
            : AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: canDonate
              ? AppColors.success.withValues(alpha: 0.3)
              : AppColors.warning.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: canDonate ? AppColors.success : AppColors.warning,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              canDonate ? Icons.check_circle : Icons.timer,
              color: AppColors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  canDonate ? 'Bağış Yapabilirsiniz!' : 'Bağış İçin Bekleyin',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: canDonate ? AppColors.success : AppColors.warning,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  canDonate
                      ? 'Kan bağışı yapabilecek durumdasınız.'
                      : 'Bir sonraki bağışınıza $daysLeft gün kaldı.',
                  style: TextStyle(fontSize: 13, color: AppColors.darkGrey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyRequestsSection(List<BloodRequestModel> requests) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'İsteklerim',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...requests
            .take(3)
            .map(
              (request) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.paleRed,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          request.bloodType,
                          style: const TextStyle(
                            color: AppColors.primaryRed,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            request.patientName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            request.hospital,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: request.isActive
                            ? AppColors.primaryRed.withValues(alpha: 0.1)
                            : AppColors.grey.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        request.isActive ? 'Aktif' : 'Kapandı',
                        style: TextStyle(
                          fontSize: 11,
                          color: request.isActive
                              ? AppColors.primaryRed
                              : AppColors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  Widget _buildSettingsSection(AppProvider appProvider) {
    final displayDistance = _sliderValue >= 200 ? -1 : _sliderValue.round();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.lightGrey, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        children: [
          // Notifications
          _buildSettingsTile(
            icon: Icons.notifications_outlined,
            title: 'Bildirimler',
            subtitle: 'Yeni isteklerden haberdar ol',
            trailing: Switch(
              value: appProvider.currentUser?.notificationsEnabled ?? true,
              onChanged: (value) {
                appProvider.updateNotificationsSetting(value);
              },
              activeColor: AppColors.primaryRed,
            ),
          ),
          const Divider(height: 1, indent: 70),

          // Distance Filter with Slider
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.paleRed,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.primaryRed,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Mesafe Filtresi',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'Yakınınızdaki istekleri görün',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryRed,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        displayDistance == -1 ? 'Tümü' : '$displayDistance km',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primaryRed,
                    inactiveTrackColor: AppColors.paleRed,
                    thumbColor: AppColors.primaryRed,
                    overlayColor: AppColors.primaryRed.withValues(alpha: 0.2),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 24,
                    ),
                    trackHeight: 8,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 14,
                      pressedElevation: 8,
                    ),
                  ),
                  child: Slider(
                    value: _sliderValue,
                    min: 10,
                    max: 200,
                    divisions: 19,
                    onChanged: (value) {
                      setState(() {
                        _sliderValue = value;
                      });
                      final newDistance = value >= 200 ? -1 : value.round();
                      appProvider.updateDistanceFilter(newDistance);
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '10 km',
                      style: TextStyle(fontSize: 11, color: AppColors.grey),
                    ),
                    Text(
                      '200 km+',
                      style: TextStyle(fontSize: 11, color: AppColors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Dark Mode (placeholder)
          _buildSettingsTile(
            icon: Icons.dark_mode_outlined,
            title: 'Koyu Tema',
            subtitle: 'Yakında',
            trailing: Switch(
              value: false,
              onChanged: null,
              activeColor: AppColors.primaryRed,
            ),
          ),
          const Divider(height: 1, indent: 70),

          // Language
          _buildSettingsTile(
            icon: Icons.language_outlined,
            title: 'Dil',
            subtitle: 'Türkçe',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Dil seçenekleri yakında eklenecek'),
                  backgroundColor: AppColors.primaryRed,
                ),
              );
            },
          ),
          const Divider(height: 1, indent: 70),

          // Privacy Policy
          _buildSettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Gizlilik Politikası',
            onTap: () => _showPrivacyPolicy(),
          ),
          const Divider(height: 1, indent: 70),

          // About
          _buildSettingsTile(
            icon: Icons.info_outline,
            title: 'Hakkında',
            onTap: () => _showAboutDialog(),
          ),
          const Divider(height: 1, indent: 70),

          // Help
          _buildSettingsTile(
            icon: Icons.help_outline,
            title: 'Yardım & Destek',
            onTap: () => _showHelpDialog(),
          ),
          const Divider(height: 1, indent: 70),

          // Rate App
          _buildSettingsTile(
            icon: Icons.star_outline,
            title: 'Uygulamayı Değerlendir',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Mağaza sayfasına yönlendiriliyorsunuz...'),
                  backgroundColor: AppColors.primaryRed,
                ),
              );
            },
          ),
          const Divider(height: 1, indent: 70),

          // Share App
          _buildSettingsTile(
            icon: Icons.share_outlined,
            title: 'Uygulamayı Paylaş',
            subtitle: 'Arkadaşlarına öner',
            onTap: () => _showAppShareSheet(),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.lightGrey,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Gizlilik Politikası',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  '''Kan Lazım! uygulaması olarak kullanıcılarımızın gizliliğine önem veriyoruz.

1. Toplanan Veriler
• Profil bilgileri (ad, kan grubu, konum)
• İletişim bilgileri
• Uygulama kullanım verileri

2. Veri Kullanımı
Verileriniz yalnızca kan bağışı eşleştirme hizmetimiz için kullanılmaktadır.

3. Veri Güvenliği
Tüm verileriniz şifrelenmiş sunucularda güvenle saklanmaktadır.

4. Üçüncü Taraflar
Verileriniz üçüncü taraflarla paylaşılmamaktadır.

5. İletişim
Sorularınız için: destek@kanlazim.com''',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.darkGrey,
                    height: 1.6,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.paleRed,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primaryRed, size: 20),
      ),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.paleRed,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.water_drop, color: AppColors.primaryRed),
            ),
            const SizedBox(width: 12),
            const Text(AppStrings.appName),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Versiyon: 1.0.0'),
            SizedBox(height: 12),
            Text(
              'Kan Lazım!, kan bağışı ihtiyacı olan hastalar ile gönüllü bağışçıları '
              'buluşturmayı amaçlayan sosyal sorumluluk projesidir.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Yardım'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '🔴 Kan İstekleri',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('Ana sayfada aktif kan isteklerini görebilirsiniz.'),
              SizedBox(height: 12),
              Text(
                '🩸 Kan İsteme',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('Kan ihtiyacınız varsa yeni istek oluşturabilirsiniz.'),
              SizedBox(height: 12),
              Text(
                '📍 Konum Filtresi',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('Ayarlardan yakınınızdaki istekleri filtreleyebilirsiniz.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anladım'),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(AppProvider appProvider) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () => _showLogoutConfirmation(appProvider),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout),
            SizedBox(width: 8),
            Text(
              'Çıkış Yap',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutConfirmation(AppProvider appProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Çıkış Yap'),
        content: const Text(
          'Hesabınızdan çıkış yapmak istediğinize emin misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () async {
              await appProvider.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const WelcomeScreen(),
                  ),
                  (route) => false,
                );
              }
            },
            child: const Text(
              'Çıkış Yap',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _showAppShareSheet() {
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

            // App Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.water_drop,
                color: AppColors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              'Kan Lazım! Uygulamasını Paylaş',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Her paylaşım bir hayat kurtarabilir.\nArkadaşlarınıza uygulamayı tanıtın!',
                style: TextStyle(color: AppColors.grey, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),

            // Share Button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ShareHelper.shareApp(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.share, color: AppColors.white),
                    SizedBox(width: 10),
                    Text(
                      'Arkadaşlarınla Paylaş',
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
            const SizedBox(height: 12),

            // Info text
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.paleRed,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.favorite,
                    color: AppColors.primaryRed,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Türkiye\'de her 3 saniyede bir kişi kan bağışına ihtiyaç duyuyor.',
                      style: TextStyle(fontSize: 12, color: AppColors.darkGrey),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
