#include "utils.h"
#include <windows.h>
#include <versionhelpers.h>

std::string GetWindowsVersion() {
  std::string version = "Windows ";

  if (IsWindows11OrGreater()) {
    version += "11";
  } else if (IsWindows10OrGreater()) {
    version += "10";
  } else if (IsWindows8Point1OrGreater()) {
    version += "8.1";
  } else if (IsWindows8OrGreater()) {
    version += "8";
  } else {
    version += "Unknown";
  }

  return version;
}