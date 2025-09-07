/* NOTE: Why do C++ exceptions have to be enabled through `-fexceptions`?
 * The translator generates throw statements when using `assign-such-that`
 * operations. One of the use cases is when we want to fetch an item from
 * a set, which is verified by Dafny to be available. So we can either
 * remove those throws from the generated code (maybe better) or permit
 * exceptions for this module.
 */
method test() {
  var i :| i in {""};
}
