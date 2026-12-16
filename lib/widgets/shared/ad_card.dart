import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// The banner ad. main.dart shows it once below every screen; screens don't
/// add it themselves.
class AdCard extends StatefulWidget {
  const AdCard({super.key});

  @override
  State<AdCard> createState() => _AdCardState();
}

class _AdCardState extends State<AdCard> {
  BannerAd? _bannerAd;

  @override
  void initState() {
    super.initState();

    final targetPlatform = defaultTargetPlatform;
    if (kIsWeb ||
        (targetPlatform != TargetPlatform.iOS &&
            targetPlatform != TargetPlatform.android)) {
      return;
    }

    final bannerAd = BannerAd(
      //adUnitId: 'ca-app-pub-3940256099942544/2934735716', // TEST AD ID
      adUnitId: targetPlatform == TargetPlatform.iOS
          ? 'ca-app-pub-8911581163547766/3745890500' // ca-app-pub-8911581163547766~5659422189
          : 'ca-app-pub-8911581163547766/3772142369', // ca-app-pub-8911581163547766~1043705548
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(),
    );
    _bannerAd = bannerAd;
    bannerAd.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bannerAd = _bannerAd;
    if (bannerAd == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: bannerAd.size.width.toDouble(),
      height: bannerAd.size.height.toDouble(),
      child: AdWidget(ad: bannerAd),
    );
  }
}
