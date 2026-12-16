using UnityEditor;
using UnityEngine;

// Lives in Assets/Editor. Applies mobile import settings to the game audio.
public class PartyAudioImport : AssetPostprocessor
{
    void OnPreprocessAudio()
    {
        if (!assetPath.StartsWith("Assets/Resources/Audio/")) return;
        var importer = (AudioImporter)assetImporter;
        var s = importer.defaultSampleSettings;
        bool music = assetPath.Contains("/Music/");
        s.loadType = music ? AudioClipLoadType.CompressedInMemory : AudioClipLoadType.DecompressOnLoad;
        s.compressionFormat = music ? AudioCompressionFormat.Vorbis : AudioCompressionFormat.ADPCM;
        s.quality = 0.7f;
        s.preloadAudioData = true;
        importer.defaultSampleSettings = s;
    }
}
