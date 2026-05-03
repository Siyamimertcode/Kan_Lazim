import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../data/turkey_locations.dart';
import '../../providers/app_provider.dart';
import '../main/main_screen.dart';
import 'login_screen.dart';
import 'consent_texts.dart';

/// Kayıt ekranı - Yeni tasarım
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  int _currentPage = 0;
  bool _isLoading = false;

  // Form Controllers
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _weightController = TextEditingController();

  // Form Values
  String? _selectedCity;
  String? _selectedDistrict;
  String? _selectedBloodGroup; // A, B, AB, 0
  String? _selectedRh; // +, -
  String? _selectedGender;
  DateTime? _selectedBirthDate;
  DateTime? _lastDonationDate;
  bool _neverDonated = true;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Consent Checkboxes
  bool _acceptedInformationConsent = false;
  bool _acceptedExplicitConsent = false;
  bool _acceptedKvkkConsent = false;
  bool _acceptedTerms = false;

  List<String> get _districts =>
      _selectedCity != null ? TurkeyLocations.getDistricts(_selectedCity!) : [];

  String? get _fullBloodType {
    if (_selectedBloodGroup == null || _selectedRh == null) return null;
    return '$_selectedBloodGroup$_selectedRh';
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      if (_validateCurrentPage()) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _validateCurrentPage() {
    switch (_currentPage) {
      case 0:
        if (_fullNameController.text.isEmpty ||
            _emailController.text.isEmpty ||
            _passwordController.text.isEmpty ||
            _confirmPasswordController.text.isEmpty ||
            _phoneController.text.isEmpty) {
          _showError('Lütfen tüm alanları doldurun');
          return false;
        }
        if (_passwordController.text != _confirmPasswordController.text) {
          _showError('Şifreler eşleşmiyor');
          return false;
        }
        if (_passwordController.text.length < 6) {
          _showError('Şifre en az 6 karakter olmalıdır');
          return false;
        }
        return true;
      case 1:
        if (_selectedBloodGroup == null ||
            _selectedRh == null ||
            _selectedGender == null ||
            _selectedBirthDate == null ||
            _selectedCity == null ||
            _selectedDistrict == null) {
          _showError('Lütfen tüm alanları doldurun');
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  Future<void> _register() async {
    if (!_acceptedInformationConsent ||
        !_acceptedExplicitConsent ||
        !_acceptedKvkkConsent ||
        !_acceptedTerms) {
      _showError('Lütfen tüm koşulları kabul edin');
      return;
    }

    setState(() => _isLoading = true);

    final appProvider = context.read<AppProvider>();
    final success = await appProvider.register(
      fullName: _fullNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      phone: _phoneController.text.trim(),
      bloodType: _fullBloodType!,
      birthDate: _selectedBirthDate!,
      gender: _selectedGender!,
      city: _selectedCity!,
      district: _selectedDistrict!,
      address: _addressController.text.trim().isNotEmpty
          ? _addressController.text.trim()
          : null,
      weight: _weightController.text.isNotEmpty
          ? double.tryParse(_weightController.text)
          : null,
      lastDonationDate: _neverDonated ? null : _lastDonationDate,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (success) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const MainScreen()),
        (route) => false,
      );
    } else {
      _showError('Kayıt sırasında bir hata oluştu');
    }
  }

  void _showConsentDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.primaryRed,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Text(content, style: const TextStyle(fontSize: 14)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.softGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        if (_currentPage > 0) {
                          _previousPage();
                        } else {
                          Navigator.of(context).pop();
                        }
                      },
                      icon: const Icon(Icons.arrow_back_ios_rounded),
                      color: AppColors.primaryRed,
                    ),
                    const Expanded(
                      child: Text(
                        AppStrings.register,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryRed,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Progress Indicator
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Row(
                  children: List.generate(3, (index) {
                    return Expanded(
                      child: Container(
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          color: index <= _currentPage
                              ? AppColors.primaryRed
                              : AppColors.lightGrey,
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 8),

              // Step Labels
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStepLabel('Hesap', 0),
                    _buildStepLabel('Bilgiler', 1),
                    _buildStepLabel('Onay', 2),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Page Content
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (page) {
                    setState(() => _currentPage = page);
                  },
                  children: [
                    _buildAccountPage(),
                    _buildInfoPage(),
                    _buildConsentPage(),
                  ],
                ),
              ),

              // Bottom Button
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            if (_currentPage < 2) {
                              _nextPage();
                            } else {
                              _register();
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryRed,
                      foregroundColor: AppColors.white,
                      elevation: 4,
                      shadowColor: AppColors.primaryRed.withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: AppColors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            _currentPage < 2 ? 'Devam Et' : 'Kaydı Tamamla',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepLabel(String label, int step) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        color: _currentPage >= step ? AppColors.primaryRed : AppColors.grey,
        fontWeight: _currentPage == step ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildAccountPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hesap Bilgileri',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Giriş yapmak için kullanacağınız bilgiler',
              style: TextStyle(fontSize: 14, color: AppColors.grey),
            ),
            const SizedBox(height: 24),

            // Ad Soyad
            _buildTextField(
              controller: _fullNameController,
              label: AppStrings.fullName,
              hint: 'Adınız Soyadınız',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),

            // E-posta
            _buildTextField(
              controller: _emailController,
              label: AppStrings.email,
              hint: 'ornek@email.com',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),

            // Telefon
            _buildTextField(
              controller: _phoneController,
              label: AppStrings.phone,
              hint: '05XX XXX XX XX',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),

            // Şifre
            _buildTextField(
              controller: _passwordController,
              label: AppStrings.password,
              hint: '••••••••',
              icon: Icons.lock_outline,
              obscureText: _obscurePassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),
            ),
            const SizedBox(height: 16),

            // Şifre Tekrar
            _buildTextField(
              controller: _confirmPasswordController,
              label: AppStrings.confirmPassword,
              hint: '••••••••',
              icon: Icons.lock_outline,
              obscureText: _obscureConfirmPassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () {
                  setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // Giriş yap
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppStrings.hasAccount,
                  style: TextStyle(color: AppColors.grey),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    AppStrings.login,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kişisel Bilgiler',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Kan bağışı için gerekli bilgiler',
            style: TextStyle(fontSize: 14, color: AppColors.grey),
          ),
          const SizedBox(height: 24),

          // Kan Grubu Seçimi - Yeni Tasarım
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.lightGrey),
            ),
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
                        Icons.water_drop,
                        color: AppColors.primaryRed,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Kan Grubu',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Kan Grubu Seçimi (A, B, AB, 0)
                const Text(
                  'Grup',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.darkGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: ['A', 'B', 'AB', '0'].map((group) {
                    final isSelected = _selectedBloodGroup == group;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _selectedBloodGroup = group),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryRed
                                : AppColors.paleRed,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryRed
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              group,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? AppColors.white
                                    : AppColors.primaryRed,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 16),

                // Rh Seçimi (+, -)
                const Text(
                  'Rh Faktörü',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.darkGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: ['+', '-'].map((rh) {
                    final isSelected = _selectedRh == rh;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedRh = rh),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryRed
                                : AppColors.paleRed,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryRed
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'Rh$rh',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? AppColors.white
                                    : AppColors.primaryRed,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                // Seçilen Kan Grubu Gösterimi
                if (_fullBloodType != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: AppColors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Seçilen: $_fullBloodType',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Cinsiyet
          _buildDropdown(
            label: AppStrings.gender,
            value: _selectedGender,
            items: const [AppStrings.male, AppStrings.female],
            icon: Icons.person_outline,
            onChanged: (value) {
              setState(() => _selectedGender = value);
            },
          ),
          const SizedBox(height: 16),

          // Doğum Tarihi
          _buildDatePicker(
            label: AppStrings.birthDate,
            value: _selectedBirthDate,
            icon: Icons.calendar_today_outlined,
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime(1990),
                firstDate: DateTime(1940),
                lastDate: DateTime.now().subtract(const Duration(days: 6570)),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: AppColors.primaryRed,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (date != null) {
                setState(() => _selectedBirthDate = date);
              }
            },
          ),
          const SizedBox(height: 16),

          // İl Seçimi
          _buildSearchableDropdown(
            label: 'İl',
            value: _selectedCity,
            items: TurkeyLocations.allCities,
            icon: Icons.location_city_outlined,
            onChanged: (value) {
              setState(() {
                _selectedCity = value;
                _selectedDistrict = null;
              });
            },
          ),
          const SizedBox(height: 16),

          // İlçe Seçimi
          _buildSearchableDropdown(
            label: 'İlçe',
            value: _selectedDistrict,
            items: _districts,
            icon: Icons.location_on_outlined,
            enabled: _selectedCity != null,
            onChanged: (value) {
              setState(() => _selectedDistrict = value);
            },
          ),
          const SizedBox(height: 16),

          // Kilo
          _buildTextField(
            controller: _weightController,
            label: '${AppStrings.weight} (Opsiyonel)',
            hint: '70',
            icon: Icons.monitor_weight_outlined,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),

          // Son Bağış
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.lightGrey),
            ),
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
                        Icons.history,
                        color: AppColors.primaryRed,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Son Kan Bağışı',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  value: _neverDonated,
                  onChanged: (value) {
                    setState(() {
                      _neverDonated = value ?? true;
                      if (_neverDonated) _lastDonationDate = null;
                    });
                  },
                  title: const Text(AppStrings.neverDonated),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.primaryRed,
                ),
                if (!_neverDonated) ...[
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().subtract(
                          const Duration(days: 90),
                        ),
                        firstDate: DateTime(2010),
                        lastDate: DateTime.now(),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.light(
                                primary: AppColors.primaryRed,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (date != null) {
                        setState(() => _lastDonationDate = date);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.paleRed,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            color: AppColors.primaryRed,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _lastDonationDate != null
                                ? DateFormat(
                                    'dd MMMM yyyy',
                                    'tr',
                                  ).format(_lastDonationDate!)
                                : 'Tarih Seçin',
                            style: TextStyle(
                              color: _lastDonationDate != null
                                  ? AppColors.black
                                  : AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildConsentPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Onay ve Sözleşmeler',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Devam etmek için aşağıdaki metinleri okuyup onaylayın',
            style: TextStyle(fontSize: 14, color: AppColors.grey),
          ),
          const SizedBox(height: 24),

          // Kan Grubu Bilgisi - Ortalanmış ve Tam Genişlik
          Center(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.softRed),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryRed,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        _fullBloodType ?? '?',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Kan Grubunuz',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (_fullBloodType != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _getBloodTypeDescription(_fullBloodType!),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.darkGrey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Bilgilendirme Metni
          _buildConsentItem(
            title: AppStrings.informationConsent,
            description:
                'Kan bağışı yapabilme kriterleri ve süreç hakkında bilgilendirme',
            checked: _acceptedInformationConsent,
            onChanged: (value) {
              setState(() => _acceptedInformationConsent = value ?? false);
            },
            onTap: () {
              _showConsentDialog(
                AppStrings.informationConsent,
                ConsentTexts.informationConsent,
              );
            },
          ),

          const SizedBox(height: 12),

          // Açık Rıza
          _buildConsentItem(
            title: AppStrings.explicitConsent,
            description: 'Kişisel verilerinizin işlenmesine ilişkin açık rıza',
            checked: _acceptedExplicitConsent,
            onChanged: (value) {
              setState(() => _acceptedExplicitConsent = value ?? false);
            },
            onTap: () {
              _showConsentDialog(
                AppStrings.explicitConsent,
                ConsentTexts.explicitConsent,
              );
            },
          ),

          const SizedBox(height: 12),

          // KVKK
          _buildConsentItem(
            title: AppStrings.kvkkConsent,
            description: 'Kişisel Verilerin Korunması Kanunu aydınlatma metni',
            checked: _acceptedKvkkConsent,
            onChanged: (value) {
              setState(() => _acceptedKvkkConsent = value ?? false);
            },
            onTap: () {
              _showConsentDialog(
                AppStrings.kvkkConsent,
                ConsentTexts.kvkkConsent,
              );
            },
          ),

          const SizedBox(height: 12),

          // Kullanım Koşulları
          _buildConsentItem(
            title: AppStrings.termsAndConditions,
            description: 'Uygulama kullanım koşulları ve gizlilik politikası',
            checked: _acceptedTerms,
            onChanged: (value) {
              setState(() => _acceptedTerms = value ?? false);
            },
            onTap: () {
              _showConsentDialog(
                AppStrings.termsAndConditions,
                ConsentTexts.termsAndConditions,
              );
            },
          ),

          const SizedBox(height: 24),

          // Uyarı
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.warning),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Kan bağışı yapabilmek için 18-65 yaş arasında ve en az 50 kg olmanız gerekmektedir.',
                    style: TextStyle(fontSize: 12, color: AppColors.darkGrey),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primaryRed, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: AppColors.primaryRed.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primaryRed, width: 2),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required IconData icon,
    required Function(String?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        items: items.map((item) {
          return DropdownMenuItem(value: item, child: Text(item));
        }).toList(),
        onChanged: onChanged,
        dropdownColor: AppColors.white,
      ),
    );
  }

  Widget _buildSearchableDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required IconData icon,
    required Function(String?) onChanged,
    bool enabled = true,
  }) {
    return InkWell(
      onTap: enabled
          ? () async {
              final result = await showModalBottomSheet<String>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) =>
                    _LocationSearchSheet(title: label, items: items),
              );
              if (result != null) {
                onChanged(result);
              }
            }
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: enabled
              ? AppColors.white
              : AppColors.lightGrey.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.lightGrey),
        ),
        child: Row(
          children: [
            Icon(icon, color: enabled ? AppColors.primaryRed : AppColors.grey),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value ?? (enabled ? 'Seçiniz' : 'Önce il seçin'),
                    style: TextStyle(
                      fontSize: 16,
                      color: value != null ? AppColors.black : AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              color: enabled ? AppColors.grey : AppColors.lightGrey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime? value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.lightGrey),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryRed),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value != null
                        ? DateFormat('dd MMMM yyyy', 'tr').format(value)
                        : 'Tarih Seçin',
                    style: TextStyle(
                      fontSize: 16,
                      color: value != null ? AppColors.black : AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_drop_down, color: AppColors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildConsentItem({
    required String title,
    required String description,
    required bool checked,
    required Function(bool?) onChanged,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: checked ? AppColors.primaryRed : AppColors.lightGrey,
        ),
      ),
      child: Column(
        children: [
          CheckboxListTile(
            value: checked,
            onChanged: onChanged,
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            subtitle: Text(
              description,
              style: TextStyle(fontSize: 12, color: AppColors.grey),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: AppColors.primaryRed,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 56, right: 16, bottom: 12),
            child: InkWell(
              onTap: onTap,
              child: Row(
                children: [
                  Text(
                    'Metni Oku',
                    style: TextStyle(
                      color: AppColors.primaryRed,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 12,
                    color: AppColors.primaryRed,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getBloodTypeDescription(String bloodType) {
    switch (bloodType) {
      case 'A+':
        return 'A Rh Pozitif - En yaygın 2. kan grubu';
      case 'A-':
        return 'A Rh Negatif - Nadir görülen kan grubu';
      case 'B+':
        return 'B Rh Pozitif - Yaygın kan grubu';
      case 'B-':
        return 'B Rh Negatif - Nadir görülen kan grubu';
      case 'AB+':
        return 'AB Rh Pozitif - Evrensel alıcı';
      case 'AB-':
        return 'AB Rh Negatif - En nadir kan grubu';
      case '0+':
        return '0 Rh Pozitif - En yaygın kan grubu';
      case '0-':
        return '0 Rh Negatif - Evrensel verici';
      default:
        return '';
    }
  }
}

/// İl/İlçe arama sheet'i
class _LocationSearchSheet extends StatefulWidget {
  final String title;
  final List<String> items;

  const _LocationSearchSheet({required this.title, required this.items});

  @override
  State<_LocationSearchSheet> createState() => _LocationSearchSheetState();
}

class _LocationSearchSheetState extends State<_LocationSearchSheet> {
  final _searchController = TextEditingController();
  List<String> _filteredItems = [];

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
  }

  void _filterItems(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredItems = widget.items;
      } else {
        _filteredItems = widget.items
            .where((item) => item.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.lightGrey,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Title
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${widget.title} Seçin',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          // Search
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              onChanged: _filterItems,
              decoration: InputDecoration(
                hintText: 'Ara...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.paleRed,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // List
          Expanded(
            child: ListView.builder(
              itemCount: _filteredItems.length,
              itemBuilder: (context, index) {
                final item = _filteredItems[index];
                return ListTile(
                  title: Text(item),
                  onTap: () => Navigator.pop(context, item),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: AppColors.grey,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
