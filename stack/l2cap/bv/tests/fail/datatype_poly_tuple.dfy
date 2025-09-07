datatype t = T

datatype option <A> = Some (a : A)
                    | None

function f () : option <(t, t)> {
  None
}
