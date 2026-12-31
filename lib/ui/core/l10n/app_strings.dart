class AppStrings {
  const AppStrings(this.lang);

  final String lang;
  bool get isTr => lang == 'tr';

  String get appTitle => 'Portline';
  String get navTransfer => isTr ? 'Aktarım' : 'Transfer';
  String get navClipboard => isTr ? 'Pano' : 'Clipboard';
  String get navSettings => isTr ? 'Ayarlar' : 'Settings';

  String get serverReady => isTr ? 'Bağlantı Aktif' : 'Connected';
  String get serverStopped => isTr ? 'Bağlantı Kapalı' : 'Disconnected';
  String get pcOpenHint => isTr
      ? 'Bilgisayar tarayıcısında bu adresi açın'
      : 'Open this address in your PC browser';
  String get connectedDevices => isTr ? 'Bağlı tarayıcı' : 'Connected browser';
  String get copyAddress => isTr ? 'Adresi Kopyala' : 'Copy Address';
  String get copied => isTr ? 'Kopyalandı' : 'Copied';
  String get showQr => isTr ? 'QR Kod' : 'QR Code';
  String get qrSubtitle => isTr
      ? 'Aynı Wi-Fi ağındaki cihazdan okutun veya adresi tarayıcıya yazın.'
      : 'Scan from a device on the same Wi-Fi or enter the address in a browser.';
  String get close => isTr ? 'Kapat' : 'Close';

  String get sendFiles => isTr ? 'Gönder' : 'Send';
  String get sendClipboard => isTr ? 'Pano Gönder' : 'Send Clipboard';
  String get startBridge => isTr ? 'Başlat' : 'Start';
  String get stopBridge => isTr ? 'Durdur' : 'Stop';

  String get laptopTapTitle =>
      isTr ? 'Bilgisayara Gönder' : 'Send to Computer';
  String get laptopTapSub => isTr
      ? 'Fotoğraf veya belge seçmek için ekrana dokun'
      : 'Tap screen to pick photos or documents';
  String get attachTitle => isTr ? 'Ne göndermek istersin?' : 'What to send?';
  String get attachPhotos => isTr ? 'Fotoğraf ve Video' : 'Photos & Videos';
  String get attachPhotosSub =>
      isTr ? 'iPhone galerisinden orijinal kalitede seç' : 'Pick from Photos in original quality';
  String get attachCamera => isTr ? 'Kamera' : 'Camera';
  String get attachCameraSub =>
      isTr ? 'Anlık fotoğraf çek ve PC\'ye gönder' : 'Take a photo and send to PC';
  String get attachDocuments => isTr ? 'Belge ve Dosya' : 'Documents & Files';
  String get attachDocumentsSub =>
      isTr ? 'PDF, Word, ZIP ve tüm dosyalar' : 'PDF, Word, ZIP and any file';

  String get saveToGallery => isTr ? 'Galeriye Kaydet' : 'Save to Photos';
  String get savedToGallery =>
      isTr ? 'Fotoğraflar galerisine kaydedildi' : 'Saved to Photos library';
  String get saveToGalleryFailed =>
      isTr ? 'Galeri izni verilmedi veya kaydedilemedi' : 'Could not save to Photos';
  String get shareOrSaveFiles =>
      isTr ? 'Paylaş / Dosyalara Kaydet' : 'Share / Save to Files';

  String get sharedFiles => isTr ? 'Paylaşılan Dosyalar' : 'Shared Files';
  String get noFilesTitle =>
      isTr ? 'Henüz aktarım yok' : 'No transfers yet';
  String get noFilesSub => isTr
      ? 'Buradan dosya seçin veya PC tarayıcısına sürükleyip bırakın.'
      : 'Pick files here or drag and drop in your PC browser.';
  String get outgoing => isTr ? 'Cihaz → PC' : 'Device → PC';
  String get incoming => isTr ? 'PC → Cihaz' : 'PC → Device';
  String get saveOrShare => isTr ? 'Kaydet / Paylaş' : 'Save / Share';
  String get openPortlineFolder =>
      isTr ? 'Dosyalar’da Portline Klasörünü Aç' : 'Open Portline Folder in Files';
  String get openPortlineFolderSub =>
      isTr ? 'Kaydedilen tüm dosyaları Dosyalar uygulamasında gör' : 'View all saved files in the Files app';
  String get reconnect => isTr ? 'Bağlantıyı Yenile' : 'Refresh Connection';
  String get savedFolderHint =>
      isTr ? 'Dosyalar › Portline klasöründe' : 'Saved in Files › Portline';
  String get fileNotFound =>
      isTr ? 'Dosya cihazda bulunamadı' : 'File not found on device';

  String get clipboardHeader => isTr ? 'Canlı Pano' : 'Live Clipboard';
  String get clipboardHint => isTr
      ? 'PC\'ye göndermek için metin veya bağlantı yazın...'
      : 'Type or paste text or a link to send to PC...';
  String get pasteFromClipboard => isTr ? 'Yapıştır' : 'Paste';
  String get send => isTr ? 'Gönder' : 'Send';
  String get clipboardEmpty => isTr
      ? 'Pano geçmişi boş. Telefon veya PC\'den metin gönderdiğinizde anında burada görünür.'
      : 'Clipboard is empty. Text sent from phone or PC appears here instantly.';
  String get clear => isTr ? 'Temizle' : 'Clear';
  String get sourceDevice => isTr ? 'Bu Cihaz' : 'This Device';
  String get sourceBrowser => isTr ? 'PC Tarayıcı' : 'PC Browser';

  // Settings
  String get sectionDevice => isTr ? 'CİHAZ VE AĞ' : 'DEVICE & NETWORK';
  String get deviceName => isTr ? 'Cihaz Adı' : 'Device Name';
  String get portNumber => isTr ? 'Yerel Port' : 'Local Port';
  String get localIpLabel => isTr ? 'Yerel IP Adresi' : 'Local IP Address';

  String get sectionSecurity => isTr ? 'GÜVENLİK' : 'SECURITY';
  String get pinProtection => isTr ? 'Oturum PIN Koruması' : 'Session PIN Lock';
  String get pinProtectionSub => isTr
      ? 'PC tarayıcısı bağlanırken 6 haneli kod ister'
      : 'Require 6-digit code in PC browser';
  String get activePin => isTr ? 'Aktif PIN Kodu' : 'Active PIN';
  String get regeneratePin => isTr ? 'Yenile' : 'Regenerate';
  String get localOnlyLabel => isTr ? 'Bulut Kullanımı' : 'Cloud Usage';
  String get localOnlyValue => isTr ? 'Kapalı (Sadece Wi-Fi)' : 'Off (Local Wi-Fi Only)';

  String get sectionMedia => isTr ? 'MEDYA VE FORMAT' : 'MEDIA & FORMAT';
  String get heicConvert =>
      isTr ? 'HEIC → JPG Dönüştür' : 'Convert HEIC → JPG';
  String get heicConvertSub => isTr
      ? 'Windows uyumluluğu için fotoğrafları JPG olarak hazırlar'
      : 'Prepares photos as JPG for seamless Windows viewing';
  String get preserveExif =>
      isTr ? 'Orijinal Kalite & EXIF' : 'Original Quality & EXIF';
  String get preserveExifSub => isTr
      ? 'Sıkıştırma yapmadan çekim tarihi ve konumu korur'
      : 'Keeps full resolution and photo metadata intact';
  String get autoSave =>
      isTr ? 'Gelenleri Otomatik Kaydet' : 'Auto-Save Incoming';
  String get autoSaveSub => isTr
      ? 'PC\'den gelen dosyaları Portline klasörüne kaydeder'
      : 'Saves incoming PC files to the Portline folder';

  String get sectionApp => isTr ? 'GÖRÜNÜM VE DAVRANIŞ' : 'APPEARANCE & BEHAVIOR';
  String get theme => isTr ? 'Tema' : 'Theme';
  String get themeLight => isTr ? 'Açık' : 'Light';
  String get themeDark => isTr ? 'Koyu' : 'Dark';
  String get themeSystem => isTr ? 'Sistem' : 'System';
  String get language => isTr ? 'Dil' : 'Language';
  String get keepAwake =>
      isTr ? 'Aktarım Sırasında Ekranı Açık Tut' : 'Keep Screen Awake';

  String get sectionMaintenance => isTr ? 'BAKIM VE BİLGİ' : 'MAINTENANCE & INFO';
  String get clearHistory => isTr ? 'Aktarım Geçmişini Temizle' : 'Clear Transfer History';
  String get historyCleared => isTr ? 'Geçmiş temizlendi' : 'History cleared';
  String get version => isTr ? 'Sürüm' : 'Version';
  String get save => isTr ? 'Kaydet' : 'Save';
  String get cancel => isTr ? 'Vazgeç' : 'Cancel';
  String get edit => isTr ? 'Düzenle' : 'Edit';
}
