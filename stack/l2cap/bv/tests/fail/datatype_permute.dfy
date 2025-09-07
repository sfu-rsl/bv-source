datatype a = A (b : b) // Problem: Giving a late type definition works in Dafny, whereas the extracted C++ fails. This is because the Dafny extraction to C++ does not perform C++ type declarations in a sufficient topological acceptable order.

datatype b = B
