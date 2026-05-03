/// Uygulama metinleri
class AppStrings {
  AppStrings._();

  // Uygulama Adı
  static const String appName = 'Kan Lazım!';
  static const String appSlogan = 'Hayat Kurtaran Bir Damla';

  // Splash Screen
  static const String splashSubtitle = 'Her damla kan, bir hayat demek';

  // Auth Screens
  static const String welcome = 'Hoş Geldiniz';
  static const String login = 'Giriş Yap';
  static const String register = 'Üye Ol';
  static const String logout = 'Çıkış Yap';
  static const String email = 'E-posta';
  static const String password = 'Şifre';
  static const String confirmPassword = 'Şifre Tekrar';
  static const String forgotPassword = 'Şifremi Unuttum';
  static const String noAccount = 'Hesabınız yok mu?';
  static const String hasAccount = 'Zaten hesabınız var mı?';
  static const String createAccount = 'Hesap Oluştur';

  // Registration Fields
  static const String fullName = 'Ad Soyad';
  static const String phone = 'Telefon Numarası';
  static const String birthDate = 'Doğum Tarihi';
  static const String gender = 'Cinsiyet';
  static const String male = 'Erkek';
  static const String female = 'Kadın';
  static const String bloodType = 'Kan Grubu';
  static const String city = 'Şehir';
  static const String district = 'İlçe';
  static const String address = 'Adres';
  static const String weight = 'Kilo (kg)';
  static const String lastDonation = 'Son Bağış Tarihi';
  static const String neverDonated = 'Hiç bağış yapmadım';

  // Blood Types
  static const List<String> bloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    '0+',
    '0-',
  ];

  // Consent Texts
  static const String informationConsent = 'Bilgilendirme Metni';
  static const String explicitConsent = 'Açık Rıza Metni';
  static const String kvkkConsent = 'KVKK Aydınlatma Metni';
  static const String termsAndConditions = 'Kullanım Koşulları';
  static const String privacyPolicy = 'Gizlilik Politikası';
  static const String iAccept = 'Okudum ve kabul ediyorum';

  // Main Navigation
  static const String home = 'Ana Sayfa';
  static const String bloodRequests = 'Kan İstekleri';
  static const String needBlood = 'Kan Lazım';
  static const String profile = 'Profil';
  static const String settings = 'Ayarlar';

  // Blood Requests
  static const String allRequests = 'Tümü';
  static const String canDonate = 'Bağış Yapabileceklerim';
  static const String urgentRequests = 'Acil İstekler';
  static const String nearbyRequests = 'Yakınımdakiler';
  static const String requestDetails = 'İstek Detayları';
  static const String contactDonor = 'Bağışçıyla İletişime Geç';
  static const String contactRequester = 'İsteyen Kişiyle İletişime Geç';

  // Create Request
  static const String createRequest = 'Kan İsteği Oluştur';
  static const String patientName = 'Hasta Adı';
  static const String hospital = 'Hastane';
  static const String hospitalCity = 'Hastane Şehri';
  static const String hospitalDistrict = 'Hastane İlçesi';
  static const String unitsNeeded = 'Gereken Ünite';
  static const String urgencyLevel = 'Aciliyet Durumu';
  static const String urgent = 'Acil';
  static const String normal = 'Normal';
  static const String notes = 'Notlar';
  static const String publishRequest = 'İsteği Yayınla';

  // Settings
  static const String notifications = 'Bildirimler';
  static const String distanceFilter = 'Mesafe Filtresi';
  static const String showWithinKm = 'Yakınımdakileri Göster';
  static const String km5 = '5 km';
  static const String km10 = '10 km';
  static const String km25 = '25 km';
  static const String km50 = '50 km';
  static const String km100 = '100 km';
  static const String allTurkey = 'Tüm Türkiye';
  static const String darkMode = 'Karanlık Mod';
  static const String language = 'Dil';
  static const String about = 'Hakkında';
  static const String help = 'Yardım';
  static const String contactUs = 'Bize Ulaşın';

  // Profile
  static const String editProfile = 'Profili Düzenle';
  static const String donationHistory = 'Bağış Geçmişi';
  static const String myRequests = 'İsteklerim';
  static const String totalDonations = 'Toplam Bağış';
  static const String livesSaved = 'Kurtarılan Hayat';
  static const String memberSince = 'Üyelik Tarihi';
  static const String lastDonationDate = 'Son Bağış';
  static const String nextDonationDate = 'Sonraki Bağış Tarihi';
  static const String canDonateAgain = 'Tekrar bağış yapabilirsiniz';
  static const String waitForDonation = 'Bağış için beklemeniz gereken süre';
  static const String days = 'gün';

  // Messages
  static const String successfulLogin = 'Giriş başarılı';
  static const String successfulRegister = 'Kayıt başarılı';
  static const String successfulRequest = 'İstek başarıyla oluşturuldu';
  static const String errorOccurred = 'Bir hata oluştu';
  static const String fillAllFields = 'Lütfen tüm alanları doldurun';
  static const String acceptTerms = 'Lütfen tüm koşulları kabul edin';
  static const String passwordMismatch = 'Şifreler eşleşmiyor';
  static const String invalidEmail = 'Geçerli bir e-posta adresi girin';
  static const String weakPassword = 'Şifre en az 6 karakter olmalıdır';
  static const String requestSent = 'İstek gönderildi';
  static const String thankYou = 'Teşekkürler!';
  static const String donationReminder = 'Bağış Hatırlatıcısı';

  // Misc
  static const String search = 'Ara';
  static const String filter = 'Filtrele';
  static const String sort = 'Sırala';
  static const String refresh = 'Yenile';
  static const String save = 'Kaydet';
  static const String cancel = 'İptal';
  static const String confirm = 'Onayla';
  static const String delete = 'Sil';
  static const String edit = 'Düzenle';
  static const String share = 'Paylaş';
  static const String call = 'Ara';
  static const String message = 'Mesaj';
  static const String loading = 'Yükleniyor...';
  static const String noData = 'Veri bulunamadı';
  static const String noRequests = 'Henüz kan isteği bulunmuyor';
  static const String pullToRefresh = 'Yenilemek için çekin';
}
