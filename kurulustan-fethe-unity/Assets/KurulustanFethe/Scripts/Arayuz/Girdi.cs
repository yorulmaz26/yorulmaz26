// =====================================================================================
//  Girdi.cs
//  ---------------------------------------------------------------------------------
//  Klavye kısayolları (Esc, Enter, 1-4 şık tuşları, D geliştirici modu ...) için ortak yer.
//
//  Unity'de iki ayrı "girdi sistemi" vardır:
//     * Eski sistem (Input Manager)     → Input.GetKeyDown(KeyCode.Escape)
//     * Yeni sistem (Input System paketi) → Keyboard.current.escapeKey.wasPressedThisFrame
//  Unity 6 ile açılan yeni projelerde çoğunlukla YENİ sistem açıktır; eski projelerde eski.
//  Proje ayarına göre Unity şu "derleme sembollerini" tanımlar:
//     ENABLE_LEGACY_INPUT_MANAGER  ve/veya  ENABLE_INPUT_SYSTEM
//  "#if" satırları, yalnızca o sistem açıksa ilgili kodun derlenmesini sağlar. Böylece kod
//  her iki ayarda da hatasız derlenir.
//
//  Android'de telefonun "Geri" tuşu Unity'ye Escape tuşu olarak gelir.
// =====================================================================================
using UnityEngine;

namespace KurulustanFethe
{
    public enum Tus { Esc, Enter, Bir, Iki, Uc, Dort, D, N }

    public static class Girdi
    {
        /// <summary>Tuşa bu karede basıldı mı?</summary>
        public static bool Basildi(Tus t)
        {
#if ENABLE_LEGACY_INPUT_MANAGER
            switch (t)
            {
                case Tus.Esc: return Input.GetKeyDown(KeyCode.Escape);
                case Tus.Enter: return Input.GetKeyDown(KeyCode.Return) || Input.GetKeyDown(KeyCode.KeypadEnter);
                case Tus.Bir: return Input.GetKeyDown(KeyCode.Alpha1) || Input.GetKeyDown(KeyCode.Keypad1);
                case Tus.Iki: return Input.GetKeyDown(KeyCode.Alpha2) || Input.GetKeyDown(KeyCode.Keypad2);
                case Tus.Uc: return Input.GetKeyDown(KeyCode.Alpha3) || Input.GetKeyDown(KeyCode.Keypad3);
                case Tus.Dort: return Input.GetKeyDown(KeyCode.Alpha4) || Input.GetKeyDown(KeyCode.Keypad4);
                case Tus.D: return Input.GetKeyDown(KeyCode.D);
                case Tus.N: return Input.GetKeyDown(KeyCode.N);
            }
            return false;
#elif ENABLE_INPUT_SYSTEM
            var k = UnityEngine.InputSystem.Keyboard.current;
            if (k == null) return false;
            switch (t)
            {
                case Tus.Esc: return k.escapeKey.wasPressedThisFrame;
                case Tus.Enter: return k.enterKey.wasPressedThisFrame || k.numpadEnterKey.wasPressedThisFrame;
                case Tus.Bir: return k.digit1Key.wasPressedThisFrame || k.numpad1Key.wasPressedThisFrame;
                case Tus.Iki: return k.digit2Key.wasPressedThisFrame || k.numpad2Key.wasPressedThisFrame;
                case Tus.Uc: return k.digit3Key.wasPressedThisFrame || k.numpad3Key.wasPressedThisFrame;
                case Tus.Dort: return k.digit4Key.wasPressedThisFrame || k.numpad4Key.wasPressedThisFrame;
                case Tus.D: return k.dKey.wasPressedThisFrame;
                case Tus.N: return k.nKey.wasPressedThisFrame;
            }
            return false;
#else
            return false;
#endif
        }

        /// <summary>1-4 rakam tuşlarından hangisine basıldı? (yoksa -1). Şık seçmek için.</summary>
        public static int RakamTusu()
        {
            if (Basildi(Tus.Bir)) return 0;
            if (Basildi(Tus.Iki)) return 1;
            if (Basildi(Tus.Uc)) return 2;
            if (Basildi(Tus.Dort)) return 3;
            return -1;
        }

        /// <summary>Şu an bir yazı kutusuna yazı yazılıyor mu? (O sırada kısayollar çalışmasın.)</summary>
        public static bool YaziYaziliyor()
        {
            var es = UnityEngine.EventSystems.EventSystem.current;
            if (es == null || es.currentSelectedGameObject == null) return false;
            var alan = es.currentSelectedGameObject.GetComponent<UnityEngine.UI.InputField>();
            return alan != null && alan.isFocused;
        }
    }
}
