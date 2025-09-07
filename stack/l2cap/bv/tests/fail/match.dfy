datatype b = T | F

method test (b : b) returns (r : bool) {
  return // the C++ extraction does not support "match" as an expression
    match b { case T => true
              case F => false };
}
