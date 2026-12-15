#include "quick_control_window.h"
#include "quick_control_region.h"

#include <shellapi.h>
#include <cstring>

namespace {
using Value = flutter::EncodableValue;
using Map = flutter::EncodableMap;

// Flutter 3.47.4 exports the non-owning controller in flutter_windows_internal.h.
// Resolve it at runtime. Never substitute the public owning constructor, which
// would shut down the application's engine when the panel is released.
struct ViewSize {
  int width;
  int height;
};
using EngineForId = FlutterDesktopEngineRef (*)(int64_t);
using AddView = FlutterDesktopViewControllerRef (*)(FlutterDesktopEngineRef,
                                                     const ViewSize*);

template <typename T>
T EngineFunction(const char* name) {
  HMODULE module = GetModuleHandleW(L"flutter_windows.dll");
  if (!module) return nullptr;
  auto address = GetProcAddress(module, name);
  T function = nullptr;
  static_assert(sizeof(function) == sizeof(address));
  std::memcpy(&function, &address, sizeof(function));
  return function;
}

Value Placement(HWND main_window) {
  // Both rectangles must use the notification area's DPI, even when the main
  // window is hidden on a different monitor.
  NOTIFYICONIDENTIFIER icon{};
  icon.cbSize = sizeof(icon);
  icon.hWnd = main_window;
  icon.uID = 1;  // plugins/tray_manager/windows/tray_manager_plugin.cpp
  RECT anchor{};
  if (FAILED(Shell_NotifyIconGetRect(&icon, &anchor)) || IsRectEmpty(&anchor)) {
    POINT point{};
    if (!GetCursorPos(&point)) return Value();
    anchor = {point.x, point.y, point.x + 1, point.y + 1};
  }
  auto monitor = MonitorFromRect(&anchor, MONITOR_DEFAULTTONEAREST);
  MONITORINFO info{};
  info.cbSize = sizeof(info);
  if (!GetMonitorInfoW(monitor, &info)) return Value();
  double scale = FlutterDesktopGetDpiForMonitor(monitor) / 96.0;
  if (scale <= 0) return Value();
  flutter::EncodableList geometry{Value(scale)};
  for (const RECT& rect : {anchor, info.rcWork}) {
    for (LONG edge : {rect.left, rect.top, rect.right, rect.bottom}) {
      geometry.emplace_back(edge / scale);
    }
  }
  return Value(geometry);
}
}  // namespace

QuickControlWindow::QuickControlWindow(flutter::BinaryMessenger* messenger,
                                       HWND main_window)
    : channel_(messenger, "fluxora/quick_control_window",
               &flutter::StandardMethodCodec::GetInstance()) {
  channel_.SetMethodCallHandler([this, main_window](const auto& call, auto result) {
    if (call.method_name() == "placement") {
      result->Success(Placement(main_window));
    } else if (call.method_name() == "show") {
      const auto* args = call.arguments() ? std::get_if<Map>(call.arguments()) : nullptr;
      if (!args || !Show(*args)) {
        if (window_) ShowWindow(window_, SW_HIDE);
        result->Error("panel-window", "Unable to open the quick control view");
        return;
      }
      result->Success(Value(FlutterDesktopViewControllerGetViewId(controller_)));
    } else if (call.method_name() == "hide") {
      if (window_) ShowWindow(window_, SW_HIDE);
      result->Success(Value(true));
    } else {
      result->NotImplemented();
    }
  });
}

QuickControlWindow::~QuickControlWindow() {
  channel_.SetMethodCallHandler(nullptr);
  Destroy();
}

void QuickControlWindow::Destroy() {
  child_ = nullptr;
  if (controller_) FlutterDesktopViewControllerDestroy(controller_);
  controller_ = nullptr;
  if (window_) DestroyWindow(window_);
  window_ = nullptr;
  engine_ = nullptr;
}

bool QuickControlWindow::Create(int64_t engine_id, int width, int height) {
  const auto engine_for_id = EngineFunction<EngineForId>("FlutterDesktopEngineForId");
  const auto add_view = EngineFunction<AddView>("FlutterDesktopEngineCreateViewController");
  if (!engine_for_id || !add_view) return false;
  engine_ = engine_for_id(engine_id);
  if (!engine_) return false;

  WNDCLASSW wc{};
  wc.lpfnWndProc = WindowProc;
  wc.hInstance = GetModuleHandleW(nullptr);
  wc.lpszClassName = L"FluxoraQuickControl";
  wc.hCursor = LoadCursor(nullptr, IDC_ARROW);
  if (!RegisterClassW(&wc) && GetLastError() != ERROR_CLASS_ALREADY_EXISTS) return false;
  // No owner: minimizing or hiding the main window must not hide this one.
  window_ = CreateWindowExW(WS_EX_TOOLWINDOW | WS_EX_TOPMOST, wc.lpszClassName,
                            L"Fluxora", WS_POPUP | WS_CLIPCHILDREN, 0, 0,
                            width, height, nullptr, nullptr, wc.hInstance, this);
  if (!window_) return false;
  const ViewSize size{width, height};
  controller_ = add_view(engine_, &size);
  if (!controller_) return false;
  child_ = FlutterDesktopViewGetHWND(FlutterDesktopViewControllerGetView(controller_));
  if (!child_) return false;
  SetParent(child_, window_);
  return GetParent(child_) == window_;
}

bool QuickControlWindow::Show(const Map& args) {
  const auto number = [&args](const char* key) -> int64_t {
    const auto found = args.find(Value(key));
    if (found == args.end()) return 0;
    if (auto v = std::get_if<int32_t>(&found->second)) return *v;
    if (auto v = std::get_if<int64_t>(&found->second)) return *v;
    return 0;
  };
  const auto radius_arg = args.find(Value("radius"));
  const auto* radius = radius_arg == args.end() ? nullptr :
                       std::get_if<double>(&radius_arg->second);
  int width = static_cast<int>(number("width"));
  int height = static_cast<int>(number("height"));
  if (!radius || width <= 0 || height <= 0 || width > 8192 || height > 8192) return false;
  if (!controller_ && !Create(number("engineId"), width, height)) {
    Destroy();
    return false;
  }
  if (!SetWindowPos(window_, HWND_TOPMOST, static_cast<int>(number("x")),
                    static_cast<int>(number("y")), width, height, SWP_NOACTIVATE) ||
      !MoveWindow(child_, 0, 0, width, height, TRUE) ||
      !ApplyQuickControlRegion(window_, *radius)) return false;
  ShowWindow(window_, SW_SHOW);
  SetForegroundWindow(window_);
  SetFocus(child_);
  FlutterDesktopViewControllerForceRedraw(controller_);
  return true;
}

LRESULT CALLBACK QuickControlWindow::WindowProc(HWND hwnd, UINT message,
                                                WPARAM wparam, LPARAM lparam) {
  if (message == WM_NCCREATE) {
    auto* create = reinterpret_cast<CREATESTRUCTW*>(lparam);
    SetWindowLongPtrW(hwnd, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(create->lpCreateParams));
  }
  auto* self = reinterpret_cast<QuickControlWindow*>(GetWindowLongPtrW(hwnd, GWLP_USERDATA));
  if (self) {
    if (message == WM_CLOSE) {
      if (self->controller_) {
        self->channel_.InvokeMethod("close", std::make_unique<Value>(
            FlutterDesktopViewControllerGetViewId(self->controller_)));
      }
      return 0;
    }
    if (message == WM_SETFOCUS && self->child_) SetFocus(self->child_);
    // Keep the scheduler alive with just the panel visible. Do not forward
    // geometry or close events to plugins registered against the main HWND.
    if (message == WM_SHOWWINDOW || message == WM_DESTROY) {
      LRESULT result = 0;
      FlutterDesktopEngineProcessExternalWindowMessage(
          self->engine_, hwnd, message, wparam, lparam, &result);
      // The embedder tracks the child HWND separately after WM_SIZE.
      if (self->child_) {
        FlutterDesktopEngineProcessExternalWindowMessage(
            self->engine_, self->child_, message, wparam, lparam, &result);
      }
    }
  }
  return DefWindowProcW(hwnd, message, wparam, lparam);
}
