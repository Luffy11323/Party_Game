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
            if (File.Exists(SavePath))
            {
                try
                {
                    string json = File.ReadAllText(SavePath);
                    var data = JsonUtility.FromJson<PartySaveData>(json);
                    if (data != null && data.Players != null && data.Players.Count >= 2)
                    {
                        return data;
                    }
                }
                catch
                {
                    // Fallback to defaults if save file is corrupted
                }
            }

            var fresh = new PartySaveData();
            string[] colors = { "#00D2A8", "#FF9F43", "#FF5C8D", "#6C3AFF" };
            for (int i = 0; i < 4; i++)
            {
                fresh.Players.Add(new PlayerProfile
                {
                    Name = $"Player {i + 1}",
                    Score = 0,
                    ColorHex = colors[i]
                });
            }
            return fresh;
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
