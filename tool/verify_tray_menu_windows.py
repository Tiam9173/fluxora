"""Exercise the production Win32 popup in isolation; never launch Fluxora/Core.

Requires an interactive Windows desktop and Visual Studio C++ Build Tools.
Two short-lived test windows exercise menu dismissal with a hidden owner.
"""

from pathlib import Path
import os
import subprocess
import sys


HARNESS = r'''
#include <windows.h>
#include <cstdio>
HWND ownerWindow;
HWND outsideWindow;
bool forcedClose = false;
bool ownerShownDuringMenu = false;
LRESULT CALLBACK WindowProc(HWND hwnd, UINT message, WPARAM wparam, LPARAM lparam) {
  if (hwnd == ownerWindow && message == WM_SHOWWINDOW && wparam) {
    ownerShownDuringMenu = true;
  }
  if (hwnd == ownerWindow && message == WM_INITMENUPOPUP) {
    SetTimer(hwnd, 1, 150, nullptr);
    SetTimer(hwnd, 2, 650, nullptr);
  }
  if (hwnd == ownerWindow && message == WM_TIMER) {
    KillTimer(hwnd, wparam);
    if (wparam == 1) SetForegroundWindow(outsideWindow);
    if (wparam == 2) { forcedClose = true; EndMenu(); }
    return 0;
  }
  return DefWindowProcW(hwnd, message, wparam, lparam);
}
HWND GetMainWindow() { return ownerWindow; }
void Popup(HMENU hMenu) {
  const bool bringAppToFront = false;
  // PRODUCTION_POPUP_BODY
}
int main() {
  const auto instance = GetModuleHandleW(nullptr);
  WNDCLASSW wc{};
  wc.lpfnWndProc = WindowProc;
  wc.hInstance = instance;
  wc.lpszClassName = L"FluxoraIsolatedMenuTest";
  if (!RegisterClassW(&wc)) return 2;
  ownerWindow = CreateWindowW(wc.lpszClassName, L"Hidden test owner",
    WS_OVERLAPPEDWINDOW, 0, 0, 240, 120, nullptr, nullptr, instance, nullptr);
  outsideWindow = CreateWindowW(wc.lpszClassName, L"Fluxora menu dismissal test",
    WS_OVERLAPPEDWINDOW, 20, 20, 280, 140, nullptr, nullptr, instance, nullptr);
  if (!ownerWindow || !outsideWindow) return 2;
  ShowWindow(outsideWindow, SW_SHOWNORMAL);
  HMENU menu = CreatePopupMenu();
  AppendMenuW(menu, MF_STRING, 1, L"Isolated menu dismissal test");
  bool passed = true;
  for (int cycle = 1; cycle <= 2; ++cycle) {
    SetForegroundWindow(outsideWindow);
    forcedClose = false;
    ownerShownDuringMenu = false;
    Popup(menu);
    KillTimer(ownerWindow, 1);
    KillTimer(ownerWindow, 2);
    const bool stayedHidden = !IsWindowVisible(ownerWindow);
    std::printf("cycle=%d dismissed_on_deactivation=%d owner_stayed_hidden=%d owner_shown_during_menu=%d\n",
      cycle, !forcedClose, stayedHidden, ownerShownDuringMenu);
    passed = passed && !forcedClose && stayedHidden && !ownerShownDuringMenu;
    MSG message;
    while (PeekMessageW(&message, nullptr, 0, 0, PM_REMOVE)) {
      TranslateMessage(&message);
      DispatchMessageW(&message);
    }
  }
  DestroyMenu(menu);
  DestroyWindow(ownerWindow);
  DestroyWindow(outsideWindow);
  return passed ? 0 : 1;
}
'''


def main():
    if sys.platform != "win32":
        raise SystemExit("NOT_VERIFIED: requires an interactive Windows desktop")
    root = Path(__file__).resolve().parents[1]
    plugin = root / "plugins/tray_manager/windows/tray_manager_plugin.cpp"
    source = plugin.read_text(encoding="utf-8")
    start = source.index("void TrayManagerPlugin::PopUpContextMenu(")
    start = source.index("  HWND hWnd = GetMainWindow();", start)
    end = source.index("  // Fallback: ensure onMenuClose", start)
    # Compile the actual popup statements, including any future changes.
    code = HARNESS.replace("  // PRODUCTION_POPUP_BODY", source[start:end])
    out = root / "build/tray-menu-dismissal"
    out.mkdir(parents=True, exist_ok=True)
    (out / "test.cpp").write_text(code, encoding="utf-8")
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
    script = out / "compile.cmd"
    script.write_text(
        f'@call "{vcvars}" >nul\n'
        '@if errorlevel 1 exit /b %errorlevel%\n'
        '@cl /nologo /EHsc test.cpp /Fotest.obj /Fetest.exe user32.lib\n',
        encoding="utf-8",
    )
    subprocess.run([os.environ["COMSPEC"], "/d", "/c", "compile.cmd"],
                   cwd=out, check=True, timeout=60)
    return subprocess.run([str(out / "test.exe")], cwd=out, timeout=10).returncode


if __name__ == "__main__":
    sys.exit(main())
