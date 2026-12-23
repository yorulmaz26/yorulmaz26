package com.yanlisrenk.game.screens

import com.badlogic.gdx.scenes.scene2d.ui.Table
import com.yanlisrenk.game.YanlisRenkGame
import com.yanlisrenk.game.ui.Pal
import com.yanlisrenk.game.ui.Ui
import com.yanlisrenk.logic.i18n.L
import com.yanlisrenk.logic.iap.IapCatalog

/** Gerçek parayla satın alımlar: reklamsız sürüm, can paketleri, satın alımları geri yükleme. */
class PremiumScreen(game: YanlisRenkGame) : BaseScreen(game) {
    override val recreate: (() -> BaseScreen) = { PremiumScreen(game) }

    override fun build() {
        root.top()
        root.add(topBar(L.t("iap.premium_title"))).growX().row()
        val list = Table()
        list.defaults().width(640f).padBottom(16f)

        // reklamsız sürüm
        val ads = ui.card(pad = 30f)
        ads.add(ui.icon("crown", 96f)).size(96f).padBottom(6f).row()
        ads.add(ui.label(L.t("iap.remove_ads_title"), Ui.Size.L)).padBottom(6f).row()
        ads.add(ui.label(L.t("iap.remove_ads_desc"), Ui.Size.S, Pal.TEXT_SOFT, wrap = true)).width(560f).padBottom(14f).row()
        if (session.data.adsRemoved) {
            ads.add(ui.label(L.t("iap.remove_ads_owned"), Ui.Size.M, Pal.GREEN)).row()
        } else {
            val b = iapButton(IapCatalog.REMOVE_ADS, "iap.buy_price", Pal.PURPLE, "check", Ui.Size.M)
            if (b != null) ads.add(b).width(480f).row() else ads.add(ui.label(L.t("iap.unavailable"), Ui.Size.S, Pal.TEXT_SOFT, wrap = true)).width(560f).row()
        }
        list.add(ads).row()

        // can paketleri
        val lives = ui.card(pad = 30f)
        lives.add(ui.label(L.t("iap.lives_title"), Ui.Size.L)).padBottom(10f).row()
        val refill = Table()
        refill.add(ui.icon("heart_full", 72f)).size(72f).padRight(14f)
        val rt = Table(); rt.add(ui.label(L.t("iap.refill_title"), Ui.Size.M, Pal.TEXT, com.badlogic.gdx.utils.Align.left)).left().row()
        rt.add(ui.label(L.t("iap.refill_desc"), Ui.Size.S, Pal.TEXT_SOFT, com.badlogic.gdx.utils.Align.left, true)).width(300f).left()
        refill.add(rt).expandX().left()
        iapButton(IapCatalog.LIVES_REFILL, "iap.price_only", Pal.GREEN, "heart_full")?.let { refill.add(it).width(190f) }
        lives.add(refill).width(580f).padBottom(14f).row()
        val pack = Table()
        pack.add(ui.icon("box", 72f)).size(72f).padRight(14f)
        val pt = Table(); pt.add(ui.label(L.t("iap.pack5_title"), Ui.Size.M, Pal.TEXT, com.badlogic.gdx.utils.Align.left)).left().row()
        pt.add(ui.label(L.t("iap.pack5_desc"), Ui.Size.S, Pal.TEXT_SOFT, com.badlogic.gdx.utils.Align.left, true)).width(300f).left()
        pack.add(pt).expandX().left()
        iapButton(IapCatalog.LIVES_PACK5, "iap.price_only", Pal.ORANGE, "box")?.let { pack.add(it).width(190f) }
        lives.add(pack).width(580f).row()
        list.add(lives).row()

        list.add(ui.button(L.t("iap.restore"), Pal.BLUE, "refresh", Ui.Size.S) {
            game.billing.restore { ok, owned ->
                if (ok) { session.setAdsRemoved(owned); ui.toast(stage, L.t("iap.restored"), "check"); root.clear(); build() }
                else ui.toast(stage, L.t("iap.error"), "info", Pal.RED)
            }
        }).width(480f).row()
        list.add(ui.label(L.t("iap.legal_note"), Ui.Size.S, Pal.TEXT_SOFT, wrap = true)).width(600f).row()
        root.add(ui.scroll(list)).grow().padBottom(20f)
    }

    override fun onBillingReady() { root.clear(); build() }
    override fun onPurchaseCompleted(productId: String) { super.onPurchaseCompleted(productId); root.clear(); build() }
}
