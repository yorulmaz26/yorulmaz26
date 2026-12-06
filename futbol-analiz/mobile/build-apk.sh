#!/usr/bin/env bash
# Çift Model Futbol — Android APK derleme betiği.
#
# Akış: (a) frontend derle → (b) frontend/out → mobile/www → (c) isteğe bağlı anlık görüntü →
#       (d) npm ci + cap sync android → (e) Gradle (debug ya da imzalı release) → (f) dist/ + sha256
#
# Kullanım: ./build-apk.sh [--skip-web] [--web-dir <dizin>] [--snapshot <dizin>] [-h]
# Ayrıntılar: mobile/README.md
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MOBILE_DIR="$SCRIPT_DIR"
FRONTEND_DIR="$(cd "$MOBILE_DIR/.." && pwd)/frontend"
WWW_DIR="$MOBILE_DIR/www"
ANDROID_DIR="$MOBILE_DIR/android"
DIST_DIR="$MOBILE_DIR/dist"
APP_SLUG="cift-model-futbol"
MIN_NODE_MAJOR=22   # @capacitor/cli 8.x
MIN_JAVA_MAJOR=21   # Capacitor 8 Android kütüphanesi Java 21 hedefler

SKIP_WEB=0
WEB_DIR=""
SNAPSHOT_DIR=""
CURRENT_STEP="başlangıç"
START_TS=$(date +%s)

usage() {
  cat <<'EOF'
Kullanım: ./build-apk.sh [seçenekler]

  --skip-web           frontend derlemesini atla; mevcut ../frontend/out kullanılır
  --web-dir <dizin>    ../frontend/out yerine bu statik web dizinini paketle (frontend derlemesi atlanır)
  --snapshot <dizin>   `python -m futbol_analiz export-snapshot --out <dizin>` çıktısını
                       uygulamaya www/snapshot/ olarak göm (sunucusuz inceleme modu)
  -h, --help           bu yardımı göster

Ortam değişkenleri:
  ANDROID_HOME         Android SDK (varsayılan: ANDROID_SDK_ROOT, yoksa /opt/android-sdk)
  FA_KEYSTORE_PATH     verilirse imzalı release APK derlenir (assembleRelease); ayrıca:
  FA_KEYSTORE_PASSWORD anahtar deposu şifresi
  FA_KEY_ALIAS         anahtar adı
  FA_KEY_PASSWORD      anahtar şifresi (yoksa FA_KEYSTORE_PASSWORD kullanılır)
  FA_VERSION_CODE      Android versionCode'u ez (varsayılan package.json sürümünden türetilir)
  FA_GRADLE_ARGS       Gradle'a eklenecek ek argümanlar (ör. "--offline --stacktrace")
EOF
}

log()  { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
info() { printf '    %s\n' "$*"; }
die()  { printf '\n\033[1;31mHATA:\033[0m %s\n' "$*" >&2; exit 1; }

on_error() {
  local code=$1 line=$2
  printf '\n\033[1;31mHATA:\033[0m "%s" adımı başarısız oldu (çıkış kodu %s, build-apk.sh satır %s).\n' \
    "$CURRENT_STEP" "$code" "$line" >&2
  exit "$code"
}
trap 'on_error $? $LINENO' ERR

need_cmd() { command -v "$1" >/dev/null 2>&1 || die "'$1' bulunamadı. $2"; }

abs_dir() {  # var olan dizinin mutlak yolu (çağırmadan önce [ -d ] ile denetlenir)
  (cd "$1" && pwd)
}

# ---------------------------------------------------------------- argümanlar
while [ $# -gt 0 ]; do
  case "$1" in
    --skip-web) SKIP_WEB=1; shift ;;
    --web-dir)
      [ $# -ge 2 ] || die "--web-dir bir dizin bekler."
      WEB_DIR="$2"; SKIP_WEB=1; shift 2 ;;
    --snapshot)
      [ $# -ge 2 ] || die "--snapshot bir dizin bekler (export-snapshot --out çıktısı)."
      SNAPSHOT_DIR="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; die "Bilinmeyen seçenek: $1" ;;
  esac
done

# ---------------------------------------------------------------- ön kontroller
CURRENT_STEP="ön kontroller"
need_cmd node "Node.js >= ${MIN_NODE_MAJOR} kurun."
need_cmd npm "Node.js ile gelen npm gerekli."
need_cmd java "JDK ${MIN_JAVA_MAJOR} kurun (ör. Temurin 21) ve PATH'e ekleyin."

NODE_MAJOR=$(node -p 'process.versions.node.split(".")[0]')
[ "$NODE_MAJOR" -ge "$MIN_NODE_MAJOR" ] || die "Node.js >= ${MIN_NODE_MAJOR} gerekli (bulunan: $(node -v))."

JAVA_VERSION_LINE=$(java -version 2>&1 | grep -m1 -E 'version "' || true)
JAVA_MAJOR=$(printf '%s' "$JAVA_VERSION_LINE" | sed -E 's/.*version "([0-9]+).*/\1/')
case "$JAVA_MAJOR" in ''|*[!0-9]*) die "Java sürümü okunamadı: '$JAVA_VERSION_LINE'" ;; esac
[ "$JAVA_MAJOR" -ge "$MIN_JAVA_MAJOR" ] || die "JDK >= ${MIN_JAVA_MAJOR} gerekli (bulunan: $JAVA_VERSION_LINE). JAVA_HOME/PATH'i JDK 21'e yönlendirin."

if [ -z "${ANDROID_HOME:-}" ]; then
  if [ -n "${ANDROID_SDK_ROOT:-}" ]; then ANDROID_HOME="$ANDROID_SDK_ROOT"; else ANDROID_HOME=/opt/android-sdk; fi
fi
[ -d "$ANDROID_HOME" ] || die "Android SDK bulunamadı: '$ANDROID_HOME'. ANDROID_HOME ortam değişkenini ayarlayın."
export ANDROID_HOME
export ANDROID_SDK_ROOT="$ANDROID_HOME"

APP_VERSION=$(node -p "require('$MOBILE_DIR/package.json').version")
[ -n "$APP_VERSION" ] || die "mobile/package.json içinde 'version' yok."

if [ -n "${FA_VERSION_CODE:-}" ]; then
  case "$FA_VERSION_CODE" in *[!0-9]*) die "FA_VERSION_CODE pozitif tamsayı olmalı: $FA_VERSION_CODE" ;; esac
  [ "$FA_VERSION_CODE" -ge 1 ] || die "FA_VERSION_CODE pozitif tamsayı olmalı: $FA_VERSION_CODE"
fi

BUILD_TYPE=debug
if [ -n "${FA_KEYSTORE_PATH:-}" ]; then
  [ -f "$FA_KEYSTORE_PATH" ] || die "FA_KEYSTORE_PATH dosyası bulunamadı: $FA_KEYSTORE_PATH"
  [ -n "${FA_KEYSTORE_PASSWORD:-}" ] || die "FA_KEYSTORE_PATH verildi ama FA_KEYSTORE_PASSWORD boş."
  [ -n "${FA_KEY_ALIAS:-}" ] || die "FA_KEYSTORE_PATH verildi ama FA_KEY_ALIAS boş."
  FA_KEYSTORE_PATH="$(cd "$(dirname "$FA_KEYSTORE_PATH")" && pwd)/$(basename "$FA_KEYSTORE_PATH")"
  export FA_KEYSTORE_PATH
  BUILD_TYPE=release
elif [ -n "${FA_KEYSTORE_PASSWORD:-}${FA_KEY_ALIAS:-}${FA_KEY_PASSWORD:-}" ]; then
  die "FA_KEYSTORE_PASSWORD/FA_KEY_ALIAS verildi ama FA_KEYSTORE_PATH yok."
fi

log "Çift Model Futbol APK — sürüm $APP_VERSION ($BUILD_TYPE)"
info "node $(node -v) · npm $(npm -v) · java $JAVA_MAJOR · ANDROID_HOME=$ANDROID_HOME"

# ---------------------------------------------------------------- (a) frontend derlemesi
if [ -n "$WEB_DIR" ]; then
  [ -d "$WEB_DIR" ] || die "--web-dir dizini bulunamadı: $WEB_DIR"
  WEB_SRC="$(abs_dir "$WEB_DIR")"
  log "(a) Frontend derlemesi atlandı (--web-dir $WEB_SRC)"
else
  WEB_SRC="$FRONTEND_DIR/out"
  if [ "$SKIP_WEB" -eq 1 ]; then
    log "(a) Frontend derlemesi atlandı (--skip-web)"
  else
    CURRENT_STEP="frontend derlemesi (npm ci && npm run build)"
    log "(a) Frontend derleniyor: $FRONTEND_DIR"
    [ -f "$FRONTEND_DIR/package.json" ] || die "frontend/package.json bulunamadı: $FRONTEND_DIR"
    [ -f "$FRONTEND_DIR/package-lock.json" ] || die "frontend/package-lock.json yok; 'npm ci' için kilit dosyası gerekli (frontend'de bir kez 'npm install' çalıştırın)."
    (cd "$FRONTEND_DIR" && npm ci --no-audit --no-fund && npm run build)
  fi
fi
[ -f "$WEB_SRC/index.html" ] || die "Statik web çıktısı yok: $WEB_SRC/index.html. Frontend'i derleyin (next.config: output: 'export') ya da --skip-web'i kaldırın."

# ---------------------------------------------------------------- (b) web içeriğini kopyala
CURRENT_STEP="web içeriğini mobile/www'ye kopyalama"
log "(b) $WEB_SRC → www/"
case "$WEB_SRC/" in "$WWW_DIR/"*) die "Web kaynağı www/ dizininin kendisi ya da içi olamaz: $WEB_SRC" ;; esac
case "$WWW_DIR/" in "$WEB_SRC/"*) die "Web kaynağı mobile/www'yi içeremez (ör. mobile/ dizininin kendisi): $WEB_SRC" ;; esac
rm -rf "$WWW_DIR"
mkdir -p "$WWW_DIR"
cp -a "$WEB_SRC/." "$WWW_DIR/"
info "$(find "$WWW_DIR" -type f | wc -l | tr -d ' ') dosya kopyalandı."

# ---------------------------------------------------------------- (c) anlık görüntü (isteğe bağlı)
if [ -n "$SNAPSHOT_DIR" ]; then
  CURRENT_STEP="anlık görüntüyü ekleme"
  [ -d "$SNAPSHOT_DIR" ] || die "--snapshot dizini bulunamadı: $SNAPSHOT_DIR"
  SNAP_SRC="$(abs_dir "$SNAPSHOT_DIR")"
  log "(c) Anlık görüntü ekleniyor: $SNAP_SRC → www/snapshot/"
  [ -f "$SNAP_SRC/meta.json" ] || die "$SNAP_SRC/meta.json yok. Önce backend'de: python -m futbol_analiz export-snapshot --out <dizin>"
  SNAP_INFO=$(node -e '
    const m = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
    if (m.data_mode !== "snapshot") { console.error("meta.json data_mode = " + JSON.stringify(m.data_mode) + " (\"snapshot\" bekleniyordu)"); process.exit(2); }
    console.log("üretim: " + (m.generated_at || "?") + " · veri kesimi: " + (m.data_cutoff || "?"));
  ' "$SNAP_SRC/meta.json") || die "Anlık görüntü meta.json geçersiz: $SNAP_SRC/meta.json"
  info "$SNAP_INFO"
  rm -rf "$WWW_DIR/snapshot"
  mkdir -p "$WWW_DIR/snapshot"
  cp -a "$SNAP_SRC/." "$WWW_DIR/snapshot/"
  info "$(find "$WWW_DIR/snapshot" -type f | wc -l | tr -d ' ') anlık görüntü dosyası eklendi."
else
  log "(c) Anlık görüntü yok: uygulama canlı sunucu modunda (Ayarlar'dan sunucu adresi)."
fi

# ---------------------------------------------------------------- (d) npm ci + cap sync
CURRENT_STEP="mobile bağımlılıkları (npm ci)"
cd "$MOBILE_DIR"
if [ ! -x node_modules/.bin/cap ] || [ ! -f node_modules/.package-lock.json ] || [ package-lock.json -nt node_modules/.package-lock.json ]; then
  log "(d) mobile/ bağımlılıkları kuruluyor (npm ci)"
  npm ci --no-audit --no-fund
else
  log "(d) mobile/ bağımlılıkları güncel"
fi
CURRENT_STEP="Capacitor eşitleme (cap sync android)"
info "npx cap sync android"
npx cap sync android
[ -f "$ANDROID_DIR/app/src/main/assets/public/index.html" ] || die "cap sync sonrası android/app/src/main/assets/public/index.html yok."

# ---------------------------------------------------------------- (e) Gradle
CURRENT_STEP="Gradle derlemesi"
if [ "$BUILD_TYPE" = release ]; then GRADLE_TASK=assembleRelease; else GRADLE_TASK=assembleDebug; fi
GRADLE_ARGS=(--no-daemon --console=plain)
if [ -n "${FA_VERSION_CODE:-}" ]; then
  GRADLE_ARGS+=("-PfaVersionCode=$FA_VERSION_CODE")
fi
if [ -n "${FA_GRADLE_ARGS:-}" ]; then
  read -r -a EXTRA_GRADLE_ARGS <<<"$FA_GRADLE_ARGS"
  GRADLE_ARGS+=("${EXTRA_GRADLE_ARGS[@]}")
fi
log "(e) ./gradlew $GRADLE_TASK ${GRADLE_ARGS[*]}"
cd "$ANDROID_DIR"
chmod +x ./gradlew
./gradlew "${GRADLE_ARGS[@]}" "$GRADLE_TASK"

APK_SRC="$ANDROID_DIR/app/build/outputs/apk/$BUILD_TYPE/app-$BUILD_TYPE.apk"
[ -f "$APK_SRC" ] || die "Gradle tamamlandı ama APK bulunamadı: $APK_SRC"

# ---------------------------------------------------------------- (f) dist + sha256
CURRENT_STEP="APK'yı dist/ dizinine kopyalama"
mkdir -p "$DIST_DIR"
APK_NAME="$APP_SLUG-$APP_VERSION-$BUILD_TYPE.apk"
APK_OUT="$DIST_DIR/$APK_NAME"
cp -f "$APK_SRC" "$APK_OUT"
if command -v sha256sum >/dev/null 2>&1; then
  (cd "$DIST_DIR" && sha256sum "$APK_NAME" > "$APK_NAME.sha256")
else
  (cd "$DIST_DIR" && shasum -a 256 "$APK_NAME" > "$APK_NAME.sha256")
fi
SHA256=$(cut -d' ' -f1 "$APK_OUT.sha256")

APKSIGNER=$(ls -1d "$ANDROID_HOME"/build-tools/*/apksigner 2>/dev/null | sort -V | tail -n1 || true)
if [ -n "$APKSIGNER" ]; then
  CURRENT_STEP="APK imza doğrulaması (apksigner verify)"
  CERT_SHA=$("$APKSIGNER" verify --print-certs "$APK_OUT" | sed -n -E 's/.*certificate SHA-256 digest: //p' | head -n1)
  info "İmza doğrulandı (sertifika SHA-256: ${CERT_SHA:-?})"
fi

ELAPSED=$(( $(date +%s) - START_TS ))
log "Tamamlandı ($((ELAPSED / 60)) dk $((ELAPSED % 60)) sn)"
info "APK    : $APK_OUT"
info "Boyut  : $(du -h "$APK_OUT" | cut -f1)"
info "SHA-256: $SHA256"
if [ "$BUILD_TYPE" = debug ]; then
  info "Not: debug anahtarıyla imzalı. Güncellemeler aynı anahtarla imzalanmalı (bkz. README 'İmzalama')."
fi
