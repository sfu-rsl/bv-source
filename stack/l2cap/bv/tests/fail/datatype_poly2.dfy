newtype{:nativeType "ushort"} uint16 = i:int | 0 <= i < 0x10000

datatype Result<T, E> = Ok (value: T) | Err (error: E)

function test() : Result<uint16, ()> {
  Err(())
}
