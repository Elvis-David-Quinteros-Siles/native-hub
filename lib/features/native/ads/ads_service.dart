import 'dart:async';
import 'dart:io';

import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Ids de prueba oficiales de Google. Cámbialos por los tuyos (y el id de app
/// en AndroidManifest.xml e Info.plist) solo al publicar.
abstract final class AdIds {
  static final banner = Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/6300978111'
      : 'ca-app-pub-3940256099942544/2934735716';
  static final interstitial = Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/1033173712'
      : 'ca-app-pub-3940256099942544/4411468910';
  static final rewarded = Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/5224354917'
      : 'ca-app-pub-3940256099942544/1712485313';
}

abstract final class AdsService {
  static Future<BannerAd> loadBanner() async {
    final completer = Completer<BannerAd>();

    await BannerAd(
      adUnitId: AdIds.banner,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!completer.isCompleted) completer.complete(ad as BannerAd);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (!completer.isCompleted) completer.completeError(error);
        },
      ),
    ).load();

    return completer.future;
  }

  static Future<InterstitialAd> loadInterstitial() async {
    final completer = Completer<InterstitialAd>();

    await InterstitialAd.load(
      adUnitId: AdIds.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdFailedToShowFullScreenContent: (ad, _) => ad.dispose(),
            onAdDismissedFullScreenContent: (ad) => ad.dispose(),
          );
          completer.complete(ad);
        },
        onAdFailedToLoad: completer.completeError,
      ),
    );

    return completer.future;
  }

  static Future<RewardedAd> loadRewarded() async {
    final completer = Completer<RewardedAd>();

    await RewardedAd.load(
      adUnitId: AdIds.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdFailedToShowFullScreenContent: (ad, _) => ad.dispose(),
            onAdDismissedFullScreenContent: (ad) => ad.dispose(),
          );
          completer.complete(ad);
        },
        onAdFailedToLoad: completer.completeError,
      ),
    );

    return completer.future;
  }
}
