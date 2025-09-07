module WaitConnectRspRefinement {
  import opened CommonTypes

  import opened SpecStateMachine
  import opened OpsStateMachine
  import opened Refinement

  lemma WaitConnectRspRefinementNextStep(s: SsmState, s': SsmState, e: SsmEvent, c: SsmCondition, a: Option<SsmAction>)
    requires s == WaitConnectRsp
    requires SsmNextStep(s, s', e, c, a)
    ensures OsmNextSeqRefines(
              ICurrentState(s),
              INextState(s', a),
              IEvent((e, c)),
              IAction(a)
            )
  {
    CloseChannelReq();
    ConnectRspSuccess();
    ConnectRspPending();
    ConnectRspRefused();
    LeConnectRspSuccess();
    LeConnectRspPending();
    LeConnectRspRefused();
    ConfigReq();
    ConfigRsp();
    DisconnectRsp();
    Data();
    Error();
  }

  lemma CloseChannelReq()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnectRsp),
                INextState(WaitDisconnect, Some(Send(L2cap6Event.DisconnectReq))),
                IEvent((Internal(AbstractEvent.CloseChannelReq), cond)),
                IAction(Some(Send(L2cap6Event.DisconnectReq)))
              )
  {
    assert OsmNextSeq(
        [WaitPeerConnectResponse, WaitPeerDisconnectResponse],
        [Local(LocalEvent.DisconnectReq)],
        [Some(SendDisconnectReq)]
      );
  }

  lemma ConnectRspSuccess()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnectRsp),
                INextState(SsmState.Config(WaitConfigReq), Some(Send(L2cap6Event.ConfigReq(ConfigOption.Unspecified)))),
                IEvent((Message(L2cap6Event.ConnectRsp(SsmStatus.Success)), cond)),
                IAction(Some(Send(L2cap6Event.ConfigReq(ConfigOption.Unspecified))))
              )
  {
    assert OsmNextSeq(
        [WaitPeerConnectResponse, OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Success, Classic)), Local(LocalEvent.ConfigReq(ConfigResult.Success))],
        [None, Some(SendConfigReq)]
      );
  }

  lemma ConnectRspPending()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnectRsp),
                INextState(WaitConnectRsp, None),
                IEvent((Message(L2cap6Event.ConnectRsp(SsmStatus.Pending)), cond)),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [WaitPeerConnectResponse, WaitPeerConnectResponse],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Pending, Classic))],
        [None]
      );
  }

  lemma ConnectRspRefused()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnectRsp),
                INextState(SsmState.Closed, None),
                IEvent((Message(L2cap6Event.ConnectRsp(SsmStatus.Failure)), cond)),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [WaitPeerConnectResponse, Destroyed],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Refused, Classic))],
        [None]
      );
  }

  lemma LeConnectRspSuccess()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnectRsp),
                INextState(SsmState.Open, None),
                IEvent((Message(LeConnectRsp(SsmStatus.Success)), cond)),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [WaitPeerConnectResponse, OsmState.Open],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Success, Ble))],
        [None]
      );
  }

  lemma LeConnectRspPending()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnectRsp),
                INextState(WaitConnectRsp, None),
                IEvent((Message(LeConnectRsp(SsmStatus.Pending)), cond)),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [WaitPeerConnectResponse, WaitPeerConnectResponse],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Pending, Ble))],
        [None]
      );
  }

  lemma LeConnectRspRefused()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnectRsp),
                INextState(SsmState.Closed, None),
                IEvent((Message(LeConnectRsp(SsmStatus.Failure)), cond)),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [WaitPeerConnectResponse, Destroyed],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Refused, Ble))],
        [None]
      );
  }

  lemma ConfigReq()
    ensures forall opt, cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnectRsp),
                INextState(WaitConnectRsp, Some(Send(CommandRejectInvalidCid))),
                IEvent((Message(L2cap6Event.ConfigReq(opt)), cond)),
                IAction(Some(Send(CommandRejectInvalidCid)))
              )
  {
    assert OsmNextSeq(
        [WaitPeerConnectResponse, WaitPeerConnectResponse],
        [Packet(PacketEvent.ConfigReq(false))],
        [Some(SendCommandReject)]
      );
    assert OsmNextSeq(
        [WaitPeerConnectResponse, WaitPeerConnectResponse],
        [Packet(PacketEvent.ConfigReq(true))],
        [Some(SendCommandReject)]
      );
  }

  lemma ConfigRsp()
    ensures forall status, cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnectRsp),
                INextState(WaitConnectRsp, Some(Ignore)),
                IEvent((Message(L2cap6Event.ConfigRsp(status)), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [WaitPeerConnectResponse, WaitPeerConnectResponse],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Success))],
        [None]
      );
    assert OsmNextSeq(
        [WaitPeerConnectResponse, WaitPeerConnectResponse],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Failure(true)))],
        [None]
      );
    assert OsmNextSeq(
        [WaitPeerConnectResponse, WaitPeerConnectResponse],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))],
        [None]
      );
  }

  lemma DisconnectRsp()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnectRsp),
                INextState(WaitConnectRsp, Some(Ignore)),
                IEvent((Message(L2cap6Event.DisconnectRsp), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [WaitPeerConnectResponse, WaitPeerConnectResponse],
        [Packet(PacketEvent.DisconnectRsp)],
        [None]
      );
  }

  lemma Data()
    ensures forall data, cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnectRsp),
                INextState(WaitConnectRsp, Some(Ignore)),
                IEvent((Message(L2cap6Event.Data(data)), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [WaitPeerConnectResponse, WaitPeerConnectResponse],
        [Packet(PacketEvent.Data)],
        [None]
      );
  }

  lemma Error()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitConnectRsp),
                INextState(Closed, None),
                IEvent((Internal(AbstractEvent.Error), cond)),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [WaitPeerConnectResponse, Destroyed],
        [Local(LocalEvent.LinkDisconnectInd)],
        [None]
      );
  }
}
