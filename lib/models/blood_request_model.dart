/// Kan isteği modeli
class BloodRequestModel {
  final String id;
  final String requesterId;
  final String requesterName;
  final String requesterPhone;
  final String bloodType;
  final String patientName;
  final String hospital;
  final String city;
  final String district;
  final String? address;
  final int unitsNeeded;
  final int unitsCollected;
  final UrgencyLevel urgency;
  final String? notes;
  final String? reason; // Kan isteme nedeni (örn: "Annemin kalp ameliyatı")
  final DateTime createdAt;
  final DateTime? expiresAt; // Son tarih
  final DateTime? deadline; // Kan ihtiyacı son tarihi
  final RequestStatus status;
  final double? latitude;
  final double? longitude;
  final List<String> respondedDonorIds;

  BloodRequestModel({
    required this.id,
    required this.requesterId,
    required this.requesterName,
    required this.requesterPhone,
    required this.bloodType,
    required this.patientName,
    required this.hospital,
    required this.city,
    required this.district,
    this.address,
    required this.unitsNeeded,
    this.unitsCollected = 0,
    required this.urgency,
    this.notes,
    this.reason,
    required this.createdAt,
    this.expiresAt,
    this.deadline,
    this.status = RequestStatus.active,
    this.latitude,
    this.longitude,
    this.respondedDonorIds = const [],
  });

  /// İsteğin tamamlanıp tamamlanmadığını kontrol et
  bool get isCompleted => unitsCollected >= unitsNeeded;

  /// Kalan ünite sayısı
  int get unitsRemaining => unitsNeeded - unitsCollected;

  /// İsteğin süresinin dolup dolmadığını kontrol et
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  /// İsteğin aktif olup olmadığını kontrol et
  bool get isActive =>
      status == RequestStatus.active && !isExpired && !isCompleted;

  /// Model'i Map'e dönüştür
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'requesterId': requesterId,
      'requesterName': requesterName,
      'requesterPhone': requesterPhone,
      'bloodType': bloodType,
      'patientName': patientName,
      'hospital': hospital,
      'city': city,
      'district': district,
      'address': address,
      'unitsNeeded': unitsNeeded,
      'unitsCollected': unitsCollected,
      'urgency': urgency.name,
      'notes': notes,
      'reason': reason,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
      'deadline': deadline?.toIso8601String(),
      'status': status.name,
      'latitude': latitude,
      'longitude': longitude,
      'respondedDonorIds': respondedDonorIds,
    };
  }

  /// Map'ten model oluştur
  factory BloodRequestModel.fromMap(Map<String, dynamic> map) {
    return BloodRequestModel(
      id: map['id'] ?? '',
      requesterId: map['requesterId'] ?? '',
      requesterName: map['requesterName'] ?? '',
      requesterPhone: map['requesterPhone'] ?? '',
      bloodType: map['bloodType'] ?? '',
      patientName: map['patientName'] ?? '',
      hospital: map['hospital'] ?? '',
      city: map['city'] ?? '',
      district: map['district'] ?? '',
      address: map['address'],
      unitsNeeded: map['unitsNeeded'] ?? 1,
      unitsCollected: map['unitsCollected'] ?? 0,
      urgency: UrgencyLevel.values.firstWhere(
        (e) => e.name == map['urgency'],
        orElse: () => UrgencyLevel.normal,
      ),
      notes: map['notes'],
      reason: map['reason'],
      createdAt: DateTime.parse(map['createdAt']),
      expiresAt: map['expiresAt'] != null
          ? DateTime.parse(map['expiresAt'])
          : null,
      deadline: map['deadline'] != null
          ? DateTime.parse(map['deadline'])
          : null,
      status: RequestStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => RequestStatus.active,
      ),
      latitude: map['latitude']?.toDouble(),
      longitude: map['longitude']?.toDouble(),
      respondedDonorIds: List<String>.from(map['respondedDonorIds'] ?? []),
    );
  }

  /// Kopyalama ile güncelleme
  BloodRequestModel copyWith({
    String? id,
    String? requesterId,
    String? requesterName,
    String? requesterPhone,
    String? bloodType,
    String? patientName,
    String? hospital,
    String? city,
    String? district,
    String? address,
    int? unitsNeeded,
    int? unitsCollected,
    UrgencyLevel? urgency,
    String? notes,
    String? reason,
    DateTime? createdAt,
    DateTime? expiresAt,
    DateTime? deadline,
    RequestStatus? status,
    double? latitude,
    double? longitude,
    List<String>? respondedDonorIds,
  }) {
    return BloodRequestModel(
      id: id ?? this.id,
      requesterId: requesterId ?? this.requesterId,
      requesterName: requesterName ?? this.requesterName,
      requesterPhone: requesterPhone ?? this.requesterPhone,
      bloodType: bloodType ?? this.bloodType,
      patientName: patientName ?? this.patientName,
      hospital: hospital ?? this.hospital,
      city: city ?? this.city,
      district: district ?? this.district,
      address: address ?? this.address,
      unitsNeeded: unitsNeeded ?? this.unitsNeeded,
      unitsCollected: unitsCollected ?? this.unitsCollected,
      urgency: urgency ?? this.urgency,
      notes: notes ?? this.notes,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      respondedDonorIds: respondedDonorIds ?? this.respondedDonorIds,
    );
  }
}

/// Aciliyet seviyesi
enum UrgencyLevel { critical, high, normal, low }

extension UrgencyLevelExtension on UrgencyLevel {
  String get displayName {
    switch (this) {
      case UrgencyLevel.critical:
        return 'Kritik';
      case UrgencyLevel.high:
        return 'Acil';
      case UrgencyLevel.normal:
        return 'Normal';
      case UrgencyLevel.low:
        return 'Düşük';
    }
  }
}

/// İstek durumu
enum RequestStatus { active, completed, cancelled, expired }

extension RequestStatusExtension on RequestStatus {
  String get displayName {
    switch (this) {
      case RequestStatus.active:
        return 'Aktif';
      case RequestStatus.completed:
        return 'Tamamlandı';
      case RequestStatus.cancelled:
        return 'İptal Edildi';
      case RequestStatus.expired:
        return 'Süresi Doldu';
    }
  }
}
