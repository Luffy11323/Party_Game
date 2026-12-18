using System;
using System.Collections.Generic;
using System.Globalization;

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
        public int TotalRoundsPlayed;
        public ThemeId EquippedTheme = ThemeId.NeonClub;
        public List<ThemeId> UnlockedThemes = new List<ThemeId> { ThemeId.NeonClub };
        public int CozyCampfireAdProgress;
        public int RetroArcadeAdProgress;
        public bool UnlockedLateNight;
        public int PartyStreakDays = 1;
        public string LastPlayedDateUtc = string.Empty;
        public bool MusicOn = true;
        public bool SfxOn = true;
        public bool HapticsOn = true;
    }

    public sealed class PartyAwardEntry
    {
        public string PlayerName;
        public int Score;
        public string Title;
        public string ColorHex;
    }

    /// <summary>
    /// Pure C# (engine-free) progression, unlock, streak, and post-game award helpers.
    /// </summary>
    public static class PartyProgressionLogic
    {
        public const int AdsRequiredPerTheme = 2;

        public static bool UpdateHostStreak(PartySaveData data, DateTime utcNow)
        {
            if (data == null) return false;
            string todayStr = utcNow.Date.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
            if (data.LastPlayedDateUtc == todayStr) return false;

            if (DateTime.TryParseExact(
                    data.LastPlayedDateUtc,
                    "yyyy-MM-dd",
                    CultureInfo.InvariantCulture,
                    DateTimeStyles.AssumeUniversal | DateTimeStyles.AdjustToUniversal,
                    out var lastDate))
            {
                int diff = (utcNow.Date - lastDate.Date).Days;
                data.PartyStreakDays = diff == 1 ? Math.Max(1, data.PartyStreakDays + 1) : 1;
            }
            else
            {
                data.PartyStreakDays = Math.Max(1, data.PartyStreakDays);
            }

            data.LastPlayedDateUtc = todayStr;
            return true;
        }

        public static int RequiredRoundsForTheme(ThemeId theme) => theme switch
        {
            ThemeId.CozyCampfire => 5,
            ThemeId.RetroArcade => 15,
            _ => 0
        };

        public static bool IsThemeUnlocked(PartySaveData data, ThemeId theme)
        {
            if (theme == ThemeId.NeonClub) return true;
            if (data == null) return false;
            if (data.UnlockedThemes != null && data.UnlockedThemes.Contains(theme)) return true;
            return Math.Max(data.TotalRoundsPlayed, data.GamesPlayed) >= RequiredRoundsForTheme(theme);
        }

        public static int GetThemeAdProgress(PartySaveData data, ThemeId theme)
        {
            if (data == null) return 0;
            return theme switch
            {
                ThemeId.CozyCampfire => data.CozyCampfireAdProgress,
                ThemeId.RetroArcade => data.RetroArcadeAdProgress,
                _ => AdsRequiredPerTheme
            };
        }

        public static bool AddThemeAdProgress(PartySaveData data, ThemeId theme, int amount = 1)
        {
            if (data == null || theme == ThemeId.NeonClub) return true;
            if (data.UnlockedThemes == null) data.UnlockedThemes = new List<ThemeId> { ThemeId.NeonClub };

            int next = Math.Min(AdsRequiredPerTheme, GetThemeAdProgress(data, theme) + Math.Max(1, amount));
            if (theme == ThemeId.CozyCampfire) data.CozyCampfireAdProgress = next;
            else if (theme == ThemeId.RetroArcade) data.RetroArcadeAdProgress = next;

            if (next >= AdsRequiredPerTheme && !data.UnlockedThemes.Contains(theme))
            {
                data.UnlockedThemes.Add(theme);
                return true;
            }
            return false;
        }

        public static int CountUnlockedThemes(PartySaveData data)
        {
            int count = 0;
            if (IsThemeUnlocked(data, ThemeId.NeonClub)) count++;
            if (IsThemeUnlocked(data, ThemeId.CozyCampfire)) count++;
            if (IsThemeUnlocked(data, ThemeId.RetroArcade)) count++;
            return count;
        }

        public static List<PartyAwardEntry> BuildRecapAwards(List<PlayerProfile> players)
        {
            var result = new List<PartyAwardEntry>();
            if (players == null || players.Count == 0) return result;

            var sorted = new List<PlayerProfile>(players);
            sorted.Sort((a, b) => b.Score.CompareTo(a.Score));

            string[] titles =
            {
                "Chaos MVP",
                "Master Spy",
                "Fastest Mouth",
                "Party Legend",
                "Vibe Captain",
                "Wildcard",
                "Plot Twist",
                "Late Night Pro",
                "Crowd Favorite",
                "Bomb Survivor",
                "Truth Seeker",
                "Daredevil"
            };

            for (int i = 0; i < sorted.Count; i++)
            {
                var p = sorted[i];
                result.Add(new PartyAwardEntry
                {
                    PlayerName = p.Name,
                    Score = p.Score,
                    Title = titles[i % titles.Length],
                    ColorHex = string.IsNullOrEmpty(p.ColorHex) ? "#00D2A8" : p.ColorHex
                });
            }
            return result;
        }
    }
}
