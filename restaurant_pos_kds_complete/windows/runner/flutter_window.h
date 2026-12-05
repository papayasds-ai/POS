#ifndef FLUTTER_WINDOW_H_
#define FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include <memory>

class FlutterWindow {
 public:
  // Creates a new FlutterWindow with the given Dart project.
  explicit FlutterWindow(const flutter::DartProject& project);
  ~FlutterWindow();

  // Creates and shows the window.
  bool CreateAndShow(const wchar_t* title, const Point& origin, const Size& size);

  // Returns the window handle.
  HWND GetHandle() const;

  // Sets the Q&A hook for the window.
  void SetQuitOnClose(bool quit_on_close);

  // Window message handler.
  static LRESULT CALLBACK WndProc(HWND hwnd, UINT message, WPARAM wparam, LPARAM lparam);

  // Handles window messages.
  LRESULT MessageHandler(HWND hwnd, UINT message, WPARAM wparam, LPARAM lparam);

 private:
  // The Dart project to run.
  flutter::DartProject project_;

  // The Flutter view controller.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  // The window handle.
  HWND hwnd_ = nullptr;

  // Whether to quit the application when the window is closed.
  bool quit_on_close_ = true;
};

#endif  // FLUTTER_WINDOW_H_