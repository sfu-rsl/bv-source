module ProofPlayground {
  import opened CommonTypes

  import opened SpecStateMachine
  import opened OpsStateMachine

  import opened Refinement
  import opened FunctionalityProof

  /**
    * For refinement proof
    */

  lemma CreatedRefinementNext(s: OsmState, s': OsmState, e: OsmEvent)
    requires OsmNext(s, s', e)
    ensures SsmNext(AbsState(s, e), AbsState(s', e), AbsEvent(s, e))
  {
    assume
      || s == Created
      || s == InitiatorWaitSecurityCheck
      || s == AcceptorWaitSecurityCheck
      || s == WaitPeerConnectResponse
      || s == WaitLocalConnectResponse
      || s == OsmState.Config
      || s == OsmState.Open
      || s == WaitPeerDisconnectResponse
      || s == WaitLocalDisconnectResponse
      ;
  }

  /**
    * For equivalence proof
    */

  lemma ClosedEquivalenceProof(
    spec_state: SsmState, spec_event: SsmEvent, spec_condition: SsmCondition,
    impl_state: OsmState, impl_event: seq<OsmEvent>
  )
    requires spec_state == Closed
    requires EqualStartStateAndEvent(spec_state, spec_event, spec_condition, impl_state, impl_event)
    ensures EqualEndStateAndAction(
              ExecuteSsmModel(spec_state, spec_event, spec_condition),
              ExecuteOsmModelSeq(impl_state, impl_event)
            )
  {
    var e1 := [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Success(false, Classic))), Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Success, Classic))];
    var e2 := [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Success(false, Ble))), Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Success, Ble))];
  }

  lemma WaitConnectRspEquivalenceProof(
    spec_state: SsmState, spec_event: SsmEvent, spec_condition: SsmCondition,
    impl_state: OsmState, impl_event: seq<OsmEvent>
  )
    requires spec_state == WaitConnectRsp
    requires EqualStartStateAndEvent(spec_state, spec_event, spec_condition, impl_state, impl_event)
    ensures EqualEndStateAndAction(
              ExecuteSsmModel(spec_state, spec_event, spec_condition),
              ExecuteOsmModelSeq(impl_state, impl_event)
            )
  {}

  lemma WaitConnectEquivalenceProof(
    spec_state: SsmState, spec_event: SsmEvent, spec_condition: SsmCondition,
    impl_state: OsmState, impl_event: seq<OsmEvent>
  )
    requires spec_state == WaitConnect
    requires EqualStartStateAndEvent(spec_state, spec_event, spec_condition, impl_state, impl_event)
    ensures EqualEndStateAndAction(
              ExecuteSsmModel(spec_state, spec_event, spec_condition),
              ExecuteOsmModelSeq(impl_state, impl_event)
            )
  {}

  lemma ConfigEquivalenceProof(
    spec_state: SsmState, spec_event: SsmEvent, spec_condition: SsmCondition,
    impl_state: OsmState, impl_event: seq<OsmEvent>
  )
    requires match spec_state {
               case Config(_) => true
               case _ => false
             }
    requires EqualStartStateAndEvent(spec_state, spec_event, spec_condition, impl_state, impl_event)
    ensures EqualEndStateAndAction(
              ExecuteSsmModel(spec_state, spec_event, spec_condition),
              ExecuteOsmModelSeq(impl_state, impl_event)
            )
  {}

  lemma OpenEquivalenceProof(
    spec_state: SsmState, spec_event: SsmEvent, spec_condition: SsmCondition,
    impl_state: OsmState, impl_event: seq<OsmEvent>
  )
    requires spec_state == SsmState.Open
    requires EqualStartStateAndEvent(spec_state, spec_event, spec_condition, impl_state, impl_event)
    ensures EqualEndStateAndAction(
              ExecuteSsmModel(spec_state, spec_event, spec_condition),
              ExecuteOsmModelSeq(impl_state, impl_event)
            )
  {
    var e1 := [Packet(PacketEvent.ConfigReq(false)), Local(LocalEvent.ConfigReq(ConfigResult.Success)), Packet(PacketEvent.ConfigReq(false))];
  }

  lemma WaitDisconnectEquivalenceProof(
    spec_state: SsmState, spec_event: SsmEvent, spec_condition: SsmCondition,
    impl_state: OsmState, impl_event: seq<OsmEvent>
  )
    requires spec_state == WaitDisconnect
    requires EqualStartStateAndEvent(spec_state, spec_event, spec_condition, impl_state, impl_event)
    ensures EqualEndStateAndAction(
              ExecuteSsmModel(spec_state, spec_event, spec_condition),
              ExecuteOsmModelSeq(impl_state, impl_event)
            )
  {}
}
