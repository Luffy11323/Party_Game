using UnityEngine;
using UnityEngine.UI;

namespace PartyGame.UI
{
    /// <summary>
    /// Dynamically adapts CanvasScaler.matchWidthOrHeight between 0 (width-fit on narrow/tall phones)
    /// and 1 (height-fit on wider 16:9 / tablet screens) to prevent clipping at any resolution up to 4K.
    /// </summary>
    [RequireComponent(typeof(CanvasScaler))]
    public sealed class PartyResponsiveCanvas : MonoBehaviour
    {
        private CanvasScaler _scaler;
        private int _lastW;
        private int _lastH;

        private void Awake()
        {
            _scaler = GetComponent<CanvasScaler>();
            Apply();
        }

        private void Update()
        {
            if (Screen.width != _lastW || Screen.height != _lastH)
                Apply();
        }

        public void Apply()
        {
            if (_scaler == null) _scaler = GetComponent<CanvasScaler>();
            if (_scaler == null || Screen.width <= 0 || Screen.height <= 0) return;

            _lastW = Screen.width;
            _lastH = Screen.height;

            float refAspect = _scaler.referenceResolution.x / Mathf.Max(1f, _scaler.referenceResolution.y);
            float screenAspect = (float)Screen.width / Screen.height;
            _scaler.matchWidthOrHeight = screenAspect <= refAspect ? 0f : 1f;
        }
    }
}
