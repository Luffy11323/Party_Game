using System;
using GoogleMobileAds.Api;
using UnityEngine;

namespace PartyGame.Ads
{
    /// <summary>
    /// Google Mobile Ads (AdMob) service for Party Night Studio with offline-safe try/catch
    /// guards, interstitial cooldown (~45s), and rewarded ad (+1) support.
    /// </summary>
    public static class PartyAdsService
    {
        public const string AndroidAppId = "ca-app-pub-3176404447000103~6592975142";
        public const string BannerId = "ca-app-pub-3176404447000103/5355915091";
        public const string InterstitialId = "ca-app-pub-3176404447000103/1779632166";
        public const string RewardedId = "ca-app-pub-3176404447000103/8313250925";
        public const int RewardAmount = 1;
        public const float InterstitialCooldownSeconds = 45f;

        private static bool _initialized;
        private static BannerView _bannerView;
        private static InterstitialAd _interstitialAd;
        private static RewardedAd _rewardedAd;
        private static int _roundsSinceInterstitial;
        private static float _lastInterstitialTime = -999f;

        public static void Initialize()
        {
            if (_initialized) return;
            _initialized = true;

            try
            {
                MobileAds.RaiseAdEventsOnUnityMainThread = true;
                MobileAds.Initialize(_ =>
                {
                    LoadBanner();
                    LoadInterstitial();
                    LoadRewarded();
                });
            }
            catch (Exception ex)
            {
                Debug.LogWarning($"[PartyAds] Initialize skipped (offline/unsupported): {ex.Message}");
            }
        }

        public static void ShowBanner(bool visible)
        {
            if (!_initialized) return;
            try
            {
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
            catch (Exception ex)
            {
                Debug.LogWarning($"[PartyAds] ShowBanner error: {ex.Message}");
            }
        }

        public static void TryShowInterstitial(int everyNRounds = 2)
        {
            _roundsSinceInterstitial++;
            if (_roundsSinceInterstitial < everyNRounds) return;
            if (Time.unscaledTime - _lastInterstitialTime < InterstitialCooldownSeconds) return;

            try
            {
                if (_interstitialAd != null && _interstitialAd.CanShowAd())
                {
                    _roundsSinceInterstitial = 0;
                    _lastInterstitialTime = Time.unscaledTime;
                    _interstitialAd.Show();
                }
                else
                {
                    LoadInterstitial();
                }
            }
            catch (Exception ex)
            {
                Debug.LogWarning($"[PartyAds] TryShowInterstitial error: {ex.Message}");
            }
        }

        public static void ShowRewarded(Action<int> onRewardGranted, Action onUnavailable = null)
        {
            try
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
                    onUnavailable?.Invoke();
                }
            }
            catch (Exception ex)
            {
                Debug.LogWarning($"[PartyAds] ShowRewarded error: {ex.Message}");
                onUnavailable?.Invoke();
            }
        }

        public static bool IsRewardedReady => _rewardedAd != null && _rewardedAd.CanShowAd();

        private static void LoadBanner()
        {
            try
            {
                _bannerView?.Destroy();
                _bannerView = new BannerView(BannerId, AdSize.Banner, AdPosition.Bottom);
                _bannerView.LoadAd(new AdRequest());
            }
            catch (Exception ex)
            {
                Debug.LogWarning($"[PartyAds] LoadBanner error: {ex.Message}");
            }
        }

        private static void LoadInterstitial()
        {
            try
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
            catch (Exception ex)
            {
                Debug.LogWarning($"[PartyAds] LoadInterstitial error: {ex.Message}");
            }
        }

        private static void LoadRewarded()
        {
            try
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
            catch (Exception ex)
            {
                Debug.LogWarning($"[PartyAds] LoadRewarded error: {ex.Message}");
            }
        }
    }
}
