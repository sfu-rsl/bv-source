#include "param_passing_class.h"
#include "param_passing_class_ptr.h"
#include "param_passing_datatype.h"
#include "param_passing_fun_ptr.h"
#include "param_passing_string.h"

int main() {
  param_passing_class::test();
  param_passing_class_ptr::test();
  param_passing_datatype::test();
  param_passing_fun_ptr::test();
  param_passing_string::test();
  return 0;
}
