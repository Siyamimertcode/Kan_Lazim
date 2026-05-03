import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../data/turkey_locations.dart';
import '../../providers/app_provider.dart';
import '../../models/blood_request_model.dart';

/// Kan isteği oluşturma ekranı - Modern ve profesyonel tasarım
class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({super.key});

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Form Controllers
  final _patientNameController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();
  final _reasonController = TextEditingController();
  final _diagnosisController = TextEditingController();

  // Blood Type Selection
  String? _selectedBloodGroup;
  String? _selectedRh;
  String? _selectedCity;
  String? _selectedDistrict;
  int _unitsNeeded = 1;
  UrgencyLevel _urgency = UrgencyLevel.normal;
  DateTime? _deadline;

  String? get _fullBloodType {
    if (_selectedBloodGroup == null || _selectedRh == null) return null;
    return '$_selectedBloodGroup$_selectedRh';
  }

  List<String> get _districts =>
      _selectedCity != null ? TurkeyLocations.getDistricts(_selectedCity!) : [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AppProvider>().currentUser;
      if (user != null) {
        setState(() {
          _selectedCity = user.city;
          _selectedDistrict = user.district;
        });
      }
    });
  }

  @override
  void dispose() {
    _patientNameController.dispose();
    _hospitalController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    _reasonController.dispose();
    _diagnosisController.dispose();
    super.dispose();
  }

  Future<void> _selectDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryRed,
              onPrimary: AppColors.white,
              surface: AppColors.white,
              onSurface: AppColors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _deadline = picked);
    }
  }

  Future<void> _createRequest() async {
    if (!_formKey.currentState!.validate()) return;
    if (_fullBloodType == null) {
      _showError('Lütfen kan grubu seçin');
      return;
    }
    if (_reasonController.text.trim().isEmpty) {
      _showError('Lütfen kan isteme nedenini yazın');
      return;
    }
    if (_selectedCity == null || _selectedDistrict == null) {
      _showError('Lütfen il ve ilçe seçin');
      return;
    }

    setState(() => _isLoading = true);

    final appProvider = context.read<AppProvider>();
    final success = await appProvider.createBloodRequest(
      patientName: _patientNameController.text.trim(),
      bloodType: _fullBloodType!,
      hospital: _hospitalController.text.trim(),
      city: _selectedCity!,
      district: _selectedDistrict!,
      address: _addressController.text.trim().isNotEmpty
          ? _addressController.text.trim()
          : null,
      unitsNeeded: _unitsNeeded,
      urgency: _urgency,
      reason: _reasonController.text.trim(),
      deadline: _deadline,
      notes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : null,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (success) {
      _showSuccessDialog();
    } else {
      _showError('İstek oluşturulurken bir hata oluştu');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primaryRed,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: AppColors.white, size: 40),
            ),
            const SizedBox(height: 24),
            const Text(
              'Başarılı!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryRed,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Kan isteğiniz başarıyla oluşturuldu.\nUygun bağışçılar sizinle iletişime geçecektir.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.darkGrey),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Dialog'u kapat
                Navigator.pop(context); // Sayfadan çık
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryRed,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text(
                'Tamam',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paleRed,
      appBar: AppBar(
        backgroundColor: AppColors.primaryRed,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_rounded,
            color: AppColors.white,
          ),
        ),
        title: const Text(
          'Kan İsteği Oluştur',
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Blood Type Section
              _buildBloodTypeSection(),
              const SizedBox(height: 24),

              // Patient Info Section
              _buildSectionTitle('Hasta Bilgileri', Icons.person_outline),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _patientNameController,
                label: 'Hasta Adı',
                hint: 'Hastanın adı soyadı',
                icon: Icons.person_outline,
                validator: (v) =>
                    v?.isEmpty ?? true ? 'Bu alan zorunludur' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _hospitalController,
                label: 'Hastane',
                hint: 'Hastane adı',
                icon: Icons.local_hospital_outlined,
                validator: (v) =>
                    v?.isEmpty ?? true ? 'Bu alan zorunludur' : null,
              ),
              const SizedBox(height: 24),

              // Location Section
              _buildSectionTitle('Konum Bilgileri', Icons.location_on_outlined),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildLocationPicker(
                      label: 'İl',
                      value: _selectedCity,
                      icon: Icons.location_city,
                      onTap: () => _showLocationSheet(
                        title: 'İl Seçin',
                        items: TurkeyLocations.allCities,
                        onSelect: (value) {
                          setState(() {
                            _selectedCity = value;
                            _selectedDistrict = null;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildLocationPicker(
                      label: 'İlçe',
                      value: _selectedDistrict,
                      icon: Icons.location_on,
                      enabled: _selectedCity != null,
                      onTap: _selectedCity != null
                          ? () => _showLocationSheet(
                              title: 'İlçe Seçin',
                              items: _districts,
                              onSelect: (value) {
                                setState(() => _selectedDistrict = value);
                              },
                            )
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _addressController,
                label: 'Adres Detayı',
                hint: 'Bina, kat, daire vb.',
                icon: Icons.home_outlined,
                validator: (v) =>
                    v?.isEmpty ?? true ? 'Adres bilgisi zorunludur' : null,
                maxLines: 2,
              ),
              const SizedBox(height: 24),

              // Reason & Diagnosis Section
              _buildSectionTitle('Tıbbi Bilgiler', Icons.healing_outlined),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _diagnosisController,
                label: 'Hastanın Tanısı',
                hint: 'Örn: Lösemi, Anemi, Talasemi vb.',
                icon: Icons.medical_information_outlined,
                validator: (v) =>
                    v?.isEmpty ?? true ? 'Tanı bilgisi zorunludur' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _reasonController,
                label: 'Kan İsteme Nedeni',
                hint: 'Örn: Annemin kalp ameliyatı için',
                icon: Icons.favorite_outline,
                validator: (v) =>
                    v?.isEmpty ?? true ? 'Neden belirtmelisiniz' : null,
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              _buildDeadlinePicker(),
              const SizedBox(height: 24),

              // Details Section
              _buildSectionTitle('İstek Detayları', Icons.info_outline),
              const SizedBox(height: 12),
              _buildUnitsSelector(),
              const SizedBox(height: 16),
              _buildUrgencySelector(),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _notesController,
                label: 'Ek Notlar',
                hint: 'Belirtmek istediğiniz ek bilgiler...',
                icon: Icons.note_alt_outlined,
                validator: (v) =>
                    v?.isEmpty ?? true ? 'Ek not zorunludur' : null,
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _createRequest,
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
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.publish_rounded, size: 24),
                            SizedBox(width: 10),
                            Text(
                              'İsteği Yayınla',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryRed, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildBloodTypeSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.water_drop,
                  color: AppColors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kan Grubu Seçimi',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'İhtiyaç duyulan kan grubunu seçin',
                    style: TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Blood Group Selection
          const Text(
            'Kan Grubu',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.darkGrey,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: ['A', 'B', 'AB', '0'].map((group) {
              final isSelected = _selectedBloodGroup == group;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() => _selectedBloodGroup = group);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppColors.primaryGradient : null,
                      color: isSelected ? null : AppColors.paleRed,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primaryRed.withValues(
                                  alpha: 0.35,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        group,
                        style: TextStyle(
                          fontSize: 22,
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
          const SizedBox(height: 20),

          // Rh Selection
          const Text(
            'Rh Faktörü',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.darkGrey,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: ['+', '-'].map((rh) {
              final isSelected = _selectedRh == rh;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() => _selectedRh = rh);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppColors.primaryGradient : null,
                      color: isSelected ? null : AppColors.paleRed,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primaryRed.withValues(
                                  alpha: 0.35,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        'Rh$rh',
                        style: TextStyle(
                          fontSize: 20,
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

          // Selected Blood Type Display
          if (_fullBloodType != null) ...[
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryRed.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primaryRed.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.primaryRed,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Seçilen Kan Grubu: $_fullBloodType',
                    style: const TextStyle(
                      color: AppColors.primaryRed,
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
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primaryRed),
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.lightGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primaryRed, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
      ),
    );
  }

  Widget _buildLocationPicker({
    required String label,
    required String? value,
    required IconData icon,
    bool enabled = true,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: enabled
              ? AppColors.white
              : AppColors.lightGrey.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: value != null ? AppColors.primaryRed : AppColors.lightGrey,
            width: value != null ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: AppColors.primaryRed),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: AppColors.grey),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    value ?? (enabled ? 'Seçin' : '-'),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: value != null ? AppColors.black : AppColors.grey,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (enabled)
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.grey,
                    size: 20,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showLocationSheet({
    required String title,
    required List<String> items,
    required Function(String) onSelect,
  }) {
    final searchController = TextEditingController();
    List<String> filteredItems = List.from(items);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.lightGrey,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: searchController,
                  onChanged: (query) {
                    setSheetState(() {
                      if (query.isEmpty) {
                        filteredItems = List.from(items);
                      } else {
                        filteredItems = items
                            .where(
                              (item) => item.toLowerCase().contains(
                                query.toLowerCase(),
                              ),
                            )
                            .toList();
                      }
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Ara...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.primaryRed,
                    ),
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
              Expanded(
                child: ListView.builder(
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    return ListTile(
                      title: Text(item),
                      onTap: () {
                        onSelect(item);
                        Navigator.pop(context);
                      },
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
        ),
      ),
    );
  }

  Widget _buildDeadlinePicker() {
    return GestureDetector(
      onTap: _selectDeadline,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _deadline != null
                ? AppColors.primaryRed
                : AppColors.lightGrey,
            width: _deadline != null ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _deadline != null
                    ? AppColors.primaryRed.withValues(alpha: 0.1)
                    : AppColors.paleRed,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.calendar_today_rounded,
                color: _deadline != null
                    ? AppColors.primaryRed
                    : AppColors.grey,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Son Tarih (Opsiyonel)',
                    style: TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _deadline != null
                        ? DateFormat('dd MMMM yyyy', 'tr').format(_deadline!)
                        : 'Tarih seçmek için dokunun',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: _deadline != null
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: _deadline != null
                          ? AppColors.black
                          : AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
            if (_deadline != null)
              GestureDetector(
                onTap: () => setState(() => _deadline = null),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.lightGrey,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.close,
                    color: AppColors.grey,
                    size: 16,
                  ),
                ),
              )
            else
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.grey,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitsSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.paleRed,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.water_drop_outlined,
              color: AppColors.primaryRed,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'İhtiyaç Duyulan Ünite',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                Text(
                  'Kaç ünite kan gerekiyor?',
                  style: TextStyle(fontSize: 12, color: AppColors.grey),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.paleRed,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: _unitsNeeded > 1
                      ? () => setState(() => _unitsNeeded--)
                      : null,
                  icon: const Icon(Icons.remove),
                  color: AppColors.primaryRed,
                  disabledColor: AppColors.grey,
                ),
                Container(
                  width: 40,
                  alignment: Alignment.center,
                  child: Text(
                    '$_unitsNeeded',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryRed,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _unitsNeeded < 10
                      ? () => setState(() => _unitsNeeded++)
                      : null,
                  icon: const Icon(Icons.add),
                  color: AppColors.primaryRed,
                  disabledColor: AppColors.grey,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUrgencySelector() {
    return Container(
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.paleRed,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.priority_high,
                  color: AppColors.primaryRed,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aciliyet Durumu',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Ne kadar acil?',
                    style: TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: UrgencyLevel.values.map((urgency) {
              final isSelected = _urgency == urgency;
              final color = _getUrgencyColor(urgency);

              return GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() => _urgency = urgency);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? color : color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? color : color.withValues(alpha: 0.3),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Text(
                    urgency.displayName,
                    style: TextStyle(
                      color: isSelected ? AppColors.white : color,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Color _getUrgencyColor(UrgencyLevel urgency) {
    switch (urgency) {
      case UrgencyLevel.critical:
        return AppColors.error;
      case UrgencyLevel.high:
        return const Color(0xFFE65100); // Turuncu
      case UrgencyLevel.normal:
        return AppColors.primaryRed;
      case UrgencyLevel.low:
        return AppColors.grey;
    }
  }
}
