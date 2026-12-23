package com.isikyolu.game.ads;

import android.app.Activity;
import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.view.View;

import androidx.annotation.NonNull;

import com.google.android.gms.ads.AdError;
import com.google.android.gms.ads.AdListener;
import com.google.android.gms.ads.AdRequest;
import com.google.android.gms.ads.AdSize;
import com.google.android.gms.ads.AdView;
import com.google.android.gms.ads.FullScreenContentCallback;
import com.google.android.gms.ads.LoadAdError;
import com.google.android.gms.ads.MobileAds;
import com.google.android.gms.ads.RequestConfiguration;
import com.google.android.gms.ads.interstitial.InterstitialAd;
import com.google.android.gms.ads.interstitial.InterstitialAdLoadCallback;
import com.google.android.gms.ads.rewarded.RewardedAd;
import com.google.android.gms.ads.rewarded.RewardedAdLoadCallback;
import com.google.android.ump.ConsentInformation;
import com.google.android.ump.ConsentRequestParameters;
import com.google.android.ump.UserMessagingPlatform;
import com.isikyolu.game.BuildConfig;

import java.util.ArrayList;
import java.util.List;
import java.util.function.Consumer;

/**
 * Google AdMob: uyarlanabilir banner, geçiş (resim) reklamı ve ödüllü video.
 * Önce Google UMP ile kullanıcı izni alınır (AB/İngiltere'de form gösterilir); izin yoksa reklam istenmez.
 * Reklam içeriği "PG" ile sınırlıdır (her yaşa uygun bulmaca oyunu).
 */
public final class AdMobProvider implements AdProvider {
    private static final long RETRY_MIN_MS = 20_000, RETRY_MAX_MS = 5 * 60_000;

    private final Handler main = new Handler(Looper.getMainLooper());
    private Context app;
    private ConsentInformation consent;
    private boolean initStarted, ready, fullscreen, consentInFlight;
    private long lastConsentRequest;
    private Runnable onAvailability = () -> { };
    /** Banner durumu: yüklendi mi, duraklatıldı mı, bekleyen yeniden deneme. */
    private static final class BannerState {
        boolean loaded, paused, retryDue;
        long backoff = RETRY_MIN_MS;
        Runnable retry;
    }

    private final java.util.Map<AdView, BannerState> banners = new java.util.HashMap<>();
    private final List<AdView> pending = new ArrayList<>();

    private InterstitialAd interstitial;
    private RewardedAd rewarded;
    private boolean loadingInterstitial, loadingRewarded;
    /** Reklamsız sürüm alındıysa geçiş reklamı hiç istenmez (gösterilmeyecek reklam yüklenmesin). */
    private boolean interstitialsWanted = true;
    private long retryInterstitial = RETRY_MIN_MS, retryRewarded = RETRY_MIN_MS;

    @Override public void setOnAvailabilityChanged(Runnable r) { onAvailability = r == null ? () -> { } : r; }

    @Override public void start(Activity a) {
        if (app == null) {
            app = a.getApplicationContext();
            consent = UserMessagingPlatform.getConsentInformation(a);
            // daha önce izin verildiyse beklemeden başla
            if (consent.canRequestAds()) initSdk();
        }
        requestConsent(a);
    }

    /** Google'ın önerisi: izin bilgisi her açılışta güncellenir; başarısızsa (çevrimdışı) sonra yeniden denenir. */
    private void requestConsent(Activity a) {
        if (consentInFlight) return;
        consentInFlight = true;
        lastConsentRequest = android.os.SystemClock.elapsedRealtime();
        ConsentRequestParameters params = new ConsentRequestParameters.Builder().build();
        consent.requestConsentInfoUpdate(a, params,
                () -> UserMessagingPlatform.loadAndShowConsentFormIfRequired(a, err -> {
                    consentInFlight = false;
                    if (consent.canRequestAds()) initSdk();
                }),
                err -> {
                    consentInFlight = false;
                    if (consent.canRequestAds()) initSdk();
                });
    }

    @Override public void retryConsent(Activity a) {
        if (app == null || initStarted || consentInFlight) return;
        if (android.os.SystemClock.elapsedRealtime() - lastConsentRequest < 30_000) return;
        requestConsent(a);
    }

    private void initSdk() {
        if (initStarted) return;
        initStarted = true;
        MobileAds.setRequestConfiguration(new RequestConfiguration.Builder()
                .setMaxAdContentRating(RequestConfiguration.MAX_AD_CONTENT_RATING_PG)
                .build());
        // Google'ın önerisi: başlatma ana iş parçacığının dışında
        new Thread(() -> MobileAds.initialize(app, status -> main.post(this::onReady)), "reklam-baslat").start();
    }

    private void onReady() {
        ready = true;
        for (AdView v : pending) v.loadAd(new AdRequest.Builder().build());
        pending.clear();
        loadInterstitial();
        loadRewarded();
    }

    // ---------- banner ----------

    @Override public View createBanner(Activity a, int widthDp, Runnable onReady, Runnable onGone) {
        AdView v = new AdView(a);
        v.setAdUnitId(BuildConfig.AD_BANNER);
        v.setAdSize(AdSize.getLargeAnchoredAdaptiveBannerAdSize(a, widthDp));
        BannerState st = new BannerState();
        banners.put(v, st);
        v.setAdListener(new AdListener() {
            @Override public void onAdLoaded() { st.loaded = true; st.backoff = RETRY_MIN_MS; onReady.run(); }

            @Override public void onAdFailedToLoad(@NonNull LoadAdError e) {
                // yüklü banner'ın yenilemesi başarısızsa eski reklam görünmeye devam eder: gizleme (ekran sıçramasın)
                if (st.loaded) return;
                onGone.run();
                // hiç yüklenemediyse (ör. çevrimdışı) artan aralıklarla yeniden dene; duraklatılmışken istek yok
                st.retry = () -> {
                    st.retry = null;
                    if (st.paused) { st.retryDue = true; return; }
                    v.loadAd(new AdRequest.Builder().build());
                };
                main.postDelayed(st.retry, st.backoff);
                st.backoff = Math.min(RETRY_MAX_MS, st.backoff * 2);
            }
        });
        if (ready) v.loadAd(new AdRequest.Builder().build());
        else pending.add(v);
        return v;
    }

    @Override public void destroyBanner(View banner) {
        if (!(banner instanceof AdView)) return;
        pending.remove(banner);
        BannerState st = banners.remove(banner);
        if (st != null && st.retry != null) main.removeCallbacks(st.retry);
        ((AdView) banner).destroy();
    }

    @Override public void pause(View banner) {
        if (!(banner instanceof AdView)) return;
        ((AdView) banner).pause();
        BannerState st = banners.get(banner);
        if (st != null) st.paused = true;
    }

    @Override public void resume(View banner) {
        if (!(banner instanceof AdView)) return;
        ((AdView) banner).resume();
        BannerState st = banners.get(banner);
        if (st == null) return;
        st.paused = false;
        if (st.retryDue) { st.retryDue = false; if (ready) ((AdView) banner).loadAd(new AdRequest.Builder().build()); }
    }

    // ---------- geçiş reklamı ----------

    @Override public void setInterstitialsWanted(boolean wanted) {
        interstitialsWanted = wanted;
        if (!wanted) interstitial = null;
        else loadInterstitial();
    }

    private void loadInterstitial() {
        if (!ready || !interstitialsWanted || loadingInterstitial || interstitial != null) return;
        loadingInterstitial = true;
        InterstitialAd.load(app, BuildConfig.AD_INTERSTITIAL, new AdRequest.Builder().build(), new InterstitialAdLoadCallback() {
            @Override public void onAdLoaded(@NonNull InterstitialAd ad) {
                loadingInterstitial = false;
                if (!interstitialsWanted) return; // bu arada reklamsız sürüm alındı
                interstitial = ad;
                retryInterstitial = RETRY_MIN_MS;
            }

            @Override public void onAdFailedToLoad(@NonNull LoadAdError e) {
                loadingInterstitial = false;
                main.postDelayed(AdMobProvider.this::loadInterstitial, retryInterstitial);
                retryInterstitial = Math.min(RETRY_MAX_MS, retryInterstitial * 2);
            }
        });
    }

    @Override public boolean interstitialReady() { return interstitial != null; }

    @Override public void showInterstitial(Activity a, Runnable onShown, Runnable onClosed) {
        InterstitialAd ad = interstitial;
        if (ad == null) { onClosed.run(); return; }
        interstitial = null;
        boolean[] done = {false};
        Runnable finish = () -> {
            if (done[0]) return;
            done[0] = true;
            fullscreen = false;
            loadInterstitial();
            onClosed.run();
        };
        ad.setFullScreenContentCallback(new FullScreenContentCallback() {
            @Override public void onAdShowedFullScreenContent() { fullscreen = true; onShown.run(); }
            @Override public void onAdDismissedFullScreenContent() { finish.run(); }
            @Override public void onAdFailedToShowFullScreenContent(@NonNull AdError e) { finish.run(); }
        });
        fullscreen = true;
        ad.show(a);
    }

    // ---------- ödüllü video ----------

    private void loadRewarded() {
        if (!ready || loadingRewarded || rewarded != null) return;
        loadingRewarded = true;
        RewardedAd.load(app, BuildConfig.AD_REWARDED, new AdRequest.Builder().build(), new RewardedAdLoadCallback() {
            @Override public void onAdLoaded(@NonNull RewardedAd ad) {
                loadingRewarded = false;
                rewarded = ad;
                retryRewarded = RETRY_MIN_MS;
                onAvailability.run();
            }

            @Override public void onAdFailedToLoad(@NonNull LoadAdError e) {
                loadingRewarded = false;
                main.postDelayed(AdMobProvider.this::loadRewarded, retryRewarded);
                retryRewarded = Math.min(RETRY_MAX_MS, retryRewarded * 2);
            }
        });
    }

    @Override public boolean rewardedReady() { return rewarded != null; }

    @Override public void showRewarded(Activity a, Runnable onEarned, Consumer<VideoResult> onClosed) {
        RewardedAd ad = rewarded;
        if (ad == null) { onClosed.accept(VideoResult.FAILED); return; }
        rewarded = null;
        boolean[] earned = {false}, done = {false}, shown = {false};
        Runnable finish = () -> {
            if (done[0]) return;
            done[0] = true;
            fullscreen = false;
            loadRewarded();
            onClosed.accept(earned[0] ? VideoResult.EARNED : shown[0] ? VideoResult.SKIPPED : VideoResult.FAILED);
        };
        ad.setFullScreenContentCallback(new FullScreenContentCallback() {
            @Override public void onAdShowedFullScreenContent() { fullscreen = true; shown[0] = true; }
            @Override public void onAdDismissedFullScreenContent() { finish.run(); }
            @Override public void onAdFailedToShowFullScreenContent(@NonNull AdError e) { finish.run(); }
        });
        fullscreen = true;
        ad.show(a, item -> {
            if (earned[0]) return;
            earned[0] = true;
            onEarned.run(); // ödül hemen kaydedilir (uygulama kapansa da kaybolmaz)
        });
    }

    @Override public boolean fullscreenShowing() { return fullscreen; }

    @Override public boolean privacyOptionsRequired() {
        return consent != null && consent.getPrivacyOptionsRequirementStatus() == ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED;
    }

    @Override public void showPrivacyOptions(Activity a) {
        UserMessagingPlatform.showPrivacyOptionsForm(a, err -> { if (consent.canRequestAds()) initSdk(); });
    }
}
