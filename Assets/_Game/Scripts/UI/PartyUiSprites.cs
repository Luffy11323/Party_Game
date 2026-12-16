using System.Collections.Generic;
using PartyGame.Core;
using UnityEngine;

namespace PartyGame.UI
{
    /// <summary>
    /// Generates crisp, anti-aliased procedural sprites (9-sliced rounded cards,
    /// glowing pills, 12-segment neon spin wheel, avatars, and icons) at runtime.
    /// </summary>
    public static class PartyUiSprites
    {
        private static readonly Dictionary<string, Sprite> Cache = new Dictionary<string, Sprite>();

        public static Sprite RoundedCard(
            Color topColor,
            Color bottomColor,
            Color borderColor,
            int radius = 28,
            int borderWidth = 3,
            int size = 128)
        {
            string key = $"rc_{ColorUtility.ToHtmlStringRGBA(topColor)}_{ColorUtility.ToHtmlStringRGBA(bottomColor)}_{ColorUtility.ToHtmlStringRGBA(borderColor)}_{radius}_{borderWidth}_{size}";
            if (Cache.TryGetValue(key, out var existing) && existing != null) return existing;

            var tex = new Texture2D(size, size, TextureFormat.RGBA32, false)
            {
                wrapMode = TextureWrapMode.Clamp,
                filterMode = FilterMode.Bilinear
            };

            float half = size * 0.5f;
            float r = Mathf.Min(radius, half - 2f);
            float innerHalf = half - r;
            var pixels = new Color32[size * size];

            for (int y = 0; y < size; y++)
            {
                float t = (float)y / (size - 1);
                Color fill = Color.Lerp(bottomColor, topColor, t);
                // Subtle top specular sheen
                if (t > 0.85f)
                {
                    float sheen = (t - 0.85f) / 0.15f;
                    fill = Color.Lerp(fill, Color.white, sheen * 0.08f);
                }

                for (int x = 0; x < size; x++)
                {
                    float dx = Mathf.Max(Mathf.Abs(x + 0.5f - half) - innerHalf, 0f);
                    float dy = Mathf.Max(Mathf.Abs(y + 0.5f - half) - innerHalf, 0f);
                    float dist = Mathf.Sqrt(dx * dx + dy * dy) - r;

                    float alpha = Mathf.Clamp01(0.5f - dist);
                    if (alpha <= 0.001f)
                    {
                        pixels[y * size + x] = new Color32(0, 0, 0, 0);
                        continue;
                    }

                    Color c = fill;
                    if (borderWidth > 0 && borderColor.a > 0.01f)
                    {
                        float borderFactor = Mathf.Clamp01((dist + borderWidth) * 0.85f);
                        c = Color.Lerp(fill, borderColor, borderFactor * borderColor.a);
                    }
                    c.a *= alpha;
                    pixels[y * size + x] = c;
                }
            }

            tex.SetPixels32(pixels);
            tex.Apply(false, false);

            int pad = Mathf.CeilToInt(r) + 2;
            var sprite = Sprite.Create(
                tex,
                new Rect(0, 0, size, size),
                new Vector2(0.5f, 0.5f),
                100f,
                0,
                SpriteMeshType.FullRect,
                new Vector4(pad, pad, pad, pad));
            Cache[key] = sprite;
            return sprite;
        }

        public static Sprite Pill(Color fillColor, Color borderColor, int borderWidth = 3)
        {
            return RoundedCard(fillColor, fillColor * 0.88f, borderColor, 46, borderWidth, 96);
        }

        public static Sprite Circle(Color fillColor, Color borderColor, int borderWidth = 4, int size = 128)
        {
            string key = $"circ_{ColorUtility.ToHtmlStringRGBA(fillColor)}_{ColorUtility.ToHtmlStringRGBA(borderColor)}_{borderWidth}_{size}";
            if (Cache.TryGetValue(key, out var existing) && existing != null) return existing;

            var tex = new Texture2D(size, size, TextureFormat.RGBA32, false)
            {
                wrapMode = TextureWrapMode.Clamp,
                filterMode = FilterMode.Bilinear
            };

            float half = size * 0.5f;
            float r = half - 2f;
            var pixels = new Color32[size * size];

            for (int y = 0; y < size; y++)
            {
                for (int x = 0; x < size; x++)
                {
                    float dx = x + 0.5f - half;
                    float dy = y + 0.5f - half;
                    float dist = Mathf.Sqrt(dx * dx + dy * dy) - r;
                    float alpha = Mathf.Clamp01(0.5f - dist);
                    if (alpha <= 0.001f)
                    {
                        pixels[y * size + x] = new Color32(0, 0, 0, 0);
                        continue;
                    }

                    Color c = fillColor;
                    if (borderWidth > 0 && borderColor.a > 0.01f)
                    {
                        float bf = Mathf.Clamp01((dist + borderWidth) * 0.85f);
                        c = Color.Lerp(fillColor, borderColor, bf * borderColor.a);
                    }
                    c.a *= alpha;
                    pixels[y * size + x] = c;
                }
            }

            tex.SetPixels32(pixels);
            tex.Apply(false, false);

            var sprite = Sprite.Create(tex, new Rect(0, 0, size, size), new Vector2(0.5f, 0.5f));
            Cache[key] = sprite;
            return sprite;
        }

        public static Sprite SpinWheel(int size = 512)
        {
            string key = $"wheel_{size}";
            if (Cache.TryGetValue(key, out var existing) && existing != null) return existing;

            var tex = new Texture2D(size, size, TextureFormat.RGBA32, false)
            {
                wrapMode = TextureWrapMode.Clamp,
                filterMode = FilterMode.Bilinear
            };

            Color[] segColors =
            {
                new Color(0.42f, 0.23f, 0.98f, 1f), // Electric Purple (Truth)
                new Color(0.95f, 0.26f, 0.52f, 1f), // Hot Pink (Dare)
                new Color(0.05f, 0.72f, 0.86f, 1f), // Cyan (Truth)
                new Color(0.96f, 0.55f, 0.14f, 1f), // Amber (Dare)
                new Color(0.56f, 0.24f, 0.96f, 1f), // Violet (Truth)
                new Color(0.92f, 0.20f, 0.36f, 1f), // Crimson (Dare)
            };

            float half = size * 0.5f;
            float outerR = half - 4f;
            float rimR = outerR - 22f;
            float hubR = 54f;
            var pixels = new Color32[size * size];

            for (int y = 0; y < size; y++)
            {
                for (int x = 0; x < size; x++)
                {
                    float dx = x + 0.5f - half;
                    float dy = y + 0.5f - half;
                    float r = Mathf.Sqrt(dx * dx + dy * dy);
                    float outerAlpha = Mathf.Clamp01(0.5f - (r - outerR));
                    if (outerAlpha <= 0.001f)
                    {
                        pixels[y * size + x] = new Color32(0, 0, 0, 0);
                        continue;
                    }

                    Color c;
                    if (r > rimR)
                    {
                        // Outer neon ring
                        c = new Color(0.14f, 0.11f, 0.30f, 1f);
                        float ringEdge = Mathf.Abs(r - (outerR - 3f));
                        if (ringEdge < 3f) c = Color.Lerp(c, new Color(0.65f, 0.45f, 1f, 1f), 1f - ringEdge / 3f);

                        // 12 glowing rim LED dots
                        float angle = Mathf.Atan2(dy, dx);
                        if (angle < 0) angle += Mathf.PI * 2f;
                        float step = Mathf.PI * 2f / 12f;
                        float nearest = Mathf.Round(angle / step) * step;
                        float dotX = Mathf.Cos(nearest) * (outerR - 11f);
                        float dotY = Mathf.Sin(nearest) * (outerR - 11f);
                        float dotDist = Mathf.Sqrt((dx - dotX) * (dx - dotX) + (dy - dotY) * (dy - dotY));
                        if (dotDist < 6.5f)
                        {
                            float glow = 1f - dotDist / 6.5f;
                            c = Color.Lerp(c, new Color(0.98f, 0.85f, 0.45f, 1f), glow);
                        }
                    }
                    else if (r < hubR)
                    {
                        // Center hub
                        c = new Color(0.12f, 0.09f, 0.26f, 1f);
                        float rim = Mathf.Abs(r - (hubR - 4f));
                        if (rim < 4f) c = Color.Lerp(c, new Color(0.95f, 0.45f, 0.90f, 1f), 1f - rim / 4f);
                    }
                    else
                    {
                        float angle = Mathf.Atan2(dy, dx);
                        if (angle < 0) angle += Mathf.PI * 2f;
                        int seg = Mathf.FloorToInt(angle / (Mathf.PI * 2f) * 12f) % 12;
                        Color baseCol = segColors[seg % segColors.Length];
                        float radialShade = Mathf.Lerp(0.75f, 1.08f, (r - hubR) / (rimR - hubR));
                        c = baseCol * radialShade;
                        c.a = 1f;

                        // Crisp white/violet divider lines between segments
                        float segAngle = seg * (Mathf.PI * 2f / 12f);
                        float diffA = Mathf.Abs(angle - segAngle);
                        float arcDist = diffA * r;
                        if (arcDist < 2.2f)
                        {
                            c = Color.Lerp(c, new Color(0.92f, 0.88f, 1f, 1f), 1f - arcDist / 2.2f);
                        }
                    }

                    c.a *= outerAlpha;
                    pixels[y * size + x] = c;
                }
            }

            tex.SetPixels32(pixels);
            tex.Apply(false, false);

            var sprite = Sprite.Create(tex, new Rect(0, 0, size, size), new Vector2(0.5f, 0.5f));
            Cache[key] = sprite;
            return sprite;
        }

        public static Sprite PointerTriangle(int size = 64)
        {
            string key = $"ptr_{size}";
            if (Cache.TryGetValue(key, out var existing) && existing != null) return existing;

            var tex = new Texture2D(size, size, TextureFormat.RGBA32, false)
            {
                wrapMode = TextureWrapMode.Clamp,
                filterMode = FilterMode.Bilinear
            };
            var pixels = new Color32[size * size];

            for (int y = 0; y < size; y++)
            {
                float ny = (float)y / (size - 1); // 0 bottom (tip), 1 top (base)
                float halfW = ny * 0.42f;
                for (int x = 0; x < size; x++)
                {
                    float nx = Mathf.Abs((float)x / (size - 1) - 0.5f);
                    float dist = (nx - halfW) * size;
                    float alpha = Mathf.Clamp01(0.5f - dist);
                    if (ny < 0.08f || ny > 0.94f) alpha *= Mathf.Clamp01((ny - 0.04f) * 12f) * Mathf.Clamp01((0.98f - ny) * 12f);
                    Color c = Color.Lerp(new Color(0.98f, 0.45f, 0.85f, 1f), new Color(0.98f, 0.85f, 0.45f, 1f), 1f - ny);
                    c.a = alpha;
                    pixels[y * size + x] = c;
                }
            }

            tex.SetPixels32(pixels);
            tex.Apply(false, false);
            var sprite = Sprite.Create(tex, new Rect(0, 0, size, size), new Vector2(0.5f, 0.5f));
            Cache[key] = sprite;
            return sprite;
        }

        public static Sprite GameBadgeIcon(GameId game, int size = 96)
        {
            string key = $"icon_{game}_{size}";
            if (Cache.TryGetValue(key, out var existing) && existing != null) return existing;

            var tex = new Texture2D(size, size, TextureFormat.RGBA32, false)
            {
                wrapMode = TextureWrapMode.Clamp,
                filterMode = FilterMode.Bilinear
            };
            var pixels = new Color32[size * size];
            Color fg = Color.white;

            for (int y = 0; y < size; y++)
            {
                float ny = (float)y / (size - 1) * 2f - 1f; // -1..1
                for (int x = 0; x < size; x++)
                {
                    float nx = (float)x / (size - 1) * 2f - 1f;
                    float d = 10f;

                    switch (game)
                    {
                        case GameId.Spy:
                            // Magnifying glass ring + handle
                            float ring = Mathf.Abs(Mathf.Sqrt((nx + 0.12f) * (nx + 0.12f) + (ny - 0.12f) * (ny - 0.12f)) - 0.36f) - 0.07f;
                            float handle = SdSegment(nx, ny, 0.14f, -0.14f, 0.58f, -0.58f) - 0.08f;
                            d = Mathf.Min(ring, handle);
                            break;
                        case GameId.WouldYouRather:
                            // Split fork arrows
                            float stem = SdSegment(nx, ny, 0f, -0.58f, 0f, -0.05f) - 0.07f;
                            float left = SdSegment(nx, ny, 0f, -0.05f, -0.45f, 0.45f) - 0.07f;
                            float right = SdSegment(nx, ny, 0f, -0.05f, 0.45f, 0.45f) - 0.07f;
                            d = Mathf.Min(stem, Mathf.Min(left, right));
                            break;
                        case GameId.NeverHaveIEver:
                            // Raised hand (palm + 4 fingers + thumb)
                            float palm = Mathf.Max(Mathf.Abs(nx) - 0.28f, Mathf.Abs(ny + 0.18f) - 0.24f);
                            float f1 = SdSegment(nx, ny, -0.22f, 0.02f, -0.22f, 0.48f) - 0.06f;
                            float f2 = SdSegment(nx, ny, -0.07f, 0.04f, -0.07f, 0.58f) - 0.06f;
                            float f3 = SdSegment(nx, ny, 0.08f, 0.04f, 0.08f, 0.54f) - 0.06f;
                            float f4 = SdSegment(nx, ny, 0.22f, 0.02f, 0.22f, 0.42f) - 0.06f;
                            float thumb = SdSegment(nx, ny, -0.24f, -0.22f, -0.48f, 0.06f) - 0.06f;
                            d = Mathf.Min(palm, Mathf.Min(Mathf.Min(f1, f2), Mathf.Min(Mathf.Min(f3, f4), thumb)));
                            break;
                        case GameId.TruthOrDare:
                            // Crossed blades / X spark
                            float b1 = SdSegment(nx, ny, -0.46f, -0.46f, 0.46f, 0.46f) - 0.07f;
                            float b2 = SdSegment(nx, ny, 0.46f, -0.46f, -0.46f, 0.46f) - 0.07f;
                            d = Mathf.Min(b1, b2);
                            break;
                        case GameId.FiveSecondBomb:
                            // Bomb sphere + fuse
                            float body = Mathf.Sqrt(nx * nx + (ny + 0.12f) * (ny + 0.12f)) - 0.42f;
                            float fuse = SdSegment(nx, ny, 0.18f, 0.25f, 0.42f, 0.55f) - 0.06f;
                            float spark = Mathf.Sqrt((nx - 0.46f) * (nx - 0.46f) + (ny - 0.58f) * (ny - 0.58f)) - 0.10f;
                            d = Mathf.Min(body, Mathf.Min(fuse, spark));
                            break;
                    }

                    float alpha = Mathf.Clamp01(0.5f - d * (size * 0.35f));
                    Color c = fg;
                    c.a = alpha;
                    pixels[y * size + x] = c;
                }
            }

            tex.SetPixels32(pixels);
            tex.Apply(false, false);
            var sprite = Sprite.Create(tex, new Rect(0, 0, size, size), new Vector2(0.5f, 0.5f));
            Cache[key] = sprite;
            return sprite;
        }

        private static float SdSegment(float px, float py, float ax, float ay, float bx, float by)
        {
            float pax = px - ax, pay = py - ay;
            float bax = bx - ax, bay = by - ay;
            float h = Mathf.Clamp01((pax * bax + pay * bay) / (bax * bax + bay * bay));
            float dx = pax - bax * h;
            float dy = pay - bay * h;
            return Mathf.Sqrt(dx * dx + dy * dy);
        }
    }
}
