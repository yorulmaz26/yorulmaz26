// =====================================================================================
//  GorselAyarlari.cs   (yalnızca Unity EDİTÖRÜNDE çalışır, oyuna dahil edilmez)
//  ---------------------------------------------------------------------------------
//  "Editor" adlı klasördeki kodlar oyunun kendisine girmez; Unity editörünü özelleştirir.
//
//  Bu dosya bir AssetPostprocessor'dır: Unity bir görseli içe aktarırken (import) bizim
//  OnPreprocessTexture fonksiyonumuzu çağırır. Burada KurulustanFethe klasöründeki bütün
//  görseller için şu ayarları yaparız:
//     * Doku türü "Sprite (2D and UI)"   → arayüzde kullanılabilsin
//     * Mipmap kapalı                    → arayüzde bulanıklık olmasın
//     * En büyük boyut 4096              → 1536x1024 haritalar ve 4011 px ordu şeridi küçülmesin
//     * NPOT (2'nin kuvveti olmayan boyut) ölçekleme yok → görsel oranı bozulmasın
//     * Sıkıştırma "yüksek kalite"
//
//  Ayrıca üst menüye "Kuruluştan Fethe → Görselleri Yeniden Ayarla" komutu eklenir.
//  Proje ilk kopyalandığında görseller bu kod derlenmeden ÖNCE içe aktarılmış olabilir;
//  o zaman bu komut bir kez çalıştırılır (README'de anlatıldı).
// =====================================================================================
using UnityEditor;
using UnityEngine;

namespace KurulustanFethe.Editor
{
    public class GorselAyarlari : AssetPostprocessor
    {
        const string KLASOR = "Assets/KurulustanFethe/Resources";

        void OnPreprocessTexture()
        {
            if (!assetPath.Replace('\\', '/').StartsWith(KLASOR)) return;
            var ti = (TextureImporter)assetImporter;
            ti.textureType = TextureImporterType.Sprite;
            ti.spriteImportMode = SpriteImportMode.Single;
            ti.mipmapEnabled = false;
            ti.npotScale = TextureImporterNPOTScale.None;
            ti.maxTextureSize = 4096;
            ti.alphaIsTransparency = true;
            ti.wrapMode = TextureWrapMode.Clamp;
            ti.filterMode = FilterMode.Bilinear;
            ti.textureCompression = TextureImporterCompression.CompressedHQ;
            // Kodda Texture2D'den Sprite üretildiği için dokunun okunabilir olmasına gerek yok.
            ti.isReadable = false;
        }

        [MenuItem("Kuruluştan Fethe/Görselleri Yeniden Ayarla")]
        static void HepsiniYenidenAktar()
        {
            var guidler = AssetDatabase.FindAssets("t:Texture2D", new[] { KLASOR });
            int n = 0;
            AssetDatabase.StartAssetEditing(); // toplu işlem: her dosyada ayrı ayrı yenileme yapma
            try
            {
                foreach (var g in guidler)
                {
                    var yol = AssetDatabase.GUIDToAssetPath(g);
                    AssetDatabase.ImportAsset(yol, ImportAssetOptions.ForceUpdate);
                    n++;
                }
            }
            finally { AssetDatabase.StopAssetEditing(); }
            Debug.Log("Kuruluştan Fethe: " + n + " görsel yeniden ayarlandı.");
        }
    }
}
