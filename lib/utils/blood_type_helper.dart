/// Kan grubu uyumluluk yardımcısı
class BloodTypeHelper {
  BloodTypeHelper._();

  /// Tüm kan grupları
  static const List<String> allBloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    '0+',
    '0-',
  ];

  /// Belirli bir kan grubuna bağış yapabilecek kan grupları
  static List<String> getCompatibleDonors(String recipientBloodType) {
    switch (recipientBloodType) {
      case 'A+':
        return ['A+', 'A-', '0+', '0-'];
      case 'A-':
        return ['A-', '0-'];
      case 'B+':
        return ['B+', 'B-', '0+', '0-'];
      case 'B-':
        return ['B-', '0-'];
      case 'AB+':
        return [
          'A+',
          'A-',
          'B+',
          'B-',
          'AB+',
          'AB-',
          '0+',
          '0-',
        ]; // Evrensel alıcı
      case 'AB-':
        return ['A-', 'B-', 'AB-', '0-'];
      case '0+':
        return ['0+', '0-'];
      case '0-':
        return ['0-']; // Evrensel verici sadece 0- alabilir
      default:
        return [];
    }
  }

  /// Belirli bir kan grubunun bağış yapabileceği kan grupları
  static List<String> getCompatibleRecipients(String donorBloodType) {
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
        return [
          'A+',
          'A-',
          'B+',
          'B-',
          'AB+',
          'AB-',
          '0+',
          '0-',
        ]; // Evrensel verici
      default:
        return [];
    }
  }

  /// Bir kan grubunun başka bir kan grubuna bağış yapıp yapamayacağını kontrol et
  static bool canDonate(String donorBloodType, String recipientBloodType) {
    return getCompatibleRecipients(donorBloodType).contains(recipientBloodType);
  }

  /// Kan grubu açıklaması
  static String getBloodTypeDescription(String bloodType) {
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

  /// Kan grubu popülerlik yüzdesi (Türkiye için yaklaşık değerler)
  static double getBloodTypePercentage(String bloodType) {
    switch (bloodType) {
      case 'A+':
        return 32.0;
      case 'A-':
        return 5.0;
      case 'B+':
        return 16.0;
      case 'B-':
        return 2.5;
      case 'AB+':
        return 7.0;
      case 'AB-':
        return 1.0;
      case '0+':
        return 33.0;
      case '0-':
        return 3.5;
      default:
        return 0.0;
    }
  }
}
