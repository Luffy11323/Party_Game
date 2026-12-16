using System;
using System.Collections.Generic;

namespace PartyGame.Core
{
    public enum GameId
    {
        Spy,
        WouldYouRather,
        NeverHaveIEver,
        TruthOrDare,
        FiveSecondBomb
    }

    public enum VibeTier
    {
        Chill,
        Chaotic,
        LateNight
    }

    public enum ThemeId
    {
        NeonClub,
        CozyCampfire,
        RetroArcade
    }

    [Serializable]
    public sealed class PlayerProfile
    {
        public string Name;
        public int Score;
        public string ColorHex;
    }

    [Serializable]
    public sealed class WyrPrompt
    {
        public string OptionA;
        public string OptionB;
        public VibeTier Tier;
    }

    [Serializable]
    public sealed class TextPrompt
    {
        public string Text;
        public VibeTier Tier;
    }

    [Serializable]
    public sealed class CustomPromptEntry
    {
        public GameId Game;
        public VibeTier Tier;
        public string TextA;
        public string TextB;
    }

    [Serializable]
    public sealed class PartySaveData
    {
        public List<PlayerProfile> Players = new List<PlayerProfile>();
        public List<CustomPromptEntry> CustomPrompts = new List<CustomPromptEntry>();
        public int GamesPlayed;
        public ThemeId EquippedTheme = ThemeId.NeonClub;
        public bool MusicOn = true;
        public bool SfxOn = true;
        public bool HapticsOn = true;
    }
}
