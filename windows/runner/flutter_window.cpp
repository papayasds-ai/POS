#include "flutter_window.h"
#include "utils.h"
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <windows.h>
#include <shellapi.h>

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() = default;

bool FlutterWindow::CreateAndShow(const wchar_t* title, const Point& origin, const Size& size) {
  WNDCLASS window_class{};
  window_class.hCursor = LoadCursor(nullptr, IDC_ARROW);
  window_class.lpszClassName = L"RestaurantPOSKDSWindow";
  window_class.style = CS_HREDRAW | CS_VREDRAW;
  window_class.cbClsExtra = 0;
  window_class.cbWndExtra = 0;
  window_class.hInstance = GetModuleHandle(nullptr);
  window_class.hIcon = LoadIcon(window_class.hInstance, IDI_APPLICATION);
  window_class.hbrBackground = nullptr;
  window_class.lpfnWndProc = FlutterWindow::WndProc;
  window_class.lpszMenuName = nullptr;

  if (!RegisterClass(&window_class)) {
    return false;
  }

  const POINT target_point = {static_cast<LONG>(origin.x), static_cast<LONG>(origin.y)};
  const SIZE target_size = {static_cast<LONG>(size.width), static_cast<LONG>(size.height)};

  HWND window = CreateWindow(
      window_class.lpszClassName, title, WS_OVERLAPPEDWINDOW | WS_VISIBLE,
      target_point.x, target_point.y, target_size.cx, target_size.cy,
      nullptr, nullptr, window_class.hInstance, this);

  if (!window) {
    return false;
  }

  hwnd_ = window;

  // Create Flutter view controller
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      flutter::FlutterViewController::CreateParams()
          .set_window_handle(hwnd_)
          .set_project(project_)
          .set_pixel_ratio(GetDpiForWindow(hwnd_) / 96.0));

  // Set up method channel for native communication
  auto channel = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      flutter_controller_->engine()->GetDartExecutor().get(),
      "com.restaurant.poskds/native",
      &flutter::StandardMethodCodec::GetInstance());

  channel->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
        if (call.method_name() == "getPlatformVersion") {
          result->Success(flutter::EncodableValue("Windows " + GetWindowsVersion()));
        } else if (call.method_name() == "printToThermal") {
          // Handle thermal printing
          result->Success(flutter::EncodableValue(true));
        } else {
          result->NotImplemented();
        }
      });

  return true;
}

HWND FlutterWindow::GetHandle() const {
  return hwnd_;
}

void FlutterWindow::SetQuitOnClose(bool quit_on_close) {
  quit_on_close_ = quit_on_close;
}

LRESULT CALLBACK FlutterWindow::WndProc(HWND hwnd, UINT message, WPARAM wparam, LPARAM lparam) {
  if (message == WM_NCCREATE) {
    auto create_struct = reinterpret_cast<CREATESTRUCT*>(lparam);
    SetWindowLongPtr(hwnd, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(create_struct->lpCreateParams));
  }

  FlutterWindow* window = reinterpret_cast<FlutterWindow*>(GetWindowLongPtr(hwnd, GWLP_USERDATA));
  if (window) {
    return window->MessageHandler(hwnd, message, wparam, lparam);
  }

  return DefWindowProc(hwnd, message, wparam, lparam);
}

LRESULT FlutterWindow::MessageHandler(HWND hwnd, UINT message, WPARAM wparam, LPARAM lparam) {
  switch (message) {
    case WM_DESTROY:
      if (quit_on_close_) {
        PostQuitMessage(0);
      }
      return 0;
    case WM_DPICHANGED: {
      auto new_rect = reinterpret_cast<RECT*>(lparam);
      SetWindowPos(hwnd, nullptr, new_rect->left, new_rect->top,
                   new_rect->right - new_rect->left, new_rect->bottom - new_rect->top,
                   SWP_NOZORDER | SWP_NOACTIVATE);
      if (flutter_controller_) {
        flutter_controller_->OnDpiChanged(GetDpiForWindow(hwnd) / 96.0);
      }
      return 0;
    }
    case WM_SIZE:
      if (flutter_controller_) {
        flutter_controller_->OnWindowResized(LOWORD(lparam), HIWORD(lparam));
      }
      return 0;
    case WM_ACTIVATE:
      if (flutter_controller_) {
        flutter_controller_->OnWindowActivated(wparam != WA_INACTIVE);
      }
      return 0;
  }

  return DefWindowProc(hwnd, message, wparam, lparam);
}