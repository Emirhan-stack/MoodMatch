# MoodMatch for Spotify (Flutter — Android & iOS)

Ruh haline göre Spotify dinleme zevkini harmanlayan, parça eşleştiren ve tek dokunuşla Spotify hesabına çalma listesi kaydeden **MoodMatch** Flutter uygulaması.

## Özellikler

- **Spotify OAuth 2.0 PKCE Girişi** (`flutter_web_auth_2` + `flutter_secure_storage`): Client Secret gerektirmeden mobil (Android & iOS) güvenli giriş ve otomatik token yenileme.
- **Güncel Spotify Web API (Development Mode) Uyumlu Motor**: Spotify'ın yeni geliştirici uygulamalarında kısıtladığı eski `/recommendations` ve `/audio-features` uçları yerine; `/v1/me`, `/v1/me/top/artists`, `/v1/me/top/tracks`, `/v1/me/player/recently-played` ve `/v1/search` uçlarını harmanlayarak kişisel uyum skoru hesaplar.
- **6 Hazır Ruh Hali + İnce Ayar**: Enerji seviyesi, Keşif/Tanıdık oranı ve özel anahtar kelime (`yağmur`, `90s`, `piyano` vb.) desteği.
- **Spotify Çalma Listesi Oluşturma**: Eşleşen parçaları tek tıkla kendi Spotify hesabınıza çalma listesi olarak kaydeder.
- **Demo Modu**: Spotify Developer Client ID bağlamadan önce tüm arayüzü ve eşleştirme akışını test edebilirsiniz.

---

## 1. Spotify Developer Kurulumu

1. [Spotify Developer Dashboard](https://developer.spotify.com/dashboard) adresine gidin ve giriş yapın.
2. **Create app** butonuna tıklayın:
   - **App name**: `MoodMatch`
   - **Redirect URIs**: `moodmatch://callback` *(Birebir aynı olmalıdır)*
   - **Which API/SDKs are you planning to use?**: `Web API` seçin.
3. Uygulama ayarlarından **Client ID** değerini kopyalayın.
4. *(Önemli)* Uygulama **Development Mode**'da iken yalnızca **User Management** sekmesine eklediğiniz e-posta adresleri uygulamaya giriş yapabilir. Kendi Spotify hesabınızın e-postasını eklemeyi unutmayın.
5. `lib/config/spotify_config.dart` dosyasında `YOUR_SPOTIFY_CLIENT_ID` yerine kendi Client ID'nizi yazın (veya çalıştırırken `--dart-define=SPOTIFY_CLIENT_ID=...` kullanın).

---

## 2. GitHub Actions ile Bulutta APK / iOS Derleme (Flutter Kurmadan)

Bilgisayarınıza Flutter kurmadan doğrudan GitHub üzerinden **Android `.apk`** (ve isteğe bağlı imzasız **iOS `.ipa`**) alabilirsiniz:

1. GitHub'da yeni bir depo (repository) oluşturun ve `spocre` klasöründeki tüm dosyaları (`lib/`, `android/`, `ios/`, `.github/`, `pubspec.yaml`, vb.) yükleyin.
   - *(Gizli klasör olan `.github` klasörünü de yüklediğinizden emin olun.)*
2. GitHub deponuzda **Actions** sekmesine girin:
   - `main` / `master` dalına her push sonrasında **Build MoodMatch App** iş akışı otomatik çalışır, testleri çalıştırır ve **MoodMatch-Android-APK** çıktısını üretir.
   - İş akışı tamamlandığında sayfanın altındaki **Artifacts** bölümünden `MoodMatch-Android-APK` dosyasını indirip Android telefonunuza kurabilirsiniz.
   - İsteğe bağlı olarak **Actions → Build MoodMatch App → Run workflow** butonuna basıp **iOS (unsigned) derlemesini de çalıştır** seçeneğini işaretleyerek imzasız `.ipa` çıktısı da alabilirsiniz (iOS cihazlara yüklemek için AltStore/Sideloadly veya Xcode imzalaması gerekir).
   - *(Opsiyonel)* Client ID'yi kod yerine GitHub Secret olarak vermek isterseniz **Settings → Secrets and variables → Actions** altına `SPOTIFY_CLIENT_ID` ekleyebilirsiniz.

---

## 3. Yerel Flutter ile Çalıştırma (Opsiyonel)

Bu klasörde kaynak kodlar ve Android/iOS manifest yapılandırmaları hazırdır. Flutter SDK kurulu bir makinede platform runner dosyalarını tamamlamak için:

```bash
flutter create . --platforms=android,ios
flutter pub get
flutter run --dart-define=SPOTIFY_CLIENT_ID=SENIN_CLIENT_ID_DEGERIN
```

> Not: `flutter create . --platforms=android,ios` komutu eksik Gradle / Xcode runner iskeletini oluştururken mevcut `lib/`, `pubspec.yaml`, `AndroidManifest.xml` ve `Info.plist` dosyalarınızı korur; yine de çalıştırmadan önce `AndroidManifest.xml` içindeki `CallbackActivity` ve `Info.plist` içindeki `CFBundleURLTypes` ayarlarının korunduğunu doğrulayın.
