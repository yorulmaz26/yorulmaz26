# Privacy Policy — Gölgen Seni Yakalamasın (Doppelglow)

> **Effective date:** 23 December 2026 (previous version: 16 December 2026)
> **App:** Gölgen Seni Yakalamasın (provisional English brand: "Doppelglow" — trademark clearance pending)
> **Package name:** com.magiclumos.doppelglow — **Version:** 1.2.0
> **Developer:** Magic Lumos Software
> **Contact:** magiclumossoftware@gmail.com


## 1. Summary

Gölgen Seni Yakalamasın is a one-finger arcade game that works offline. The game has **no accounts, no login, no chat, no user-generated content and no location permission.** The game's own code does not collect, send to our servers, or sell any personal data. The game is free and ad-supported; ads are served by Google's advertising services (Google Mobile Ads SDK / AdMob), which may process the data described below. The game also offers **optional in-app purchases** (an ad-free version and a lives refill). Payments are processed entirely by **Google Play**; we never see your card or payment details (see Section 5).

## 2. Data we do not collect

Magic Lumos Software does **not** collect through the game:

- Name, email address, phone number or any account information
- Precise (GPS) location — the game does not request a location permission
- Contacts, photos, files, microphone or camera data
- Messages, chat content or user content
- Payment or financial information (your card, bank or billing details never reach us; Google Play processes payments)

The game's own code sends no data to us or to any other server. Network access is used only by the ads SDK and by the Google Play Billing library (when you make a purchase and to verify your purchases).

## 3. Data stored locally on your device

Your game progress (e.g. high score, settings, sound/vibration preferences, daily rewarded-ad counter) and your purchase status (whether the ad-free version is active, plus recent purchase tokens used to prevent the same purchase from being granted twice) are stored **only on your device** using Android SharedPreferences. It is never sent to us.

The app has Android Auto Backup enabled (`allowBackup=true`). Therefore, **depending on your device's backup settings**, this local game data may be backed up to your Google account by Android's own backup service. That backup is performed by Google according to your device settings; Magic Lumos Software has no access to it. You can turn backup off in Android Settings (Settings > System/Google > Backup).

## 4. Advertising and the Google Mobile Ads SDK

The game uses the **Google Mobile Ads SDK (AdMob)** to show ads:

- **Banner ads:** on menu screens only,
- **Interstitial ads:** only between runs, with frequency limits,
- **Rewarded video ads:** entirely optional; shown only if you choose to watch one (e.g. for +1 life).

No ads are shown during gameplay. If you have bought the **ad-free version**, banner and interstitial ads are not shown; optional rewarded videos remain available only if you choose them. For this reason the ads SDK is still initialized in the ad-free version (for rewarded videos) and may process the data below.

The Google Mobile Ads SDK **may collect and transmit to Google** the following data for the purposes of serving ads, measuring ad performance, analytics, and preventing fraud and abuse:

- **Device or other identifiers:** the Android Advertising ID, App Set ID and similar identifiers
- **IP address:** which may be used to estimate approximate location (country/city level)
- **App interactions:** e.g. ad impressions, ad clicks, app launches
- **Diagnostic and performance data:** crash logs, SDK performance and error information
- Technical information such as device model, OS version, language and network type

For details on how Google uses this data, see:

- How Google uses information from sites or apps that use its services: <https://policies.google.com/technologies/partner-sites>
- Google Privacy Policy: <https://policies.google.com/privacy>

Related permissions requested by the app: `INTERNET`, `ACCESS_NETWORK_STATE` (to load ads), `com.google.android.gms.permission.AD_ID` (advertising ID), `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_TOPICS` (Android Privacy Sandbox ad APIs), `WAKE_LOCK` and `FOREGROUND_SERVICE` (added by the WorkManager library inside the ads SDK for background tasks). The game itself also uses the `VIBRATE` permission for haptic feedback. The Google Play Billing library adds the `com.android.vending.BILLING` permission for purchases.

## 5. In-app purchases — Google Play Billing

The game offers two optional products:

- **Ad-free version** (`remove_ads`, one-time, permanent): turns off banner and interstitial ads.
- **Lives refill** (`lives_refill`, consumable): instantly refills your Map Mode lives.

Purchases are made through **Google Play Billing (Google Play Billing Library)**. Payment, invoicing and refunds are handled by Google under the **Google Play Terms of Service** and the Google Privacy Policy. Google processes your Google account, payment method and purchase history to complete the purchase; none of this is passed to Magic Lumos Software.

To confirm a purchase and deliver the product, the game receives only the following from Google Play, **on your device**: product ID, purchase state, purchase token, order ID and Google's digital signature. This information is not sent to any server; it is used only to deliver the product, acknowledge/consume the purchase and make sure the same purchase is not granted twice. The ad-free version is checked with Google Play every time the game starts: it is restored automatically on a new device or after reinstalling with the same Google account (you can also use Settings > "Restore purchases"), and it is removed if refunded.

**Refunds:** refund requests are made through Google Play (Google Play refund policy: <https://support.google.com/googleplay/answer/2479637>). You can also write to us about a purchase: magiclumossoftware@gmail.com.

## 6. Consent management — Google UMP

For users in the European Economic Area (EEA), the United Kingdom and Switzerland, the game shows a consent form via the **Google User Messaging Platform (UMP)**. Through this form you can consent to, refuse, or manage personalized advertising and related data processing. If you do not consent, Google may show non-personalized or limited ads in accordance with applicable rules. You can change your choice later via the in-game privacy options (where available) or by clearing the app's data.

## 7. Resetting or deleting your advertising ID

You can control your advertising ID on your Android device:

- **Android 12 and later:** Settings > Privacy > Ads (or Settings > Google > Ads) > "Delete advertising ID". Once deleted, apps receive a string of zeros instead of an identifier.
- **Older versions:** Settings > Google > Ads > "Reset advertising ID" and/or "Opt out of Ads Personalization".

Menu names may differ by device manufacturer. You can also manage ad personalization at <https://myadcenter.google.com>.

## 8. Children's privacy

The game is **not directed to children under 13**; the recommended audience is 13 and older. We do not knowingly collect personal data from children under 13. If you believe a child has used the game and shared data via the ads SDK, please contact us at magiclumossoftware@gmail.com.

## 9. Data retention

- **Local game data:** remains on your device until you uninstall the app or clear its data (any Android backup is subject to Google's backup rules).
- **Ads SDK data:** retained by Google under Google's own retention policies. Magic Lumos Software does not store this data.
- **Purchase records:** retained by Google Play (purchase history, invoices and legal retention obligations) under Google's policies. The purchase status on your device is lost when app data is cleared; the ad-free version can be restored from Google Play.

## 10. Data deletion

Because we hold no data about you on any server, you can delete your local data by (an ad-free version you bought stays linked to your Google account and can be restored):

- Settings > Apps > Gölgen Seni Yakalamasın > Storage > "Clear data", or
- Uninstalling the app.

For advertising data processed by Google, you can delete/reset your advertising ID (see Section 7) and use Google's privacy tools.

## 11. Security

The game itself does not transmit data. According to Google, data sent by the ads SDK to Google is encrypted in transit (HTTPS/TLS). Local data is stored inside Android's app sandbox. No system is 100% secure, but we take reasonable measures.

## 12. Your rights — GDPR and KVKK

Under the **EU/UK General Data Protection Regulation (GDPR)** and, for users in Türkiye, the **Personal Data Protection Law No. 6698 (KVKK)**, you have the right to:

- Learn whether your personal data is processed and request information,
- Access your data and request its rectification or erasure,
- Request restriction of processing and object to processing,
- Withdraw consent at any time (via the UMP form or device settings),
- Data portability (GDPR),
- Lodge a complaint with a supervisory authority (in Türkiye, the Personal Data Protection Authority; in the EEA/UK, your local data protection authority).

In the relevant regions, the legal basis for personalized advertising is your consent obtained through UMP. For requests concerning data collected by the ads SDK you can also use Google's privacy tools. Requests to Magic Lumos Software: magiclumossoftware@gmail.com.

## 13. Changes

We may update this policy from time to time. The current version will always be published at the same URL and the effective date at the top will be updated. We will provide reasonable notice of material changes.

## 14. Contact

Magic Lumos Software
Email: magiclumossoftware@gmail.com

