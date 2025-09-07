class C {
}

method test() returns (r: C) {
  r := new C;
  return r; // explicitly returning the value will make clang++ fail
}
