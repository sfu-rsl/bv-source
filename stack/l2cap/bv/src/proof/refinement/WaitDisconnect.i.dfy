module WaitDisconnectRefinement {
  import opened CommonTypes

  import opened SpecStateMachine
  import opened OpsStateMachine
  import opened Refinement

  lemma WaitDisconnectRefinementNextStep(s: SsmState, s': SsmState, e: SsmEvent, c: SsmCondition, a: Option<SsmAction>)
    requires s == WaitDisconnect
    requires SsmNextStep(s, s', e, c, a)
    ensures OsmNextSeqRefines(
              ICurrentState(s),
              INextState(s', a),
              IEvent((e, c)),
              IAction(a)
            )
  {
    ConnectRsp();
    ConfigReq();
    ConfigRsp();
    DisconnectReq();
    DisconnectRsp();
    Data();
    Error();
  }

  lemma ConnectRsp()
    ensures forall status, cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitDisconnect),
                INextState(WaitDisconnect, Some(Ignore)),
                IEvent((Message(L2cap6Event.ConnectRsp(status)), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [WaitPeerDisconnectResponse, WaitPeerDisconnectResponse],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Success, Classic))],
        [None]
      );
    assert OsmNextSeq(
        [WaitPeerDisconnectResponse, WaitPeerDisconnectResponse],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Pending, Classic))],
        [None]
      );
    assert OsmNextSeq(
        [WaitPeerDisconnectResponse, WaitPeerDisconnectResponse],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Refused, Classic))],
        [None]
      );
  }

  lemma ConfigReq()
    ensures forall status, cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitDisconnect),
                INextState(WaitDisconnect, Some(Send(CommandRejectInvalidCid))),
                IEvent((Message(L2cap6Event.ConfigReq(status)), cond)),
                IAction(Some(Send(CommandRejectInvalidCid)))
              )
  {
    assert OsmNextSeq(
        [WaitPeerDisconnectResponse, WaitPeerDisconnectResponse],
        [Packet(PacketEvent.ConfigReq(false))],
        [Some(SendCommandReject)]
      );
    assert OsmNextSeq(
        [WaitPeerDisconnectResponse, WaitPeerDisconnectResponse],
        [Packet(PacketEvent.ConfigReq(true))],
        [Some(SendCommandReject)]
      );
  }

  lemma ConfigRsp()
    ensures forall status, cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitDisconnect),
                INextState(WaitDisconnect, Some(Ignore)),
                IEvent((Message(L2cap6Event.ConfigRsp(status)), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [WaitPeerDisconnectResponse, WaitPeerDisconnectResponse],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Success))],
        [None]
      );
    assert OsmNextSeq(
        [WaitPeerDisconnectResponse, WaitPeerDisconnectResponse],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Failure(true)))],
        [None]
      );
    assert OsmNextSeq(
        [WaitPeerDisconnectResponse, WaitPeerDisconnectResponse],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))],
        [None]
      );
  }

  lemma DisconnectReq()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitDisconnect),
                INextState(Closed, Some(Send(L2cap6Event.DisconnectRsp))),
                IEvent((Message(L2cap6Event.DisconnectReq), cond)),
                IAction(Some(Send(L2cap6Event.DisconnectRsp)))
              )
  {
    assert OsmNextSeq(
        [WaitPeerDisconnectResponse, Destroyed],
        [Packet(PacketEvent.DisconnectReq)],
        [Some(SendDisconnectRsp)]
      );
  }

  lemma DisconnectRsp()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitDisconnect),
                INextState(Closed, None),
                IEvent((Message(L2cap6Event.DisconnectRsp), cond)),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [WaitPeerDisconnectResponse, Destroyed],
        [Packet(PacketEvent.DisconnectRsp)],
        [None]
      );
  }

  lemma Data()
    ensures forall data, cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitDisconnect),
                INextState(WaitDisconnect, Some(Ignore)),
                IEvent((Message(L2cap6Event.Data(data)), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [WaitPeerDisconnectResponse, WaitPeerDisconnectResponse],
        [Packet(PacketEvent.Data)],
        [None]
      );
  }

  lemma Error()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(WaitDisconnect),
                INextState(Closed, None),
                IEvent((Internal(AbstractEvent.Error), cond)),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [WaitPeerDisconnectResponse, Destroyed],
        [Local(LocalEvent.LinkDisconnectInd)],
        [None]
      );
  }
}
