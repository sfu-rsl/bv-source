datatype Const <A> = Const (a : A)

function test() : Const<bool> {
  Const(true) // extraction feature not yet supported: the extraction should not generate a too general type
}
