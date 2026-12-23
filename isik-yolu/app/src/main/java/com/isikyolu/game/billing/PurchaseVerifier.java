package com.isikyolu.game.billing;

import java.nio.charset.StandardCharsets;
import java.security.KeyFactory;
import java.security.PublicKey;
import java.security.Signature;
import java.security.spec.X509EncodedKeySpec;
import java.util.Base64;

/**
 * Satın alma imzasını uygulamanın Play lisans anahtarıyla doğrular (Play Console > Para kazanma kurulumu >
 * Lisanslama: "Base64 kodlu RSA ortak anahtarı"). Anahtar verilmemişse doğrulama atlanır.
 * Sunucusuz bir oyunda bu, sahte satın alma verilerine karşı temel bir korumadır.
 */
public final class PurchaseVerifier {
    private PurchaseVerifier() {}

    /** Anahtar boşsa true (doğrulama kapalı); anahtar varsa imza geçerliyse true. */
    public static boolean verify(String base64PublicKey, String signedData, String signature) {
        if (base64PublicKey == null || base64PublicKey.trim().isEmpty()) return true;
        if (signedData == null || signature == null || signature.isEmpty()) return false;
        try {
            byte[] key = Base64.getDecoder().decode(base64PublicKey.trim());
            PublicKey pk = KeyFactory.getInstance("RSA").generatePublic(new X509EncodedKeySpec(key));
            Signature s = Signature.getInstance("SHA1withRSA");
            s.initVerify(pk);
            s.update(signedData.getBytes(StandardCharsets.UTF_8));
            return s.verify(Base64.getDecoder().decode(signature));
        } catch (Exception e) {
            return false;
        }
    }
}
