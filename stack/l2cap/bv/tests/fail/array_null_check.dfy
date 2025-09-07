newtype{:nativeType "byte"} byte = i:int | 0 <= i < 0x100

datatype D = D (
  data: array?<byte>
)

function test_pass1(d : D) : bool {
  d.data == null // working
}

function test_pass2(d : D) : bool {
  ! (d.data == null) // working
}

function test_fail(d : D) : bool {
  d.data != null // not working (error when compiling the C++)
}
