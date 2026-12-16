using System;
using System.Collections;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;

namespace PartyGame.UI
{
    /// <summary>
    /// Smooth unscaled-time UI animations: 3D-feel card flips, pop-ins,
    /// button press bounces, bomb shake, and timer pulse.
    /// </summary>
    public static class PartyUiAnimator
    {
        public static IEnumerator FlipCard(RectTransform target, Action onMidFlip, float duration = 0.32f)
        {
            if (target == null)
            {
                onMidFlip?.Invoke();
                yield break;
            }

            float half = duration * 0.5f;
            float t = 0f;
            Vector3 startScale = Vector3.one;

            while (t < half)
            {
                t += Time.unscaledDeltaTime;
                float k = Mathf.Clamp01(t / half);
                float sx = Mathf.Lerp(1f, 0.02f, k * k);
                target.localScale = new Vector3(sx, 1f + k * 0.04f, 1f);
                yield return null;
            }

            onMidFlip?.Invoke();

            t = 0f;
            while (t < half)
            {
                t += Time.unscaledDeltaTime;
                float k = Mathf.Clamp01(t / half);
                float easeOut = 1f - (1f - k) * (1f - k);
                float sx = Mathf.Lerp(0.02f, 1f, easeOut);
                target.localScale = new Vector3(sx, 1f + (1f - easeOut) * 0.04f, 1f);
                yield return null;
            }

            target.localScale = startScale;
        }

        public static IEnumerator PopIn(RectTransform target, float duration = 0.24f)
        {
            if (target == null) yield break;
            float t = 0f;
            while (t < duration)
            {
                t += Time.unscaledDeltaTime;
                float k = Mathf.Clamp01(t / duration);
                float s = k < 0.7f
                    ? Mathf.Lerp(0.90f, 1.04f, k / 0.7f)
                    : Mathf.Lerp(1.04f, 1.0f, (k - 0.7f) / 0.3f);
                target.localScale = new Vector3(s, s, 1f);
                yield return null;
            }
            target.localScale = Vector3.one;
        }

        public static IEnumerator Shake(RectTransform target, float amplitude = 16f, float duration = 0.45f)
        {
            if (target == null) yield break;
            Vector2 origin = target.anchoredPosition;
            float t = 0f;
            while (t < duration)
            {
                t += Time.unscaledDeltaTime;
                float decay = 1f - Mathf.Clamp01(t / duration);
                float ox = Mathf.Sin(t * 70f) * amplitude * decay;
                float oy = Mathf.Cos(t * 58f) * amplitude * 0.6f * decay;
                target.anchoredPosition = origin + new Vector2(ox, oy);
                yield return null;
            }
            target.anchoredPosition = origin;
        }

        public static void AttachPressBounce(Button btn)
        {
            if (btn == null) return;
            if (btn.GetComponent<PartyButtonBounce>() == null)
                btn.gameObject.AddComponent<PartyButtonBounce>();
        }
    }

    public sealed class PartyButtonBounce : MonoBehaviour, IPointerDownHandler, IPointerUpHandler, IPointerExitHandler
    {
        private Vector3 _target = Vector3.one;

        private void Update()
        {
            transform.localScale = Vector3.Lerp(transform.localScale, _target, Time.unscaledDeltaTime * 18f);
        }

        public void OnPointerDown(PointerEventData eventData) => _target = new Vector3(0.96f, 0.96f, 1f);
        public void OnPointerUp(PointerEventData eventData) => _target = Vector3.one;
        public void OnPointerExit(PointerEventData eventData) => _target = Vector3.one;
    }
}
