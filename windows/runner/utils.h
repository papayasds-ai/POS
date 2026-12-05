#ifndef UTILS_H_
#define UTILS_H_

#include <string>

std::string GetWindowsVersion();

struct Point {
  double x;
  double y;
};

struct Size {
  double width;
  double height;
};

#endif  // UTILS_H_