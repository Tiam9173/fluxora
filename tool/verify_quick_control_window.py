"""Compile and exercise the tray window's native clip on an isolated HWND.

No Fluxora, Core, Helper or system-network operations are started.
"""

from pathlib import Path
import os
import subprocess
import sys


HARNESS = r'''
#include "quick_control_region.h"
#include <cstdio>
int main() {
  SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
  HRGN region = CreateRectRgn(0, 0, 0, 0);
  bool passed = true;
  for (DWORD style : {DWORD(WS_POPUP), DWORD(WS_OVERLAPPEDWINDOW)}) {
    HWND window = CreateWindowExW(0, L"STATIC", L"Isolated Fluxora clip test",
        style, 100, 80, 400, 660, nullptr, nullptr, GetModuleHandleW(nullptr), nullptr);
    if (!window) return 2;
    for (int cycle = 0; cycle < 100; ++cycle) {
      const int width = 400 + cycle;
      const int height = 660 + cycle;
      SetWindowPos(window, nullptr, 0, 0, width, height, SWP_NOACTIVATE | SWP_NOZORDER);
      RECT bounds{}, client{}, clip{};
      POINT origin{};
      GetWindowRect(window, &bounds);
      GetClientRect(window, &client);
      ClientToScreen(window, &origin);
      const int left = origin.x - bounds.left;
      const int top = origin.y - bounds.top;
      const int right = left + client.right;
      const int bottom = top + client.bottom;
      passed = ApplyQuickControlRegion(window, 28.0) && passed;
      passed = (GetWindowRgn(window, region) == COMPLEXREGION) && passed;
      GetRgnBox(region, &clip);
      if (cycle == 0) {
        std::printf("style=%lu client=(%d,%d)-(%d,%d) clip=(%ld,%ld)-(%ld,%ld)\n",
            style, left, top, right, bottom, clip.left, clip.top, clip.right, clip.bottom);
      }
      passed = passed && clip.left == left && clip.top == top;
      passed = passed && clip.right == right && clip.bottom == bottom;
      passed = passed && !PtInRegion(region, left, top);
      passed = passed && !PtInRegion(region, right - 1, top);
      passed = passed && !PtInRegion(region, left, bottom - 1);
      passed = passed && !PtInRegion(region, right - 1, bottom - 1);
      passed = passed && PtInRegion(region, (left + right) / 2, (top + bottom) / 2);
      passed = !ApplyQuickControlRegion(window, -1) && passed;
      passed = !ApplyQuickControlRegion(window, NAN) && passed;
      passed = ApplyQuickControlRegion(window, 0) && passed;
      passed = (GetWindowRgn(window, region) == ERROR) && passed;
    }
    DestroyWindow(window);
  }
  DeleteObject(region);
  std::printf("200 bordered/frameless resize/clip/restore cycles: %s\n", passed ? "PASS" : "FAIL");
  return passed ? 0 : 1;
}
'''


def main():
    if sys.platform != "win32":
        raise SystemExit("NOT_VERIFIED: Windows required")
    root = Path(__file__).resolve().parents[1]
    out = root / "build/quick-control-window-test"
    out.mkdir(parents=True, exist_ok=True)
    (out / "test.cpp").write_text(HARNESS, encoding="utf-8")
    vswhere = (Path(os.environ["ProgramFiles(x86)"])
               / "Microsoft Visual Studio/Installer/vswhere.exe")
    installation = subprocess.check_output([
        str(vswhere), "-latest", "-products", "*", "-requires",
        "Microsoft.VisualStudio.Component.VC.Tools.x86.x64",
        "-property", "installationPath",
    ], text=True).strip()
    if not installation:
        raise SystemExit("NOT_VERIFIED: Visual Studio C++ Build Tools unavailable")
    vcvars = Path(installation) / "VC/Auxiliary/Build/vcvars64.bat"
    (out / "compile.cmd").write_text(
        f'@call "{vcvars}" >nul\n'
        '@if errorlevel 1 exit /b %errorlevel%\n'
        f'@cl /nologo /EHsc /std:c++17 /I"{root / "windows/runner"}" '
        'test.cpp /Fotest.obj /Fetest.exe user32.lib gdi32.lib\n',
        encoding="utf-8",
    )
    subprocess.run([os.environ["COMSPEC"], "/d", "/c", "compile.cmd"],
                   cwd=out, check=True, timeout=60)
    return subprocess.run([str(out / "test.exe")], cwd=out, timeout=10).returncode


if __name__ == "__main__":
    sys.exit(main())
