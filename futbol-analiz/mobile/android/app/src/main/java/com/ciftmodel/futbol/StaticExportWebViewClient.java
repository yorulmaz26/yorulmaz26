package com.ciftmodel.futbol;

import android.content.res.AssetManager;
import android.net.Uri;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebView;
import com.getcapacitor.Bridge;
import com.getcapacitor.BridgeWebViewClient;
import java.io.IOException;
import java.io.InputStream;
import java.util.HashMap;
import java.util.Map;

/**
 * Uygulama kökenindeki (https://localhost) uzantısız GET isteklerini, varsa Next.js'in o yol için ürettiği
 * HTML dosyasına yönlendirir; yoksa Capacitor'ın varsayılan davranışı (kök index.html) sürer.
 */
class StaticExportWebViewClient extends BridgeWebViewClient {

    private static final String ASSET_ROOT = "public/";

    private final Bridge bridge;
    private final AssetManager assets;

    StaticExportWebViewClient(Bridge bridge) {
        super(bridge);
        this.bridge = bridge;
        this.assets = bridge.getContext().getAssets();
    }

    @Override
    public WebResourceResponse shouldInterceptRequest(WebView view, WebResourceRequest request) {
        WebResourceResponse page = pageFor(request);
        return page != null ? page : super.shouldInterceptRequest(view, request);
    }

    private WebResourceResponse pageFor(WebResourceRequest request) {
        if (!"GET".equalsIgnoreCase(request.getMethod())) {
            return null;
        }
        Uri url = request.getUrl();
        if (url == null || !bridge.getScheme().equalsIgnoreCase(url.getScheme()) || !bridge.getHost().equalsIgnoreCase(url.getHost())) {
            return null;
        }
        for (String candidate : StaticExportPaths.candidates(url.getPath())) {
            InputStream stream;
            try {
                stream = assets.open(ASSET_ROOT + candidate);
            } catch (IOException notFound) {
                continue;
            }
            Map<String, String> headers = new HashMap<>();
            headers.put("Cache-Control", "no-cache");
            InputStream body = bridge.getLocalServer().getJavaScriptInjectedStream(stream);
            return new WebResourceResponse("text/html", "utf-8", 200, "OK", headers, body);
        }
        return null;
    }
}
