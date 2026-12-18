using System.Collections;
using System.Collections.Generic;
using PartyGame.Ads;
using PartyGame.Core;
using PartyGame.Data;
using PartyGame.UI;
using TMPro;
using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.UI;

namespace PartyGame.App
{
#pragma warning disable UAL0010, UAL0013
    public sealed class PartyAppController : MonoBehaviour
    {
        [Header("Root & Chrome")]
        [SerializeField] private Image _backgroundImage;
        [SerializeField] private RectTransform _contentArea;
        [SerializeField] private GameObject _bottomNav;
        [SerializeField] private GameObject _homePanel;
        [SerializeField] private GameObject _playersPanel;
        [SerializeField] private GameObject _customPanel;
        [SerializeField] private GameObject _settingsPanel;
        [SerializeField] private GameObject _spyPanel;
        [SerializeField] private GameObject _wyrPanel;
        [SerializeField] private GameObject _nhiePanel;
        [SerializeField] private GameObject _truthDarePanel;
        [SerializeField] private GameObject _bombPanel;
        [SerializeField] private GameObject _recapPanel;
        [SerializeField] private GameObject _lateNightModal;

        [Header("Home")]
        [SerializeField] private TextMeshProUGUI _playersReadyText;
        [SerializeField] private TextMeshProUGUI _hostStreakText;
        [SerializeField] private Image[] _homeAvatarDots;
        [SerializeField] private Button _playersPillBtn;
        [SerializeField] private Button _spyCardBtn;
        [SerializeField] private Button _wyrCardBtn;
        [SerializeField] private Button _nhieCardBtn;
        [SerializeField] private Button _tdCardBtn;
        [SerializeField] private Button _bombCardBtn;

        [Header("Bottom Nav")]
        [SerializeField] private Button _navHomeBtn;
        [SerializeField] private Button _navPlayersBtn;
        [SerializeField] private Button _navCustomBtn;
        [SerializeField] private Button _navSettingsBtn;

        [Header("Players & Scoreboard")]
        [SerializeField] private TMP_InputField _playerNameInput;
        [SerializeField] private Button _addPlayerBtn;
        [SerializeField] private Button _resetScoresBtn;
        [SerializeField] private Button _openRecapBtn;
        [SerializeField] private Transform _playersListContent;
        [SerializeField] private TextMeshProUGUI _playersCountLabel;

        [Header("Party Recap & Awards")]
        [SerializeField] private TextMeshProUGUI _recapSummaryText;
        [SerializeField] private Transform _recapListContent;
        [SerializeField] private Button _recapPlayAgainBtn;
        [SerializeField] private Button _recapHomeBtn;

        [Header("Late Night Gate Modal")]
        [SerializeField] private TextMeshProUGUI _lateNightDescText;
        [SerializeField] private Button _lateNightUnlockAdBtn;
        [SerializeField] private TextMeshProUGUI _lateNightUnlockAdLabel;
        [SerializeField] private Button _lateNightCancelBtn;

        [Header("Custom Cards")]
        [SerializeField] private TMP_Dropdown _customGameDropdown;
        [SerializeField] private TMP_Dropdown _customTierDropdown;
        [SerializeField] private TMP_InputField _customInputA;
        [SerializeField] private TMP_InputField _customInputB;
        [SerializeField] private Button _saveCustomBtn;
        [SerializeField] private TextMeshProUGUI _customStatusText;
        [SerializeField] private Transform _customListContent;

        [Header("Settings")]
        [SerializeField] private Toggle _musicToggle;
        [SerializeField] private Toggle _sfxToggle;
        [SerializeField] private Toggle _hapticsToggle;
        [SerializeField] private TextMeshProUGUI _themeStatusText;
        [SerializeField] private TextMeshProUGUI _roundsPlayedText;
        [SerializeField] private Button _themeNeonBtn;
        [SerializeField] private Button _themeCampfireBtn;
        [SerializeField] private Button _themeArcadeBtn;
        [SerializeField] private TextMeshProUGUI _themeNeonLabel;
        [SerializeField] private TextMeshProUGUI _themeCampfireLabel;
        [SerializeField] private TextMeshProUGUI _themeArcadeLabel;
        [SerializeField] private Button _watchRewardedAdBtn;

        [Header("Spy Game")]
        [SerializeField] private TextMeshProUGUI _spyPlayerPromptText;
        [SerializeField] private RectTransform _spyCardTransform;
        [SerializeField] private Image _spyCardBg;
        [SerializeField] private TextMeshProUGUI _spyRoleCardText;
        [SerializeField] private Button _spyCardTapBtn;
        [SerializeField] private Button _spyRevealBtn;
        [SerializeField] private Button _spyNextPlayerBtn;
        [SerializeField] private TextMeshProUGUI _spyTimerText;
        [SerializeField] private TextMeshProUGUI _spyVoteStatusText;
        [SerializeField] private Transform _spyVoteRowContent;
        [SerializeField] private Button _spyNewRoundBtn;
        [SerializeField] private Button _spyBackBtn;

        [Header("Would You Rather")]
        [SerializeField] private RectTransform _wyrCardARect;
        [SerializeField] private RectTransform _wyrCardBRect;
        [SerializeField] private TextMeshProUGUI _wyrTierText;
        [SerializeField] private TextMeshProUGUI _wyrOptionAText;
        [SerializeField] private TextMeshProUGUI _wyrOptionBText;
        [SerializeField] private Button _wyrOptionABtn;
        [SerializeField] private Button _wyrOptionBBtn;
        [SerializeField] private Button _wyrNextBtn;
        [SerializeField] private TextMeshProUGUI _wyrNextLabel;
        [SerializeField] private Button _wyrChillBtn;
        [SerializeField] private Button _wyrChaoticBtn;
        [SerializeField] private Button _wyrLateBtn;
        [SerializeField] private Button _wyrBackBtn;

        [Header("Never Have I Ever")]
        [SerializeField] private TextMeshProUGUI _nhiePlayerText;
        [SerializeField] private RectTransform _nhieCardRect;
        [SerializeField] private TextMeshProUGUI _nhiePromptText;
        [SerializeField] private Button _nhieIHaveBtn;
        [SerializeField] private Button _nhieNeverBtn;
        [SerializeField] private Button _nhieChillBtn;
        [SerializeField] private Button _nhieChaoticBtn;
        [SerializeField] private Button _nhieLateBtn;
        [SerializeField] private Button _nhieBackBtn;

        [Header("Truth or Dare")]
        [SerializeField] private RectTransform _tdWheelTransform;
        [SerializeField] private RectTransform _tdCardRect;
        [SerializeField] private TextMeshProUGUI _tdPlayerText;
        [SerializeField] private TextMeshProUGUI _tdTypeBadgeText;
        [SerializeField] private TextMeshProUGUI _tdPromptText;
        [SerializeField] private Button _tdSpinBtn;
        [SerializeField] private Button _tdCompletedBtn;
        [SerializeField] private Button _tdSkipBtn;
        [SerializeField] private TextMeshProUGUI _tdSkipLabel;
        [SerializeField] private Button _tdChillBtn;
        [SerializeField] private Button _tdChaoticBtn;
        [SerializeField] private Button _tdLateBtn;
        [SerializeField] private Button _tdBackBtn;

        [Header("5-Second Bomb")]
        [SerializeField] private RectTransform _bombCardRect;
        [SerializeField] private TextMeshProUGUI _bombPlayerText;
        [SerializeField] private TextMeshProUGUI _bombTimerText;
        [SerializeField] private TextMeshProUGUI _bombPromptText;
        [SerializeField] private Button _bombStartBtn;
        [SerializeField] private Button _bombPassBtn;
        [SerializeField] private Button _bombChillBtn;
        [SerializeField] private Button _bombChaoticBtn;
        [SerializeField] private Button _bombLateBtn;
        [SerializeField] private Button _bombBackBtn;

        private PartySaveData _save;
        private VibeTier _activeTier = VibeTier.Chill;
        private int _currentPlayerIdx;

        // Spy state
        private int _spyPlayerIndex;
        private int _spyImposterIndex;
        private string _spyLocation;
        private int _spyDealStep;
        private bool _spyRevealed;
        private bool _spyVotingPhase;
        private bool _spyRoundResolved;
        private float _spyTimerSeconds;
        private int _spyLastWholeSecond = -1;
        private bool _spyTimerRunning;
        private Coroutine _spyFlipRoutine;
        private Coroutine _spyVoteRoutine;

        // WYR / NHIE / TD / Bomb state
        private bool _tdSpinning;
        private Coroutine _tdSpinRoutine;
        private bool _bombRunning;
        private float _bombSeconds;
        private int _bombLastWholeSecond = -1;

        // Retention & Monetization session state
        private int _freeSkipsRemaining = 2;
        private bool _lateNightSessionTrial;
        private System.Action _pendingLateNightCallback;
        private TMP_FontAsset _defaultFont;

        private readonly List<GameObject> _dynamicPlayerRows = new List<GameObject>();
        private readonly List<GameObject> _dynamicCustomRows = new List<GameObject>();
        private readonly List<GameObject> _dynamicSpyVoteCards = new List<GameObject>();
        private readonly List<GameObject> _dynamicRecapRows = new List<GameObject>();

        private static readonly Color NavActiveColor = new Color(0.42f, 0.23f, 1.0f, 1f);
        private static readonly Color NavIdleColor = new Color(0.12f, 0.10f, 0.24f, 0.9f);

        private void Awake()
        {
            _defaultFont = TMP_Settings.defaultFontAsset != null
                ? TMP_Settings.defaultFontAsset
                : Resources.Load<TMP_FontAsset>("Fonts & Materials/LiberationSans SDF");
            _save = PartySaveService.Load();
            PartyAudio.MusicOn = _save.MusicOn;
            PartyAudio.SfxOn = _save.SfxOn;
            PartyAdsService.Initialize();
            WireEvents();
            ApplyTheme(_save.EquippedTheme);
            RefreshHomeSummary();
            RefreshPlayersUI();
            RefreshCustomListUI();
            RefreshSettingsUI();
            ShowScreen(_homePanel, showNav: true, _navHomeBtn, "music_menu");
        }

        private void Update()
        {
            if (Keyboard.current != null && Keyboard.current.escapeKey.wasPressedThisFrame)
            {
                HandleBackButton();
                return;
            }

            if (_spyTimerRunning)
            {
                _spyTimerSeconds -= Time.unscaledDeltaTime;
                if (_spyTimerSeconds <= 0f)
                {
                    _spyTimerSeconds = 0f;
                    _spyTimerRunning = false;
                    _spyTimerText.text = "00:00  TIME UP — VOTE NOW!";
                    PartyAudio.Play("timer_warning");
                    TriggerHaptic();
                }
                else
                {
                    int whole = Mathf.CeilToInt(_spyTimerSeconds);
                    if (whole != _spyLastWholeSecond)
                    {
                        _spyLastWholeSecond = whole;
                        if (whole <= 10) PartyAudio.Play("timer_warning");
                    }
                    int mins = Mathf.FloorToInt(_spyTimerSeconds / 60f);
                    int secs = Mathf.FloorToInt(_spyTimerSeconds % 60f);
                    _spyTimerText.text = $"{mins:00}:{secs:00}  DISCUSSION TIMER";
                }
            }

            if (_bombRunning)
            {
                _bombSeconds -= Time.unscaledDeltaTime;
                if (_bombSeconds <= 0f)
                {
                    _bombSeconds = 0f;
                    _bombRunning = false;
                    _bombTimerText.text = "BOOM! 0.00s";
                    _bombTimerText.color = new Color(1f, 0.28f, 0.36f, 1f);
                    _bombPromptText.text = $"{CurrentPlayer().Name} got caught by the bomb!";
                    _bombPassBtn.interactable = false;
                    _bombStartBtn.interactable = true;
                    PartyAudio.Play("bomb_explode");
                    PartyAudio.Play("loss");
                    PartyAudio.Music("music_gameplay");
                    StartCoroutine(PartyUiAnimator.Shake(_bombCardRect, 22f, 0.55f));
                    TriggerHaptic();
                    IncrementRoundsPlayed();
                }
                else
                {
                    int whole = Mathf.CeilToInt(_bombSeconds);
                    if (whole != _bombLastWholeSecond)
                    {
                        _bombLastWholeSecond = whole;
                        PartyAudio.Play(whole <= 2 ? "timer_warning" : "timer_tick");
                    }
                    _bombTimerText.text = $"{_bombSeconds:0.00}s";
                    _bombTimerText.color = _bombSeconds <= 2f
                        ? new Color(1f, 0.32f, 0.40f, 1f)
                        : new Color(0.20f, 0.88f, 0.62f, 1f);
                }
            }
        }

        private void WireEvents()
        {
            AttachBounceAll();

            // Home & Nav
            _playersPillBtn.onClick.AddListener(() => { Tap(); OpenPlayersTab(); });
            _navHomeBtn.onClick.AddListener(() => { Tap(); ShowScreen(_homePanel, true, _navHomeBtn, "music_menu"); });
            _navPlayersBtn.onClick.AddListener(() => { Tap(); OpenPlayersTab(); });
            _navCustomBtn.onClick.AddListener(() => { Tap(); RefreshCustomListUI(); ShowScreen(_customPanel, true, _navCustomBtn, "music_menu"); });
            _navSettingsBtn.onClick.AddListener(() => { Tap(); RefreshSettingsUI(); ShowScreen(_settingsPanel, true, _navSettingsBtn, "music_menu"); });

            // Game Cards
            _spyCardBtn.onClick.AddListener(() => { Tap(); StartSpy(); });
            _wyrCardBtn.onClick.AddListener(() => { Tap(); StartWyr(); });
            _nhieCardBtn.onClick.AddListener(() => { Tap(); StartNhie(); });
            _tdCardBtn.onClick.AddListener(() => { Tap(); StartTruthOrDare(); });
            _bombCardBtn.onClick.AddListener(() => { Tap(); StartBombScreen(); });

            // Players
            _addPlayerBtn.onClick.AddListener(AddPlayer);
            _resetScoresBtn.onClick.AddListener(() =>
            {
                Tap();
                foreach (var p in _save.Players) p.Score = 0;
                PartySaveService.Save(_save);
                RefreshPlayersUI();
            });
            if (_openRecapBtn != null) _openRecapBtn.onClick.AddListener(() => { Tap(); OpenPartyRecap(); });

            // Party Recap
            if (_recapPlayAgainBtn != null)
            {
                _recapPlayAgainBtn.onClick.AddListener(() =>
                {
                    Tap();
                    foreach (var p in _save.Players) p.Score = 0;
                    _freeSkipsRemaining = 2;
                    PartySaveService.Save(_save);
                    ShowScreen(_homePanel, true, _navHomeBtn, "music_menu");
                });
            }
            if (_recapHomeBtn != null)
            {
                _recapHomeBtn.onClick.AddListener(() =>
                {
                    Tap();
                    ShowScreen(_homePanel, true, _navHomeBtn, "music_menu");
                });
            }

            // Late Night Modal
            if (_lateNightUnlockAdBtn != null) _lateNightUnlockAdBtn.onClick.AddListener(HandleLateNightUnlockClick);
            if (_lateNightCancelBtn != null)
            {
                _lateNightCancelBtn.onClick.AddListener(() =>
                {
                    Tap();
                    _pendingLateNightCallback = null;
                    if (_lateNightModal != null) _lateNightModal.SetActive(false);
                });
            }

            // Custom Cards
            _saveCustomBtn.onClick.AddListener(SaveCustomCard);

            // Settings
            _musicToggle.onValueChanged.AddListener(v =>
            {
                _save.MusicOn = v;
                PartyAudio.MusicOn = v;
                PartySaveService.Save(_save);
                Tap();
            });
            _sfxToggle.onValueChanged.AddListener(v =>
            {
                _save.SfxOn = v;
                PartyAudio.SfxOn = v;
                PartySaveService.Save(_save);
                if (v) PartyAudio.Play("tap");
            });
            _hapticsToggle.onValueChanged.AddListener(v =>
            {
                _save.HapticsOn = v;
                PartySaveService.Save(_save);
                Tap();
            });
            _themeNeonBtn.onClick.AddListener(() => { Tap(); TryEquipTheme(ThemeId.NeonClub); });
            _themeCampfireBtn.onClick.AddListener(() => { Tap(); TryEquipOrUnlockTheme(ThemeId.CozyCampfire); });
            _themeArcadeBtn.onClick.AddListener(() => { Tap(); TryEquipOrUnlockTheme(ThemeId.RetroArcade); });
            if (_watchRewardedAdBtn != null)
            {
                _watchRewardedAdBtn.onClick.AddListener(() =>
                {
                    Tap();
                    PartyAdsService.ShowRewarded(
                        reward =>
                        {
                            _save.GamesPlayed += reward;
                            PartySaveService.Save(_save);
                            PartyAudio.Play("win");
                            RefreshSettingsUI();
                        },
                        () =>
                        {
                            PartyAudio.Play("wrong");
                            if (_themeStatusText != null)
                                _themeStatusText.text = "Ad is loading or offline — try again in a moment!";
                        });
                });
            }

            // Spy
            _spyCardTapBtn.onClick.AddListener(ToggleSpyReveal);
            _spyRevealBtn.onClick.AddListener(ToggleSpyReveal);
            _spyNextPlayerBtn.onClick.AddListener(NextSpyPlayer);
            _spyNewRoundBtn.onClick.AddListener(() => { Tap(); StartSpy(); });
            _spyBackBtn.onClick.AddListener(ReturnHomeFromGame);

            // WYR
            _wyrOptionABtn.onClick.AddListener(() => PickWyrOption(true));
            _wyrOptionBBtn.onClick.AddListener(() => PickWyrOption(false));
            _wyrNextBtn.onClick.AddListener(() => TryConsumeSkipOrWatchAd(NextWyrPrompt));
            _wyrChillBtn.onClick.AddListener(() => SetTier(VibeTier.Chill, NextWyrPrompt));
            _wyrChaoticBtn.onClick.AddListener(() => SetTier(VibeTier.Chaotic, NextWyrPrompt));
            _wyrLateBtn.onClick.AddListener(() => TrySelectLateNight(NextWyrPrompt));
            _wyrBackBtn.onClick.AddListener(ReturnHomeFromGame);

            // NHIE
            _nhieIHaveBtn.onClick.AddListener(() =>
            {
                PartyAudio.Play("correct");
                AwardCurrentPlayer(1);
                AdvancePlayer();
                NextNhiePrompt();
            });
            _nhieNeverBtn.onClick.AddListener(() =>
            {
                PartyAudio.Play("card_flip");
                AdvancePlayer();
                NextNhiePrompt();
            });
            _nhieChillBtn.onClick.AddListener(() => SetTier(VibeTier.Chill, NextNhiePrompt));
            _nhieChaoticBtn.onClick.AddListener(() => SetTier(VibeTier.Chaotic, NextNhiePrompt));
            _nhieLateBtn.onClick.AddListener(() => TrySelectLateNight(NextNhiePrompt));
            _nhieBackBtn.onClick.AddListener(ReturnHomeFromGame);

            // Truth or Dare
            _tdSpinBtn.onClick.AddListener(SpinTruthOrDare);
            _tdCompletedBtn.onClick.AddListener(() =>
            {
                PartyAudio.Play("correct");
                AwardCurrentPlayer(1);
                AdvancePlayer();
                UpdateTdPlayerLabel();
                _tdTypeBadgeText.text = "SPIN FOR NEXT";
                _tdPromptText.text = "Tap SPIN for the next Truth or Dare!";
                StartCoroutine(PartyUiAnimator.PopIn(_tdCardRect));
            });
            _tdSkipBtn.onClick.AddListener(() => TryConsumeSkipOrWatchAd(() =>
            {
                AdvancePlayer();
                UpdateTdPlayerLabel();
                ShowTruthOrDarePrompt(Random.value > 0.5f);
            }));
            _tdChillBtn.onClick.AddListener(() => SetTier(VibeTier.Chill, () => UpdateTdTierButtons()));
            _tdChaoticBtn.onClick.AddListener(() => SetTier(VibeTier.Chaotic, () => UpdateTdTierButtons()));
            _tdLateBtn.onClick.AddListener(() => TrySelectLateNight(() => UpdateTdTierButtons()));
            _tdBackBtn.onClick.AddListener(ReturnHomeFromGame);

            // 5-Second Bomb
            _bombStartBtn.onClick.AddListener(StartBombCountdown);
            _bombPassBtn.onClick.AddListener(PassBomb);
            _bombChillBtn.onClick.AddListener(() => SetTier(VibeTier.Chill, () => UpdateBombTierButtons()));
            _bombChaoticBtn.onClick.AddListener(() => SetTier(VibeTier.Chaotic, () => UpdateBombTierButtons()));
            _bombLateBtn.onClick.AddListener(() => TrySelectLateNight(() => UpdateBombTierButtons()));
            _bombBackBtn.onClick.AddListener(ReturnHomeFromGame);
        }

        private void AttachBounceAll()
        {
            Button[] all =
            {
                _playersPillBtn, _spyCardBtn, _wyrCardBtn, _nhieCardBtn, _tdCardBtn, _bombCardBtn,
                _navHomeBtn, _navPlayersBtn, _navCustomBtn, _navSettingsBtn,
                _addPlayerBtn, _resetScoresBtn, _openRecapBtn, _recapPlayAgainBtn, _recapHomeBtn,
                _lateNightUnlockAdBtn, _lateNightCancelBtn, _saveCustomBtn,
                _themeNeonBtn, _themeCampfireBtn, _themeArcadeBtn, _watchRewardedAdBtn,
                _spyCardTapBtn, _spyRevealBtn, _spyNextPlayerBtn, _spyNewRoundBtn, _spyBackBtn,
                _wyrOptionABtn, _wyrOptionBBtn, _wyrNextBtn, _wyrChillBtn, _wyrChaoticBtn, _wyrLateBtn, _wyrBackBtn,
                _nhieIHaveBtn, _nhieNeverBtn, _nhieChillBtn, _nhieChaoticBtn, _nhieLateBtn, _nhieBackBtn,
                _tdSpinBtn, _tdCompletedBtn, _tdSkipBtn, _tdChillBtn, _tdChaoticBtn, _tdLateBtn, _tdBackBtn,
                _bombStartBtn, _bombPassBtn, _bombChillBtn, _bombChaoticBtn, _bombLateBtn, _bombBackBtn
            };
            foreach (var b in all) PartyUiAnimator.AttachPressBounce(b);
        }

        private void OpenPlayersTab()
        {
            RefreshPlayersUI();
            ShowScreen(_playersPanel, true, _navPlayersBtn, "music_menu");
        }

        private void ReturnHomeFromGame()
        {
            Tap();
            StopAllActiveGameAudioAndRoutines();
            ShowScreen(_homePanel, true, _navHomeBtn, "music_menu");
        }

        private void HandleBackButton()
        {
            if (_lateNightModal != null && _lateNightModal.activeSelf)
            {
                Tap();
                _lateNightModal.SetActive(false);
            }
            else if (_spyPanel.activeSelf || _wyrPanel.activeSelf || _nhiePanel.activeSelf || _truthDarePanel.activeSelf || _bombPanel.activeSelf)
            {
                ReturnHomeFromGame();
            }
            else if (_playersPanel.activeSelf || _customPanel.activeSelf || _settingsPanel.activeSelf || (_recapPanel != null && _recapPanel.activeSelf))
            {
                Tap();
                ShowScreen(_homePanel, true, _navHomeBtn, "music_menu");
            }
            else
            {
                Application.Quit();
            }
        }

        private void StopAllActiveGameAudioAndRoutines()
        {
            _spyTimerRunning = false;
            _bombRunning = false;
            _tdSpinning = false;
            if (_tdSpinRoutine != null) { StopCoroutine(_tdSpinRoutine); _tdSpinRoutine = null; }
            if (_spyFlipRoutine != null) { StopCoroutine(_spyFlipRoutine); _spyFlipRoutine = null; }
            if (_spyVoteRoutine != null) { StopCoroutine(_spyVoteRoutine); _spyVoteRoutine = null; }
            PartyAudio.StopSfx();
        }

        private void ShowScreen(GameObject target, bool showNav, Button activeNavBtn, string musicName)
        {
            _homePanel.SetActive(target == _homePanel);
            _playersPanel.SetActive(target == _playersPanel);
            _customPanel.SetActive(target == _customPanel);
            _settingsPanel.SetActive(target == _settingsPanel);
            _spyPanel.SetActive(target == _spyPanel);
            _wyrPanel.SetActive(target == _wyrPanel);
            _nhiePanel.SetActive(target == _nhiePanel);
            _truthDarePanel.SetActive(target == _truthDarePanel);
            _bombPanel.SetActive(target == _bombPanel);
            if (_recapPanel != null) _recapPanel.SetActive(target == _recapPanel);
            if (_lateNightModal != null) _lateNightModal.SetActive(false);

            if (_bottomNav != null) _bottomNav.SetActive(showNav);
            if (_contentArea != null)
                _contentArea.offsetMin = new Vector2(0f, showNav ? 156f : 0f);

            UpdateNavHighlights(activeNavBtn);
            PartyAdsService.ShowBanner(showNav);
            if (!string.IsNullOrEmpty(musicName)) PartyAudio.Music(musicName);
            RefreshHomeSummary();
        }

        private void UpdateNavHighlights(Button active)
        {
            SetNavStyle(_navHomeBtn, _navHomeBtn == active);
            SetNavStyle(_navPlayersBtn, _navPlayersBtn == active);
            SetNavStyle(_navCustomBtn, _navCustomBtn == active);
            SetNavStyle(_navSettingsBtn, _navSettingsBtn == active);
        }

        private static void SetNavStyle(Button btn, bool active)
        {
            if (btn == null) return;
            var img = btn.GetComponent<Image>();
            if (img != null) img.color = active ? NavActiveColor : NavIdleColor;
        }

        private void Tap() => PartyAudio.Play("tap");

        // ---------- PLAYERS ----------
        private PlayerProfile CurrentPlayer()
        {
            if (_save.Players.Count == 0)
            {
                _save.Players.Add(new PlayerProfile { Name = "Player 1", ColorHex = "#00D2A8" });
                _save.Players.Add(new PlayerProfile { Name = "Player 2", ColorHex = "#FF5C8D" });
            }
            _currentPlayerIdx = Mathf.Clamp(_currentPlayerIdx, 0, _save.Players.Count - 1);
            return _save.Players[_currentPlayerIdx];
        }

        private void AdvancePlayer()
        {
            if (_save.Players.Count == 0) return;
            _currentPlayerIdx = (_currentPlayerIdx + 1) % _save.Players.Count;
        }

        private void AwardCurrentPlayer(int delta)
        {
            CurrentPlayer().Score += delta;
            PartySaveService.Save(_save);
            RefreshHomeSummary();
        }

        private void AddPlayer()
        {
            string raw = _playerNameInput.text.Trim();
            if (string.IsNullOrEmpty(raw))
            {
                PartyAudio.Play("wrong");
                return;
            }
            if (_save.Players.Count >= 12)
            {
                PartyAudio.Play("wrong");
                if (_playersCountLabel != null) _playersCountLabel.text = "Max 12 players reached";
                return;
            }

            string[] palette = { "#00D2A8", "#FF9F43", "#FF5C8D", "#6C3AFF", "#34D399", "#38BDF8" };
            _save.Players.Add(new PlayerProfile
            {
                Name = raw,
                Score = 0,
                ColorHex = palette[_save.Players.Count % palette.Length]
            });
            _playerNameInput.text = string.Empty;
            PartyAudio.Play("correct");
            PartySaveService.Save(_save);
            RefreshPlayersUI();
            RefreshHomeSummary();
        }

        private void RefreshHomeSummary()
        {
            if (_playersReadyText != null)
                _playersReadyText.text = $"{_save.Players.Count} Players Ready · Offline";

            if (_hostStreakText != null)
            {
                int unlockedThemes = PartyProgressionLogic.CountUnlockedThemes(_save);
                string lateStatus = _save.UnlockedLateNight ? "Late Night Open" : "2/3 Vibes Open";
                _hostStreakText.text = $"Host Streak: {_save.PartyStreakDays}d  ·  {unlockedThemes}/3 Themes  ·  {lateStatus}";
            }

            if (_homeAvatarDots != null)
            {
                for (int i = 0; i < _homeAvatarDots.Length; i++)
                {
                    if (_homeAvatarDots[i] == null) continue;
                    bool show = i < _save.Players.Count;
                    _homeAvatarDots[i].gameObject.SetActive(show);
                    if (show && ColorUtility.TryParseHtmlString(_save.Players[i].ColorHex, out var col))
                        _homeAvatarDots[i].color = col;
                }
            }
        }

        private void RefreshPlayersUI()
        {
            foreach (var go in _dynamicPlayerRows) Destroy(go);
            _dynamicPlayerRows.Clear();

            if (_playersCountLabel != null)
                _playersCountLabel.text = $"{_save.Players.Count} / 12 Players";

            if (_playersListContent == null) return;

            int topScore = int.MinValue;
            foreach (var p in _save.Players)
                if (p.Score > topScore) topScore = p.Score;

            for (int i = 0; i < _save.Players.Count; i++)
            {
                int idx = i;
                var p = _save.Players[i];
                bool isLeader = topScore > 0 && p.Score == topScore;
                var row = BuildPlayerRow(p, isLeader, idx);
                _dynamicPlayerRows.Add(row);
            }
        }

        private GameObject BuildPlayerRow(PlayerProfile p, bool isLeader, int index)
        {
            var rowGo = new GameObject($"PlayerRow_{index}", typeof(RectTransform), typeof(Image), typeof(HorizontalLayoutGroup), typeof(LayoutElement));
            rowGo.transform.SetParent(_playersListContent, false);
            rowGo.GetComponent<LayoutElement>().preferredHeight = 112f;

            var rowImg = rowGo.GetComponent<Image>();
            rowImg.sprite = PartyUiSprites.RoundedCard(
                new Color(0.14f, 0.11f, 0.28f, 1f),
                new Color(0.10f, 0.08f, 0.22f, 1f),
                isLeader ? new Color(0.96f, 0.77f, 0.32f, 0.9f) : new Color(0.32f, 0.26f, 0.58f, 0.6f),
                24, 2);
            rowImg.type = Image.Type.Sliced;

            var hlg = rowGo.GetComponent<HorizontalLayoutGroup>();
            hlg.padding = new RectOffset(22, 22, 14, 14);
            hlg.spacing = 18f;
            hlg.childAlignment = TextAnchor.MiddleLeft;
            hlg.childControlWidth = true;
            hlg.childControlHeight = true;
            hlg.childForceExpandWidth = false;
            hlg.childForceExpandHeight = false;

            // Avatar circle
            var avGo = new GameObject("Avatar", typeof(RectTransform), typeof(Image), typeof(LayoutElement));
            avGo.transform.SetParent(rowGo.transform, false);
            var avLe = avGo.GetComponent<LayoutElement>();
            avLe.preferredWidth = 68f;
            avLe.preferredHeight = 68f;
            Color avatarCol = new Color(0.0f, 0.82f, 0.66f, 1f);
            ColorUtility.TryParseHtmlString(p.ColorHex, out avatarCol);
            var avImg = avGo.GetComponent<Image>();
            avImg.sprite = PartyUiSprites.Circle(avatarCol, Color.white, 3, 96);
            avImg.raycastTarget = false;

            // Name + Crown
            var nameGo = new GameObject("Name", typeof(RectTransform), typeof(TextMeshProUGUI), typeof(LayoutElement));
            nameGo.transform.SetParent(rowGo.transform, false);
            nameGo.GetComponent<LayoutElement>().flexibleWidth = 1f;
            var nameTxt = nameGo.GetComponent<TextMeshProUGUI>();
            if (_defaultFont != null) nameTxt.font = _defaultFont;
            nameTxt.text = isLeader ? $"{p.Name}  ★" : p.Name;
            nameTxt.fontSize = 32f;
            nameTxt.fontStyle = FontStyles.Bold;
            nameTxt.color = isLeader ? new Color(0.98f, 0.82f, 0.36f, 1f) : Color.white;
            nameTxt.alignment = TextAlignmentOptions.MidlineLeft;
            nameTxt.raycastTarget = false;

            // Score badge
            var scoreGo = new GameObject("Score", typeof(RectTransform), typeof(TextMeshProUGUI), typeof(LayoutElement));
            scoreGo.transform.SetParent(rowGo.transform, false);
            scoreGo.GetComponent<LayoutElement>().preferredWidth = 110f;
            var scoreTxt = scoreGo.GetComponent<TextMeshProUGUI>();
            if (_defaultFont != null) scoreTxt.font = _defaultFont;
            scoreTxt.text = $"{p.Score} pts";
            scoreTxt.fontSize = 28f;
            scoreTxt.fontStyle = FontStyles.Bold;
            scoreTxt.color = new Color(0.35f, 0.92f, 0.85f, 1f);
            scoreTxt.alignment = TextAlignmentOptions.Center;
            scoreTxt.raycastTarget = false;

            // +1 button
            CreateSmallRowButton(rowGo.transform, "+1", new Color(0.05f, 0.62f, 0.50f, 1f), 78f, () =>
            {
                PartyAudio.Play("correct");
                p.Score++;
                PartySaveService.Save(_save);
                RefreshPlayersUI();
            });

            // Remove button (only if > 2 players)
            if (_save.Players.Count > 2)
            {
                CreateSmallRowButton(rowGo.transform, "×", new Color(0.65f, 0.16f, 0.26f, 1f), 72f, () =>
                {
                    Tap();
                    _save.Players.RemoveAt(index);
                    PartySaveService.Save(_save);
                    RefreshPlayersUI();
                    RefreshHomeSummary();
                });
            }

            return rowGo;
        }

        private static void CreateSmallRowButton(Transform parent, string label, Color col, float width, UnityEngine.Events.UnityAction onClick)
        {
            var go = new GameObject($"Btn_{label}", typeof(RectTransform), typeof(Image), typeof(Button), typeof(LayoutElement));
            go.transform.SetParent(parent, false);
            var le = go.GetComponent<LayoutElement>();
            le.preferredWidth = width;
            le.preferredHeight = 68f;
            var img = go.GetComponent<Image>();
            img.sprite = PartyUiSprites.RoundedCard(col, col * 0.8f, Color.clear, 18, 0);
            img.type = Image.Type.Sliced;

            var txtGo = new GameObject("Label", typeof(RectTransform), typeof(TextMeshProUGUI));
            txtGo.transform.SetParent(go.transform, false);
            var rt = (RectTransform)txtGo.transform;
            rt.anchorMin = Vector2.zero; rt.anchorMax = Vector2.one;
            rt.offsetMin = Vector2.zero; rt.offsetMax = Vector2.zero;
            var txt = txtGo.GetComponent<TextMeshProUGUI>();
            var f = TMP_Settings.defaultFontAsset ?? Resources.Load<TMP_FontAsset>("Fonts & Materials/LiberationSans SDF");
            if (f != null) txt.font = f;
            txt.text = label;
            txt.fontSize = 28f;
            txt.fontStyle = FontStyles.Bold;
            txt.color = Color.white;
            txt.alignment = TextAlignmentOptions.Center;
            txt.raycastTarget = false;

            var btn = go.GetComponent<Button>();
            btn.onClick.AddListener(onClick);
            PartyUiAnimator.AttachPressBounce(btn);
        }

        // ---------- CUSTOM CARDS ----------
        private void SaveCustomCard()
        {
            string a = _customInputA.text.Trim();
            if (string.IsNullOrEmpty(a))
            {
                PartyAudio.Play("wrong");
                _customStatusText.text = "Please enter a prompt or location first!";
                return;
            }
            var entry = new CustomPromptEntry
            {
                Game = (GameId)_customGameDropdown.value,
                Tier = (VibeTier)_customTierDropdown.value,
                TextA = a,
                TextB = _customInputB.text.Trim()
            };
            _save.CustomPrompts.Add(entry);
            PartySaveService.Save(_save);
            _customInputA.text = string.Empty;
            _customInputB.text = string.Empty;
            PartyAudio.Play("correct");
            _customStatusText.text = $"Saved! ({_save.CustomPrompts.Count} custom cards stored offline)";
            RefreshCustomListUI();
        }

        private void RefreshCustomListUI()
        {
            foreach (var go in _dynamicCustomRows) Destroy(go);
            _dynamicCustomRows.Clear();
            if (_customListContent == null) return;

            for (int i = _save.CustomPrompts.Count - 1; i >= 0; i--)
            {
                int idx = i;
                var c = _save.CustomPrompts[i];
                var rowGo = new GameObject($"Custom_{i}", typeof(RectTransform), typeof(Image), typeof(HorizontalLayoutGroup), typeof(LayoutElement));
                rowGo.transform.SetParent(_customListContent, false);
                rowGo.GetComponent<LayoutElement>().preferredHeight = 96f;
                var img = rowGo.GetComponent<Image>();
                img.sprite = PartyUiSprites.RoundedCard(
                    new Color(0.14f, 0.11f, 0.28f, 1f),
                    new Color(0.10f, 0.08f, 0.22f, 1f),
                    new Color(0.42f, 0.23f, 1f, 0.45f), 20, 2);
                img.type = Image.Type.Sliced;

                var hlg = rowGo.GetComponent<HorizontalLayoutGroup>();
                hlg.padding = new RectOffset(20, 20, 10, 10);
                hlg.spacing = 14f;
                hlg.childAlignment = TextAnchor.MiddleLeft;
                hlg.childControlWidth = true;
                hlg.childControlHeight = true;
                hlg.childForceExpandWidth = false;

                var txtGo = new GameObject("Text", typeof(RectTransform), typeof(TextMeshProUGUI), typeof(LayoutElement));
                txtGo.transform.SetParent(rowGo.transform, false);
                txtGo.GetComponent<LayoutElement>().flexibleWidth = 1f;
                var txt = txtGo.GetComponent<TextMeshProUGUI>();
                if (_defaultFont != null) txt.font = _defaultFont;
                txt.text = $"[{c.Game} · {c.Tier}]  {c.TextA}";
                txt.fontSize = 24f;
                txt.color = Color.white;
                txt.alignment = TextAlignmentOptions.MidlineLeft;
                txt.overflowMode = TextOverflowModes.Ellipsis;
                txt.raycastTarget = false;

                CreateSmallRowButton(rowGo.transform, "×", new Color(0.65f, 0.16f, 0.26f, 1f), 64f, () =>
                {
                    Tap();
                    _save.CustomPrompts.RemoveAt(idx);
                    PartySaveService.Save(_save);
                    RefreshCustomListUI();
                });

                _dynamicCustomRows.Add(rowGo);
            }
        }

        // ---------- SETTINGS & THEMES ----------
        private void RefreshSettingsUI()
        {
            if (_musicToggle != null) _musicToggle.SetIsOnWithoutNotify(_save.MusicOn);
            if (_sfxToggle != null) _sfxToggle.SetIsOnWithoutNotify(_save.SfxOn);
            if (_hapticsToggle != null) _hapticsToggle.SetIsOnWithoutNotify(_save.HapticsOn);
            if (_themeStatusText != null) _themeStatusText.text = $"Equipped Theme: {_save.EquippedTheme}";
            if (_roundsPlayedText != null) _roundsPlayedText.text = $"Total Rounds: {_save.TotalRoundsPlayed}  ·  Host Streak: {_save.PartyStreakDays}d";

            RefreshThemeButtonLabel(_themeNeonLabel, ThemeId.NeonClub, "Neon Club");
            RefreshThemeButtonLabel(_themeCampfireLabel, ThemeId.CozyCampfire, "Cozy Campfire");
            RefreshThemeButtonLabel(_themeArcadeLabel, ThemeId.RetroArcade, "Retro Arcade");
        }

        private void RefreshThemeButtonLabel(TextMeshProUGUI lbl, ThemeId theme, string displayName)
        {
            if (lbl == null) return;
            if (PartyProgressionLogic.IsThemeUnlocked(_save, theme))
            {
                lbl.text = _save.EquippedTheme == theme ? $"{displayName}  ·  EQUIPPED" : $"{displayName}  ·  Unlocked";
                return;
            }
            int prog = PartyProgressionLogic.GetThemeAdProgress(_save, theme);
            int rounds = PartyProgressionLogic.RequiredRoundsForTheme(theme);
            lbl.text = PartyAdsService.IsRewardedReady
                ? $"{displayName}  ·  AD ({prog}/{PartyProgressionLogic.AdsRequiredPerTheme}) or {rounds} Rounds"
                : $"{displayName}  ·  {rounds} Rounds to Unlock";
        }

        private void TryEquipTheme(ThemeId theme)
        {
            _save.EquippedTheme = theme;
            PartySaveService.Save(_save);
            ApplyTheme(theme);
            PartyAudio.Play("win");
            RefreshSettingsUI();
        }

        private void TryEquipOrUnlockTheme(ThemeId theme)
        {
            if (PartyProgressionLogic.IsThemeUnlocked(_save, theme))
            {
                TryEquipTheme(theme);
                return;
            }

            if (PartyAdsService.IsRewardedReady)
            {
                PartyAdsService.ShowRewarded(
                    reward =>
                    {
                        bool unlockedNow = PartyProgressionLogic.AddThemeAdProgress(_save, theme, reward);
                        if (unlockedNow) _save.EquippedTheme = theme;
                        PartySaveService.Save(_save);
                        ApplyTheme(_save.EquippedTheme);
                        PartyAudio.Play("win");
                        RefreshSettingsUI();
                    },
                    () =>
                    {
                        PartyAudio.Play("wrong");
                        if (_themeStatusText != null)
                            _themeStatusText.text = "Ad is loading or offline — play rounds to unlock!";
                    });
            }
            else
            {
                int needed = PartyProgressionLogic.RequiredRoundsForTheme(theme) - Mathf.Max(_save.TotalRoundsPlayed, _save.GamesPlayed);
                PartyAudio.Play("wrong");
                if (_themeStatusText != null)
                    _themeStatusText.text = $"Offline — play {Mathf.Max(1, needed)} more rounds to unlock {theme}!";
            }
        }

        private void ApplyTheme(ThemeId theme)
        {
            if (_backgroundImage == null) return;
            _backgroundImage.color = theme switch
            {
                ThemeId.CozyCampfire => new Color(0.11f, 0.06f, 0.05f, 1f),
                ThemeId.RetroArcade => new Color(0.04f, 0.06f, 0.15f, 1f),
                _ => new Color(0.055f, 0.043f, 0.118f, 1f)
            };
        }

        // ---------- SPY (IMPOSTER) ----------
        private void StartSpy()
        {
            StopAllActiveGameAudioAndRoutines();
            if (_save.Players.Count < 2) return;

            _spyImposterIndex = Random.Range(0, _save.Players.Count);
            _spyPlayerIndex = 0;
            _spyDealStep = 0;
            _spyRevealed = false;
            _spyVotingPhase = false;
            _spyRoundResolved = false;

            var locs = new List<string>();
            foreach (var l in PartyContentBank.SpyLocations) locs.Add(l.Location);
            foreach (var c in _save.CustomPrompts)
                if (c.Game == GameId.Spy) locs.Add(c.TextA);

            _spyLocation = locs[Random.Range(0, locs.Count)];
            _spyTimerSeconds = 120f;
            _spyLastWholeSecond = -1;
            _spyTimerRunning = false;
            _spyTimerText.text = "02:00  DISCUSSION TIMER";
            _spyVoteStatusText.text = "Pass phone to each player, then discuss & vote!";
            UpdateSpyCardVisual(immediate: true);
            BuildSpyVoteRow();
            ShowScreen(_spyPanel, false, null, "music_gameplay");
        }

        private void ToggleSpyReveal()
        {
            if (_spyVotingPhase || _spyRoundResolved) return;
            _spyRevealed = !_spyRevealed;

            if (_spyFlipRoutine != null) StopCoroutine(_spyFlipRoutine);
            _spyFlipRoutine = StartCoroutine(PartyUiAnimator.FlipCard(_spyCardTransform, () =>
            {
                UpdateSpyCardVisual(immediate: false);
                PartyAudio.Play(_spyRevealed ? "reveal" : "card_flip");
            }));
        }

        private void UpdateSpyCardVisual(bool immediate)
        {
            var p = _save.Players[_spyPlayerIndex];
            _spyPlayerPromptText.text = $"PASS PHONE TO:  {p.Name.ToUpperInvariant()}";

            if (_spyRevealed)
            {
                bool isSpy = _spyPlayerIndex == _spyImposterIndex;
                _spyRoleCardText.text = isSpy
                    ? "YOU ARE THE SPY!\n\nBlend in and guess the secret location."
                    : $"SECRET LOCATION:\n\n{_spyLocation.ToUpperInvariant()}";
                if (_spyCardBg != null)
                {
                    _spyCardBg.sprite = PartyUiSprites.RoundedCard(
                        isSpy ? new Color(0.55f, 0.12f, 0.22f, 1f) : new Color(0.04f, 0.24f, 0.34f, 1f),
                        isSpy ? new Color(0.32f, 0.06f, 0.14f, 1f) : new Color(0.02f, 0.14f, 0.22f, 1f),
                        isSpy ? new Color(1f, 0.35f, 0.45f, 1f) : new Color(0.0f, 0.88f, 0.72f, 1f),
                        30, 4);
                    _spyCardBg.type = Image.Type.Sliced;
                }
            }
            else
            {
                _spyRoleCardText.text = "TAP TO REVEAL ROLE\n\n(Keep screen hidden from others)";
                if (_spyCardBg != null)
                {
                    _spyCardBg.sprite = PartyUiSprites.RoundedCard(
                        new Color(0.11f, 0.16f, 0.32f, 1f),
                        new Color(0.07f, 0.10f, 0.22f, 1f),
                        new Color(0.0f, 0.78f, 0.68f, 0.85f),
                        30, 3);
                    _spyCardBg.type = Image.Type.Sliced;
                }
            }

            if (immediate && _spyCardTransform != null)
                _spyCardTransform.localScale = Vector3.one;
        }

        private void NextSpyPlayer()
        {
            if (_spyVotingPhase || _spyRoundResolved) return;
            PartyAudio.Play("card_flip");
            _spyRevealed = false;
            _spyDealStep++;

            if (_spyDealStep >= _save.Players.Count)
            {
                _spyVotingPhase = true;
                _spyTimerRunning = true;
                _spyPlayerPromptText.text = "DISCUSSION & VOTING";
                _spyRoleCardText.text = "ALL ROLES DEALT!\n\nDiscuss for 02:00 and tap a player below to vote out the Spy.";
                _spyVoteStatusText.text = "Tap a player card below to cast the group vote!";
                StartCoroutine(PartyUiAnimator.PopIn(_spyCardTransform));
                return;
            }

            _spyPlayerIndex = (_spyPlayerIndex + 1) % _save.Players.Count;
            if (_spyFlipRoutine != null) StopCoroutine(_spyFlipRoutine);
            _spyFlipRoutine = StartCoroutine(PartyUiAnimator.FlipCard(_spyCardTransform, () =>
            {
                UpdateSpyCardVisual(immediate: false);
            }));
        }

        private void BuildSpyVoteRow()
        {
            foreach (var go in _dynamicSpyVoteCards) Destroy(go);
            _dynamicSpyVoteCards.Clear();
            if (_spyVoteRowContent == null) return;

            int topScore = int.MinValue;
            foreach (var p in _save.Players)
                if (p.Score > topScore) topScore = p.Score;

            for (int i = 0; i < _save.Players.Count; i++)
            {
                int idx = i;
                var p = _save.Players[i];
                bool isLeader = topScore > 0 && p.Score == topScore;

                var card = new GameObject($"VoteCard_{i}", typeof(RectTransform), typeof(Image), typeof(Button), typeof(LayoutElement));
                card.transform.SetParent(_spyVoteRowContent, false);
                var le = card.GetComponent<LayoutElement>();
                le.preferredWidth = 156f;
                le.preferredHeight = 164f;

                Color avCol = new Color(0.0f, 0.82f, 0.66f, 1f);
                ColorUtility.TryParseHtmlString(p.ColorHex, out avCol);

                var img = card.GetComponent<Image>();
                img.sprite = PartyUiSprites.RoundedCard(
                    new Color(0.14f, 0.11f, 0.28f, 1f),
                    new Color(0.09f, 0.07f, 0.20f, 1f),
                    isLeader ? new Color(0.96f, 0.77f, 0.32f, 0.95f) : avCol,
                    22, 3);
                img.type = Image.Type.Sliced;

                var avGo = new GameObject("Avatar", typeof(RectTransform), typeof(Image));
                avGo.transform.SetParent(card.transform, false);
                var avRt = (RectTransform)avGo.transform;
                avRt.anchorMin = new Vector2(0.5f, 0.62f);
                avRt.anchorMax = new Vector2(0.5f, 0.62f);
                avRt.sizeDelta = new Vector2(64f, 64f);
                var avImg = avGo.GetComponent<Image>();
                avImg.sprite = PartyUiSprites.Circle(avCol, Color.white, 3, 96);
                avImg.raycastTarget = false;

                var nameGo = new GameObject("Name", typeof(RectTransform), typeof(TextMeshProUGUI));
                nameGo.transform.SetParent(card.transform, false);
                var nRt = nameGo.transform as RectTransform;
                if (nRt != null)
                {
                    nRt.anchorMin = new Vector2(0.05f, 0.05f);
                    nRt.anchorMax = new Vector2(0.95f, 0.42f);
                    nRt.offsetMin = Vector2.zero; nRt.offsetMax = Vector2.zero;
                }
                var nTxt = nameGo.GetComponent<TextMeshProUGUI>();
                if (_defaultFont != null) nTxt.font = _defaultFont;
                nTxt.text = isLeader ? $"★ {p.Name}" : p.Name;
                nTxt.fontSize = 22f;
                nTxt.fontStyle = FontStyles.Bold;
                nTxt.color = Color.white;
                nTxt.alignment = TextAlignmentOptions.Center;
                nTxt.overflowMode = TextOverflowModes.Ellipsis;
                nTxt.raycastTarget = false;

                var btn = card.GetComponent<Button>();
                btn.onClick.AddListener(() => CastSpyVote(idx));
                PartyUiAnimator.AttachPressBounce(btn);
                _dynamicSpyVoteCards.Add(card);
            }
        }

        private void CastSpyVote(int votedIdx)
        {
            if (_spyRoundResolved) return;
            _spyRoundResolved = true;
            _spyTimerRunning = false;

            if (_spyVoteRoutine != null) StopCoroutine(_spyVoteRoutine);
            _spyVoteRoutine = StartCoroutine(ResolveSpyVoteRoutine(votedIdx));
        }

        private IEnumerator ResolveSpyVoteRoutine(int votedIdx)
        {
            PartyAudio.Play("vote_drumroll");
            _spyVoteStatusText.text = $"Locking vote on {_save.Players[votedIdx].Name}...";
            yield return new WaitForSecondsRealtime(0.85f);

            PartyAudio.Play("vote_lock");
            yield return new WaitForSecondsRealtime(0.25f);

            var realSpy = _save.Players[_spyImposterIndex];
            bool caught = votedIdx == _spyImposterIndex;

            if (caught)
            {
                for (int i = 0; i < _save.Players.Count; i++)
                    if (i != _spyImposterIndex) _save.Players[i].Score += 1;
                PartyAudio.Play("win");
                _spyVoteStatusText.text = $"CAUGHT! {realSpy.Name} WAS THE SPY! (+1 Citizens)";
            }
            else
            {
                realSpy.Score += 2;
                PartyAudio.Play("loss");
                _spyVoteStatusText.text = $"WRONG VOTE! {realSpy.Name} WAS THE SPY! (+2 Spy)";
            }

            PartyAudio.Play("reveal");
            _spyRoleCardText.text = caught
                ? $"SPY CAUGHT!\n\n{realSpy.Name} was the Spy at {_spyLocation}."
                : $"SPY ESCAPED!\n\n{realSpy.Name} was the Spy at {_spyLocation}.";
            StartCoroutine(PartyUiAnimator.PopIn(_spyCardTransform));
            IncrementRoundsPlayed();
            BuildSpyVoteRow();
        }

        // ---------- WOULD YOU RATHER ----------
        private void StartWyr()
        {
            StopAllActiveGameAudioAndRoutines();
            ShowScreen(_wyrPanel, false, null, "music_gameplay");
            UpdateWyrTierButtons();
            NextWyrPrompt();
        }

        private void PickWyrOption(bool pickedA)
        {
            PartyAudio.Play("correct");
            StartCoroutine(PartyUiAnimator.PopIn(pickedA ? _wyrCardARect : _wyrCardBRect));
            NextWyrPrompt();
        }

        private void NextWyrPrompt()
        {
            var pool = new List<WyrPrompt>();
            foreach (var p in PartyContentBank.WyrPrompts)
                if (p.Tier == _activeTier) pool.Add(p);
            foreach (var c in _save.CustomPrompts)
                if (c.Game == GameId.WouldYouRather && c.Tier == _activeTier)
                    pool.Add(new WyrPrompt { OptionA = c.TextA, OptionB = string.IsNullOrEmpty(c.TextB) ? "Pass" : c.TextB, Tier = c.Tier });

            if (pool.Count == 0) pool.AddRange(PartyContentBank.WyrPrompts);
            var chosen = pool[Random.Range(0, pool.Count)];
            _wyrTierText.text = $"WOULD YOU RATHER · {_activeTier.ToString().ToUpperInvariant()}";

            StartCoroutine(PartyUiAnimator.FlipCard(_wyrCardARect, () => _wyrOptionAText.text = chosen.OptionA));
            StartCoroutine(PartyUiAnimator.FlipCard(_wyrCardBRect, () => _wyrOptionBText.text = chosen.OptionB));
            UpdateWyrTierButtons();
            RefreshSkipLabels();
        }

        // ---------- NEVER HAVE I EVER ----------
        private void StartNhie()
        {
            StopAllActiveGameAudioAndRoutines();
            ShowScreen(_nhiePanel, false, null, "music_gameplay");
            UpdateNhieTierButtons();
            NextNhiePrompt();
        }

        private void NextNhiePrompt()
        {
            var pool = new List<TextPrompt>();
            foreach (var p in PartyContentBank.NhiePrompts)
                if (p.Tier == _activeTier) pool.Add(p);
            foreach (var c in _save.CustomPrompts)
                if (c.Game == GameId.NeverHaveIEver && c.Tier == _activeTier)
                    pool.Add(new TextPrompt { Text = c.TextA, Tier = c.Tier });

            if (pool.Count == 0) pool.AddRange(PartyContentBank.NhiePrompts);
            var chosen = pool[Random.Range(0, pool.Count)];
            _nhiePlayerText.text = $"{CurrentPlayer().Name}'s Turn";
            StartCoroutine(PartyUiAnimator.FlipCard(_nhieCardRect, () => _nhiePromptText.text = chosen.Text));
            UpdateNhieTierButtons();
        }

        // ---------- TRUTH OR DARE ----------
        private void StartTruthOrDare()
        {
            StopAllActiveGameAudioAndRoutines();
            ShowScreen(_truthDarePanel, false, null, "music_gameplay");
            UpdateTdPlayerLabel();
            UpdateTdTierButtons();
            _tdTypeBadgeText.text = "TAP SPIN!";
            _tdPromptText.text = "Spin the neon wheel for Truth or Dare!";
            RefreshSkipLabels();
        }

        private void UpdateTdPlayerLabel() => _tdPlayerText.text = $"{CurrentPlayer().Name}'s Turn";

        private void SpinTruthOrDare()
        {
            if (_tdSpinning) return;
            _tdSpinRoutine = StartCoroutine(SpinWheelRoutine());
        }

        private IEnumerator SpinWheelRoutine()
        {
            _tdSpinning = true;
            PartyAudio.Play("wheel_spin");
            float startZ = _tdWheelTransform.localEulerAngles.z;
            float delta = 1080f + Random.Range(0f, 360f);
            float elapsed = 0f;
            const float duration = 1.65f;

            while (elapsed < duration)
            {
                elapsed += Time.unscaledDeltaTime;
                float t = Mathf.Clamp01(elapsed / duration);
                float easeOut = 1f - Mathf.Pow(1f - t, 3f);
                _tdWheelTransform.localEulerAngles = new Vector3(0f, 0f, startZ - delta * easeOut);
                yield return null;
            }

            _tdSpinning = false;
            bool isTruth = Random.value > 0.5f;
            PartyAudio.Play("reveal");
            ShowTruthOrDarePrompt(isTruth);
            IncrementRoundsPlayed();
        }

        private void ShowTruthOrDarePrompt(bool isTruth)
        {
            var source = isTruth ? PartyContentBank.TruthPrompts : PartyContentBank.DarePrompts;
            var pool = new List<string>();
            foreach (var p in source)
                if (p.Tier == _activeTier) pool.Add(p.Text);
            foreach (var c in _save.CustomPrompts)
                if (c.Game == GameId.TruthOrDare && c.Tier == _activeTier)
                    pool.Add(c.TextA);

            if (pool.Count == 0)
                foreach (var p in source) pool.Add(p.Text);

            _tdTypeBadgeText.text = isTruth ? "TRUTH" : "DARE";
            _tdPromptText.text = pool[Random.Range(0, pool.Count)];
            StartCoroutine(PartyUiAnimator.PopIn(_tdCardRect));
        }

        // ---------- 5-SECOND BOMB ----------
        private void StartBombScreen()
        {
            StopAllActiveGameAudioAndRoutines();
            ShowScreen(_bombPanel, false, null, "music_gameplay");
            UpdateBombTierButtons();
            _bombPlayerText.text = $"{CurrentPlayer().Name} holds the Bomb!";
            _bombTimerText.text = "5.00s";
            _bombTimerText.color = new Color(0.20f, 0.88f, 0.62f, 1f);
            _bombPromptText.text = "Tap START BOMB and pass before it explodes!";
            _bombStartBtn.interactable = true;
            _bombPassBtn.interactable = false;
        }

        private void StartBombCountdown()
        {
            var pool = new List<string>();
            foreach (var p in PartyContentBank.BombPrompts)
                if (p.Tier == _activeTier) pool.Add(p.Text);
            foreach (var c in _save.CustomPrompts)
                if (c.Game == GameId.FiveSecondBomb && c.Tier == _activeTier)
                    pool.Add(c.TextA);
            if (pool.Count == 0)
                foreach (var p in PartyContentBank.BombPrompts) pool.Add(p.Text);

            _bombPromptText.text = pool[Random.Range(0, pool.Count)];
            _bombSeconds = 5.0f;
            _bombLastWholeSecond = 6;
            _bombRunning = true;
            _bombStartBtn.interactable = false;
            _bombPassBtn.interactable = true;
            PartyAudio.Music("music_bomb");
            StartCoroutine(PartyUiAnimator.PopIn(_bombCardRect));
        }

        private void PassBomb()
        {
            if (!_bombRunning) return;
            _bombRunning = false;
            PartyAudio.Play("correct");
            PartyAudio.Music("music_gameplay");
            AwardCurrentPlayer(1);
            AdvancePlayer();
            _bombPlayerText.text = $"{CurrentPlayer().Name} holds the Bomb!";
            _bombTimerText.text = "SAFE! +1 PT";
            _bombTimerText.color = new Color(0.20f, 0.88f, 0.62f, 1f);
            _bombStartBtn.interactable = true;
            _bombPassBtn.interactable = false;
            IncrementRoundsPlayed();
        }

        // ---------- HELPERS ----------
        private void SetTier(VibeTier tier, System.Action onChanged)
        {
            Tap();
            _activeTier = tier;
            onChanged?.Invoke();
        }

        private void UpdateWyrTierButtons() => StyleTierButtons(_wyrChillBtn, _wyrChaoticBtn, _wyrLateBtn);
        private void UpdateNhieTierButtons() => StyleTierButtons(_nhieChillBtn, _nhieChaoticBtn, _nhieLateBtn);
        private void UpdateTdTierButtons() => StyleTierButtons(_tdChillBtn, _tdChaoticBtn, _tdLateBtn);
        private void UpdateBombTierButtons() => StyleTierButtons(_bombChillBtn, _bombChaoticBtn, _bombLateBtn);

        private void StyleTierButtons(Button chill, Button chaotic, Button late)
        {
            SetTierBtn(chill, _activeTier == VibeTier.Chill);
            SetTierBtn(chaotic, _activeTier == VibeTier.Chaotic);
            SetTierBtn(late, _activeTier == VibeTier.LateNight);
        }

        private static void SetTierBtn(Button btn, bool active)
        {
            if (btn == null) return;
            var img = btn.GetComponent<Image>();
            if (img != null)
            {
                img.color = active ? new Color(0.46f, 0.25f, 1f, 1f) : new Color(0.14f, 0.11f, 0.28f, 0.85f);
            }
        }

        // ---------- RETENTION, REWARDED HOOKS & RECAP ----------
        private void TrySelectLateNight(System.Action onUnlocked)
        {
            if (_save.UnlockedLateNight || _lateNightSessionTrial)
            {
                SetTier(VibeTier.LateNight, onUnlocked);
                return;
            }

            Tap();
            _pendingLateNightCallback = onUnlocked;
            if (_lateNightModal != null)
            {
                bool adReady = PartyAdsService.IsRewardedReady;
                if (_lateNightDescText != null)
                    _lateNightDescText.text = adReady
                        ? "Unlock Late Night (wild & deep prompts) permanently by watching 1 short rewarded ad!"
                        : "You're offline! Enjoy a Free Trial of Late Night for this party session.";
                if (_lateNightUnlockAdLabel != null)
                    _lateNightUnlockAdLabel.text = adReady ? "UNLOCK WITH AD (1x)" : "OFFLINE — FREE TRIAL ROUND";
                _lateNightModal.SetActive(true);
            }
        }

        private void HandleLateNightUnlockClick()
        {
            if (PartyAdsService.IsRewardedReady)
            {
                PartyAdsService.ShowRewarded(
                    _ =>
                    {
                        _save.UnlockedLateNight = true;
                        PartySaveService.Save(_save);
                        PartyAudio.Play("win");
                        if (_lateNightModal != null) _lateNightModal.SetActive(false);
                        var cb = _pendingLateNightCallback;
                        _pendingLateNightCallback = null;
                        SetTier(VibeTier.LateNight, cb);
                    },
                    () =>
                    {
                        _lateNightSessionTrial = true;
                        PartyAudio.Play("correct");
                        if (_lateNightModal != null) _lateNightModal.SetActive(false);
                        var cb = _pendingLateNightCallback;
                        _pendingLateNightCallback = null;
                        SetTier(VibeTier.LateNight, cb);
                    });
            }
            else
            {
                _lateNightSessionTrial = true;
                PartyAudio.Play("correct");
                if (_lateNightModal != null) _lateNightModal.SetActive(false);
                var cb = _pendingLateNightCallback;
                _pendingLateNightCallback = null;
                SetTier(VibeTier.LateNight, cb);
            }
        }

        private void TryConsumeSkipOrWatchAd(System.Action onSkip)
        {
            if (_freeSkipsRemaining > 0)
            {
                _freeSkipsRemaining--;
                PartyAudio.Play("card_flip");
                RefreshSkipLabels();
                onSkip?.Invoke();
                return;
            }

            if (PartyAdsService.IsRewardedReady)
            {
                PartyAdsService.ShowRewarded(
                    _ =>
                    {
                        _freeSkipsRemaining += 2;
                        PartyAudio.Play("win");
                        RefreshSkipLabels();
                        onSkip?.Invoke();
                    },
                    () =>
                    {
                        PartyAudio.Play("card_flip");
                        onSkip?.Invoke();
                    });
            }
            else
            {
                PartyAudio.Play("card_flip");
                onSkip?.Invoke();
            }
        }

        private void RefreshSkipLabels()
        {
            string label = _freeSkipsRemaining > 0
                ? $"SKIP ({_freeSkipsRemaining} FREE)"
                : (PartyAdsService.IsRewardedReady ? "AD +2 SKIPS" : "FREE REROLL (OFFLINE)");
            if (_wyrNextLabel != null) _wyrNextLabel.text = label;
            if (_tdSkipLabel != null) _tdSkipLabel.text = label;
        }

        private void OpenPartyRecap()
        {
            foreach (var go in _dynamicRecapRows) Destroy(go);
            _dynamicRecapRows.Clear();

            var awards = PartyProgressionLogic.BuildRecapAwards(_save.Players);
            if (_recapSummaryText != null)
                _recapSummaryText.text = $"Total Rounds: {_save.TotalRoundsPlayed}  ·  Host Streak: {_save.PartyStreakDays}d";

            if (_recapListContent != null)
            {
                for (int i = 0; i < awards.Count; i++)
                {
                    var a = awards[i];
                    var row = new GameObject($"Award_{i}", typeof(RectTransform), typeof(Image), typeof(HorizontalLayoutGroup), typeof(LayoutElement));
                    row.transform.SetParent(_recapListContent, false);
                    row.GetComponent<LayoutElement>().preferredHeight = 104f;

                    var img = row.GetComponent<Image>();
                    img.sprite = PartyUiSprites.RoundedCard(
                        new Color(0.16f, 0.12f, 0.34f, 1f),
                        new Color(0.10f, 0.08f, 0.22f, 1f),
                        i == 0 ? new Color(0.98f, 0.80f, 0.32f, 0.95f) : new Color(0.42f, 0.23f, 1f, 0.55f),
                        24, 3);
                    img.type = Image.Type.Sliced;

                    var hlg = row.GetComponent<HorizontalLayoutGroup>();
                    hlg.padding = new RectOffset(22, 22, 12, 12);
                    hlg.spacing = 16f;
                    hlg.childAlignment = TextAnchor.MiddleLeft;
                    hlg.childControlWidth = true;
                    hlg.childControlHeight = true;
                    hlg.childForceExpandWidth = false;

                    var txtGo = new GameObject("AwardText", typeof(RectTransform), typeof(TextMeshProUGUI), typeof(LayoutElement));
                    txtGo.transform.SetParent(row.transform, false);
                    txtGo.GetComponent<LayoutElement>().flexibleWidth = 1f;
                    var txt = txtGo.GetComponent<TextMeshProUGUI>();
                    if (_defaultFont != null) txt.font = _defaultFont;
                    txt.text = $"#{i + 1}  {a.PlayerName}  —  {a.Title}";
                    txt.fontSize = 28f;
                    txt.fontStyle = FontStyles.Bold;
                    txt.color = i == 0 ? new Color(0.98f, 0.82f, 0.36f, 1f) : Color.white;
                    txt.alignment = TextAlignmentOptions.MidlineLeft;
                    txt.raycastTarget = false;

                    var ptsGo = new GameObject("Score", typeof(RectTransform), typeof(TextMeshProUGUI), typeof(LayoutElement));
                    ptsGo.transform.SetParent(row.transform, false);
                    ptsGo.GetComponent<LayoutElement>().preferredWidth = 120f;
                    var pts = ptsGo.GetComponent<TextMeshProUGUI>();
                    if (_defaultFont != null) pts.font = _defaultFont;
                    pts.text = $"{a.Score} pts";
                    pts.fontSize = 28f;
                    pts.fontStyle = FontStyles.Bold;
                    pts.color = new Color(0.35f, 0.92f, 0.85f, 1f);
                    pts.alignment = TextAlignmentOptions.Center;
                    pts.raycastTarget = false;

                    _dynamicRecapRows.Add(row);
                }
            }

            PartyAudio.Play("win");
            ShowScreen(_recapPanel, false, null, "music_menu");
            PartyAdsService.TryShowInterstitial(2);
        }

        private void IncrementRoundsPlayed()
        {
            _save.GamesPlayed++;
            _save.TotalRoundsPlayed++;
            PartySaveService.Save(_save);
            PartyAdsService.TryShowInterstitial(2);
        }

        private void TriggerHaptic()
        {
#if UNITY_ANDROID && !UNITY_EDITOR
            if (_save.HapticsOn) Handheld.Vibrate();
#endif
        }
    }
}
