using System;
using System.Collections.Generic;
using System.IO;
using PartyGame.Core;
using UnityEngine;

namespace PartyGame.Data
{
    public static class PartySaveService
    {
        private static string SavePath => Path.Combine(Application.persistentDataPath, "party_save.json");

        public static PartySaveData Load()
        {
            PartySaveData data = null;
            if (File.Exists(SavePath))
            {
                try
                {
                    string json = File.ReadAllText(SavePath);
                    var parsed = JsonUtility.FromJson<PartySaveData>(json);
                    if (parsed != null && parsed.Players != null && parsed.Players.Count >= 2)
                        data = parsed;
                }
                catch
                {
                    // Fallback to defaults if save file is corrupted
                }
            }

            if (data == null)
            {
                data = new PartySaveData();
                string[] colors = { "#00D2A8", "#FF9F43", "#FF5C8D", "#6C3AFF" };
                for (int i = 0; i < 4; i++)
                {
                    data.Players.Add(new PlayerProfile
                    {
                        Name = $"Player {i + 1}",
                        Score = 0,
                        ColorHex = colors[i]
                    });
                }
            }

            if (data.UnlockedThemes == null)
                data.UnlockedThemes = new List<ThemeId>();
            if (!data.UnlockedThemes.Contains(ThemeId.NeonClub))
                data.UnlockedThemes.Add(ThemeId.NeonClub);

            data.TotalRoundsPlayed = Mathf.Max(data.TotalRoundsPlayed, data.GamesPlayed);
            if (PartyProgressionLogic.UpdateHostStreak(data, DateTime.UtcNow))
                Save(data);

            return data;
        }

        public static void Save(PartySaveData data)
        {
            if (data == null) return;
            try
            {
                string json = JsonUtility.ToJson(data, true);
                File.WriteAllText(SavePath, json);
            }
            catch
            {
                // Ignore disk errors gracefully
            }
        }
    }
}
