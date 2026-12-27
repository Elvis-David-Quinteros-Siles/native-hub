import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../core/plugins/app_preferences.dart';
import 'ads_service.dart';

class ShowAdsNotifier extends Notifier<bool> {
  static const _key = 'showAds';

  @override
  bool build() {
    _load();
    return false; // No se cargan anuncios hasta leer la preferencia.
  }

  Future<void> _load() async {
    final saved = await AppPreferences.getBool(_key) ?? false;
    if (ref.mounted) state = saved;
  }

  Future<void> toggle() async {
    state = !state;
    await AppPreferences.setBool(_key, state);
  }
}

final showAdsProvider = NotifierProvider<ShowAdsNotifier, bool>(
  ShowAdsNotifier.new,
);

/// Los tres providers devuelven null si el usuario desactivó los anuncios.
final bannerAdProvider = FutureProvider.autoDispose<BannerAd?>((ref) async {
  if (!ref.watch(showAdsProvider)) return null;

  final ad = await AdsService.loadBanner();
  if (!ref.mounted) {
    await ad.dispose();
    return null;
  }
  ref.onDispose(ad.dispose);
  return ad;
});

final interstitialAdProvider = FutureProvider.autoDispose<InterstitialAd?>(
  (ref) async =>
      ref.watch(showAdsProvider) ? await AdsService.loadInterstitial() : null,
);

final rewardedAdProvider = FutureProvider.autoDispose<RewardedAd?>(
  (ref) async =>
      ref.watch(showAdsProvider) ? await AdsService.loadRewarded() : null,
);

class AdPointsNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void add(int points) => state += points;
}

final adPointsProvider = NotifierProvider<AdPointsNotifier, int>(
  AdPointsNotifier.new,
);
