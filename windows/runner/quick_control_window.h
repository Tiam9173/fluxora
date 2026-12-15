#ifndef RUNNER_QUICK_CONTROL_WINDOW_H_
#define RUNNER_QUICK_CONTROL_WINDOW_H_

#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <flutter_windows.h>

class QuickControlWindow {
 public:
  QuickControlWindow(flutter::BinaryMessenger* messenger, HWND main_window);
  ~QuickControlWindow();

 private:
  static LRESULT CALLBACK WindowProc(HWND hwnd, UINT message, WPARAM wparam,
                                     LPARAM lparam);
  bool Create(int64_t engine_id, int width, int height);
  bool Show(const flutter::EncodableMap& args);
  void Destroy();

  flutter::MethodChannel<flutter::EncodableValue> channel_;
  FlutterDesktopEngineRef engine_ = nullptr;
  FlutterDesktopViewControllerRef controller_ = nullptr;
  HWND window_ = nullptr;
  HWND child_ = nullptr;
};

#endif  // RUNNER_QUICK_CONTROL_WINDOW_H_
