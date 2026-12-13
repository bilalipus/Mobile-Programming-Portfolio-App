# HANDOFF

Her turun sonunda güncellenir: ne bitti, ne yarım kaldı, sıradaki adım.

## Tur 2 — Bilal (Mac) · 13 Aralık 2026
- **Bitti:** Uygulama iOS simülatöründe (iPhone 18 Pro, Xcode 27.1) açılıyor. `YahooPriceService` gerçek fiyatları çekiyor (THYAO.IS, SPY, GC=F, USDTRY=X; gram altın = GC=F × USDTRY ÷ 31,1035); Yahoo hata/limit verirse `FallbackPriceService` sahte fiyatlara geçiyor ve dashboard uyarı gösteriyor. Google girişi kodu hazır (`AuthService`, `AuthViewModel`, `LoginScreen`). `flutter analyze` temiz, 16 test geçiyor.
- **Yarım:** Firebase projesi henüz açılmadı. `lib/firebase_options.dart` geçici bir yer tutucu; bu yüzden uygulama şimdilik girişsiz açılıyor (bilerek, hiçbir makinede çökmesin diye).
- **Sıradaki:** Firebase konsolunda proje aç → Authentication'da Google'ı etkinleştir → `flutterfire configure` (Android + iOS) → iOS Info.plist'e REVERSED_CLIENT_ID URL scheme ekle. Ardından Tur 3: Android debug SHA-1'i Firebase'e ekle.
