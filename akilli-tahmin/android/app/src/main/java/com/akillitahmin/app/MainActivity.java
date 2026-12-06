package com.akillitahmin.app;

import android.Manifest;
import android.app.Activity;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.net.ConnectivityManager;
import android.net.LinkAddress;
import android.net.LinkProperties;
import android.net.Network;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.webkit.CookieManager;
import android.webkit.JavascriptInterface;
import android.webkit.WebResourceError;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.FrameLayout;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.net.Inet4Address;
import java.net.InetAddress;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.regex.Pattern;

/**
 * Akıllı Tahmin Android uygulaması.
 *
 * Tahminleri bilgisayardaki Akıllı Tahmin programı hesaplar; uygulama aynı Wi-Fi ağındaki bu programın web
 * arayüzünü açar. İlk açılışta bilgisayarı ağda arar (port 8000, /api/v1/pair/ping) ve bilgisayarda yazan 6
 * haneli eşleştirme kodunu ister. Radar bildirimleri sayfadaki JavaScript'ten "AkilliTahminApp.notify" ile
 * telefonun bildirimlerine aktarılır.
 */
public class MainActivity extends Activity {

    static final String PREFS = "ayarlar";
    static final String KEY_HOST = "host";
    static final String KEY_CODE = "code";
    static final String CHANNEL = "radar";
    static final int DEFAULT_PORT = 8000;
    static final String SETUP_URL = "file:///android_asset/kurulum.html";
    static final String OFFLINE_URL = "file:///android_asset/baglanti.html";
    static final Pattern HOST_RE = Pattern.compile("^[A-Za-z0-9.\\-]{1,253}(:[0-9]{1,5})?$");
    static final Pattern CODE_RE = Pattern.compile("^[0-9]{6}$");

    private WebView web;
    private SharedPreferences prefs;
    private final ExecutorService pool = Executors.newCachedThreadPool();

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        prefs = getSharedPreferences(PREFS, MODE_PRIVATE);
        createChannel();

        // Kenar boşlukları sistemce yönetilir (Android 15'te temadaki windowOptOutEdgeToEdgeEnforcement ile);
        // klavye açıldığında pencere yeniden boyutlanır (adjustResize).
        FrameLayout root = new FrameLayout(this);
        web = new WebView(this);
        root.addView(web, new FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT));
        setContentView(root);

        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setAllowFileAccess(true);  // yalnızca kendi kurulum sayfalarımız (android_asset)
        s.setAllowContentAccess(false);
        s.setSupportMultipleWindows(false);
        s.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);
        s.setTextZoom(100);
        CookieManager.getInstance().setAcceptCookie(true);
        web.addJavascriptInterface(new Bridge(), "AkilliTahminApp");
        web.setWebViewClient(new Client());

        if (savedInstanceState != null && web.restoreState(savedInstanceState) != null) {
            return;
        }
        start(null);
    }

    @Override
    protected void onSaveInstanceState(Bundle outState) {
        super.onSaveInstanceState(outState);
        web.saveState(outState);
    }

    @Override
    protected void onPause() {
        super.onPause();
        CookieManager.getInstance().flush();
    }

    @Override
    protected void onDestroy() {
        pool.shutdownNow();
        web.destroy();
        super.onDestroy();
    }

    @Override
    @SuppressWarnings("deprecation")
    public void onBackPressed() {
        if (web.canGoBack()) {
            web.goBack();
        } else {
            super.onBackPressed();
        }
    }

    // ───────────────────────── gezinme ─────────────────────────

    private String host() {
        return prefs.getString(KEY_HOST, null);
    }

    private void start(String setupMessage) {
        String host = host();
        String code = prefs.getString(KEY_CODE, null);
        if (host == null || code == null) {
            showSetup(setupMessage);
        } else {
            web.loadUrl("http://" + host + "/eslestir?kod=" + code);
        }
    }

    private void showSetup(String message) {
        String url = SETUP_URL;
        if (message != null) {
            url += "#" + Uri.encode(message);
        }
        web.loadUrl(url);
    }

    private boolean isOwnUrl(Uri uri) {
        if (uri == null) {
            return false;
        }
        String url = uri.toString();
        if (url.startsWith("file:///android_asset/")) {
            return true;
        }
        String host = host();
        if (host == null || !"http".equals(uri.getScheme())) {
            return false;
        }
        String auth = uri.getEncodedAuthority();
        return host.equalsIgnoreCase(auth);
    }

    private class Client extends WebViewClient {
        @Override
        public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
            Uri uri = request.getUrl();
            if (isOwnUrl(uri)) {
                return false;
            }
            try {  // dış bağlantılar (ör. veri kaynağı) telefonun tarayıcısında açılır
                startActivity(new Intent(Intent.ACTION_VIEW, uri));
            } catch (Exception ignored) {
                // açacak uygulama yok
            }
            return true;
        }

        @Override
        public void onReceivedError(WebView view, WebResourceRequest request, WebResourceError error) {
            if (request.isForMainFrame() && !request.getUrl().toString().startsWith("file:")) {
                view.loadUrl(OFFLINE_URL + "#" + Uri.encode(host() == null ? "" : host()));
            }
        }

        @Override
        public void onReceivedHttpError(WebView view, WebResourceRequest request, WebResourceResponse response) {
            int status = response.getStatusCode();
            if (!request.isForMainFrame()) {
                return;
            }
            if (status == 401 || status == 403) {
                prefs.edit().remove(KEY_CODE).apply();
                showSetup("Eşleştirme kodu geçersiz veya değişmiş. Bilgisayarda yazan kodu girin.");
            } else if (status == 429) {
                prefs.edit().remove(KEY_CODE).apply();
                showSetup("Çok fazla yanlış deneme yapıldı. 10 dakika sonra yeniden deneyin.");
            }
        }
    }

    // ───────────────────────── bildirimler ─────────────────────────

    private void createChannel() {
        NotificationChannel ch = new NotificationChannel(CHANNEL, getString(R.string.channel_radar),
                NotificationManager.IMPORTANCE_HIGH);
        ch.setDescription(getString(R.string.channel_radar_desc));
        getSystemService(NotificationManager.class).createNotificationChannel(ch);
    }

    private boolean notificationsAllowed() {
        return Build.VERSION.SDK_INT < 33
                || checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED;
    }

    private void postNotification(String title, String body, String tag) {
        if (!notificationsAllowed()) {
            return;
        }
        Intent open = new Intent(this, MainActivity.class).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP);
        PendingIntent pi = PendingIntent.getActivity(this, 0, open,
                PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
        Notification n = new Notification.Builder(this, CHANNEL)
                .setSmallIcon(R.drawable.ic_notification)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(new Notification.BigTextStyle().bigText(body))
                .setAutoCancel(true)
                .setContentIntent(pi)
                .build();
        getSystemService(NotificationManager.class).notify(tag == null ? 0 : tag.hashCode(), n);
    }

    // ───────────────────────── ağda bilgisayarı bulma ─────────────────────────

    /** Telefonun Wi-Fi IPv4 adresi ve önek uzunluğu (bulunamazsa null). */
    private LinkAddress wifiAddress() {
        ConnectivityManager cm = getSystemService(ConnectivityManager.class);
        Network net = cm.getActiveNetwork();
        if (net == null) {
            return null;
        }
        LinkProperties lp = cm.getLinkProperties(net);
        if (lp == null) {
            return null;
        }
        for (LinkAddress la : lp.getLinkAddresses()) {
            InetAddress a = la.getAddress();
            if (a instanceof Inet4Address && a.isSiteLocalAddress()) {
                return la;
            }
        }
        return null;
    }

    private static boolean ping(String host) {
        HttpURLConnection c = null;
        try {
            c = (HttpURLConnection) new URL("http://" + host + "/api/v1/pair/ping").openConnection();
            c.setConnectTimeout(700);
            c.setReadTimeout(1500);
            if (c.getResponseCode() != 200) {
                return false;
            }
            try (InputStream in = c.getInputStream()) {
                ByteArrayOutputStream out = new ByteArrayOutputStream();
                byte[] buf = new byte[512];
                int n;
                while ((n = in.read(buf)) > 0 && out.size() < 4096) {
                    out.write(buf, 0, n);
                }
                return out.toString("UTF-8").contains("akilli-tahmin");
            }
        } catch (Exception e) {
            return false;
        } finally {
            if (c != null) {
                c.disconnect();
            }
        }
    }

    private List<String> scan() {
        LinkAddress la = wifiAddress();
        List<String> found = Collections.synchronizedList(new ArrayList<>());
        if (la == null) {
            return found;
        }
        byte[] b = la.getAddress().getAddress();
        String prefix = (b[0] & 0xff) + "." + (b[1] & 0xff) + "." + (b[2] & 0xff) + ".";
        int own = b[3] & 0xff;
        ExecutorService scanPool = Executors.newFixedThreadPool(48);
        for (int i = 1; i <= 254; i++) {
            if (i == own) {
                continue;
            }
            final String host = prefix + i + ":" + DEFAULT_PORT;
            scanPool.execute(() -> {
                if (ping(host)) {
                    found.add(host);
                }
            });
        }
        scanPool.shutdown();
        try {
            scanPool.awaitTermination(20, TimeUnit.SECONDS);
        } catch (InterruptedException ignored) {
            Thread.currentThread().interrupt();
        }
        scanPool.shutdownNow();
        Collections.sort(found);
        return found;
    }

    private void sendToPage(String fn, Object arg) {
        String js = "window." + fn + " && window." + fn + "(" + JSONObject.quote(String.valueOf(arg)) + ")";
        runOnUiThread(() -> web.evaluateJavascript(js, null));
    }

    private static String normalizeHost(String raw) {
        if (raw == null) {
            return null;
        }
        String h = raw.trim().replaceFirst("^https?://", "").replaceAll("/+$", "");
        if (!HOST_RE.matcher(h).matches()) {
            return null;
        }
        if (!h.contains(":")) {
            h = h + ":" + DEFAULT_PORT;
        }
        return h;
    }

    // ───────────────────────── sayfa köprüsü ─────────────────────────

    /** Sayfalardaki JavaScript'in çağırabildiği yöntemler (window.AkilliTahminApp). */
    private class Bridge {
        @JavascriptInterface
        public void notify(String title, String body, String tag) {
            postNotification(title, body, tag);
        }

        @JavascriptInterface
        public void requestPermission() {
            if (Build.VERSION.SDK_INT >= 33 && !notificationsAllowed()) {
                runOnUiThread(() -> requestPermissions(new String[]{Manifest.permission.POST_NOTIFICATIONS}, 1));
            }
        }

        @JavascriptInterface
        public boolean notificationsEnabled() {
            return notificationsAllowed();
        }

        @JavascriptInterface
        public String savedHost() {
            String h = host();
            return h == null ? "" : h;
        }

        @JavascriptInterface
        public String version() {
            return "1.0";
        }

        @JavascriptInterface
        public void discover() {
            pool.execute(() -> {
                JSONArray arr = new JSONArray();
                for (String h : scan()) {
                    arr.put(h);
                }
                sendToPage("onDiscover", arr.toString());
            });
        }

        @JavascriptInterface
        public void connect(String rawHost, String rawCode) {
            String host = normalizeHost(rawHost);
            String code = rawCode == null ? "" : rawCode.trim();
            if (host == null) {
                sendToPage("onConnectError", "Bilgisayar adresi geçersiz. Örnek: 192.168.1.35");
                return;
            }
            if (!CODE_RE.matcher(code).matches()) {
                sendToPage("onConnectError", "Eşleştirme kodu 6 rakam olmalı.");
                return;
            }
            pool.execute(() -> {
                if (!ping(host)) {
                    sendToPage("onConnectError", "Bu adreste Akıllı Tahmin bulunamadı. Bilgisayarda baslat açık mı, "
                            + "telefon aynı Wi-Fi'da mı?");
                    return;
                }
                prefs.edit().putString(KEY_HOST, host).putString(KEY_CODE, code).apply();
                runOnUiThread(() -> {
                    start(null);
                    if (Build.VERSION.SDK_INT >= 33 && !notificationsAllowed()) {  // radar bildirimleri için
                        requestPermissions(new String[]{Manifest.permission.POST_NOTIFICATIONS}, 1);
                    }
                });
            });
        }

        @JavascriptInterface
        public void retry() {
            runOnUiThread(() -> start(null));
        }

        @JavascriptInterface
        public void forget() {
            prefs.edit().remove(KEY_CODE).apply();
            runOnUiThread(() -> showSetup(null));
        }
    }
}
