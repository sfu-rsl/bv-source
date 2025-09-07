datatype option <a> = Some (val : a)
                    | None

datatype event = Event_A
               | Event_B
               | Event_C

datatype action = Action_A
                | Action_B

function test1 (event : event) : option <()> {
  match event {
    case Event_ZZZZZZZZZZZZ => Some (())
    case Event_A => Some (())
    case Event_B => Some (())
    case _ => None
  }
  // Good: The warning allows us to deduce that the first branch actually contains an erroneous variable capturing all cases.
}

function test2 (event : event, action : action) : option <()> {
  // Problem: It would be nice to have a warning raised, e.g. something inside the `match` indicating that there is some unused variable.
  match (event, action) {
    case (Event_ZZZZZZZZZZZZ, Action_A) => Some (())
    case (Event_A, _) => Some (())
    case (Event_B, Action_B) => Some (())
    case _ => None
  }
}
