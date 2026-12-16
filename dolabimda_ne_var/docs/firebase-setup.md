# Firebase kurulumu (dev / staging / prod)

V1'de Firebase **yalnızca kimlik doğrulama** için kullanılır (Authentication: e-posta/parola + Google). Kişisel dolap verisi cihazdadır; Firestore/Storage V1 istemcisinden kullanılmaz (kurallar V2 için önceden sabitlenmiştir ve varsayılan olarak kapalıdır).

> Bu depoda gerçek Firebase projesi veya anahtar **yoktur**. Yapılandırma verilmezse uygulama misafir modunda tam çalışır; giriş/kayıt ekranları "hesap servisi bu derlemede yapılandırılmamış" der. Canlı giriş yapıldığı iddia edilmez.

## 1. Projeleri oluşturun

Firebase konsolunda üç proje: `dolabimda-ne-var-dev`, `dolabimda-ne-var-staging`, `dolabimda-ne-var-prod` (adlar örnektir). `firebase/.firebaserc.example` dosyasını `.firebaserc` olarak kopyalayıp düzenleyin.

## 2. Uygulamaları kaydedin

Her projede:
- **Android**: paket adı `com.magiclumos.dolabimda_ne_var`. SHA-1 ve SHA-256 parmak izlerini ekleyin (debug anahtarı + yükleme anahtarı + Play App Signing anahtarı). Google ile giriş için SHA-1 zorunludur.
- **iOS**: bundle id `com.magiclumos.dolabimdaNeVar`.

## 3. Authentication

- Sign-in method: **Email/Password** ve **Google** etkin.
- Templates: e-posta doğrulama ve parola sıfırlama şablonlarını altı dilde düzenleyin (Türkçe varsayılan).
- Settings › User actions: "Email enumeration protection" açık önerilir (uygulama "kullanıcı bulunamadı" ile "yanlış parola"yı aynı mesajla gösterir).
- Google ile giriş için Google Cloud Console'daki **Web client (OAuth) ID** değerini `GOOGLE_SERVER_CLIENT_ID` olarak kullanın; iOS için iOS istemci kimliğini `GOOGLE_IOS_CLIENT_ID` olarak verin ve Info.plist'e ters istemci kimliğini URL şeması olarak ekleyin.

## 4. Ortam dosyası

`env/<ortam>.example.json` → `env/<ortam>.json` (depoya eklenmez). Firebase konsolundaki uygulama ayarlarından şu değerleri doldurun:

| Anahtar | Kaynak |
|---|---|
| `FIREBASE_API_KEY` | Proje ayarları › Web API Key (Android/iOS uygulama yapılandırmasındaki `api_key`) |
| `FIREBASE_APP_ID_ANDROID` / `FIREBASE_APP_ID_IOS` | Uygulama kimliği (`1:…:android:…`) |
| `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_STORAGE_BUCKET` | Proje ayarları |
| `GOOGLE_SERVER_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID` | Google Cloud › Credentials |

Çalıştırma: `flutter run --dart-define-from-file=env/dev.json`

Bu değerler istemci yapılandırmasıdır (gizli anahtar değildir); erişim güvenliği kurallar ve App Check ile sağlanır. Sunucu anahtarları/servis hesapları hiçbir zaman uygulamaya veya depoya konmaz.

## 5. Geliştirme emülatörü

```bash
cd firebase
npx firebase-tools emulators:start --only auth   # Auth emülatörü :9099
# Başka bir terminalde (Android emülatörü için host 10.0.2.2):
flutter run --dart-define-from-file=env/dev.json   # USE_AUTH_EMULATOR=true
```

Emülatörde Google ile giriş, emülatörün sahte Google hesabı penceresiyle test edilir.

## 6. Güvenlik kuralları

`firebase/firestore.rules`, `firebase/storage.rules`: deny-by-default; kullanıcı yalnızca kendi `users/{uid}` ağacına erişir; istemci sayaç/beğeni/oy yazamaz. Testler:

```bash
cd firebase/rules-tests && npm install && npm test
```

Dağıtım: `npx firebase-tools deploy --only firestore:rules,storage --project <ortam>`

## 7. App Check (V2 öncesi önerilir)

Android için Play Integrity, iOS için App Attest/DeviceCheck. V1 yalnızca Auth kullandığından App Check zorunlu değildir; V2 senkron ve AI çağrılarından önce etkinleştirilecektir.

## 8. Hesap silme

Uygulama içinden: Profil › Hesap › Hesabı sil (yakın tarihli giriş gerekebilir). Play Console için ayrıca web üzerinden hesap silme talep bağlantısı gerekir — bkz. [`play-console-checklist.md`](play-console-checklist.md).
