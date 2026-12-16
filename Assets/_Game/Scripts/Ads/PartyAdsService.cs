using System;
using GoogleMobileAds.Api;
using UnityEngine;

namespace PartyGame.Ads
{
    /// <summary>
    /// Google Mobile Ads (AdMob) service for Party Night Studio.
    /// App ID: ca-app-pub-3176404447000103~6592975142
    /// </summary>
    public static class PartyAdsService
    {
        public const string AndroidAppId = "ca-app-pub-3176404447000103~6592975142";
        public const string BannerId = "ca-app-pub-3176404447000103/5355915091";
        public const string InterstitialId = "ca-app-pub-3176404447000103/1779632166";
        public const string RewardedId = "ca-app-pub-3176404447000103/8313250925";
        public const int RewardAmount = 1;

        private static bool _initialized;
        private static BannerView _bannerView;
        private static InterstitialAd _interstitialAd;
        private static RewardedAd _rewardedAd;
        private static int _roundsSinceInterstitial;

        public static void Initialize()
        {
            if (_initialized) return;
            _initialized = true;

            MobileAds.RaiseAdEventsOnUnityMainThread = true;
            MobileAds.Initialize(_ =>
            {
                LoadBanner();
                LoadInterstitial();
                LoadRewarded();
            });
        }

        public static void ShowBanner(bool visible)
        {
            if (!_initialized) return;
            if (visible)
            {
                if (_bannerView == null) LoadBanner();
                _bannerView?.Show();
            }
            else
            {
                _bannerView?.Hide();
            }
        }

        public static void TryShowInterstitial(int everyNRounds = 3)
        {
            _roundsSinceInterstitial++;
            if (_roundsSinceInterstitial < everyNRounds) return;

            if (_interstitialAd != null && _interstitialAd.CanShowAd())
            {
                _roundsSinceInterstitial = 0;
                _interstitialAd.Show();
            }
            else
            {
                LoadInterstitial();
            }
        }

        public static void ShowRewarded(Action<int> onRewardGranted)
        {
            if (_rewardedAd != null && _rewardedAd.CanShowAd())
            {
                _rewardedAd.Show(reward =>
                {
                    int amount = reward != null && reward.Amount > 0 ? (int)reward.Amount : RewardAmount;
                    onRewardGranted?.Invoke(amount);
                });
            }
            else
            {
                LoadRewarded();
            }
        }

        public static bool IsRewardedReady => _rewardedAd != null && _rewardedAd.CanShowAd();

        private static void LoadBanner()
        {
            _bannerView?.Destroy();
            _bannerView = new BannerView(BannerId, AdSize.Banner, AdPosition.Bottom);
            _bannerView.LoadAd(new AdRequest());
        }

        private static void LoadInterstitial()
        {
            _interstitialAd?.Destroy();
            _interstitialAd = null;
            InterstitialAd.Load(InterstitialId, new AdRequest(), (ad, error) =>
            {
                if (error != null || ad == null) return;
                _interstitialAd = ad;
                _interstitialAd.OnAdFullScreenContentClosed += LoadInterstitial;
                _interstitialAd.OnAdFullScreenContentFailed += _ => LoadInterstitial();
            });
        }

        private static void LoadRewarded()
        {
            _rewardedAd?.Destroy();
            _rewardedAd = null;
            RewardedAd.Load(RewardedId, new AdRequest(), (ad, error) =>
            {
                if (error != null || ad == null) return;
                _rewardedAd = ad;
                _rewardedAd.OnAdFullScreenContentClosed += LoadRewarded;
                _rewardedAd.OnAdFullScreenContentFailed += _ => LoadRewarded();
            });
        }
    }
}
