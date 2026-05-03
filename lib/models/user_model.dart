/// Kullanıcı modeli
class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String bloodType;
  final DateTime birthDate;
  final String gender;
  final String city;
  final String district;
  final String? address;
  final double? weight;
  final DateTime? lastDonationDate;
  final DateTime createdAt;
  final int totalDonations;
  final bool isVerified;
  final bool notificationsEnabled;
  final int distanceFilter; // km cinsinden
  final double? latitude;
  final double? longitude;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.bloodType,
    required this.birthDate,
    required this.gender,
    required this.city,
    required this.district,
    this.address,
    this.weight,
    this.lastDonationDate,
    required this.createdAt,
    this.totalDonations = 0,
    this.isVerified = false,
    this.notificationsEnabled = true,
    this.distanceFilter = 50,
    this.latitude,
    this.longitude,
  });

  /// Kullanıcının yaşını hesapla
  int get age {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  /// Kullanıcının bağış yapıp yapamayacağını kontrol et (erkekler 3 ay, kadınlar 4 ay)
  bool get canDonate {
    if (lastDonationDate == null) return true;

    final now = DateTime.now();
    final monthsRequired = gender == 'Erkek' ? 3 : 4;
    final nextDonationDate = DateTime(
      lastDonationDate!.year,
      lastDonationDate!.month + monthsRequired,
      lastDonationDate!.day,
    );

    return now.isAfter(nextDonationDate);
  }

  /// Sonraki bağış tarihini hesapla
  DateTime? get nextDonationDate {
    if (lastDonationDate == null) return null;

    final monthsRequired = gender == 'Erkek' ? 3 : 4;
    return DateTime(
      lastDonationDate!.year,
      lastDonationDate!.month + monthsRequired,
      lastDonationDate!.day,
    );
  }

  /// Bağış yapabilmek için kalan gün sayısı
  int get daysUntilCanDonate {
    if (canDonate) return 0;
    return nextDonationDate!.difference(DateTime.now()).inDays;
  }

  /// Model'i Map'e dönüştür
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'bloodType': bloodType,
      'birthDate': birthDate.toIso8601String(),
      'gender': gender,
      'city': city,
      'district': district,
      'address': address,
      'weight': weight,
      'lastDonationDate': lastDonationDate?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'totalDonations': totalDonations,
      'isVerified': isVerified,
      'notificationsEnabled': notificationsEnabled,
      'distanceFilter': distanceFilter,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  /// Map'ten model oluştur
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      bloodType: map['bloodType'] ?? '',
      birthDate: DateTime.parse(map['birthDate']),
      gender: map['gender'] ?? '',
      city: map['city'] ?? '',
      district: map['district'] ?? '',
      address: map['address'],
      weight: map['weight']?.toDouble(),
      lastDonationDate: map['lastDonationDate'] != null
          ? DateTime.parse(map['lastDonationDate'])
          : null,
      createdAt: DateTime.parse(map['createdAt']),
      totalDonations: map['totalDonations'] ?? 0,
      isVerified: map['isVerified'] ?? false,
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      distanceFilter: map['distanceFilter'] ?? 50,
      latitude: map['latitude']?.toDouble(),
      longitude: map['longitude']?.toDouble(),
    );
  }

  /// Kopyalama ile güncelleme
  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? bloodType,
    DateTime? birthDate,
    String? gender,
    String? city,
    String? district,
    String? address,
    double? weight,
    DateTime? lastDonationDate,
    DateTime? createdAt,
    int? totalDonations,
    bool? isVerified,
    bool? notificationsEnabled,
    int? distanceFilter,
    double? latitude,
    double? longitude,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      bloodType: bloodType ?? this.bloodType,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      city: city ?? this.city,
      district: district ?? this.district,
      address: address ?? this.address,
      weight: weight ?? this.weight,
      lastDonationDate: lastDonationDate ?? this.lastDonationDate,
      createdAt: createdAt ?? this.createdAt,
      totalDonations: totalDonations ?? this.totalDonations,
      isVerified: isVerified ?? this.isVerified,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      distanceFilter: distanceFilter ?? this.distanceFilter,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
