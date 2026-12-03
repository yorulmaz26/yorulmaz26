#!/usr/bin/env bash
# Android APK üretir: oyunun web dosyalarını android/ projesine kopyalayıp derler.
# Gerekenler: JDK 17+, Gradle 8.9+, Android SDK (platforms;android-34, build-tools;34.0.0).
#   ANDROID_HOME=/android/sdk/yolu  KF_KEYSTORE=/anahtar.jks  KF_KEYSTORE_PASS=şifre  araclar/apk_yap.sh
# İmza anahtarı (KF_KEYSTORE) verilmezse imzasız release APK çıkar. Aynı uygulamayı güncellemek için
# her zaman AYNI anahtar kullanılmalıdır; anahtarı kaybetmeyin ve depoya koymayın.
set -euo pipefail
cd "$(dirname "$0")/../android"
: "${ANDROID_HOME:?ANDROID_HOME ayarlanmalı}"
echo "sdk.dir=$ANDROID_HOME" > local.properties
GRADLE="${GRADLE:-gradle}"
"$GRADLE" --no-daemon -q assembleRelease
OUT=app/build/outputs/apk/release
ls "$OUT"/*.apk
