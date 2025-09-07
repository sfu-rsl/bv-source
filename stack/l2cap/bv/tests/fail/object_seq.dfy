newtype{:nativeType "ushort"} uint16 = i:int | 0 <= i < 0x10000
const UINT16_MAX :uint16 := 0xffff

method NotNullFilter(blocks: seq<object?>) returns (result: set<uint16>)
  requires |blocks| < UINT16_MAX as int
  ensures |result| <= |blocks| as int
  ensures forall i :: i in result ==> i < |blocks| as uint16 && blocks[i] != null
{
  var filter := {};
  var i := 0;
  while i < |blocks| as uint16
    invariant i as int <= |blocks|
    invariant |filter| <= i as int
    invariant forall i :: i in filter ==> i < |blocks| as uint16 && blocks[i] != null
  {
    if blocks[i] != null {
      filter := filter + {i};
    }
    i := i + 1;
  }

  return filter;
}