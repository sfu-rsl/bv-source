module RefinementProof {
  import opened CommonTypes

  import opened SpecStateMachine
  import opened OpsStateMachine
  import opened Refinement

  import opened ClosedRefinement
  import opened WaitConnectRefinement
  import opened WaitConnectRspRefinement
  import opened ConfigRefinement
  import opened OpenRefinement
  import opened WaitDisconnectRefinement

  lemma SsmRefinesOsm(s: SsmState, s': SsmState, e: SsmEventCondition, a: Option<SsmAction>)
    requires SsmNextStep(s, s', e.0, e.1, a)
    ensures OsmNextSeqRefines(
              ICurrentState(s),
              INextState(s', a),
              IEvent(e),
              IAction(a)
            )
  {
    match s {
      case Closed => ClosedRefinementNextStep(s, s', e.0, e.1, a);
      case WaitConnect => WaitConnectRefinementNextStep(s, s', e.0, e.1, a);
      case WaitConnectRsp => WaitConnectRspRefinementNextStep(s, s', e.0, e.1, a);
      case Config(_) => ConfigRefinementNextStep(s, s', e.0, e.1, a);
      case Open => OpenRefinementNextStep(s, s', e.0, e.1, a);
      case WaitDisconnect => WaitDisconnectRefinementNextStep(s, s', e.0, e.1, a);
    }
  }

  lemma OsmRefinesSsm(s: OsmState, s': OsmState, e: OsmEvent)
    requires OsmNext(s, s', e)
    ensures SsmNext(AbsState(s, e), AbsState(s', e), AbsEvent(s, e))
  {}
}
