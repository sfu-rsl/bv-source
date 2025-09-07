module FunctionalityProof {
  import opened CommonTypes

  import opened SpecStateMachine
  import opened OpsStateMachine
  import opened Equivalence

  ghost predicate EqualStartStateAndEvent(
    spec_state: SsmState, spec_event: SsmEvent, spec_condition: SsmCondition,
    impl_state: OsmState, impl_event: seq<OsmEvent>
  ) {
    equal_start_state_event(
      spec_state, (spec_event, spec_condition),
      impl_state, impl_event
    )
  }

  ghost predicate EqualEndStateAndAction(spec_model: SsmActionStatePair, impl_model: OsmActionStatePair) {
    && equal_end_state(spec_model.state, impl_model.state)
    && equal_action(spec_model.action, impl_model.action)
  }

  // Functionality Lemma:
  // Given any sequence of SSM events and the same start state,
  // both SSM and OSM arrive at the same end state and perform the same actions.
  // ---------------------------------------------------------
  // To prove this lemma, it is sufficient to establish an equivalent statement:
  // Given a single SSM event and the same start state,
  // both SSM and OSM arrive at the same end state and perform the same actions.
  lemma Functionality(
    spec_state: SsmState, spec_event: SsmEvent, spec_condition: SsmCondition,
    impl_state: OsmState, impl_event: seq<OsmEvent>
  )
    requires EqualStartStateAndEvent(spec_state, spec_event, spec_condition, impl_state, impl_event)
    ensures EqualEndStateAndAction(
              ExecuteSsmModel(spec_state, spec_event, spec_condition),
              ExecuteOsmModelSeq(impl_state, impl_event)
            )
  {
    var e1 := [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Success(false, Classic))), Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Success, Classic))];
    var e2 := [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Success(false, Ble))), Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Success, Ble))];
    var e3 := [Packet(PacketEvent.ConfigReq(false)), Local(LocalEvent.ConfigReq(ConfigResult.Success)), Packet(PacketEvent.ConfigReq(false))];
  }
}
