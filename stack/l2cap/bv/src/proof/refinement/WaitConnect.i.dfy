module WaitConnectRefinement {
  import opened CommonTypes

  import opened SpecStateMachine
  import opened OpsStateMachine
  import opened Refinement

  lemma WaitConnectRefinementNextStep(s: SsmState, s': SsmState, e: SsmEvent, c: SsmCondition, a: Option<SsmAction>)
    requires s == WaitConnect
    requires SsmNextStep(s, s', e, c, a)
    ensures OsmNextSeqRefines(
              ICurrentState(s),
              INextState(s', a),
              IEvent((e, c)),
              IAction(a)
            )
  {
    OpenChannelRspSuccess();
    OpenChannelRspFailure();
    LeOpenChannelRspSuccess();
    LeOpenChannelRspFailure();
    CloseChannelReq();
    ConnectRsp();
    ConfigRsp();
    DisconnectRsp();
    Data();
    Error();
  }

  lemma OpenChannelRspSuccess()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnect),
                INextState(SsmState.Config(WaitConfig), Some(Send(L2cap6Event.ConnectRsp(SsmStatus.Success)))),
                IEvent((Internal(AbstractEvent.OpenChannelRsp), SsmCondition(proc, SsmStatus.Success))),
                IAction(Some(Send(L2cap6Event.ConnectRsp(SsmStatus.Success))))
              )
  {
    assert OsmNextSeq(
        [WaitLocalConnectResponse, OsmState.Config],
        [Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Success, Classic))],
        [Some(SendConnectRsp(ConnectRspResult.Success))]
      );
  }

  lemma OpenChannelRspFailure()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnect),
                INextState(Closed, Some(Send(L2cap6Event.ConnectRsp(SsmStatus.Failure)))),
                IEvent((Internal(AbstractEvent.OpenChannelRsp), SsmCondition(proc, SsmStatus.Failure))),
                IAction(Some(Send(L2cap6Event.ConnectRsp(SsmStatus.Failure))))
              )
  {
    assert OsmNextSeq(
        [WaitLocalConnectResponse, Destroyed],
        [Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Refused, Classic))],
        [Some(SendConnectRsp(ConnectRspResult.Refused))]
      );
  }

  lemma LeOpenChannelRspSuccess()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnect),
                INextState(SsmState.Open, Some(Send(LeConnectRsp(SsmStatus.Success)))),
                IEvent((Internal(LeOpenChannelRsp), SsmCondition(proc, SsmStatus.Success))),
                IAction(Some(Send(LeConnectRsp(SsmStatus.Success))))
              )
  {
    assert OsmNextSeq(
        [WaitLocalConnectResponse, OsmState.Open],
        [Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Success, Ble))],
        [Some(SendConnectRsp(ConnectRspResult.Success))]
      );
  }

  lemma LeOpenChannelRspFailure()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnect),
                INextState(Closed, Some(Send(LeConnectRsp(SsmStatus.Failure)))),
                IEvent((Internal(LeOpenChannelRsp), SsmCondition(proc, SsmStatus.Failure))),
                IAction(Some(Send(LeConnectRsp(SsmStatus.Failure))))
              )
  {
    assert OsmNextSeq(
        [WaitLocalConnectResponse, Destroyed],
        [Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Refused, Ble))],
        [Some(SendConnectRsp(ConnectRspResult.Refused))]
      );
  }

  lemma CloseChannelReq()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnect),
                INextState(WaitDisconnect, Some(Send(L2cap6Event.DisconnectReq))),
                IEvent((Internal(AbstractEvent.CloseChannelReq), cond)),
                IAction(Some(Send(L2cap6Event.DisconnectReq)))
              )
  {
    assert OsmNextSeq(
        [WaitLocalConnectResponse, WaitPeerDisconnectResponse],
        [Local(LocalEvent.DisconnectReq)],
        [Some(SendDisconnectReq)]
      );
  }

  lemma ConnectRsp()
    ensures forall status, cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnect),
                INextState(WaitConnect, Some(Ignore)),
                IEvent((Message(L2cap6Event.ConnectRsp(status)), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [WaitLocalConnectResponse, WaitLocalConnectResponse],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Success, Classic))],
        [None]
      );
    assert OsmNextSeq(
        [WaitLocalConnectResponse, WaitLocalConnectResponse],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Pending, Classic))],
        [None]
      );
    assert OsmNextSeq(
        [WaitLocalConnectResponse, WaitLocalConnectResponse],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Refused, Classic))],
        [None]
      );
  }

  lemma ConfigRsp()
    ensures forall status, cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnect),
                INextState(WaitConnect, Some(Ignore)),
                IEvent((Message(L2cap6Event.ConfigRsp(status)), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [WaitLocalConnectResponse, WaitLocalConnectResponse],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Success))],
        [None]
      );
    assert OsmNextSeq(
        [WaitLocalConnectResponse, WaitLocalConnectResponse],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Failure(true)))],
        [None]
      );
    assert OsmNextSeq(
        [WaitLocalConnectResponse, WaitLocalConnectResponse],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))],
        [None]
      );
  }

  lemma DisconnectRsp()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnect),
                INextState(WaitConnect, Some(Ignore)),
                IEvent((Message(L2cap6Event.DisconnectRsp), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [WaitLocalConnectResponse, WaitLocalConnectResponse],
        [Packet(PacketEvent.DisconnectRsp)],
        [None]
      );
  }

  lemma Data()
    ensures forall data, cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnect),
                INextState(WaitConnect, Some(Ignore)),
                IEvent((Message(L2cap6Event.Data(data)), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [WaitLocalConnectResponse, WaitLocalConnectResponse],
        [Packet(PacketEvent.Data)],
        [None]
      );
  }

  lemma Error()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnect),
                INextState(Closed, None),
                IEvent((Internal(AbstractEvent.Error), cond)),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [WaitLocalConnectResponse, Destroyed],
        [Local(LocalEvent.LinkDisconnectInd)],
        [None]
      );
  }
}
