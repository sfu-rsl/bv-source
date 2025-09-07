newtype{:nativeType "byte"} byte = i:int | 0 <= i < 0x100
newtype{:nativeType "ushort"} uint16 = i:int | 0 <= i < 0x10000

method test1() {
  var i : byte := 5;
  // print "(1) ", i, "\n"; // correct compilation, but wrong printing and no warning raised
  // print "(2) ", i as uint16, "\n"; // correct printing after explicit cast
}

datatype d = A

method test() {
  // print A; // extraction feature not yet supported
}
