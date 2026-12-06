package com.akillitahmin.app;

import android.app.Activity;
import android.content.Intent;
import android.content.SharedPreferences;
import android.net.Uri;
import android.os.Bundle;
import android.webkit.JavascriptInterface;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * Akıllı Tahmin — bilgisayarsız telefon uygulaması.
 *
 * Arayüz uygulamanın içindeki sayfalardır (assets/index.html, app.js, radar.js). Tahmin bülteni her gün bulutta
 * hesaplanıp GitHub'a konur; uygulama onu indirir. Canlı radar kullanıcının API-Football anahtarıyla doğrudan
 * API-Football'a istek gönderir. Ağ istekleri Java tarafında yapılır ve yalnızca iki adrese izin verilir.
 * API anahtarı yalnızca bu cihazda (uygulamaya özel ayarlarda) saklanır; JavaScript'e geri verilmez.
 */
public class MainActivity extends Activity {

    static final String HOME = "file:///android_asset/index.html";
    static final String HOST_BULLETIN = "raw.githubusercontent.com";
    static final String HOST_APIF = "v3.football.api-sports.io";
    static final int MAX_BODY = 8 * 1024 * 1024;

    private WebView web;
    private SharedPreferences secrets;
    private SharedPreferences cache;
    private final ExecutorService pool = Executors.newFixedThreadPool(3);

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        secrets = getSharedPreferences("gizli", MODE_PRIVATE);
        cache = getSharedPreferences("onbellek", MODE_PRIVATE);

        web = new WebView(this);
        setContentView(web);
        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setAllowFileAccess(false);  // android_asset yine de açılır; diğer dosyalar kapalı
        s.setAllowContentAccess(false);
        s.setSupportMultipleWindows(false);
        s.setTextZoom(100);
        web.addJavascriptInterface(new Bridge(), "AkilliTahminApp");
        web.setWebViewClient(new WebViewClient() {
            @Override
            public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                Uri uri = request.getUrl();
                if (uri.toString().startsWith("file:///android_asset/")) {
                    return false;
                }
                openExternal(uri);
                return true;
            }
        });
        if (savedInstanceState == null || web.restoreState(savedInstanceState) == null) {
            web.loadUrl(HOME);
        }
    }

    @Override
    protected void onSaveInstanceState(Bundle outState) {
        super.onSaveInstanceState(outState);
        web.saveState(outState);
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

    private void openExternal(Uri uri) {
        try {
            if ("https".equals(uri.getScheme())) {
                startActivity(new Intent(Intent.ACTION_VIEW, uri));
            }
        } catch (Exception ignored) {
            // açacak uygulama yok
        }
    }

    private void deliver(String id, int status, int remaining, String body) {
        String js = "window.__onHttp && window.__onHttp(" + JSONObject.quote(id) + "," + status + "," + remaining
                + "," + JSONObject.quote(body == null ? "" : body) + ")";
        runOnUiThread(() -> web.evaluateJavascript(js, null));
    }

    private void fetch(String url, String id) {
        HttpURLConnection c = null;
        try {
            URL u = new URL(url);
            String host = u.getHost();
            if (!"https".equals(u.getProtocol()) || !(HOST_BULLETIN.equals(host) || HOST_APIF.equals(host))) {
                deliver(id, 0, -1, "");
                return;
            }
            c = (HttpURLConnection) u.openConnection();
            c.setConnectTimeout(15000);
            c.setReadTimeout(30000);
            c.setRequestProperty("Accept", "application/json");
            if (HOST_APIF.equals(host)) {
                String key = secrets.getString("apif_key", "");
                if (key.isEmpty()) {
                    deliver(id, 0, -1, "");
                    return;
                }
                c.setRequestProperty("x-apisports-key", key);
            }
            int status = c.getResponseCode();
            int remaining = -1;
            try {
                String r = c.getHeaderField("x-ratelimit-requests-remaining");
                if (r != null) {
                    remaining = Integer.parseInt(r.trim());
                }
            } catch (NumberFormatException ignored) {
                remaining = -1;
            }
            InputStream in = status >= 400 ? c.getErrorStream() : c.getInputStream();
            String body = "";
            if (in != null) {
                try (InputStream is = in) {
                    ByteArrayOutputStream out = new ByteArrayOutputStream();
                    byte[] buf = new byte[16384];
                    int n;
                    while ((n = is.read(buf)) > 0 && out.size() < MAX_BODY) {
                        out.write(buf, 0, n);
                    }
                    body = new String(out.toByteArray(), StandardCharsets.UTF_8);
                }
            }
            deliver(id, status, remaining, body);
        } catch (Exception e) {
            deliver(id, 0, -1, "");
        } finally {
            if (c != null) {
                c.disconnect();
            }
        }
    }

    /** Sayfalardaki JavaScript'in çağırabildiği yöntemler (window.AkilliTahminApp). */
    private class Bridge {
        @JavascriptInterface
        public void get(String url, String id) {
            pool.execute(() -> fetch(url, id));
        }

        @JavascriptInterface
        public void setApiKey(String key) {
            String k = key == null ? "" : key.trim();
            if (k.isEmpty()) {
                secrets.edit().remove("apif_key").apply();
            } else if (k.matches("[A-Za-z0-9]{16,64}")) {
                secrets.edit().putString("apif_key", k).apply();
            }
        }

        @JavascriptInterface
        public boolean hasApiKey() {
            return !secrets.getString("apif_key", "").isEmpty();
        }

        @JavascriptInterface
        public String cacheGet(String key) {
            return cache.getString(key, null);
        }

        @JavascriptInterface
        public void cacheSet(String key, String value) {
            cache.edit().putString(key, value).apply();
        }

        @JavascriptInterface
        public String version() {
            return "2.0";
        }
    }
}
