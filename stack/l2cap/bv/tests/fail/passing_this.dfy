class Foo {
  method MakeBar() returns (result: Bar) {
    result := new Bar(this);
  }
}

class Bar {
  var foo: Foo

  constructor(foo: Foo) {
    this.foo := foo;
  }
}