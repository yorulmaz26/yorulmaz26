package com.ciftmodel.futbol;

import android.os.Bundle;
import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        // Next.js statik çıktısındaki alt sayfalar (ör. /mac/ → mac/index.html) tam sayfa yüklemede de
        // doğru dosyadan açılsın; Capacitor varsayılanı uzantısız her yola kök index.html döndürür.
        if (bridge != null) {
            bridge.setWebViewClient(new StaticExportWebViewClient(bridge));
        }
    }
}
