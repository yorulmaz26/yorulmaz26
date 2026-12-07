#!/usr/bin/env bash
# Çift Model Futbol — Android yayın (release) anahtarı oluşturma yardımcısı.
#
# keytool ile depo DIŞINDA bir anahtar deposu (.jks, PKCS12) üretir ve GitHub Actions'a girilecek dört gizli
# değişkeni yazdırır: FA_KEYSTORE_BASE64, FA_KEYSTORE_PASSWORD, FA_KEY_ALIAS, FA_KEY_PASSWORD
# (bkz. docs/GUNCELLEME.md "APK güncellemeleri" ve .github/workflows/futbol-analiz-apk.yml).
#
# Kullanım: scripts/make-release-keystore.sh [-o <dosya>] [-a <ad>] [--dname <DN>] [--validity <gün>] [-h]
# Anahtar dosyası bir git çalışma ağacının içine asla yazılmaz; var olan dosyanın üzerine yazılmaz.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd -P)"   # betiğin bulunduğu deponun kökü (git yoksa da denetlenir)

OUT="${HOME:-}/anahtarlar/cift-model-futbol-release.jks"
ALIAS="fa"
DNAME="CN=Cift Model Futbol, O=Kisisel, C=TR"
VALIDITY=10000

usage() {
  cat <<'EOF'
Kullanım: scripts/make-release-keystore.sh [seçenekler]

  -o, --out <dosya>     anahtar deposunun yazılacağı yol; depo DIŞINDA olmalı
                        (varsayılan: ~/anahtarlar/cift-model-futbol-release.jks)
  -a, --alias <ad>      anahtar adı (varsayılan: fa)
  --dname <DN>          sertifika sahibi (varsayılan: "CN=Cift Model Futbol, O=Kisisel, C=TR")
  --validity <gün>      geçerlilik süresi (varsayılan: 10000 gün ≈ 27 yıl)
  -h, --help            bu yardımı göster

Şifre: FA_KEYSTORE_PASSWORD ortam değişkeni verilirse o kullanılır (en az 6 karakter); verilmezse
rastgele 48 karakterlik bir şifre üretilir ve bir kez ekrana yazılır. PKCS12 anahtar depolarında anahtar
şifresi depo şifresiyle aynıdır (FA_KEY_PASSWORD = FA_KEYSTORE_PASSWORD).

Çıktıdaki dört değeri GitHub'da Settings › Secrets and variables › Actions › New repository secret ile
ekleyin. Anahtar dosyasını ve şifreyi yedekleyin: kaybolursa aynı uygulamaya güncelleme yayımlanamaz.
EOF
}

die() { printf '\nHATA: %s\n' "$*" >&2; exit 1; }

while [ $# -gt 0 ]; do
  case "$1" in
    -o|--out) [ $# -ge 2 ] || die "$1 bir dosya yolu bekler."; OUT="$2"; shift 2 ;;
    -a|--alias) [ $# -ge 2 ] || die "$1 bir ad bekler."; ALIAS="$2"; shift 2 ;;
    --dname) [ $# -ge 2 ] || die "--dname bir değer bekler."; DNAME="$2"; shift 2 ;;
    --validity) [ $# -ge 2 ] || die "--validity gün sayısı bekler."; VALIDITY="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; die "Bilinmeyen seçenek: $1" ;;
  esac
done

command -v keytool >/dev/null 2>&1 || die "keytool bulunamadı. Bir JDK kurun (ör. Temurin 21) ve PATH'e ekleyin."
command -v base64 >/dev/null 2>&1 || die "base64 bulunamadı."
[ -n "$OUT" ] || die "Çıktı yolu boş."
case "$ALIAS" in ''|*[!A-Za-z0-9_.-]*) die "Anahtar adı yalnızca harf, rakam, '_', '.', '-' içerebilir: '$ALIAS'" ;; esac
case "$VALIDITY" in ''|*[!0-9]*) die "--validity pozitif tamsayı olmalı: $VALIDITY" ;; esac
[ "$VALIDITY" -ge 1 ] || die "--validity pozitif tamsayı olmalı: $VALIDITY"

# ---------------------------------------------------------------- çıktı yolu güvenliği
case "$OUT" in /*) ;; *) OUT="$PWD/$OUT" ;; esac
case "$OUT" in */) die "Çıktı bir dosya yolu olmalı (dizin değil): $OUT" ;; esac
[ ! -e "$OUT" ] && [ ! -L "$OUT" ] || die "$OUT zaten var; üzerine yazılmaz. Başka bir yol verin ya da eski dosyayı kendiniz taşıyın."
OUT_NAME="$(basename "$OUT")"
OUT_PARENT="$(dirname "$OUT")"

# Var olan en yakın üst dizin (sembolik bağlar çözülerek); git denetimi buradan yapılır.
probe="$OUT_PARENT"
while [ ! -d "$probe" ]; do
  [ "$probe" != / ] || die "Üst dizin bulunamadı: $OUT_PARENT"
  probe="$(dirname "$probe")"
done
probe_real="$(cd "$probe" && pwd -P)"

inside_git=0
case "$probe_real/" in "$REPO_ROOT/"*) inside_git=1 ;; esac
if command -v git >/dev/null 2>&1 && git -C "$probe_real" rev-parse --git-dir >/dev/null 2>&1; then
  inside_git=1
fi
[ "$inside_git" -eq 0 ] || die "$OUT bir git deposunun içinde ($probe_real). Anahtar deposu ASLA depoya konmaz; depo dışında bir yol verin (ör. -o ~/anahtarlar/cift-model-futbol-release.jks)."

umask 077
mkdir -p "$OUT_PARENT"
OUT="$(cd "$OUT_PARENT" && pwd -P)/$OUT_NAME"
# mkdir sonrası yeniden denetle (ara dizinlerde sembolik bağ olabilir)
case "$OUT" in "$REPO_ROOT/"*) die "$OUT depo içinde; vazgeçildi." ;; esac
if command -v git >/dev/null 2>&1 && git -C "$(dirname "$OUT")" rev-parse --git-dir >/dev/null 2>&1; then
  die "$OUT bir git deposunun içinde; vazgeçildi."
fi

# ---------------------------------------------------------------- şifre
GENERATED=0
if [ -n "${FA_KEYSTORE_PASSWORD:-}" ]; then
  [ "${#FA_KEYSTORE_PASSWORD}" -ge 6 ] || die "FA_KEYSTORE_PASSWORD en az 6 karakter olmalı (keytool sınırı)."
  FA_KS_PASS="$FA_KEYSTORE_PASSWORD"
else
  FA_KS_PASS="$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')"
  [ "${#FA_KS_PASS}" -eq 48 ] || die "Rastgele şifre üretilemedi."
  GENERATED=1
fi
export FA_KS_PASS   # keytool şifreyi ortamdan okur (-storepass:env), komut satırında görünmez

# ---------------------------------------------------------------- anahtar
printf '==> Anahtar deposu oluşturuluyor: %s (ad: %s, RSA 4096, %s gün)\n' "$OUT" "$ALIAS" "$VALIDITY"
keytool -genkeypair -noprompt \
  -keystore "$OUT" -storetype PKCS12 \
  -storepass:env FA_KS_PASS -keypass:env FA_KS_PASS \
  -alias "$ALIAS" -keyalg RSA -keysize 4096 -sigalg SHA256withRSA \
  -validity "$VALIDITY" -dname "$DNAME" >/dev/null
chmod 600 "$OUT"

CERT_SHA256="$(keytool -list -v -keystore "$OUT" -storepass:env FA_KS_PASS -alias "$ALIAS" 2>/dev/null \
  | sed -n -E 's/^[[:space:]]*SHA256:[[:space:]]*//p' | head -n1 || true)"
B64="$(base64 < "$OUT" | tr -d '\n')"

cat <<EOF

Anahtar deposu hazır: $OUT
Sertifika SHA-256: ${CERT_SHA256:-?}
(build-apk.sh imzalı APK'yı derledikten sonra aynı değeri "sertifika SHA-256" olarak yazdırır.)

GitHub'da Settings › Secrets and variables › Actions › New repository secret ile şu dört gizli değişkeni ekleyin:

  FA_KEY_ALIAS          $ALIAS
EOF
if [ "$GENERATED" -eq 1 ]; then
  cat <<EOF
  FA_KEYSTORE_PASSWORD  $FA_KS_PASS
  FA_KEY_PASSWORD       $FA_KS_PASS   (PKCS12: depo şifresiyle aynı)
EOF
else
  cat <<'EOF'
  FA_KEYSTORE_PASSWORD  (FA_KEYSTORE_PASSWORD ortam değişkeninde verdiğiniz şifre)
  FA_KEY_PASSWORD       (aynı şifre; PKCS12'de anahtar şifresi depo şifresiyle aynıdır)
EOF
fi
cat <<EOF
  FA_KEYSTORE_BASE64    aşağıdaki BAŞLA/BİTTİ satırları arasındaki tek satır
                        (yeniden üretmek için: base64 < "$OUT" | tr -d '\\n')

----- FA_KEYSTORE_BASE64 BAŞLA -----
$B64
----- FA_KEYSTORE_BASE64 BİTTİ -----

Önemli:
* Anahtar dosyasını ve şifreyi güvenli bir yere yedekleyin (parola yöneticisi + depo dışı yedek). Kaybolursa
  aynı uygulamaya güncelleme yayımlanamaz; yeni anahtarla imzalı APK eskisinin üzerine kurulamaz.
* Bu çıktıyı (özellikle şifreyi) kimseyle paylaşmayın; terminal geçmişini/kaydını temizlemeyi düşünün.
* Yerel imzalı derleme:
    FA_KEYSTORE_PATH="$OUT" FA_KEYSTORE_PASSWORD=… FA_KEY_ALIAS=$ALIAS ./build-apk.sh
EOF
