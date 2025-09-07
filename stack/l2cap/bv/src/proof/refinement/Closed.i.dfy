module ClosedRefinement {
  import opened CommonTypes

  import opened SpecStateMachine
  import opened OpsStateMachine
  import opened Refinement

  lemma ClosedRefinementNextStep(s: SsmState, s': SsmState, e: SsmEvent, c: SsmCondition, a: Option<SsmAction>)
    requires s == Closed
    requires SsmNextStep(s, s', e, c, a)
    ensures OsmNextSeqRefines(
              ICurrentState(s),
              INextState(s', a),
              IEvent((e, c)),
              IAction(a)
            )
  {
    OpenChannelReq();
    ConnectReqSuccess();
    ConnectReqPending();
    ConnectReqRefused();
    LeConnectReqSuccess();
    LeConnectReqPending();
    LeConnectReqRefused();
    ConnectRsp();
    ConfigReq();
    ConfigRsp();
    DisconnectReq();
    DisconnectRsp();
    Data();
    Error();
  }

  lemma OpenChannelReq()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(Closed),
                INextState(WaitConnectRsp, Some(Send(L2cap6Event.ConnectReq))),
                IEvent((Internal(AbstractEvent.OpenChannelReq), cond)),
                IAction(Some(Send(L2cap6Event.ConnectReq)))
              )
  {
    assert OsmNextSeq(
        [Created, InitiatorWaitSecurityCheck, WaitPeerConnectResponse],
        [Local(LocalEvent.OpenChannelReq), Local(SecurityCheckComplete(CheckResult.Success(false, Classic)))],
        [Some(CheckSecurityRequirements), Some(SendConnectReq)]
      );
  }

  lemma ConnectReqSuccess()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(Closed),
                INextState(SsmState.Config(WaitConfig), Some(Send(L2cap6Event.ConnectRsp(SsmStatus.Success)))),
                IEvent((Message(L2cap6Event.ConnectReq), SsmCondition(proc, SsmStatus.Success))),
                IAction(Some(Send(L2cap6Event.ConnectRsp(SsmStatus.Success))))
              )
  {
    assert OsmNextSeq(
        [Created, AcceptorWaitSecurityCheck, WaitLocalConnectResponse, OsmState.Config],
        [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Success(false, Classic))), Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Success, Classic))],
        [Some(CheckSecurityRequirements), None, Some(SendConnectRsp(ConnectRspResult.Success))]
      );
  }

  lemma ConnectReqPending()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(Closed),
                INextState(WaitConnect, Some(Send(L2cap6Event.ConnectRsp(SsmStatus.Pending)))),
                IEvent((Message(L2cap6Event.ConnectReq), SsmCondition(proc, SsmStatus.Pending))),
                IAction(Some(Send(L2cap6Event.ConnectRsp(SsmStatus.Pending))))
              )
  {
    assert OsmNextSeq(
        [Created, AcceptorWaitSecurityCheck, WaitLocalConnectResponse],
        [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Success(true, Classic)))],
        [Some(CheckSecurityRequirements), Some(SendConnectRsp(ConnectRspResult.Pending))]
      );
  }

  lemma ConnectReqRefused()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(Closed),
                INextState(Closed, Some(Send(L2cap6Event.ConnectRsp(SsmStatus.Failure)))),
                IEvent((Message(L2cap6Event.ConnectReq), SsmCondition(proc, SsmStatus.Failure))),
                IAction(Some(Send(L2cap6Event.ConnectRsp(SsmStatus.Failure))))
              )
  {
    assert OsmNextSeq(
        [Created, AcceptorWaitSecurityCheck, Destroyed],
        [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Failure))],
        [Some(CheckSecurityRequirements), Some(SendConnectRsp(ConnectRspResult.Refused))]
      );
  }

  lemma LeConnectReqSuccess()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(Closed),
                INextState(SsmState.Open, Some(Send(L2cap6Event.ConnectRsp(SsmStatus.Success)))),
                IEvent((Message(LeConnectReq), SsmCondition(proc, SsmStatus.Success))),
                IAction(Some(Send(LeConnectRsp(SsmStatus.Success))))
              )
  {
    assert OsmNextSeq(
        [Created, AcceptorWaitSecurityCheck, WaitLocalConnectResponse, OsmState.Open],
        [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Success(false, Ble))), Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Success, Ble))],
        [Some(CheckSecurityRequirements), None, Some(SendConnectRsp(ConnectRspResult.Success))]
      );
  }

  lemma LeConnectReqPending()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(Closed),
                INextState(WaitConnect, Some(Send(L2cap6Event.ConnectRsp(SsmStatus.Pending)))),
                IEvent((Message(LeConnectReq), SsmCondition(proc, SsmStatus.Pending))),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [Created, AcceptorWaitSecurityCheck, WaitLocalConnectResponse],
        [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Success(false, CreditBased)))],
        [Some(CheckSecurityRequirements), None]
      );
  }

  lemma LeConnectReqRefused()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(Closed),
                INextState(Closed, Some(Send(L2cap6Event.ConnectRsp(SsmStatus.Failure)))),
                IEvent((Message(LeConnectReq), SsmCondition(proc, SsmStatus.Failure))),
                IAction(Some(Send(LeConnectRsp(SsmStatus.Failure))))
              )
  {
    assert OsmNextSeq(
        [Created, AcceptorWaitSecurityCheck, Destroyed],
        [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Failure))],
        [Some(CheckSecurityRequirements), Some(SendConnectRsp(ConnectRspResult.Refused))]
      );
  }

  lemma ConnectRsp()
    ensures forall status, cond ::
              OsmNextSeqRefines(
                ICurrentState(Closed),
                INextState(Closed, Some(Ignore)),
                IEvent((Message(L2cap6Event.ConnectRsp(status)), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [Created, Created],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Success, Classic))],
        [None]
      );
    assert OsmNextSeq(
        [Created, Created],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Pending, Classic))],
        [None]
      );
    assert OsmNextSeq(
        [Created, Created],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Refused, Classic))],
        [None]
      );
  }

  lemma ConfigReq()
    ensures forall opt, cond ::
              OsmNextSeqRefines(
                ICurrentState(Closed),
                INextState(Closed, Some(Send(CommandRejectInvalidCid))),
                IEvent((Message(L2cap6Event.ConfigReq(opt)), cond)),
                IAction(Some(Send(CommandRejectInvalidCid)))
              )
  {
    assert OsmNextSeq(
        [Created, Created],
        [Packet(PacketEvent.ConfigReq(false))],
        [Some(SendCommandReject)]
      );
    assert OsmNextSeq(
        [Created, Created],
        [Packet(PacketEvent.ConfigReq(true))],
        [Some(SendCommandReject)]
      );
  }

  lemma ConfigRsp()
    ensures forall status, cond ::
              OsmNextSeqRefines(
                ICurrentState(Closed),
                INextState(Closed, Some(Ignore)),
                IEvent((Message(L2cap6Event.ConfigRsp(status)), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [Created, Created],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Success))],
        [None]
      );
    assert OsmNextSeq(
        [Created, Created],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Failure(true)))],
        [None]
      );
    assert OsmNextSeq(
        [Created, Created],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))],
        [None]
      );
  }

  lemma DisconnectReq()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(Closed),
                INextState(Closed, Some(Send(L2cap6Event.DisconnectRsp))),
                IEvent((Message(L2cap6Event.DisconnectReq), cond)),
                IAction(Some(Send(L2cap6Event.DisconnectRsp)))
              )
  {
    assert OsmNextSeq(
        [Created, Destroyed],
        [Packet(PacketEvent.DisconnectReq)],
        [Some(SendDisconnectRsp)]
      );
  }

  lemma DisconnectRsp()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(Closed),
                INextState(Closed, Some(Ignore)),
                IEvent((Message(L2cap6Event.DisconnectRsp), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [Created, Created],
        [Packet(PacketEvent.DisconnectRsp)],
        [None]
      );
  }

  lemma Data()
    ensures forall data, cond ::
              OsmNextSeqRefines(
                ICurrentState(Closed),
                INextState(Closed, Some(Ignore)),
                IEvent((Message(L2cap6Event.Data(data)), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [Created, Created],
        [Packet(PacketEvent.Data)],
        [None]
      );
  }

  lemma Error()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(Closed),
                INextState(Closed, None),
                IEvent((Internal(AbstractEvent.Error), cond)),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [Created, Destroyed],
        [Local(LocalEvent.LinkDisconnectInd)],
        [None]
      );
  }
}
