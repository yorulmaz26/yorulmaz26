package com.magiclumos.phantrail.core;

/** Dünya olaylarını (ses, titreşim, parçacık) arayüze iletir. Tahsis yapmaz. */
public interface GameEvents {
    int DIAMOND = 1;
    int HIT = 2;
    int SHADOW_SPAWN = 3;
    int DODGE = 4;
    int DEATH = 5;
    int WIN = 6;
    int POWERUP = 7;       // GameWorld.lastPowerup türü
    int SHIELD_BREAK = 8;
    int STAGE = 9;         // GameWorld.stage yeni aşama
    int COMBO = 10;        // çarpan arttı
    int STAR = 11;         // bölüm yıldızı toplandı
    int LEVEL_STAGE = 12;  // bölümde 2. aşamaya geçildi
    int THEME = 13;        // sonsuz mod: yeni harita (GameWorld.theme)
    int EXTRA_HIT = 14;    // kalkan 1 dk korundu: +1 çarpma hakkı
    int FEAST_START = 15;  // gölge avı başladı
    int SHADOW_EATEN = 16; // gölge yendi (GameWorld.feastEaten)
    int FEAST_END = 17;    // av bitti, gölgeler birer birer döner

    void onEvent(int type, float x, float y);
}
