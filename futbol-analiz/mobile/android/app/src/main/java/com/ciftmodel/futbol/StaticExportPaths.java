package com.ciftmodel.futbol;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * Next.js statik dışa aktarımında (output: "export") bir URL yolunun karşılığı olabilecek HTML dosyaları.
 *
 * <p>Capacitor'ın yerel sunucusu uzantısız her yol için kök {@code index.html}'i döndürür (SPA varsayımı).
 * Next.js ise her sayfayı ayrı bir dosyaya yazar: {@code trailingSlash: true} ile {@code /mac/ → mac/index.html},
 * aksi halde {@code /mac → mac.html}. Bu sınıf, tam sayfa yüklemelerinde (yenileme, {@code location.assign})
 * doğru dosyayı bulmak için aday yolları üretir. Android'e bağımlı değildir; birim testi vardır.
 */
final class StaticExportPaths {

    private StaticExportPaths() {}

    /**
     * @param path URL yolu (çözülmüş, ör. {@code /mac/}); sorgu dizgisi içermez
     * @return {@code public/} altındaki göreli aday dosyalar (öncelik sırasıyla); kök, dosya istekleri ve
     *     geçersiz yollar için boş liste
     */
    static List<String> candidates(String path) {
        if (path == null || path.isEmpty() || "/".equals(path)) {
            return Collections.emptyList();
        }
        String rel = path;
        while (rel.startsWith("/")) {
            rel = rel.substring(1);
        }
        boolean trailingSlash = rel.endsWith("/");
        while (rel.endsWith("/")) {
            rel = rel.substring(0, rel.length() - 1);
        }
        if (rel.isEmpty() || rel.contains("\\") || rel.contains("//")) {
            return Collections.emptyList();
        }
        String[] segments = rel.split("/");
        for (String segment : segments) {
            if (segment.isEmpty() || ".".equals(segment) || "..".equals(segment)) {
                return Collections.emptyList();
            }
        }
        if (segments[segments.length - 1].contains(".")) {
            return Collections.emptyList(); // dosya isteği (.js, .txt, .json …): Capacitor'ın varsayılan işleyişi
        }
        List<String> out = new ArrayList<>(2);
        out.add(rel + "/index.html");
        if (!trailingSlash) {
            out.add(rel + ".html");
        }
        return out;
    }
}
