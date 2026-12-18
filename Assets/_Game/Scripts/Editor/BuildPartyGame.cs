using System.Collections.Generic;
using System.IO;
using System.Reflection;
using PartyGame.Ads;
using PartyGame.App;
using PartyGame.UI;
using TMPro;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.InputSystem.UI;
using UnityEngine.UI;

namespace PartyGame.Editor
{
    public static class BuildPartyGame
    {
        private const string MainScenePath = "Assets/_Game/Scenes/Main.unity";
        private const string OutputDir = "Builds/Android";
        private const string AabPath = "Builds/Android/PartyNightStudio.aab";
        private const string ApkPath = "Builds/Android/PartyNightStudio.apk";
        private const string KeystorePath = "Keystore/kodessy-partynight.keystore";
        private const string AppIconPath = "Assets/_Game/Art/AppIcon.jpg";
        private static TMP_FontAsset _cachedFont;

        private static TMP_FontAsset GetDefaultFont()
        {
            if (_cachedFont != null) return _cachedFont;
            _cachedFont = AssetDatabase.LoadAssetAtPath<TMP_FontAsset>("Assets/TextMesh Pro/Resources/Fonts & Materials/LiberationSans SDF.asset");
            if (_cachedFont == null) _cachedFont = TMP_Settings.defaultFontAsset;
            return _cachedFont;
        }

        [MenuItem("Tools/PartyGame/1. Build Scene")]
        public static void BuildScene()
        {
            Directory.CreateDirectory("Assets/_Game/Scenes");
            Directory.CreateDirectory("Assets/_Game/Art");

            var scene = EditorSceneManager.NewScene(NewSceneSetup.DefaultGameObjects, NewSceneMode.Single);
            var canvasGo = new GameObject("PartyCanvas", typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
            var canvas = canvasGo.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            var scaler = canvasGo.GetComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(1080, 1920);
            scaler.matchWidthOrHeight = 0.5f;
            canvasGo.AddComponent<PartyResponsiveCanvas>();

            if (Object.FindAnyObjectByType<EventSystem>() == null)
                new GameObject("EventSystem", typeof(EventSystem), typeof(InputSystemUIInputModule));

            // Full-bleed themed background
            var bgImg = CreateFullStretchPanel("Background", canvas.transform, new Color(0.055f, 0.043f, 0.118f, 1f)).GetComponent<Image>();

            // SafeArea Root
            var safeRoot = CreateFullStretchPanel("SafeAreaRoot", canvas.transform, Color.clear);
            safeRoot.AddComponent<PartySafeArea>();

            // Content Area (above BottomNav when visible)
            var contentArea = CreateFullStretchPanel("ContentArea", safeRoot.transform, Color.clear);
            var contentRt = (RectTransform)contentArea.transform;
            contentRt.offsetMin = new Vector2(0, 156);

            // Persistent Bottom Nav Bar
            var navBar = CreatePanel("BottomNav", safeRoot.transform, new Color(0.07f, 0.055f, 0.15f, 0.98f));
            var navRt = (RectTransform)navBar.transform;
            navRt.anchorMin = new Vector2(0, 0);
            navRt.anchorMax = new Vector2(1, 0);
            navRt.pivot = new Vector2(0.5f, 0);
            navRt.anchoredPosition = Vector2.zero;
            navRt.sizeDelta = new Vector2(0, 156);
            var navHlg = navBar.AddComponent<HorizontalLayoutGroup>();
            navHlg.padding = new RectOffset(24, 24, 18, 22);
            navHlg.spacing = 16;
            navHlg.childControlWidth = true;
            navHlg.childControlHeight = true;
            navHlg.childForceExpandWidth = true;
            navHlg.childForceExpandHeight = true;

            var navHome = CreateRoundedButton("NavHome", navBar.transform, "Home", new Color(0.42f, 0.23f, 1f, 1f), 26);
            var navPlayers = CreateRoundedButton("NavPlayers", navBar.transform, "Players", new Color(0.12f, 0.10f, 0.24f, 0.9f), 26);
            var navCustom = CreateRoundedButton("NavCustom", navBar.transform, "Custom", new Color(0.12f, 0.10f, 0.24f, 0.9f), 26);
            var navSettings = CreateRoundedButton("NavSettings", navBar.transform, "Settings", new Color(0.12f, 0.10f, 0.24f, 0.9f), 26);

            // 1. HOME PANEL (Scrollable VerticalLayoutGroup matching Screenshot 1)
            var homePanel = CreateFullStretchPanel("HomePanel", contentArea.transform, Color.clear);
            var homeScroll = CreateScrollColumn("HomeScroll", homePanel.transform, out var homeContent, 24, new RectOffset(44, 44, 34, 34));

            CreateLayoutText("HomeTitle", homeContent, "PARTY NIGHT STUDIO", 48, FontStyles.Bold, new Color(0.95f, 0.48f, 0.92f, 1f), 68);
            CreateLayoutText("HomeSub", homeContent, "PASS & PLAY  ·  ZERO WIFI NEEDED", 24, FontStyles.Bold, new Color(0.35f, 0.92f, 0.85f, 1f), 36);

            // Player Roster Pill
            var playersPillGo = new GameObject("PlayersPill", typeof(RectTransform), typeof(Image), typeof(Button), typeof(HorizontalLayoutGroup), typeof(LayoutElement));
            playersPillGo.transform.SetParent(homeContent, false);
            playersPillGo.GetComponent<LayoutElement>().preferredHeight = 96;
            var playersPillImg = playersPillGo.GetComponent<Image>();
            var playersPillBtn = playersPillGo.GetComponent<Button>();
            var pillHlg = playersPillGo.GetComponent<HorizontalLayoutGroup>();
            pillHlg.padding = new RectOffset(28, 28, 12, 12);
            pillHlg.spacing = 10;
            pillHlg.childAlignment = TextAnchor.MiddleCenter;
            pillHlg.childControlWidth = false;
            pillHlg.childControlHeight = false;

            var avatarDots = new Image[4];
            for (int i = 0; i < 4; i++)
            {
                var dotGo = new GameObject($"Dot_{i}", typeof(RectTransform), typeof(Image), typeof(LayoutElement));
                dotGo.transform.SetParent(playersPillGo.transform, false);
                dotGo.GetComponent<LayoutElement>().preferredWidth = 36;
                dotGo.GetComponent<LayoutElement>().preferredHeight = 36;
                ((RectTransform)dotGo.transform).sizeDelta = new Vector2(36, 36);
                avatarDots[i] = dotGo.GetComponent<Image>();
            }
            var playersReadyTxt = CreateLayoutText("PlayersReadyText", playersPillGo.transform, "4 Players Ready · Offline", 28, FontStyles.Bold, Color.white, 48);
            playersReadyTxt.rectTransform.sizeDelta = new Vector2(420, 48);

            var hostStreakTxt = CreateLayoutText("HostStreakText", homeContent, "Host Streak: 1d  ·  1/3 Themes  ·  2/3 Vibes Open", 24, FontStyles.Bold, new Color(0.96f, 0.77f, 0.32f, 1f), 36);

            // 5 Gradient Game Cards
            var spyCard = CreateHomeGameCard("SpyCard", homeContent, "Spy", "Find the Imposter · 02:00 Timer", new Color(0.02f, 0.56f, 0.76f, 1f), out var spyIcon);
            var wyrCard = CreateHomeGameCard("WyrCard", homeContent, "Would You Rather", "Tough Choices · 3 Vibe Tiers", new Color(0.88f, 0.50f, 0.04f, 1f), out var wyrIcon);
            var nhieCard = CreateHomeGameCard("NhieCard", homeContent, "Never Have I Ever", "Confess & Score · Pass & Play", new Color(0.84f, 0.16f, 0.46f, 1f), out var nhieIcon);
            var tdCard = CreateHomeGameCard("TruthDareCard", homeContent, "Truth or Dare", "Neon Spin Wheel · 3 Vibe Tiers", new Color(0.80f, 0.14f, 0.20f, 1f), out var tdIcon);
            var bombCard = CreateHomeGameCard("BombCard", homeContent, "5-Second Bomb", "Hot Potato · Beat the Clock", new Color(0.05f, 0.58f, 0.40f, 1f), out var bombIcon);

            // 2. PLAYERS PANEL
            var playersPanel = CreateFullStretchPanel("PlayersPanel", contentArea.transform, Color.clear);
            var playersVlg = CreateVlgRoot("PlayersRoot", playersPanel.transform, 18, new RectOffset(40, 40, 30, 24));
            CreateLayoutText("PlayersHeader", playersVlg, "PLAYERS & SCOREBOARD", 40, FontStyles.Bold, new Color(0.96f, 0.77f, 0.32f, 1f), 60);
            var playersCountLbl = CreateLayoutText("PlayersCount", playersVlg, "4 / 12 Players", 24, FontStyles.Normal, new Color(0.65f, 0.85f, 0.92f, 1f), 32);

            var addRow = CreateHlgRow("AddPlayerRow", playersVlg, 14, 90);
            var playerInput = CreateInputField("PlayerNameInput", addRow, "Enter player name...", 1f);
            var addPlayerBtn = CreateRoundedButton("AddPlayerBtn", addRow, "+ ADD", new Color(0.02f, 0.65f, 0.55f, 1f), 28, 210);

            CreateScrollColumn("PlayersListScroll", playersVlg, out var playersListContent, 14, new RectOffset(0, 0, 8, 8), flexibleHeight: true);
            var playersBottomRow = CreateHlgRow("PlayersBottomRow", playersVlg, 14, 86);
            var resetScoresBtn = CreateRoundedButton("ResetScoresBtn", playersBottomRow, "Reset Scores", new Color(0.48f, 0.16f, 0.26f, 1f), 26);
            var openRecapBtn = CreateRoundedButton("OpenRecapBtn", playersBottomRow, "Party Recap & Awards", new Color(0.42f, 0.23f, 1f, 1f), 26);
            playersPanel.SetActive(false);

            // 3. CUSTOM CARDS PANEL
            var customPanel = CreateFullStretchPanel("CustomPanel", contentArea.transform, Color.clear);
            var customVlg = CreateVlgRoot("CustomRoot", customPanel.transform, 16, new RectOffset(40, 40, 30, 24));
            CreateLayoutText("CustomHeader", customVlg, "CUSTOM PARTY CARDS", 40, FontStyles.Bold, new Color(0.96f, 0.77f, 0.32f, 1f), 60);

            var ddRow = CreateHlgRow("DropdownRow", customVlg, 16, 88);
            var customGameDd = CreateDropdown("GameDropdown", ddRow, new[] { "Spy", "Would You Rather", "Never Have I Ever", "Truth or Dare", "5-Second Bomb" });
            var customTierDd = CreateDropdown("TierDropdown", ddRow, new[] { "Chill", "Chaotic", "Late Night" });

            var customInA = CreateInputField("CustomInputA", customVlg, "Prompt / Location / Option A...", 0f, 96);
            var customInB = CreateInputField("CustomInputB", customVlg, "Option B (for Would You Rather only)...", 0f, 96);
            var saveCustomBtn = CreateRoundedButton("SaveCustomBtn", customVlg, "SAVE CUSTOM CARD", new Color(0.42f, 0.23f, 1f, 1f), 28, 0, 92);
            var customStatusTxt = CreateLayoutText("CustomStatusText", customVlg, "Add your own custom prompts — stored offline!", 24, FontStyles.Normal, new Color(0.75f, 0.72f, 0.92f, 1f), 38);
            CreateScrollColumn("CustomListScroll", customVlg, out var customListContent, 12, new RectOffset(0, 0, 6, 6), flexibleHeight: true);
            customPanel.SetActive(false);

            // 4. SETTINGS PANEL ($300 4K Designer Polish)
            var settingsPanel = CreateFullStretchPanel("SettingsPanel", contentArea.transform, Color.clear);
            CreateScrollColumn("SettingsScroll", settingsPanel.transform, out var settingsVlg, 20, new RectOffset(40, 40, 30, 30));
            CreateLayoutText("SettingsHeader", settingsVlg, "SETTINGS & STUDIO", 42, FontStyles.Bold, new Color(0.96f, 0.77f, 0.32f, 1f), 60);

            var audioSection = CreateSectionCard("AudioSection", settingsVlg, "AUDIO & HAPTICS");
            var musicTgl = CreateToggleRow("MusicToggle", audioSection, "Background Music");
            var sfxTgl = CreateToggleRow("SfxToggle", audioSection, "Sound Effects (SFX)");
            var hapticsTgl = CreateToggleRow("HapticsToggle", audioSection, "Haptics / Vibration");

            var themeSection = CreateSectionCard("ThemeSection", settingsVlg, "VISUAL THEMES");
            var themeStatusTxt = CreateLayoutText("ThemeStatusText", themeSection, "Equipped Theme: NeonClub", 26, FontStyles.Bold, new Color(0.35f, 0.92f, 0.85f, 1f), 40);
            var roundsPlayedTxt = CreateLayoutText("RoundsPlayedText", themeSection, "Total Party Rounds Played: 0", 22, FontStyles.Normal, new Color(0.75f, 0.72f, 0.92f, 1f), 32);
            var themeNeonBtn = CreateRoundedButton("ThemeNeonBtn", themeSection, "Neon Club  ·  Unlocked", new Color(0.42f, 0.23f, 1f, 1f), 26, 0, 88);
            var themeCampBtn = CreateRoundedButton("ThemeCampfireBtn", themeSection, "Cozy Campfire  ·  5 Rounds", new Color(0.62f, 0.28f, 0.14f, 1f), 26, 0, 88);
            var themeArcadeBtn = CreateRoundedButton("ThemeArcadeBtn", themeSection, "Retro Arcade  ·  15 Rounds", new Color(0.12f, 0.28f, 0.65f, 1f), 26, 0, 88);
            var watchRewardedBtn = CreateRoundedButton("WatchRewardedAdBtn", themeSection, "Watch Ad  ·  +1 Round Unlock", new Color(0.05f, 0.60f, 0.45f, 1f), 26, 0, 88);

            CreateLayoutText("PrivacyNote", settingsVlg, "Party Night Studio · Kodessy Offline Edition\n100% Offline · Zero Ads · kodessy.com/privacy", 22, FontStyles.Normal, new Color(0.60f, 0.58f, 0.78f, 1f), 64);
            settingsPanel.SetActive(false);

            // 5. SPY PANEL (Matches Screenshot 2)
            var spyPanel = CreateFullStretchPanel("SpyPanel", contentArea.transform, Color.clear);
            var spyVlg = CreateVlgRoot("SpyRoot", spyPanel.transform, 18, new RectOffset(38, 38, 24, 24));
            var spyTopRow = CreateHlgRow("SpyTop", spyVlg, 12, 76);
            var spyBackBtn = CreateRoundedButton("SpyBack", spyTopRow, "← Back", new Color(0.18f, 0.15f, 0.34f, 1f), 26, 170);
            CreateLayoutText("SpyTitle", spyTopRow, "FIND THE IMPOSTER", 32, FontStyles.Bold, new Color(0.96f, 0.77f, 0.32f, 1f), 64, 1f);
            var spyNewBtn = CreateRoundedButton("SpyNewBtn", spyTopRow, "New Round", new Color(0.18f, 0.15f, 0.34f, 1f), 24, 200);

            var spyPlayerTxt = CreateLayoutText("SpyPlayerPrompt", spyVlg, "PASS PHONE TO: PLAYER 1", 30, FontStyles.Bold, new Color(0.35f, 0.92f, 0.85f, 1f), 46);

            // Flip Card
            var spyCardGo = new GameObject("SpyCard", typeof(RectTransform), typeof(Image), typeof(Button), typeof(LayoutElement));
            spyCardGo.transform.SetParent(spyVlg, false);
            var spyCardLe = spyCardGo.GetComponent<LayoutElement>();
            spyCardLe.flexibleHeight = 1f;
            spyCardLe.minHeight = 360f;
            var spyCardBg = spyCardGo.GetComponent<Image>();
            var spyCardTapBtn = spyCardGo.GetComponent<Button>();
            var spyRoleTxt = CreateStretchText("SpyRoleText", spyCardGo.transform, "TAP TO REVEAL ROLE", 38, FontStyles.Bold, Color.white, 36);

            var spyActRow = CreateHlgRow("SpyActions", spyVlg, 16, 92);
            var spyRevealBtn = CreateRoundedButton("SpyRevealBtn", spyActRow, "REVEAL / HIDE", new Color(0.02f, 0.65f, 0.55f, 1f), 28);
            var spyNextBtn = CreateRoundedButton("SpyNextPlayerBtn", spyActRow, "NEXT PLAYER", new Color(0.42f, 0.23f, 1f, 1f), 28);

            // Discussion Timer Pill
            var spyTimerPill = new GameObject("SpyTimerPill", typeof(RectTransform), typeof(Image), typeof(LayoutElement));
            spyTimerPill.transform.SetParent(spyVlg, false);
            spyTimerPill.GetComponent<LayoutElement>().preferredHeight = 82f;
            var spyTimerPillBg = spyTimerPill.GetComponent<Image>();
            var spyTimerTxt = CreateStretchText("SpyTimerText", spyTimerPill.transform, "02:00  DISCUSSION TIMER", 30, FontStyles.Bold, new Color(0.96f, 0.77f, 0.32f, 1f), 12);

            var spyVoteStatusTxt = CreateLayoutText("SpyVoteStatus", spyVlg, "Pass phone to each player, then vote below!", 24, FontStyles.Normal, new Color(0.82f, 0.82f, 0.96f, 1f), 38);

            // Horizontal Voting Row
            var spyVoteScroll = CreateHorizontalScrollRow("SpyVoteRow", spyVlg, out var spyVoteRowContent, 184f);
            spyPanel.SetActive(false);

            // 6. WOULD YOU RATHER PANEL
            var wyrPanel = CreateFullStretchPanel("WyrPanel", contentArea.transform, Color.clear);
            var wyrVlg = CreateVlgRoot("WyrRoot", wyrPanel.transform, 18, new RectOffset(38, 38, 24, 24));
            var wyrTop = CreateHlgRow("WyrTop", wyrVlg, 12, 76);
            var wyrBackBtn = CreateRoundedButton("WyrBack", wyrTop, "← Back", new Color(0.18f, 0.15f, 0.34f, 1f), 26, 170);
            var wyrTierTxt = CreateLayoutText("WyrTierText", wyrTop, "WOULD YOU RATHER", 30, FontStyles.Bold, new Color(1f, 0.65f, 0.26f, 1f), 64, 1f);

            CreateTierBar("WyrTierBar", wyrVlg, out var wyrChill, out var wyrChaotic, out var wyrLate);
            var wyrABtn = CreateRoundedButton("WyrOptA", wyrVlg, "Option A", new Color(0.14f, 0.42f, 0.88f, 1f), 34, 0, 280, flexibleHeight: true);
            var wyrBBtn = CreateRoundedButton("WyrOptB", wyrVlg, "Option B", new Color(0.86f, 0.32f, 0.22f, 1f), 34, 0, 280, flexibleHeight: true);
            var wyrNextBtn = CreateRoundedButton("WyrNext", wyrVlg, "SKIP / NEXT", new Color(0.18f, 0.15f, 0.34f, 1f), 28, 0, 96);
            wyrPanel.SetActive(false);

            // 7. NEVER HAVE I EVER PANEL
            var nhiePanel = CreateFullStretchPanel("NhiePanel", contentArea.transform, Color.clear);
            var nhieVlg = CreateVlgRoot("NhieRoot", nhiePanel.transform, 18, new RectOffset(38, 38, 24, 24));
            var nhieTop = CreateHlgRow("NhieTop", nhieVlg, 12, 76);
            var nhieBackBtn = CreateRoundedButton("NhieBack", nhieTop, "← Back", new Color(0.18f, 0.15f, 0.34f, 1f), 26, 170);
            var nhiePlayerTxt = CreateLayoutText("NhiePlayer", nhieTop, "Player 1's Turn", 30, FontStyles.Bold, new Color(1f, 0.36f, 0.58f, 1f), 64, 1f);

            CreateTierBar("NhieTierBar", nhieVlg, out var nhieChill, out var nhieChaotic, out var nhieLate);

            var nhieCardGo = new GameObject("NhieCardBg", typeof(RectTransform), typeof(Image), typeof(LayoutElement));
            nhieCardGo.transform.SetParent(nhieVlg, false);
            nhieCardGo.GetComponent<LayoutElement>().flexibleHeight = 1f;
            var nhiePromptCardBg = nhieCardGo.GetComponent<Image>();
            var nhiePromptTxt = CreateStretchText("NhiePrompt", nhieCardGo.transform, "Never have I ever...", 38, FontStyles.Bold, Color.white, 40);

            var nhieActRow = CreateHlgRow("NhieActions", nhieVlg, 16, 108);
            var nhieIHaveBtn = CreateRoundedButton("NhieIHave", nhieActRow, "I HAVE (+1)", new Color(0.86f, 0.20f, 0.50f, 1f), 30);
            var nhieNeverBtn = CreateRoundedButton("NhieNever", nhieActRow, "NEVER", new Color(0.18f, 0.15f, 0.34f, 1f), 30);
            nhiePanel.SetActive(false);

            // 8. TRUTH OR DARE PANEL (Matches Screenshot 3)
            var tdPanel = CreateFullStretchPanel("TruthDarePanel", contentArea.transform, Color.clear);
            var tdVlg = CreateVlgRoot("TdRoot", tdPanel.transform, 14, new RectOffset(38, 38, 24, 24));
            var tdTop = CreateHlgRow("TdTop", tdVlg, 12, 76);
            var tdBackBtn = CreateRoundedButton("TdBack", tdTop, "← Back", new Color(0.18f, 0.15f, 0.34f, 1f), 26, 170);
            var tdPlayerTxt = CreateLayoutText("TdPlayer", tdTop, "Player 1's Turn", 30, FontStyles.Bold, new Color(0.35f, 0.92f, 0.85f, 1f), 64, 1f);

            CreateTierBar("TdTierBar", tdVlg, out var tdChill, out var tdChaotic, out var tdLate);

            // Wheel container
            var wheelContainer = new GameObject("WheelContainer", typeof(RectTransform), typeof(LayoutElement));
            wheelContainer.transform.SetParent(tdVlg, false);
            var wcLe = wheelContainer.GetComponent<LayoutElement>();
            wcLe.preferredHeight = 460f;
            wcLe.flexibleHeight = 0.6f;

            var wheelGo = new GameObject("SpinWheel", typeof(RectTransform), typeof(Image));
            wheelGo.transform.SetParent(wheelContainer.transform, false);
            var wheelRt = (RectTransform)wheelGo.transform;
            wheelRt.anchorMin = new Vector2(0.5f, 0.5f);
            wheelRt.anchorMax = new Vector2(0.5f, 0.5f);
            wheelRt.sizeDelta = new Vector2(430, 430);
            var wheelImg = wheelGo.GetComponent<Image>();

            var ptrGo = new GameObject("WheelPointer", typeof(RectTransform), typeof(Image));
            ptrGo.transform.SetParent(wheelContainer.transform, false);
            var ptrRt = (RectTransform)ptrGo.transform;
            ptrRt.anchorMin = new Vector2(0.5f, 0.5f);
            ptrRt.anchorMax = new Vector2(0.5f, 0.5f);
            ptrRt.anchoredPosition = new Vector2(0, 210);
            ptrRt.sizeDelta = new Vector2(54, 54);
            var ptrImg = ptrGo.GetComponent<Image>();

            var tdSpinBtn = CreateRoundedButton("TdSpinBtn", wheelContainer.transform, "SPIN", new Color(0.12f, 0.09f, 0.26f, 0.95f), 28);
            var spinRt = (RectTransform)tdSpinBtn.transform;
            spinRt.anchorMin = new Vector2(0.5f, 0.5f);
            spinRt.anchorMax = new Vector2(0.5f, 0.5f);
            spinRt.sizeDelta = new Vector2(126, 126);

            // Gradient Pink-Purple Prompt Card
            var tdCardGo = new GameObject("TdPromptCard", typeof(RectTransform), typeof(Image), typeof(VerticalLayoutGroup), typeof(LayoutElement));
            tdCardGo.transform.SetParent(tdVlg, false);
            tdCardGo.GetComponent<LayoutElement>().flexibleHeight = 0.7f;
            tdCardGo.GetComponent<LayoutElement>().minHeight = 290f;
            var tdPromptCardBg = tdCardGo.GetComponent<Image>();
            var tdCardVlg = tdCardGo.GetComponent<VerticalLayoutGroup>();
            tdCardVlg.padding = new RectOffset(28, 28, 20, 20);
            tdCardVlg.spacing = 12;
            tdCardVlg.childControlWidth = true;
            tdCardVlg.childControlHeight = true;
            tdCardVlg.childForceExpandWidth = true;

            var tdBadgeTxt = CreateLayoutText("TdBadge", tdCardGo.transform, "TAP SPIN!", 26, FontStyles.Bold, new Color(0.98f, 0.85f, 0.45f, 1f), 36);
            var tdPromptTxt = CreateLayoutText("TdPrompt", tdCardGo.transform, "Spin the neon wheel for Truth or Dare!", 32, FontStyles.Bold, Color.white, 120, 1f);

            var tdActRow = CreateHlgRow("TdActions", tdCardGo.transform, 14, 86);
            var tdCompletedBtn = CreateRoundedButton("TdCompleted", tdActRow, "COMPLETED (+1)", new Color(0.55f, 0.24f, 0.95f, 1f), 26);
            var tdSkipBtn = CreateRoundedButton("TdSkip", tdActRow, "SKIP", new Color(0.22f, 0.14f, 0.38f, 0.9f), 26, 200);
            tdPanel.SetActive(false);

            // 9. 5-SECOND BOMB PANEL
            var bombPanel = CreateFullStretchPanel("BombPanel", contentArea.transform, Color.clear);
            var bombVlg = CreateVlgRoot("BombRoot", bombPanel.transform, 18, new RectOffset(38, 38, 24, 24));
            var bombTop = CreateHlgRow("BombTop", bombVlg, 12, 76);
            var bombBackBtn = CreateRoundedButton("BombBack", bombTop, "← Back", new Color(0.18f, 0.15f, 0.34f, 1f), 26, 170);
            var bombPlayerTxt = CreateLayoutText("BombPlayer", bombTop, "Player 1 holds the Bomb!", 28, FontStyles.Bold, new Color(0.20f, 0.88f, 0.62f, 1f), 64, 1f);

            CreateTierBar("BombTierBar", bombVlg, out var bombChill, out var bombChaotic, out var bombLate);

            var bombRingGo = new GameObject("BombRing", typeof(RectTransform), typeof(Image), typeof(LayoutElement));
            bombRingGo.transform.SetParent(bombVlg, false);
            bombRingGo.GetComponent<LayoutElement>().preferredHeight = 280f;
            var bombRingBg = bombRingGo.GetComponent<Image>();
            bombRingBg.preserveAspect = true;
            var bombTimerTxt = CreateStretchText("BombTimer", bombRingGo.transform, "5.00s", 64, FontStyles.Bold, new Color(0.20f, 0.88f, 0.62f, 1f), 10);

            var bombCardGo = new GameObject("BombCardBg", typeof(RectTransform), typeof(Image), typeof(LayoutElement));
            bombCardGo.transform.SetParent(bombVlg, false);
            bombCardGo.GetComponent<LayoutElement>().flexibleHeight = 1f;
            var bombCardBgImg = bombCardGo.GetComponent<Image>();
            bombCardBgImg.color = new Color(0.08f, 0.16f, 0.24f, 0.92f);
            var bombPromptTxt = CreateStretchText("BombPrompt", bombCardGo.transform, "Tap START BOMB and pass before it explodes!", 36, FontStyles.Bold, Color.white, 36);

            var bombActRow = CreateHlgRow("BombActions", bombVlg, 16, 108);
            var bombStartBtn = CreateRoundedButton("BombStart", bombActRow, "START BOMB", new Color(0.05f, 0.58f, 0.40f, 1f), 30);
            var bombPassBtn = CreateRoundedButton("BombPass", bombActRow, "PASS! (+1)", new Color(0.92f, 0.45f, 0.12f, 1f), 30);
            bombPanel.SetActive(false);

            // 10. PARTY RECAP & AWARDS PANEL
            var recapPanel = CreateFullStretchPanel("RecapPanel", contentArea.transform, Color.clear);
            var recapVlg = CreateVlgRoot("RecapRoot", recapPanel.transform, 18, new RectOffset(40, 40, 32, 28));
            CreateLayoutText("RecapHeader", recapVlg, "PARTY RECAP & AWARDS", 42, FontStyles.Bold, new Color(0.96f, 0.77f, 0.32f, 1f), 60);
            var recapSummaryTxt = CreateLayoutText("RecapSummary", recapVlg, "Total Rounds: 0  ·  Host Streak: 1d", 26, FontStyles.Bold, new Color(0.35f, 0.92f, 0.85f, 1f), 40);
            CreateScrollColumn("RecapListScroll", recapVlg, out var recapListContent, 14, new RectOffset(0, 0, 8, 8), flexibleHeight: true);
            var recapBtnRow = CreateHlgRow("RecapBtns", recapVlg, 16, 96);
            var recapPlayAgainBtn = CreateRoundedButton("RecapPlayAgain", recapBtnRow, "PLAY AGAIN", new Color(0.05f, 0.62f, 0.50f, 1f), 28);
            var recapHomeBtn = CreateRoundedButton("RecapHome", recapBtnRow, "HOME", new Color(0.42f, 0.23f, 1f, 1f), 28);
            recapPanel.SetActive(false);

            // 11. LATE NIGHT GATE MODAL (on SafeAreaRoot)
            var lateNightModal = CreateFullStretchPanel("LateNightModal", safeRoot.transform, new Color(0.02f, 0.02f, 0.06f, 0.88f));
            var modalCard = new GameObject("ModalCard", typeof(RectTransform), typeof(Image), typeof(VerticalLayoutGroup));
            modalCard.transform.SetParent(lateNightModal.transform, false);
            var mcRt = modalCard.transform as RectTransform;
            if (mcRt != null)
            {
                mcRt.anchorMin = new Vector2(0.08f, 0.30f);
                mcRt.anchorMax = new Vector2(0.92f, 0.70f);
                mcRt.offsetMin = Vector2.zero; mcRt.offsetMax = Vector2.zero;
            }
            modalCard.GetComponent<Image>().color = new Color(0.12f, 0.09f, 0.26f, 1f);
            var mcVlg = modalCard.GetComponent<VerticalLayoutGroup>();
            mcVlg.padding = new RectOffset(36, 36, 36, 36);
            mcVlg.spacing = 22;
            mcVlg.childControlWidth = true;
            mcVlg.childControlHeight = true;
            mcVlg.childForceExpandWidth = true;

            CreateLayoutText("ModalTitle", modalCard.transform, "LATE NIGHT VIBE", 38, FontStyles.Bold, new Color(0.95f, 0.48f, 0.92f, 1f), 54);
            var lateNightDescTxt = CreateLayoutText("ModalDesc", modalCard.transform, "Unlock Late Night permanently by watching 1 short rewarded ad!", 26, FontStyles.Normal, Color.white, 110, 1f);
            var lateNightUnlockBtn = CreateRoundedButton("ModalUnlockBtn", modalCard.transform, "UNLOCK WITH AD (1x)", new Color(0.42f, 0.23f, 1f, 1f), 28, 0, 96);
            var lateNightCancelBtn = CreateRoundedButton("ModalCancelBtn", modalCard.transform, "Keep Chill / Chaotic", new Color(0.18f, 0.15f, 0.34f, 1f), 26, 0, 82);
            lateNightModal.SetActive(false);

            // Runtime Sprite Binder
            var styler = canvasGo.AddComponent<PartyUiRuntimeSprites>();
            var stylerSo = new SerializedObject(styler);
            stylerSo.FindProperty("_playersPillBg").objectReferenceValue = playersPillImg;
            var stylerDots = stylerSo.FindProperty("_homeAvatarDots");
            stylerDots.arraySize = avatarDots.Length;
            for (int i = 0; i < avatarDots.Length; i++)
                stylerDots.GetArrayElementAtIndex(i).objectReferenceValue = avatarDots[i];
            stylerSo.FindProperty("_spyCardBg").objectReferenceValue = spyCard.GetComponent<Image>();
            stylerSo.FindProperty("_wyrCardBg").objectReferenceValue = wyrCard.GetComponent<Image>();
            stylerSo.FindProperty("_nhieCardBg").objectReferenceValue = nhieCard.GetComponent<Image>();
            stylerSo.FindProperty("_tdCardBg").objectReferenceValue = tdCard.GetComponent<Image>();
            stylerSo.FindProperty("_bombCardBg").objectReferenceValue = bombCard.GetComponent<Image>();
            stylerSo.FindProperty("_spyIcon").objectReferenceValue = spyIcon;
            stylerSo.FindProperty("_wyrIcon").objectReferenceValue = wyrIcon;
            stylerSo.FindProperty("_nhieIcon").objectReferenceValue = nhieIcon;
            stylerSo.FindProperty("_tdIcon").objectReferenceValue = tdIcon;
            stylerSo.FindProperty("_bombIcon").objectReferenceValue = bombIcon;
            stylerSo.FindProperty("_tdWheelImage").objectReferenceValue = wheelImg;
            stylerSo.FindProperty("_tdPointerImage").objectReferenceValue = ptrImg;
            stylerSo.FindProperty("_tdPromptCardBg").objectReferenceValue = tdPromptCardBg;
            stylerSo.FindProperty("_spyTimerPillBg").objectReferenceValue = spyTimerPillBg;
            stylerSo.FindProperty("_nhiePromptCardBg").objectReferenceValue = nhiePromptCardBg;
            stylerSo.FindProperty("_bombRingBg").objectReferenceValue = bombRingBg;
            stylerSo.ApplyModifiedPropertiesWithoutUndo();
            styler.ApplyAll();

            // Wire PartyAppController
            var appGo = new GameObject("PartyAppController");
            var ctrl = appGo.AddComponent<PartyAppController>();
            var so = new SerializedObject(ctrl);

            so.FindProperty("_backgroundImage").objectReferenceValue = bgImg;
            so.FindProperty("_contentArea").objectReferenceValue = contentRt;
            so.FindProperty("_bottomNav").objectReferenceValue = navBar;
            so.FindProperty("_homePanel").objectReferenceValue = homePanel;
            so.FindProperty("_playersPanel").objectReferenceValue = playersPanel;
            so.FindProperty("_customPanel").objectReferenceValue = customPanel;
            so.FindProperty("_settingsPanel").objectReferenceValue = settingsPanel;
            so.FindProperty("_spyPanel").objectReferenceValue = spyPanel;
            so.FindProperty("_wyrPanel").objectReferenceValue = wyrPanel;
            so.FindProperty("_nhiePanel").objectReferenceValue = nhiePanel;
            so.FindProperty("_truthDarePanel").objectReferenceValue = tdPanel;
            so.FindProperty("_bombPanel").objectReferenceValue = bombPanel;
            so.FindProperty("_recapPanel").objectReferenceValue = recapPanel;
            so.FindProperty("_lateNightModal").objectReferenceValue = lateNightModal;

            so.FindProperty("_playersReadyText").objectReferenceValue = playersReadyTxt;
            so.FindProperty("_hostStreakText").objectReferenceValue = hostStreakTxt;
            var dotsProp = so.FindProperty("_homeAvatarDots");
            dotsProp.arraySize = avatarDots.Length;
            for (int i = 0; i < avatarDots.Length; i++)
                dotsProp.GetArrayElementAtIndex(i).objectReferenceValue = avatarDots[i];
            so.FindProperty("_playersPillBtn").objectReferenceValue = playersPillBtn;
            so.FindProperty("_spyCardBtn").objectReferenceValue = spyCard;
            so.FindProperty("_wyrCardBtn").objectReferenceValue = wyrCard;
            so.FindProperty("_nhieCardBtn").objectReferenceValue = nhieCard;
            so.FindProperty("_tdCardBtn").objectReferenceValue = tdCard;
            so.FindProperty("_bombCardBtn").objectReferenceValue = bombCard;

            so.FindProperty("_navHomeBtn").objectReferenceValue = navHome;
            so.FindProperty("_navPlayersBtn").objectReferenceValue = navPlayers;
            so.FindProperty("_navCustomBtn").objectReferenceValue = navCustom;
            so.FindProperty("_navSettingsBtn").objectReferenceValue = navSettings;

            so.FindProperty("_playerNameInput").objectReferenceValue = playerInput;
            so.FindProperty("_addPlayerBtn").objectReferenceValue = addPlayerBtn;
            so.FindProperty("_resetScoresBtn").objectReferenceValue = resetScoresBtn;
            so.FindProperty("_openRecapBtn").objectReferenceValue = openRecapBtn;
            so.FindProperty("_playersListContent").objectReferenceValue = playersListContent;
            so.FindProperty("_playersCountLabel").objectReferenceValue = playersCountLbl;

            so.FindProperty("_recapSummaryText").objectReferenceValue = recapSummaryTxt;
            so.FindProperty("_recapListContent").objectReferenceValue = recapListContent;
            so.FindProperty("_recapPlayAgainBtn").objectReferenceValue = recapPlayAgainBtn;
            so.FindProperty("_recapHomeBtn").objectReferenceValue = recapHomeBtn;

            so.FindProperty("_lateNightDescText").objectReferenceValue = lateNightDescTxt;
            so.FindProperty("_lateNightUnlockAdBtn").objectReferenceValue = lateNightUnlockBtn;
            so.FindProperty("_lateNightUnlockAdLabel").objectReferenceValue = lateNightUnlockBtn.GetComponentInChildren<TextMeshProUGUI>();
            so.FindProperty("_lateNightCancelBtn").objectReferenceValue = lateNightCancelBtn;

            so.FindProperty("_customGameDropdown").objectReferenceValue = customGameDd;
            so.FindProperty("_customTierDropdown").objectReferenceValue = customTierDd;
            so.FindProperty("_customInputA").objectReferenceValue = customInA;
            so.FindProperty("_customInputB").objectReferenceValue = customInB;
            so.FindProperty("_saveCustomBtn").objectReferenceValue = saveCustomBtn;
            so.FindProperty("_customStatusText").objectReferenceValue = customStatusTxt;
            so.FindProperty("_customListContent").objectReferenceValue = customListContent;

            so.FindProperty("_musicToggle").objectReferenceValue = musicTgl;
            so.FindProperty("_sfxToggle").objectReferenceValue = sfxTgl;
            so.FindProperty("_hapticsToggle").objectReferenceValue = hapticsTgl;
            so.FindProperty("_themeStatusText").objectReferenceValue = themeStatusTxt;
            so.FindProperty("_roundsPlayedText").objectReferenceValue = roundsPlayedTxt;
            so.FindProperty("_themeNeonBtn").objectReferenceValue = themeNeonBtn;
            so.FindProperty("_themeCampfireBtn").objectReferenceValue = themeCampBtn;
            so.FindProperty("_themeArcadeBtn").objectReferenceValue = themeArcadeBtn;
            so.FindProperty("_themeNeonLabel").objectReferenceValue = themeNeonBtn.GetComponentInChildren<TextMeshProUGUI>();
            so.FindProperty("_themeCampfireLabel").objectReferenceValue = themeCampBtn.GetComponentInChildren<TextMeshProUGUI>();
            so.FindProperty("_themeArcadeLabel").objectReferenceValue = themeArcadeBtn.GetComponentInChildren<TextMeshProUGUI>();
            so.FindProperty("_watchRewardedAdBtn").objectReferenceValue = watchRewardedBtn;

            so.FindProperty("_spyPlayerPromptText").objectReferenceValue = spyPlayerTxt;
            so.FindProperty("_spyCardTransform").objectReferenceValue = (RectTransform)spyCardGo.transform;
            so.FindProperty("_spyCardBg").objectReferenceValue = spyCardBg;
            so.FindProperty("_spyRoleCardText").objectReferenceValue = spyRoleTxt;
            so.FindProperty("_spyCardTapBtn").objectReferenceValue = spyCardTapBtn;
            so.FindProperty("_spyRevealBtn").objectReferenceValue = spyRevealBtn;
            so.FindProperty("_spyNextPlayerBtn").objectReferenceValue = spyNextBtn;
            so.FindProperty("_spyTimerText").objectReferenceValue = spyTimerTxt;
            so.FindProperty("_spyVoteStatusText").objectReferenceValue = spyVoteStatusTxt;
            so.FindProperty("_spyVoteRowContent").objectReferenceValue = spyVoteRowContent;
            so.FindProperty("_spyNewRoundBtn").objectReferenceValue = spyNewBtn;
            so.FindProperty("_spyBackBtn").objectReferenceValue = spyBackBtn;

            so.FindProperty("_wyrCardARect").objectReferenceValue = (RectTransform)wyrABtn.transform;
            so.FindProperty("_wyrCardBRect").objectReferenceValue = (RectTransform)wyrBBtn.transform;
            so.FindProperty("_wyrTierText").objectReferenceValue = wyrTierTxt;
            so.FindProperty("_wyrOptionAText").objectReferenceValue = wyrABtn.GetComponentInChildren<TextMeshProUGUI>();
            so.FindProperty("_wyrOptionBText").objectReferenceValue = wyrBBtn.GetComponentInChildren<TextMeshProUGUI>();
            so.FindProperty("_wyrOptionABtn").objectReferenceValue = wyrABtn;
            so.FindProperty("_wyrOptionBBtn").objectReferenceValue = wyrBBtn;
            so.FindProperty("_wyrNextBtn").objectReferenceValue = wyrNextBtn;
            so.FindProperty("_wyrNextLabel").objectReferenceValue = wyrNextBtn.GetComponentInChildren<TextMeshProUGUI>();
            so.FindProperty("_wyrChillBtn").objectReferenceValue = wyrChill;
            so.FindProperty("_wyrChaoticBtn").objectReferenceValue = wyrChaotic;
            so.FindProperty("_wyrLateBtn").objectReferenceValue = wyrLate;
            so.FindProperty("_wyrBackBtn").objectReferenceValue = wyrBackBtn;

            so.FindProperty("_nhiePlayerText").objectReferenceValue = nhiePlayerTxt;
            so.FindProperty("_nhieCardRect").objectReferenceValue = (RectTransform)nhieCardGo.transform;
            so.FindProperty("_nhiePromptText").objectReferenceValue = nhiePromptTxt;
            so.FindProperty("_nhieIHaveBtn").objectReferenceValue = nhieIHaveBtn;
            so.FindProperty("_nhieNeverBtn").objectReferenceValue = nhieNeverBtn;
            so.FindProperty("_nhieChillBtn").objectReferenceValue = nhieChill;
            so.FindProperty("_nhieChaoticBtn").objectReferenceValue = nhieChaotic;
            so.FindProperty("_nhieLateBtn").objectReferenceValue = nhieLate;
            so.FindProperty("_nhieBackBtn").objectReferenceValue = nhieBackBtn;

            so.FindProperty("_tdWheelTransform").objectReferenceValue = wheelRt;
            so.FindProperty("_tdCardRect").objectReferenceValue = (RectTransform)tdCardGo.transform;
            so.FindProperty("_tdPlayerText").objectReferenceValue = tdPlayerTxt;
            so.FindProperty("_tdTypeBadgeText").objectReferenceValue = tdBadgeTxt;
            so.FindProperty("_tdPromptText").objectReferenceValue = tdPromptTxt;
            so.FindProperty("_tdSpinBtn").objectReferenceValue = tdSpinBtn;
            so.FindProperty("_tdCompletedBtn").objectReferenceValue = tdCompletedBtn;
            so.FindProperty("_tdSkipBtn").objectReferenceValue = tdSkipBtn;
            so.FindProperty("_tdSkipLabel").objectReferenceValue = tdSkipBtn.GetComponentInChildren<TextMeshProUGUI>();
            so.FindProperty("_tdChillBtn").objectReferenceValue = tdChill;
            so.FindProperty("_tdChaoticBtn").objectReferenceValue = tdChaotic;
            so.FindProperty("_tdLateBtn").objectReferenceValue = tdLate;
            so.FindProperty("_tdBackBtn").objectReferenceValue = tdBackBtn;

            so.FindProperty("_bombCardRect").objectReferenceValue = (RectTransform)bombCardGo.transform;
            so.FindProperty("_bombPlayerText").objectReferenceValue = bombPlayerTxt;
            so.FindProperty("_bombTimerText").objectReferenceValue = bombTimerTxt;
            so.FindProperty("_bombPromptText").objectReferenceValue = bombPromptTxt;
            so.FindProperty("_bombStartBtn").objectReferenceValue = bombStartBtn;
            so.FindProperty("_bombPassBtn").objectReferenceValue = bombPassBtn;
            so.FindProperty("_bombChillBtn").objectReferenceValue = bombChill;
            so.FindProperty("_bombChaoticBtn").objectReferenceValue = bombChaotic;
            so.FindProperty("_bombLateBtn").objectReferenceValue = bombLate;
            so.FindProperty("_bombBackBtn").objectReferenceValue = bombBackBtn;

            so.ApplyModifiedPropertiesWithoutUndo();

            EditorSceneManager.SaveScene(scene, MainScenePath);
            EditorBuildSettings.scenes = new[] { new EditorBuildSettingsScene(MainScenePath, true) };
            ConfigureAdMobSettings();
            AssetDatabase.SaveAssets();
            Debug.Log("[PartyNightStudio] 4K Responsive Main.unity + AdMob configured.");
        }

        [MenuItem("Tools/PartyGame/Configure AdMob IDs")]
        public static void ConfigureAdMobSettings()
        {
            var settingsType = typeof(GoogleMobileAds.Editor.GoogleMobileAdsSettingsEditor).Assembly
                .GetType("GoogleMobileAds.Editor.GoogleMobileAdsSettings");
            if (settingsType == null) return;
            var loadMethod = settingsType.GetMethod("LoadInstance", BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public);
            var instance = loadMethod?.Invoke(null, null) as UnityEngine.Object;
            if (instance == null) return;

            var prop = settingsType.GetProperty("GoogleMobileAdsAndroidAppId", BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic);
            prop?.SetValue(instance, PartyAdsService.AndroidAppId);
            EditorUtility.SetDirty(instance);
            Debug.Log($"[PartyNightStudio] AdMob Android App ID set: {PartyAdsService.AndroidAppId}");
        }

        [MenuItem("Tools/PartyGame/2. Build Android (Signed AAB)")]
        public static void BuildAab() => BuildAndroid(true, AabPath, "AAB");

        [MenuItem("Tools/PartyGame/3. Build Android (Signed APK)")]
        public static void BuildApk() => BuildAndroid(false, ApkPath, "APK");

        private static void BuildAndroid(bool aab, string outPath, string label)
        {
            BuildScene();
            if (EditorUserBuildSettings.activeBuildTarget != BuildTarget.Android)
                EditorUserBuildSettings.SwitchActiveBuildTarget(BuildTargetGroup.Android, BuildTarget.Android);

            PlayerSettings.companyName = "Kodessy";
            PlayerSettings.productName = "Party Night Studio";
            PlayerSettings.SetApplicationIdentifier(NamedBuildTarget.Android, "com.kodessy.partynight");
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.Portrait;
            PlayerSettings.SetScriptingBackend(NamedBuildTarget.Android, ScriptingImplementation.IL2CPP);
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
            PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel26;
            EditorUserBuildSettings.buildAppBundle = aab;

            var iconTex = AssetDatabase.LoadAssetAtPath<Texture2D>(AppIconPath);
            if (iconTex != null)
            {
                PlayerSettings.SetIcons(NamedBuildTarget.Unknown, new[] { iconTex }, IconKind.Any);
                PlayerSettings.SetIcons(NamedBuildTarget.Android, new[] { iconTex }, IconKind.Application);
            }

            if (File.Exists(KeystorePath))
            {
                PlayerSettings.Android.useCustomKeystore = true;
                PlayerSettings.Android.keystoreName = KeystorePath;
                PlayerSettings.Android.keystorePass = "Kodessy#2026";
                PlayerSettings.Android.keyaliasName = "kodessy";
                PlayerSettings.Android.keyaliasPass = "Kodessy#2026";
            }

            Directory.CreateDirectory(OutputDir);
            BuildReport report = BuildPipeline.BuildPlayer(new BuildPlayerOptions
            {
                scenes = new[] { MainScenePath },
                locationPathName = outPath,
                target = BuildTarget.Android,
                options = BuildOptions.None
            });

            if (report.summary.result == BuildResult.Succeeded)
                Debug.Log($"[PartyNightStudio] Signed {label} built: {outPath}");
            else
            {
                Debug.LogError($"[PartyNightStudio] {label} failed: {report.summary.result}");
                if (Application.isBatchMode) EditorApplication.Exit(1);
            }
        }

        // ---------- LAYOUT BUILDER HELPERS ----------
        private static GameObject CreateFullStretchPanel(string name, Transform parent, Color color)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image));
            go.transform.SetParent(parent, false);
            var rt = (RectTransform)go.transform;
            rt.anchorMin = Vector2.zero;
            rt.anchorMax = Vector2.one;
            rt.offsetMin = Vector2.zero;
            rt.offsetMax = Vector2.zero;
            var img = go.GetComponent<Image>();
            img.color = color;
            if (color.a <= 0.001f) img.raycastTarget = false;
            return go;
        }

        private static GameObject CreatePanel(string name, Transform parent, Color color)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image));
            go.transform.SetParent(parent, false);
            go.GetComponent<Image>().color = color;
            return go;
        }

        private static Transform CreateVlgRoot(string name, Transform parent, float spacing, RectOffset pad)
        {
            var go = CreateFullStretchPanel(name, parent, Color.clear);
            var vlg = go.AddComponent<VerticalLayoutGroup>();
            vlg.spacing = spacing;
            vlg.padding = pad;
            vlg.childControlWidth = true;
            vlg.childControlHeight = true;
            vlg.childForceExpandWidth = true;
            vlg.childForceExpandHeight = false;
            return go.transform;
        }

        private static Transform CreateHlgRow(string name, Transform parent, float spacing, float height)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(HorizontalLayoutGroup), typeof(LayoutElement));
            go.transform.SetParent(parent, false);
            var le = go.GetComponent<LayoutElement>();
            le.preferredHeight = height;
            le.flexibleHeight = 0f;
            var hlg = go.GetComponent<HorizontalLayoutGroup>();
            hlg.spacing = spacing;
            hlg.childControlWidth = true;
            hlg.childControlHeight = true;
            hlg.childForceExpandWidth = true;
            hlg.childForceExpandHeight = true;
            return go.transform;
        }

        private static GameObject CreateScrollColumn(string name, Transform parent, out Transform content, float spacing, RectOffset pad, bool flexibleHeight = false)
        {
            var scrollGo = new GameObject(name, typeof(RectTransform), typeof(ScrollRect), typeof(Image), typeof(Mask));
            scrollGo.transform.SetParent(parent, false);
            var rt = (RectTransform)scrollGo.transform;
            rt.anchorMin = Vector2.zero;
            rt.anchorMax = Vector2.one;
            rt.offsetMin = Vector2.zero;
            rt.offsetMax = Vector2.zero;
            if (flexibleHeight)
            {
                var le = scrollGo.AddComponent<LayoutElement>();
                le.preferredHeight = 0f;
                le.minHeight = 120f;
                le.flexibleHeight = 1f;
            }
            scrollGo.GetComponent<Image>().color = new Color(1, 1, 1, 0.004f);
            scrollGo.GetComponent<Mask>().showMaskGraphic = false;

            var contentGo = new GameObject("Content", typeof(RectTransform), typeof(VerticalLayoutGroup), typeof(ContentSizeFitter));
            contentGo.transform.SetParent(scrollGo.transform, false);
            var cRt = (RectTransform)contentGo.transform;
            cRt.anchorMin = new Vector2(0, 1);
            cRt.anchorMax = new Vector2(1, 1);
            cRt.pivot = new Vector2(0.5f, 1);
            cRt.offsetMin = Vector2.zero;
            cRt.offsetMax = Vector2.zero;

            var vlg = contentGo.GetComponent<VerticalLayoutGroup>();
            vlg.spacing = spacing;
            vlg.padding = pad;
            vlg.childControlWidth = true;
            vlg.childControlHeight = true;
            vlg.childForceExpandWidth = true;
            vlg.childForceExpandHeight = false;

            contentGo.GetComponent<ContentSizeFitter>().verticalFit = ContentSizeFitter.FitMode.PreferredSize;

            var sr = scrollGo.GetComponent<ScrollRect>();
            sr.content = cRt;
            sr.horizontal = false;
            sr.vertical = true;
            sr.movementType = ScrollRect.MovementType.Elastic;

            content = contentGo.transform;
            return scrollGo;
        }

        private static GameObject CreateHorizontalScrollRow(string name, Transform parent, out Transform content, float height)
        {
            var scrollGo = new GameObject(name, typeof(RectTransform), typeof(ScrollRect), typeof(Image), typeof(Mask), typeof(LayoutElement));
            scrollGo.transform.SetParent(parent, false);
            scrollGo.GetComponent<LayoutElement>().preferredHeight = height;
            scrollGo.GetComponent<Image>().color = new Color(1, 1, 1, 0.004f);
            scrollGo.GetComponent<Mask>().showMaskGraphic = false;

            var contentGo = new GameObject("Content", typeof(RectTransform), typeof(HorizontalLayoutGroup), typeof(ContentSizeFitter));
            contentGo.transform.SetParent(scrollGo.transform, false);
            var cRt = (RectTransform)contentGo.transform;
            cRt.anchorMin = new Vector2(0, 0);
            cRt.anchorMax = new Vector2(0, 1);
            cRt.pivot = new Vector2(0, 0.5f);
            cRt.offsetMin = Vector2.zero;
            cRt.offsetMax = Vector2.zero;

            var hlg = contentGo.GetComponent<HorizontalLayoutGroup>();
            hlg.spacing = 14;
            hlg.padding = new RectOffset(4, 4, 4, 4);
            hlg.childControlWidth = true;
            hlg.childControlHeight = true;
            hlg.childForceExpandWidth = false;
            hlg.childForceExpandHeight = false;

            contentGo.GetComponent<ContentSizeFitter>().horizontalFit = ContentSizeFitter.FitMode.PreferredSize;

            var sr = scrollGo.GetComponent<ScrollRect>();
            sr.content = cRt;
            sr.horizontal = true;
            sr.vertical = false;
            content = contentGo.transform;
            return scrollGo;
        }

        private static Button CreateHomeGameCard(string name, Transform parent, string title, string subtitle, Color accent, out Image iconOut)
        {
            var card = new GameObject(name, typeof(RectTransform), typeof(Image), typeof(Button), typeof(HorizontalLayoutGroup), typeof(LayoutElement));
            card.transform.SetParent(parent, false);
            card.GetComponent<LayoutElement>().preferredHeight = 166f;

            var hlg = card.GetComponent<HorizontalLayoutGroup>();
            hlg.padding = new RectOffset(28, 28, 22, 22);
            hlg.spacing = 24;
            hlg.childAlignment = TextAnchor.MiddleLeft;
            hlg.childControlWidth = true;
            hlg.childControlHeight = true;
            hlg.childForceExpandWidth = false;
            hlg.childForceExpandHeight = false;

            var badgeGo = new GameObject("IconBadge", typeof(RectTransform), typeof(Image), typeof(LayoutElement));
            badgeGo.transform.SetParent(card.transform, false);
            var bLe = badgeGo.GetComponent<LayoutElement>();
            bLe.preferredWidth = 96;
            bLe.preferredHeight = 96;
            var badgeImg = badgeGo.GetComponent<Image>();
            badgeImg.color = new Color(0, 0, 0, 0.25f);
            badgeImg.raycastTarget = false;

            var iconGo = new GameObject("Icon", typeof(RectTransform), typeof(Image));
            iconGo.transform.SetParent(badgeGo.transform, false);
            var iRt = iconGo.transform as RectTransform;
            if (iRt != null)
            {
                iRt.anchorMin = new Vector2(0.15f, 0.15f);
                iRt.anchorMax = new Vector2(0.85f, 0.85f);
                iRt.offsetMin = Vector2.zero; iRt.offsetMax = Vector2.zero;
            }
            iconOut = iconGo.GetComponent<Image>();
            iconOut.raycastTarget = false;

            var textCol = new GameObject("TextCol", typeof(RectTransform), typeof(VerticalLayoutGroup), typeof(LayoutElement));
            textCol.transform.SetParent(card.transform, false);
            textCol.GetComponent<LayoutElement>().flexibleWidth = 1f;
            var tVlg = textCol.GetComponent<VerticalLayoutGroup>();
            tVlg.spacing = 4;
            tVlg.childAlignment = TextAnchor.MiddleLeft;
            tVlg.childControlWidth = true;
            tVlg.childControlHeight = true;

            var tTitle = CreateLayoutText("Title", textCol.transform, title, 34, FontStyles.Bold, Color.white, 44);
            tTitle.alignment = TextAlignmentOptions.MidlineLeft;
            var tSub = CreateLayoutText("Sub", textCol.transform, subtitle, 22, FontStyles.Normal, new Color(1f, 1f, 1f, 0.82f), 32);
            tSub.alignment = TextAlignmentOptions.MidlineLeft;

            card.GetComponent<Image>().color = accent;
            return card.GetComponent<Button>();
        }

        private static Transform CreateSectionCard(string name, Transform parent, string header)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image), typeof(VerticalLayoutGroup), typeof(LayoutElement));
            go.transform.SetParent(parent, false);
            var img = go.GetComponent<Image>();
            img.color = new Color(0.11f, 0.09f, 0.23f, 0.95f);
            var vlg = go.GetComponent<VerticalLayoutGroup>();
            vlg.padding = new RectOffset(24, 24, 20, 20);
            vlg.spacing = 14;
            vlg.childControlWidth = true;
            vlg.childControlHeight = true;
            vlg.childForceExpandWidth = true;
            var h = CreateLayoutText("Header", go.transform, header, 24, FontStyles.Bold, new Color(0.75f, 0.72f, 0.96f, 1f), 36);
            h.alignment = TextAlignmentOptions.MidlineLeft;
            return go.transform;
        }

        private static void CreateTierBar(string name, Transform parent, out Button chill, out Button chaotic, out Button late)
        {
            var row = CreateHlgRow(name, parent, 12, 74);
            chill = CreateRoundedButton("Chill", row, "Chill", new Color(0.46f, 0.25f, 1f, 1f), 26);
            chaotic = CreateRoundedButton("Chaotic", row, "Chaotic", new Color(0.14f, 0.11f, 0.28f, 0.85f), 26);
            late = CreateRoundedButton("LateNight", row, "Late Night", new Color(0.14f, 0.11f, 0.28f, 0.85f), 26);
        }

        private static TextMeshProUGUI CreateLayoutText(string name, Transform parent, string text, float size, FontStyles style, Color color, float height, float flexW = 0f)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(TextMeshProUGUI), typeof(LayoutElement));
            go.transform.SetParent(parent, false);
            var le = go.GetComponent<LayoutElement>();
            le.preferredHeight = height;
            le.flexibleHeight = 0f;
            if (flexW > 0f) le.flexibleWidth = flexW;
            var tmp = go.GetComponent<TextMeshProUGUI>();
            var f = GetDefaultFont();
            if (f != null) tmp.font = f;
            tmp.text = text;
            tmp.fontSize = size;
            tmp.fontStyle = style;
            tmp.alignment = TextAlignmentOptions.Center;
            tmp.color = color;
            tmp.raycastTarget = false;
            return tmp;
        }

        private static TextMeshProUGUI CreateStretchText(string name, Transform parent, string text, float size, FontStyles style, Color color, float pad)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(TextMeshProUGUI));
            go.transform.SetParent(parent, false);
            var rt = (RectTransform)go.transform;
            rt.anchorMin = Vector2.zero; rt.anchorMax = Vector2.one;
            rt.offsetMin = new Vector2(pad, pad); rt.offsetMax = new Vector2(-pad, -pad);
            var tmp = go.GetComponent<TextMeshProUGUI>();
            var f = GetDefaultFont();
            if (f != null) tmp.font = f;
            tmp.text = text;
            tmp.fontSize = size;
            tmp.fontStyle = style;
            tmp.alignment = TextAlignmentOptions.Center;
            tmp.color = color;
            tmp.raycastTarget = false;
            return tmp;
        }

        private static Button CreateRoundedButton(string name, Transform parent, string label, Color color, float fontSize, float preferredWidth = 0f, float preferredHeight = 0f, bool flexibleHeight = false)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image), typeof(Button), typeof(LayoutElement));
            go.transform.SetParent(parent, false);
            var le = go.GetComponent<LayoutElement>();
            if (preferredWidth > 0f) { le.preferredWidth = preferredWidth; le.flexibleWidth = 0f; }
            if (preferredHeight > 0f) le.preferredHeight = preferredHeight;
            le.flexibleHeight = flexibleHeight ? 1f : 0f;
            go.GetComponent<Image>().color = color;
            CreateStretchText("Label", go.transform, label, fontSize, FontStyles.Bold, Color.white, 14);
            return go.GetComponent<Button>();
        }

        private static TMP_InputField CreateInputField(string name, Transform parent, string placeholder, float flexW = 0f, float height = 88f)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image), typeof(TMP_InputField), typeof(LayoutElement));
            go.transform.SetParent(parent, false);
            var le = go.GetComponent<LayoutElement>();
            le.preferredHeight = height;
            le.flexibleHeight = 0f;
            if (flexW > 0f) le.flexibleWidth = flexW;
            go.GetComponent<Image>().color = new Color(0.14f, 0.11f, 0.28f, 1f);
            var area = CreateFullStretchPanel("TextArea", go.transform, Color.clear);
            var areaRt = (RectTransform)area.transform;
            areaRt.offsetMin = new Vector2(20, 8); areaRt.offsetMax = new Vector2(-20, -8);
            var ph = CreateStretchText("Placeholder", area.transform, placeholder, 26, FontStyles.Normal, new Color(0.62f, 0.62f, 0.78f, 0.65f), 4);
            ph.alignment = TextAlignmentOptions.MidlineLeft;
            var txt = CreateStretchText("Text", area.transform, "", 28, FontStyles.Normal, Color.white, 4);
            txt.alignment = TextAlignmentOptions.MidlineLeft;
            var inp = go.GetComponent<TMP_InputField>();
            inp.textViewport = areaRt;
            inp.textComponent = txt;
            inp.placeholder = ph;
            return inp;
        }

        private static TMP_Dropdown CreateDropdown(string name, Transform parent, string[] options)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image), typeof(TMP_Dropdown), typeof(LayoutElement));
            go.transform.SetParent(parent, false);
            go.GetComponent<Image>().color = new Color(0.16f, 0.13f, 0.32f, 1f);
            var lbl = CreateStretchText("Label", go.transform, options[0], 26, FontStyles.Bold, Color.white, 10);
            var dd = go.GetComponent<TMP_Dropdown>();
            dd.captionText = lbl;
            var list = new List<TMP_Dropdown.OptionData>();
            foreach (var o in options) list.Add(new TMP_Dropdown.OptionData(o));
            dd.options = list;
            return dd;
        }

        private static Toggle CreateToggleRow(string name, Transform parent, string label)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image), typeof(Toggle), typeof(LayoutElement));
            go.transform.SetParent(parent, false);
            go.GetComponent<LayoutElement>().preferredHeight = 76f;
            go.GetComponent<Image>().color = new Color(0.16f, 0.13f, 0.32f, 1f);

            var lbl = CreateStretchText("Label", go.transform, label, 28, FontStyles.Bold, Color.white, 20);
            lbl.alignment = TextAlignmentOptions.MidlineLeft;

            var box = CreatePanel("Box", go.transform, new Color(0.24f, 0.20f, 0.44f, 1f));
            var boxRt = (RectTransform)box.transform;
            boxRt.anchorMin = new Vector2(1, 0.5f);
            boxRt.anchorMax = new Vector2(1, 0.5f);
            boxRt.anchoredPosition = new Vector2(-48, 0);
            boxRt.sizeDelta = new Vector2(56, 36);

            var check = CreatePanel("Check", box.transform, new Color(0.20f, 0.88f, 0.62f, 1f));
            var chkRt = (RectTransform)check.transform;
            chkRt.anchorMin = Vector2.zero; chkRt.anchorMax = Vector2.one;
            chkRt.offsetMin = new Vector2(6, 6); chkRt.offsetMax = new Vector2(-6, -6);

            var tgl = go.GetComponent<Toggle>();
            tgl.targetGraphic = box.GetComponent<Image>();
            tgl.graphic = check.GetComponent<Image>();
            return tgl;
        }
    }
}
