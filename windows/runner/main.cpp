#include "flutter_window.h"
#include <flutter/dart_project.h>
#include <windows.h>

int APIENTRY wWinMain(HINSTANCE instance, HINSTANCE prev, wchar_t* command_line, int show_command) {
  // Initialize COM for Flutter
  if (FAILED(CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED))) {
    return EXIT_FAILURE;
  }

  // Create Dart project
  flutter::DartProject project(L"data");

  // Parse command line arguments for KDS mode
  std::wstring cmd_line(command_line);
  if (cmd_line.find(L"--kds") != std::wstring::npos) {
    project.set_dart_entrypoint_args({L"--kds"});
  }

  // Create window
  FlutterWindow window(project);
  const Point origin{100, 100};
  const Size size{1366, 768};

  if (!window.CreateAndShow(L"Restaurant POS & KDS", origin, size)) {
    CoUninitialize();
    return EXIT_FAILURE;
  }

  // Set window icon
  HICON icon = LoadIcon(instance, IDI_APPLICATION);
  SendMessage(window.GetHandle(), WM_SETICON, ICON_BIG, reinterpret_cast<LPARAM>(icon));
  SendMessage(window.GetHandle(), WM_SETICON, ICON_SMALL, reinterpret_cast<LPARAM>(icon));

  // Message loop
  MSG msg;
  while (GetMessage(&msg, nullptr, 0, 0)) {
    TranslateMessage(&msg);
    DispatchMessage(&msg);
  }

  CoUninitialize();
  return EXIT_SUCCESS;
}