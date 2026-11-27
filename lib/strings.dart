/// All user-facing UI strings (the app UI is Turkish).
class S {
  static const String appName = 'QR Atölye';
  static const String appVersion = '1.0.0';
  static const String githubUrl = 'https://github.com/Bayraminadresi/qr_atolye';

  // Tabs
  static const String tabCreate = 'Oluştur';
  static const String tabHistory = 'Geçmiş';
  static const String tabSettings = 'Ayarlar';

  // Create screen
  static const String scan = 'QR tara';
  static const String scanPrompt = 'QR kodu çerçevenin içine getir';
  static const String scanTypeUrl = 'Bağlantı';
  static const String scanTypeText = 'Metin';
  static const String scanTypeWifi = 'Wi-Fi ağı';
  static const String scanSecurity = 'Güvenlik';
  static const String scanOpen = 'Tarayıcıda aç';
  static const String scanOpenFailed = 'Bağlantıyı açacak uygulama bulunamadı';
  static const String scanCopy = 'Kopyala';
  static const String scanCopied = 'Panoya kopyalandı';
  static const String scanCopyPassword = 'Şifreyi kopyala';
  static const String scanPasswordCopied = 'Şifre panoya kopyalandı';
  static const String scanEdit = 'QR olarak düzenle';
  static const String modeText = 'Link / Metin';
  static const String modeWifi = 'Wi-Fi';
  static const String wifiSsid = 'Ağ adı (SSID)';
  static const String wifiSsidHint = 'Ör. EvAgi';
  static const String wifiPassword = 'Şifre';
  static const String wifiShowPassword = 'Şifreyi göster';
  static const String wifiHidePassword = 'Şifreyi gizle';
  static const String wifiHidden = 'Gizli ağ';
  static const String wifiHiddenSub = 'Ağ adı yayınlanmıyorsa aç';
  static String wifiTitle(String ssid) => 'Wi-Fi: $ssid';
  static const String inputLabel = 'Link veya metin';
  static const String inputHint = 'Linki yapıştır veya metin yaz';
  static const String exportSizeLabel = 'Kayıt boyutu';
  static const String fileTypeLabel = 'Dosya türü';
  static String fileInfo(String type, int w, int h) =>
      'Kaydedilecek dosya: $type · $w × $h px';
  static const String fileInfoSvg =
      'Kaydedilecek dosya: SVG · vektör, her boyutta net. Kaydet, konum seçmeni ister.';
  static const String savedFile = 'Dosya kaydedildi';
  static const String paste = 'Yapıştır';
  static const String clear = 'Temizle';
  static const String style = 'Stil';
  static const String save = 'Kaydet';
  static const String share = 'Paylaş';
  static const String previewEmpty = 'Önizleme için link yaz';
  static const String tooLong = 'Metin QR koda sığmayacak kadar uzun. Lütfen kısalt.';
  static const String clipboardEmpty = 'Panoda metin yok';
  static const String saved = 'Galeriye kaydedildi (QR Atölye albümü)';
  static const String saveFailed = 'Kaydedilemedi';
  static const String shareFailed = 'Paylaşılamadı';
  static const String warnLowContrast =
      'Düşük kontrast: bazı kameralar bu QR kodu okuyamayabilir.';
  static const String warnInverted =
      'Ters renk: ön plan arka plandan açık. Bazı okuyucular ters QR kodu okuyamaz.';

  // Style sheet
  static const String templates = 'Şablonlar';
  static const String pattern = 'Desen';
  static const String eye = 'Köşe';
  static const String captionTitle = 'Çerçeve yazısı';
  static const String captionHint = 'Ör. Beni tara';
  static const String captionHelper = 'QR\'ın altına yazılı bir etiket ekler. Boş = çerçeve yok.';
  static const List<String> captionSuggestions = [
    'Beni tara',
    'Menü için tara',
    'Wi-Fi için tara',
    'Web sitemiz',
  ];
  static const String fgColor = 'Ön plan rengi';
  static const String bgColor = 'Arka plan rengi';
  static const String logo = 'Logo';
  static const String addLogo = 'Logo ekle';
  static const String changeLogo = 'Logoyu değiştir';
  static const String removeLogo = 'Kaldır';
  static const String resetStyle = 'Varsayılana dön';
  static const String hexHint = 'Hex (ör. 1A237E)';
  static const String logoFailed = 'Logo yüklenemedi';
  static const String patternSquare = 'Kare';
  static const String patternRounded = 'Yuvarlak';
  static const String patternDots = 'Nokta';
  static const String patternFluid = 'Akıcı';
  static const String eyeSquare = 'Kare';
  static const String eyeRounded = 'Yuvarlatılmış';
  static const String eyeCircle = 'Daire';

  // History
  static const String searchHint = 'Geçmişte ara';
  static const String clearAll = 'Tümünü temizle';
  static const String clearAllConfirm =
      'Tüm geçmiş kayıtları silinsin mi? Bu işlem geri alınamaz.';
  static const String cancel = 'Vazgeç';
  static const String delete = 'Sil';
  static const String deleted = 'Kayıt silindi';
  static const String historyEmpty = 'Henüz kayıt yok. Kaydettiğin veya paylaştığın QR kodlar burada görünür.';
  static const String noResults = 'Sonuç yok';
  static const String historyCleared = 'Geçmiş silindi';

  // Settings
  static const String sectionHistory = 'Geçmiş';
  static const String sectionApp = 'Uygulama';
  static const String sectionAbout = 'Hakkında';
  static const String keepHistory = 'Geçmişi tut';
  static const String keepHistorySub = 'Kapalıyken yeni QR kodlar geçmişe eklenmez';
  static const String deleteHistory = 'Geçmişi sil';
  static const String shareApp = 'Uygulamayı paylaş';
  static const String shareAppSub = 'QR Atölye\'yi arkadaşlarına gönder';
  static const String shareAppLink = 'Bağlantıyı paylaş';
  static const String shareAppLinkSub = 'GitHub sayfasının adresini gönderir';
  static const String shareAppApk = 'Kurulum dosyasını (APK) paylaş';
  static const String shareAppApkSub = 'İnternetsiz: Quick Share veya Bluetooth ile gönderilebilir';
  static const String shareAppText =
      'QR Atölye: linkleri internetsiz QR koda çeviren, reklamsız ve açık kaynak '
      'Android uygulaması. $githubUrl';
  static const String showTour = 'Tanıtımı tekrar göster';

  // Onboarding
  static const String tourSkip = 'Atla';
  static const String tourNext = 'İleri';
  static const String tourStart = 'Başla';
  static const String tour1Title = 'Linkini yapıştır, QR hazır';
  static const String tour1Text =
      'Yazdıkça QR kod anında oluşur. Başka bir uygulamada Paylaş → QR Atölye ile de link gönderebilirsin.';
  static const String tour2Title = 'Tarzını seç';
  static const String tour2Text =
      'Stil panelinden desen, köşe, renk, ortaya logo ve "Beni tara" gibi bir çerçeve yazısı ekle.';
  static const String tour3Title = 'Wi-Fi ve tarama';
  static const String tour3Text =
      'Wi-Fi bilgilerinden misafirlerin tek dokunuşla bağlanacağı bir QR yap. Sağ üstteki simgeyle QR kodları tara.';
  static const String tour4Title = 'Kaydet, paylaş, gizli kalsın';
  static const String tour4Text =
      'PNG, JPG veya SVG olarak kaydet ya da paylaş. Uygulamanın internet izni yok; her şey cihazında kalır.';
  static const String version = 'Sürüm';
  static const String sourceCode = 'Kaynak kod';
  static const String copied = 'Link panoya kopyalandı';
}
