/// App UI language. English is the default; Turkish can be chosen in the tour or Settings.
enum AppLang { en, tr }

/// All user-facing UI strings in English and Turkish.
/// [S.lang] is set at startup from settings and when the user switches language.
class S {
  static AppLang lang = AppLang.en;

  static String _t(String en, String tr) => lang == AppLang.tr ? tr : en;

  static const String appName = 'QR Forge';
  static const String appVersion = '1.2.2';
  static const String githubUrl = 'https://github.com/Bayraminadresi/qr-forge';
  static const String galleryAlbum = 'QR Forge';

  // Language
  static String get language => _t('Language', 'Dil');
  static const String langEnglish = 'English';
  static const String langTurkish = 'Türkçe';
  static String get languageTitle => _t('Choose your language', 'Dilini seç');
  static String get languageText => _t(
      'You can change it later in Settings.',
      'Daha sonra Ayarlar\'dan değiştirebilirsin.');

  // Theme
  static String get theme => _t('Theme', 'Tema');
  static String get themeSystem => _t('System', 'Sistem');
  static String get themeLight => _t('Light', 'Açık');
  static String get themeDark => _t('Dark', 'Koyu');

  // Tabs
  static String get tabCreate => _t('Create', 'Oluştur');
  static String get tabHistory => _t('History', 'Geçmiş');
  static String get tabSettings => _t('Settings', 'Ayarlar');

  // Scanner
  static String get scan => _t('Scan QR', 'QR tara');
  static String get scanPrompt =>
      _t('Place the QR code inside the frame', 'QR kodu çerçevenin içine getir');
  static String get scanTypeUrl => _t('Link', 'Bağlantı');
  static String get scanTypeText => _t('Text', 'Metin');
  static String get scanTypeWifi => _t('Wi-Fi network', 'Wi-Fi ağı');
  static String get scanSecurity => _t('Security', 'Güvenlik');
  static String get scanOpen => _t('Open in browser', 'Tarayıcıda aç');
  static String get scanOpenFailed =>
      _t('No app found to open this link', 'Bağlantıyı açacak uygulama bulunamadı');
  static String get scanCopy => _t('Copy', 'Kopyala');
  static String get scanCopied => _t('Copied to clipboard', 'Panoya kopyalandı');
  static String get scanCopyPassword => _t('Copy password', 'Şifreyi kopyala');
  static String get scanPasswordCopied =>
      _t('Password copied to clipboard', 'Şifre panoya kopyalandı');
  static String get scanEdit => _t('Edit as QR', 'QR olarak düzenle');

  // Create screen
  static String get modeText => _t('Link / Text', 'Link / Metin');
  static const String modeWifi = 'Wi-Fi';
  static String get wifiSsid => _t('Network name (SSID)', 'Ağ adı (SSID)');
  static String get wifiSsidHint => _t('e.g. HomeWiFi', 'Ör. EvAgi');
  static String get wifiPassword => _t('Password', 'Şifre');
  static String get wifiShowPassword => _t('Show password', 'Şifreyi göster');
  static String get wifiHidePassword => _t('Hide password', 'Şifreyi gizle');
  static String get wifiHidden => _t('Hidden network', 'Gizli ağ');
  static String get wifiHiddenSub =>
      _t('Turn on if the network name is not broadcast', 'Ağ adı yayınlanmıyorsa aç');
  static String get wifiOpen => _t('Open', 'Şifresiz');
  static String wifiTitle(String ssid) => 'Wi-Fi: $ssid';
  static String get inputLabel => _t('Link or text', 'Link veya metin');
  static String get inputHint => _t('Paste a link or type text', 'Linki yapıştır veya metin yaz');
  static String get exportSizeLabel => _t('Export size', 'Kayıt boyutu');
  static String get fileTypeLabel => _t('File type', 'Dosya türü');
  static String fileInfo(String type, int w, int h) =>
      _t('File to save: $type · $w × $h px', 'Kaydedilecek dosya: $type · $w × $h px');
  static String get fileInfoSvg => _t(
      'File to save: SVG · vector, sharp at any size. Save asks where to store it.',
      'Kaydedilecek dosya: SVG · vektör, her boyutta net. Kaydet, konum seçmeni ister.');
  static String get savedFile => _t('File saved', 'Dosya kaydedildi');
  static String get paste => _t('Paste', 'Yapıştır');
  static String get clear => _t('Clear', 'Temizle');
  static String get style => _t('Style', 'Stil');
  static String get save => _t('Save', 'Kaydet');
  static String get share => _t('Share', 'Paylaş');
  static String get previewEmpty => _t('Type a link to preview', 'Önizleme için link yaz');
  static String get tooLong => _t(
      'The text is too long to fit in a QR code. Please shorten it.',
      'Metin QR koda sığmayacak kadar uzun. Lütfen kısalt.');
  static String get clipboardEmpty => _t('No text on the clipboard', 'Panoda metin yok');
  static String get saved => _t('Saved to gallery ($galleryAlbum album)',
      'Galeriye kaydedildi ($galleryAlbum albümü)');
  static String get saveFailed => _t('Could not save', 'Kaydedilemedi');
  static String get shareFailed => _t('Could not share', 'Paylaşılamadı');
  static String get warnLowContrast => _t(
      'Low contrast: some cameras may not be able to read this QR code.',
      'Düşük kontrast: bazı kameralar bu QR kodu okuyamayabilir.');
  static String get warnInverted => _t(
      'Inverted colors: the foreground is lighter than the background. Some readers cannot scan inverted QR codes.',
      'Ters renk: ön plan arka plandan açık. Bazı okuyucular ters QR kodu okuyamaz.');

  // Style sheet
  static String get templates => _t('Templates', 'Şablonlar');
  static String templateName(String id) {
    switch (id) {
      case 'classic':
        return _t('Classic', 'Klasik');
      case 'soft':
        return _t('Soft', 'Yumuşak');
      case 'dots':
        return _t('Dots', 'Nokta');
      default:
        return _t('Flow', 'Akış');
    }
  }

  static String get pattern => _t('Pattern', 'Desen');
  static String get eye => _t('Corners', 'Köşe');
  static String get captionTitle => _t('Frame caption', 'Çerçeve yazısı');
  static String get captionHint => _t('e.g. Scan me', 'Ör. Beni tara');
  static String get captionHelper => _t(
      'Adds a text label below the QR. Empty = no frame.',
      'QR\'ın altına yazılı bir etiket ekler. Boş = çerçeve yok.');
  static List<String> get captionSuggestions => lang == AppLang.tr
      ? const ['Beni tara', 'Menü için tara', 'Wi-Fi için tara', 'Web sitemiz']
      : const ['Scan me', 'Scan for menu', 'Scan for Wi-Fi', 'Visit our website'];
  static String get fgColor => _t('Foreground color', 'Ön plan rengi');
  static String get bgColor => _t('Background color', 'Arka plan rengi');
  static const String logo = 'Logo';
  static String get addLogo => _t('Add logo', 'Logo ekle');
  static String get changeLogo => _t('Change logo', 'Logoyu değiştir');
  static String get removeLogo => _t('Remove', 'Kaldır');
  static String get resetStyle => _t('Reset to default', 'Varsayılana dön');
  static String get hexHint => _t('Hex (e.g. 1A237E)', 'Hex (ör. 1A237E)');
  static String get logoFailed => _t('Could not load the logo', 'Logo yüklenemedi');
  static String get patternSquare => _t('Square', 'Kare');
  static String get patternRounded => _t('Rounded', 'Yuvarlak');
  static String get patternDots => _t('Dots', 'Nokta');
  static String get patternFluid => _t('Fluid', 'Akıcı');
  static String get eyeSquare => _t('Square', 'Kare');
  static String get eyeRounded => _t('Rounded', 'Yuvarlatılmış');
  static String get eyeCircle => _t('Circle', 'Daire');

  // History
  static String get searchHint => _t('Search history', 'Geçmişte ara');
  static String get clearAll => _t('Clear all', 'Tümünü temizle');
  static String get clearAllConfirm => _t(
      'Delete all history entries? This cannot be undone.',
      'Tüm geçmiş kayıtları silinsin mi? Bu işlem geri alınamaz.');
  static String get cancel => _t('Cancel', 'Vazgeç');
  static String get delete => _t('Delete', 'Sil');
  static String get deleted => _t('Entry deleted', 'Kayıt silindi');
  static String get historyEmpty => _t(
      'Nothing here yet. QR codes you save or share will appear here.',
      'Henüz kayıt yok. Kaydettiğin veya paylaştığın QR kodlar burada görünür.');
  static String get noResults => _t('No results', 'Sonuç yok');
  static String get historyCleared => _t('History cleared', 'Geçmiş silindi');

  // Settings
  static String get sectionHistory => _t('History', 'Geçmiş');
  static String get sectionApp => _t('App', 'Uygulama');
  static String get sectionAbout => _t('About', 'Hakkında');
  static String get keepHistory => _t('Keep history', 'Geçmişi tut');
  static String get keepHistorySub => _t(
      'When off, new QR codes are not added to history',
      'Kapalıyken yeni QR kodlar geçmişe eklenmez');
  static String get deleteHistory => _t('Delete history', 'Geçmişi sil');
  static String get shareApp => _t('Share the app', 'Uygulamayı paylaş');
  static String get shareAppSub =>
      _t('Send $appName to your friends', '$appName\'u arkadaşlarına gönder');
  static String get shareAppLink => _t('Share link', 'Bağlantıyı paylaş');
  static String get shareAppLinkSub =>
      _t('Sends the GitHub page address', 'GitHub sayfasının adresini gönderir');
  static String get shareAppApk => _t('Share the installer (APK)', 'Kurulum dosyasını (APK) paylaş');
  static String get shareAppApkSub => _t(
      'Offline: can be sent via Quick Share or Bluetooth',
      'İnternetsiz: Quick Share veya Bluetooth ile gönderilebilir');
  static String get shareAppText => _t(
      '$appName: an ad-free, open-source Android app that turns links into QR codes without internet. $githubUrl',
      '$appName: linkleri internetsiz QR koda çeviren, reklamsız ve açık kaynak Android uygulaması. $githubUrl');
  static String get showTour => _t('Show the tour again', 'Tanıtımı tekrar göster');
  static String get version => _t('Version', 'Sürüm');
  static String get sourceCode => _t('Source code', 'Kaynak kod');
  static String get copied => _t('Link copied to clipboard', 'Link panoya kopyalandı');

  // Onboarding
  static String get tourSkip => _t('Skip', 'Atla');
  static String get tourNext => _t('Next', 'İleri');
  static String get tourStart => _t('Get started', 'Başla');
  static String get tour1Title => _t('Paste a link, get a QR', 'Linkini yapıştır, QR hazır');
  static String get tour1Text => _t(
      'The QR code appears instantly as you type. You can also send a link from any app with Share → $appName.',
      'Yazdıkça QR kod anında oluşur. Başka bir uygulamada Paylaş → $appName ile de link gönderebilirsin.');
  static String get tour2Title => _t('Make it yours', 'Tarzını seç');
  static String get tour2Text => _t(
      'Pick a pattern, corners, colors, a center logo and a frame caption like "Scan me" in the Style panel.',
      'Stil panelinden desen, köşe, renk, ortaya logo ve "Beni tara" gibi bir çerçeve yazısı ekle.');
  static String get tour3Title => _t('Wi-Fi and scanning', 'Wi-Fi ve tarama');
  static String get tour3Text => _t(
      'Turn your Wi-Fi details into a QR guests can join with one tap. Scan QR codes with the icon at the top right.',
      'Wi-Fi bilgilerinden misafirlerin tek dokunuşla bağlanacağı bir QR yap. Sağ üstteki simgeyle QR kodları tara.');
  static String get tour4Title => _t('Save and share', 'Kaydet ve paylaş');
  static String get tour4Text => _t(
      'Save as PNG, JPG or SVG to your gallery, or share it straight to any app. Your history keeps the codes you made.',
      'PNG, JPG veya SVG olarak galerine kaydet ya da doğrudan bir uygulamaya paylaş. Yaptığın kodlar geçmişte durur.');

  static String get welcomeTitle => _t('Welcome to QR Forge', 'QR Forge\'a hoş geldin');
  static String get welcomeText =>
      _t('Make good-looking QR codes in seconds. Choose your language:', 'Saniyeler içinde şık QR kodlar yap. Dilini seç:');
  static String get privacyText => _t(
      'QR Forge has no internet permission. Your links, Wi-Fi passwords and history stay on your phone.',
      'QR Forge\'un internet izni yok. Linklerin, Wi-Fi şifrelerin ve geçmişin telefonunda kalır.');
  static String get chipNoInternet => _t('No internet', 'İnternet yok');
  static String get chipNoAds => _t('No ads', 'Reklam yok');
  static String get chipNoAccount => _t('No account', 'Hesap yok');
  static String get chipOpenSource => _t('Open source', 'Açık kaynak');

  // Privacy page of the tour
  static String get privacyTitle => _t('Your data stays yours', 'Verilerin sende kalır');
  static String get privacyIntro => _t(
      'QR Forge is built to protect your privacy and your data.',
      'QR Forge, gizliliğini ve verilerini korumak için tasarlandı.');
  static String get privacyNoInternet => _t(
      'No internet access. The app has no internet permission, so it cannot send anything anywhere.',
      'İnternet erişimi yok. Uygulamanın internet izni yok; hiçbir yere veri gönderemez.');
  static String get privacyNoTracking => _t(
      'No account, no ads, no analytics, no trackers.',
      'Hesap yok, reklam yok, analitik yok, takip yok.');
  static String get privacyLocal => _t(
      'Links, Wi-Fi passwords, logos and history stay in the app\'s private storage and are left out of cloud backups.',
      'Linkler, Wi-Fi şifreleri, logolar ve geçmiş uygulamanın özel alanında kalır; bulut yedeklerine dahil edilmez.');
  static String get privacyDirect => _t(
      'Your QR contains exactly your link. No redirect server sees or counts the scans.',
      'QR kodun doğrudan senin linkini içerir. Taramaları gören ya da sayan bir yönlendirme sunucusu yok.');
  static String get privacyPermissions => _t(
      'Only one permission: the camera, and only when you open the scanner.',
      'Tek izin: kamera, o da yalnız tarayıcıyı açtığında.');
  static String get privacyOpenSource => _t(
      'Open source, so anyone can check what the app does.',
      'Açık kaynak; uygulamanın ne yaptığını herkes kontrol edebilir.');
}
