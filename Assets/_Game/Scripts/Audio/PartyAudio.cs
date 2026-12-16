using System.Collections.Generic;
using UnityEngine;

// Clips live in Assets/Resources/Audio/Music and Assets/Resources/Audio/SFX
public class PartyAudio : MonoBehaviour
{
    static PartyAudio instance;
    AudioSource music, sfx;
    readonly Dictionary<string, AudioClip> cache = new Dictionary<string, AudioClip>();

    static PartyAudio I
    {
        get
        {
            if (instance == null)
            {
                var go = new GameObject("PartyAudio");
                DontDestroyOnLoad(go);
                instance = go.AddComponent<PartyAudio>();
                instance.music = go.AddComponent<AudioSource>();
                instance.music.loop = true;
                instance.music.volume = 0.5f;
                instance.sfx = go.AddComponent<AudioSource>();
                instance.music.mute = !MusicOn;
                instance.sfx.mute = !SfxOn;
                if (FindAnyObjectByType<AudioListener>() == null) go.AddComponent<AudioListener>();
            }
            return instance;
        }
    }

    // Bind these to the toggles in Settings. Saved between launches.
    public static bool MusicOn
    {
        get => PlayerPrefs.GetInt("music_on", 1) == 1;
        set { PlayerPrefs.SetInt("music_on", value ? 1 : 0); PlayerPrefs.Save(); I.music.mute = !value; }
    }

    public static bool SfxOn
    {
        get => PlayerPrefs.GetInt("sfx_on", 1) == 1;
        set { PlayerPrefs.SetInt("sfx_on", value ? 1 : 0); PlayerPrefs.Save(); I.sfx.mute = !value; }
    }

    // Call when leaving a screen or skipping, so long sounds don't carry over.
    public static void StopSfx() => I.sfx.Stop();

    float duckUntil;

    void Update()
    {
        float target = Time.unscaledTime < duckUntil ? 0.15f : 0.5f;
        music.volume = Mathf.MoveTowards(music.volume, target, Time.unscaledDeltaTime * 2f);
    }

    AudioClip Load(string path)
    {
        if (!cache.TryGetValue(path, out var clip))
        {
            clip = Resources.Load<AudioClip>("Audio/" + path);
            if (clip == null) Debug.LogWarning("Missing audio: " + path);
            cache[path] = clip;
        }
        return clip;
    }

    // PartyAudio.Play("win");
    public static void Play(string name)
    {
        var clip = I.Load("SFX/" + name);
        if (clip == null) return;
        I.sfx.PlayOneShot(clip);
        // Lower the music under the big moments
        if (SfxOn && (name == "reveal" || name == "win" || name == "loss" || name == "bomb_explode"))
            I.duckUntil = Time.unscaledTime + clip.length;
    }

    // PartyAudio.Music("music_gameplay");
    public static void Music(string name)
    {
        var clip = I.Load("Music/" + name);
        if (clip == null || (I.music.clip == clip && I.music.isPlaying)) return;
        I.music.clip = clip;
        I.music.Play();
    }

    public static void StopMusic() => I.music.Stop();
}
