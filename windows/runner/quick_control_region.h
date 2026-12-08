#ifndef RUNNER_QUICK_CONTROL_REGION_H_
#define RUNNER_QUICK_CONTROL_REGION_H_

#include <windows.h>
#include <algorithm>
#include <cmath>

// Flutter's rounded clip does not clip its opaque native HWND. Apply the same
// radius to the window, including on Windows 10 where DWM corners are absent.
inline bool ApplyQuickControlRegion(HWND window, double radius) {
  if (radius == 0) return SetWindowRgn(window, nullptr, TRUE) != 0;
  if (!std::isfinite(radius) || radius < 0 || radius > 64) return false;
  RECT bounds{}, client{};
  POINT origin{};
  if (!GetWindowRect(window, &bounds) || !GetClientRect(window, &client) ||
      !ClientToScreen(window, &origin)) return false;
  // Hidden-titlebar windows can retain non-client insets. Clip to Flutter's
  // actual client area so those opaque borders cannot remain around the lens.
  const int left = origin.x - bounds.left;
  const int top = origin.y - bounds.top;
  const int width = client.right - client.left;
  const int height = client.bottom - client.top;
  if (width <= 0 || height <= 0) return false;
  const int diameter = (std::min)(
      static_cast<int>(std::ceil(radius * 2 * GetDpiForWindow(window) / 96.0)),
      (std::min)(width, height));
  HRGN region = CreateRoundRectRgn(left, top, left + width + 1,
                                 top + height + 1, diameter, diameter);
  if (!region) return false;
  if (!SetWindowRgn(window, region, TRUE)) {
    DeleteObject(region);
    return false;
  }
  // SetWindowRgn owns the region after success.
  return true;
}

#endif  // RUNNER_QUICK_CONTROL_REGION_H_
