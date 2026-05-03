import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../models/blood_request_model.dart';

/// Uygulama durumu yöneticisi
class AppProvider extends ChangeNotifier {
  static const String _userKey = 'user_data';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _bloodRequestsKey = 'blood_requests';
  static const String _distanceFilterKey = 'distance_filter';
  static const String _notificationsEnabledKey = 'notifications_enabled';

  UserModel? _currentUser;
  List<BloodRequestModel> _bloodRequests = [];
  bool _isLoading = false;
  bool _isLoggedIn = false;
  int _distanceFilter = 50; // km
  bool _notificationsEnabled = true;

  // Getters
  UserModel? get currentUser => _currentUser;
  List<BloodRequestModel> get bloodRequests => _bloodRequests;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  int get distanceFilter => _distanceFilter;
  bool get notificationsEnabled => _notificationsEnabled;

  /// Aktif kan istekleri
  List<BloodRequestModel> get activeRequests =>
      _bloodRequests.where((r) => r.isActive).toList();

  /// Kullanıcının bağış yapabileceği kan istekleri
  List<BloodRequestModel> getCompatibleRequests(String donorBloodType) {
    return activeRequests.where((request) {
      return _canDonateBlood(donorBloodType, request.bloodType);
    }).toList();
  }

  /// Kan bağışı uyumluluğunu kontrol et
  bool _canDonateBlood(String donorType, String recipientType) {
    final compatibleRecipients = _getCompatibleRecipients(donorType);
    return compatibleRecipients.contains(recipientType);
  }

  /// Bağış yapılabilecek kan grupları
  List<String> _getCompatibleRecipients(String donorBloodType) {
    switch (donorBloodType) {
      case 'A+':
        return ['A+', 'AB+'];
      case 'A-':
        return ['A+', 'A-', 'AB+', 'AB-'];
      case 'B+':
        return ['B+', 'AB+'];
      case 'B-':
        return ['B+', 'B-', 'AB+', 'AB-'];
      case 'AB+':
        return ['AB+'];
      case 'AB-':
        return ['AB+', 'AB-'];
      case '0+':
        return ['A+', 'B+', 'AB+', '0+'];
      case '0-':
        return ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', '0+', '0-'];
      default:
        return [];
    }
  }

  /// Kullanıcının kendi istekleri
  List<BloodRequestModel> get myRequests {
    if (_currentUser == null) return [];
    return _bloodRequests
        .where((r) => r.requesterId == _currentUser!.id)
        .toList();
  }

  /// Uygulama başlatıldığında verileri yükle
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();

      // Giriş durumunu kontrol et
      _isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;

      // Kullanıcı verilerini yükle
      final userData = prefs.getString(_userKey);
      if (userData != null) {
        _currentUser = UserModel.fromMap(json.decode(userData));
      }

      // Kan isteklerini yükle
      final requestsData = prefs.getString(_bloodRequestsKey);
      if (requestsData != null) {
        final List<dynamic> requestsList = json.decode(requestsData);
        _bloodRequests = requestsList
            .map((r) => BloodRequestModel.fromMap(r))
            .toList();
      } else {
        // Demo veriler ekle
        _bloodRequests = _generateDemoRequests();
        await _saveBloodRequests();
      }

      // Ayarları yükle
      _distanceFilter = prefs.getInt(_distanceFilterKey) ?? 50;
      _notificationsEnabled = prefs.getBool(_notificationsEnabledKey) ?? true;
    } catch (e) {
      debugPrint('Initialize error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Demo kan istekleri oluştur
  List<BloodRequestModel> _generateDemoRequests() {
    final uuid = const Uuid();
    final now = DateTime.now();

    return [
      BloodRequestModel(
        id: uuid.v4(),
        requesterId: 'demo1',
        requesterName: 'Ahmet Yılmaz',
        requesterPhone: '05551234567',
        bloodType: 'A+',
        patientName: 'Mehmet Yılmaz',
        hospital: 'Ankara Şehir Hastanesi',
        city: 'Ankara',
        district: 'Çankaya',
        unitsNeeded: 3,
        unitsCollected: 1,
        urgency: UrgencyLevel.critical,
        reason: 'Babamın acil kalp ameliyatı',
        notes: 'Acil ameliyat için kan gerekiyor.',
        createdAt: now.subtract(const Duration(hours: 2)),
        deadline: now.add(const Duration(days: 1)),
        latitude: 39.9334,
        longitude: 32.8597,
      ),
      BloodRequestModel(
        id: uuid.v4(),
        requesterId: 'demo2',
        requesterName: 'Fatma Demir',
        requesterPhone: '05559876543',
        bloodType: 'B-',
        patientName: 'Ali Demir',
        hospital: 'İstanbul Üniversitesi Tıp Fakültesi',
        city: 'İstanbul',
        district: 'Fatih',
        unitsNeeded: 2,
        unitsCollected: 0,
        urgency: UrgencyLevel.high,
        reason: 'Oğlumun lösemi tedavisi',
        notes: 'Lösemi tedavisi için acil kan ihtiyacı.',
        createdAt: now.subtract(const Duration(hours: 5)),
        deadline: now.add(const Duration(days: 3)),
        latitude: 41.0082,
        longitude: 28.9784,
      ),
      BloodRequestModel(
        id: uuid.v4(),
        requesterId: 'demo3',
        requesterName: 'Ayşe Kaya',
        requesterPhone: '05553456789',
        bloodType: '0-',
        patientName: 'Zeynep Kaya',
        hospital: 'İzmir Katip Çelebi Üniversitesi Hastanesi',
        city: 'İzmir',
        district: 'Konak',
        unitsNeeded: 4,
        unitsCollected: 2,
        urgency: UrgencyLevel.normal,
        reason: 'Annemin planlı böbrek ameliyatı',
        notes: 'Planlı operasyon için kan stoku.',
        createdAt: now.subtract(const Duration(days: 1)),
        deadline: now.add(const Duration(days: 7)),
        latitude: 38.4189,
        longitude: 27.1287,
      ),
      BloodRequestModel(
        id: uuid.v4(),
        requesterId: 'demo4',
        requesterName: 'Mustafa Öz',
        requesterPhone: '05557891234',
        bloodType: 'AB+',
        patientName: 'Elif Öz',
        hospital: 'Antalya Eğitim ve Araştırma Hastanesi',
        city: 'Antalya',
        district: 'Muratpaşa',
        unitsNeeded: 2,
        unitsCollected: 1,
        urgency: UrgencyLevel.normal,
        reason: 'Eşimin doğum sonrası takviyesi',
        notes: 'Doğum sonrası kan takviyesi.',
        createdAt: now.subtract(const Duration(days: 2)),
        deadline: now.add(const Duration(days: 5)),
        latitude: 36.8969,
        longitude: 30.7133,
      ),
      BloodRequestModel(
        id: uuid.v4(),
        requesterId: 'demo5',
        requesterName: 'Hüseyin Çelik',
        requesterPhone: '05552345678',
        bloodType: 'A-',
        patientName: 'Hasan Çelik',
        hospital: 'Bursa Uludağ Üniversitesi Hastanesi',
        city: 'Bursa',
        district: 'Nilüfer',
        unitsNeeded: 3,
        unitsCollected: 0,
        urgency: UrgencyLevel.critical,
        reason: 'Kardeşimin trafik kazası',
        notes: 'Trafik kazası, acil müdahale.',
        createdAt: now.subtract(const Duration(hours: 1)),
        deadline: now.add(const Duration(hours: 12)),
        latitude: 40.1885,
        longitude: 29.0610,
      ),
    ];
  }

  /// Kullanıcı kaydı
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String bloodType,
    required DateTime birthDate,
    required String gender,
    required String city,
    required String district,
    String? address,
    double? weight,
    DateTime? lastDonationDate,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final uuid = const Uuid();
      final user = UserModel(
        id: uuid.v4(),
        fullName: fullName,
        email: email,
        phone: phone,
        bloodType: bloodType,
        birthDate: birthDate,
        gender: gender,
        city: city,
        district: district,
        address: address,
        weight: weight,
        lastDonationDate: lastDonationDate,
        createdAt: DateTime.now(),
      );

      _currentUser = user;
      _isLoggedIn = true;

      // Verileri kaydet
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, json.encode(user.toMap()));
      await prefs.setBool(_isLoggedInKey, true);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Register error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Kullanıcı girişi
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Demo için basit kontrol
      await Future.delayed(const Duration(seconds: 1));

      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString(_userKey);

      if (userData != null) {
        final user = UserModel.fromMap(json.decode(userData));
        if (user.email == email) {
          _currentUser = user;
          _isLoggedIn = true;
          await prefs.setBool(_isLoggedInKey, true);

          _isLoading = false;
          notifyListeners();
          return true;
        }
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('Login error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Kullanıcı çıkışı
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, false);

      _currentUser = null;
      _isLoggedIn = false;
    } catch (e) {
      debugPrint('Logout error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Profil güncelle
  Future<bool> updateProfile(UserModel updatedUser) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentUser = updatedUser;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, json.encode(updatedUser.toMap()));

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Update profile error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Kan isteği oluştur
  Future<bool> createBloodRequest({
    required String patientName,
    required String bloodType,
    required String hospital,
    required String city,
    required String district,
    required int unitsNeeded,
    required UrgencyLevel urgency,
    String? address,
    String? notes,
    String? reason,
    DateTime? deadline,
  }) async {
    if (_currentUser == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final uuid = const Uuid();
      final request = BloodRequestModel(
        id: uuid.v4(),
        requesterId: _currentUser!.id,
        requesterName: _currentUser!.fullName,
        requesterPhone: _currentUser!.phone,
        bloodType: bloodType,
        patientName: patientName,
        hospital: hospital,
        city: city,
        district: district,
        address: address,
        unitsNeeded: unitsNeeded,
        urgency: urgency,
        notes: notes,
        reason: reason,
        deadline: deadline,
        createdAt: DateTime.now(),
      );

      _bloodRequests.insert(0, request);
      await _saveBloodRequests();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Create blood request error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Kan isteğine yanıt ver
  Future<bool> respondToRequest(String requestId) async {
    if (_currentUser == null) return false;

    try {
      final index = _bloodRequests.indexWhere((r) => r.id == requestId);
      if (index != -1) {
        final request = _bloodRequests[index];
        if (!request.respondedDonorIds.contains(_currentUser!.id)) {
          _bloodRequests[index] = request.copyWith(
            respondedDonorIds: [...request.respondedDonorIds, _currentUser!.id],
          );
          await _saveBloodRequests();
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Respond to request error: $e');
      return false;
    }
  }

  /// Kan isteğini iptal et
  Future<bool> cancelRequest(String requestId) async {
    try {
      final index = _bloodRequests.indexWhere((r) => r.id == requestId);
      if (index != -1) {
        _bloodRequests[index] = _bloodRequests[index].copyWith(
          status: RequestStatus.cancelled,
        );
        await _saveBloodRequests();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Cancel request error: $e');
      return false;
    }
  }

  /// Mesafe filtresini güncelle
  Future<void> updateDistanceFilter(int km) async {
    _distanceFilter = km;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_distanceFilterKey, km);

    notifyListeners();
  }

  /// Bildirim ayarını güncelle
  Future<void> updateNotificationsSetting(bool enabled) async {
    _notificationsEnabled = enabled;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsEnabledKey, enabled);

    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(notificationsEnabled: enabled);
      await prefs.setString(_userKey, json.encode(_currentUser!.toMap()));
    }

    notifyListeners();
  }

  /// Kan isteklerini kaydet
  Future<void> _saveBloodRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final requestsJson = _bloodRequests.map((r) => r.toMap()).toList();
    await prefs.setString(_bloodRequestsKey, json.encode(requestsJson));
  }

  /// Verileri yenile
  Future<void> refreshData() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _isLoading = false;
    notifyListeners();
  }
}
