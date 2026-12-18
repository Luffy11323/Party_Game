using PartyGame.Core;
using UnityEngine;
using UnityEngine.UI;

namespace PartyGame.UI
{
    /// <summary>
    /// Ensures all procedural 4K rounded cards, pills, neon spin wheel, pointer,
    /// and game badge icons are generated and bound at runtime (and in Editor).
    /// </summary>
    public sealed class PartyUiRuntimeSprites : MonoBehaviour
    {
        [SerializeField] private Image _playersPillBg;
        [SerializeField] private Image[] _homeAvatarDots;
        [SerializeField] private Image _spyCardBg;
        [SerializeField] private Image _wyrCardBg;
        [SerializeField] private Image _nhieCardBg;
        [SerializeField] private Image _tdCardBg;
        [SerializeField] private Image _bombCardBg;

        [SerializeField] private Image _spyIcon;
        [SerializeField] private Image _wyrIcon;
        [SerializeField] private Image _nhieIcon;
        [SerializeField] private Image _tdIcon;
        [SerializeField] private Image _bombIcon;

        [SerializeField] private Image _tdWheelImage;
        [SerializeField] private Image _tdPointerImage;
        [SerializeField] private Image _tdPromptCardBg;
        [SerializeField] private Image _spyTimerPillBg;
        [SerializeField] private Image _nhiePromptCardBg;
        [SerializeField] private Image _bombRingBg;

        private void Awake() => ApplyAll();

        public void ApplyAll()
        {
            ApplySliced(_playersPillBg, PartyUiSprites.Pill(new Color(0.11f, 0.09f, 0.24f, 0.96f), new Color(0.0f, 0.82f, 0.66f, 0.9f), 3));

            if (_homeAvatarDots != null)
            {
                var dotSprite = PartyUiSprites.Circle(Color.white, Color.white, 2, 64);
                foreach (var dot in _homeAvatarDots)
                {
                    if (dot != null) dot.sprite = dotSprite;
                }
            }

            var btnRounded = PartyUiSprites.RoundedCard(Color.white, new Color(0.86f, 0.86f, 0.92f, 1f), new Color(1f, 1f, 1f, 0.22f), 22, 2);
            foreach (var btn in GetComponentsInChildren<Button>(true))
            {
                if (btn == null || btn.image == null || btn.image.sprite != null) continue;
                if (btn.name == "TdSpinBtn")
                {
                    btn.image.sprite = PartyUiSprites.Circle(Color.white, new Color(0.95f, 0.45f, 0.90f, 0.9f), 5, 128);
                    continue;
                }
                btn.image.sprite = btnRounded;
                btn.image.type = Image.Type.Sliced;
            }

            ApplySliced(_spyCardBg, PartyUiSprites.RoundedCard(new Color(0.02f, 0.60f, 0.80f, 1f), new Color(0.01f, 0.40f, 0.58f, 1f), new Color(0.35f, 0.92f, 1f, 0.45f), 28, 3));
            ApplySliced(_wyrCardBg, PartyUiSprites.RoundedCard(new Color(0.92f, 0.55f, 0.06f, 1f), new Color(0.72f, 0.34f, 0.03f, 1f), new Color(1f, 0.80f, 0.35f, 0.45f), 28, 3));
            ApplySliced(_nhieCardBg, PartyUiSprites.RoundedCard(new Color(0.88f, 0.17f, 0.48f, 1f), new Color(0.62f, 0.09f, 0.32f, 1f), new Color(1f, 0.48f, 0.72f, 0.45f), 28, 3));
            ApplySliced(_tdCardBg, PartyUiSprites.RoundedCard(new Color(0.84f, 0.16f, 0.22f, 1f), new Color(0.58f, 0.08f, 0.12f, 1f), new Color(1f, 0.45f, 0.50f, 0.45f), 28, 3));
            ApplySliced(_bombCardBg, PartyUiSprites.RoundedCard(new Color(0.06f, 0.62f, 0.42f, 1f), new Color(0.03f, 0.40f, 0.26f, 1f), new Color(0.30f, 0.95f, 0.68f, 0.45f), 28, 3));

            SetIcon(_spyIcon, GameId.Spy);
            SetIcon(_wyrIcon, GameId.WouldYouRather);
            SetIcon(_nhieIcon, GameId.NeverHaveIEver);
            SetIcon(_tdIcon, GameId.TruthOrDare);
            SetIcon(_bombIcon, GameId.FiveSecondBomb);

            if (_tdWheelImage != null)
            {
                _tdWheelImage.sprite = PartyUiSprites.SpinWheel(512);
                _tdWheelImage.color = Color.white;
            }
            if (_tdPointerImage != null)
            {
                _tdPointerImage.sprite = PartyUiSprites.PointerTriangle(64);
                _tdPointerImage.color = Color.white;
            }
            ApplySliced(_tdPromptCardBg, PartyUiSprites.RoundedCard(new Color(0.82f, 0.20f, 0.55f, 1f), new Color(0.42f, 0.18f, 0.82f, 1f), new Color(0.95f, 0.55f, 0.90f, 0.6f), 30, 3));
            ApplySliced(_spyTimerPillBg, PartyUiSprites.Pill(new Color(0.11f, 0.09f, 0.24f, 0.96f), new Color(0.45f, 0.35f, 0.95f, 0.85f), 3));
            ApplySliced(_nhiePromptCardBg, PartyUiSprites.RoundedCard(new Color(0.28f, 0.12f, 0.40f, 1f), new Color(0.15f, 0.08f, 0.26f, 1f), new Color(1f, 0.36f, 0.58f, 0.7f), 30, 3));
            if (_bombRingBg != null)
            {
                _bombRingBg.sprite = PartyUiSprites.Circle(new Color(0.10f, 0.08f, 0.22f, 1f), new Color(0.20f, 0.88f, 0.62f, 0.9f), 8, 256);
                _bombRingBg.color = Color.white;
            }
        }

        private static void ApplySliced(Image img, Sprite sp)
        {
            if (img == null) return;
            img.sprite = sp;
            img.type = Image.Type.Sliced;
            img.color = Color.white;
        }

        private static void SetIcon(Image img, GameId game)
        {
            if (img == null) return;
            img.sprite = PartyUiSprites.GameBadgeIcon(game, 96);
            img.color = Color.white;
        }
    }
}
