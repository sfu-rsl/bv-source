module OpenRefinement {
  import opened CommonTypes

  import opened SpecStateMachine
  import opened OpsStateMachine
  import opened Refinement

  lemma OpenRefinementNextStep(s: SsmState, s': SsmState, e: SsmEvent, c: SsmCondition, a: Option<SsmAction>)
    requires s == SsmState.Open
    requires SsmNextStep(s, s', e, c, a)
    ensures OsmNextSeqRefines(
              ICurrentState(s),
              INextState(s', a),
              IEvent((e, c)),
              IAction(a)
            )
  {
    SendDataReq();
    ReconfigureChannelReq();
    CloseChannelReq();
    ConnectRsp();
    ConfigReqSuccess();
    ConfigReqFailure();
    DisconnectReq();
    DisconnectRsp();
    Data();
    Error();
  }

  lemma SendDataReq()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Open),
                INextState(SsmState.Open, Some(Send(L2cap6Event.Data(Default)))),
                IEvent((Internal(AbstractEvent.SendDataReq), cond)),
                IAction(Some(Send(L2cap6Event.Data(Default))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Open, OsmState.Open],
        [Local(WriteData)],
        [Some(SendData)]
      );
  }

  lemma ReconfigureChannelReq()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Open),
                INextState(SsmState.Config(WaitConfigReqRsp), Some(SsmAction.Seq(CompleteSdu, Send(L2cap6Event.ConfigReq(ConfigOption.Unspecified))))),
                IEvent((Internal(AbstractEvent.ReconfigureChannelReq), cond)),
                IAction(Some(SsmAction.Seq(CompleteSdu, Send(L2cap6Event.ConfigReq(ConfigOption.Unspecified)))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Open, OsmState.Config],
        [Local(LocalEvent.ConfigReq(Reconfig))],
        [Some(SendConfigReq)]
      );
  }

  lemma CloseChannelReq()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Open),
                INextState(SsmState.WaitDisconnect, Some(Send(L2cap6Event.DisconnectReq))),
                IEvent((Internal(AbstractEvent.CloseChannelReq), cond)),
                IAction(Some(Send(L2cap6Event.DisconnectReq)))
              )
  {
    assert OsmNextSeq(
        [OsmState.Open, WaitPeerDisconnectResponse],
        [Local(LocalEvent.DisconnectReq)],
        [Some(SendDisconnectReq)]
      );
  }

  lemma ConnectRsp()
    ensures forall cond, status ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Open),
                INextState(SsmState.Open, Some(Ignore)),
                IEvent((Message(L2cap6Event.ConnectRsp(status)), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [OsmState.Open, OsmState.Open],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Success, Classic))],
        [None]
      );
    assert OsmNextSeq(
        [OsmState.Open, OsmState.Open],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Pending, Classic))],
        [None]
      );
    assert OsmNextSeq(
        [OsmState.Open, OsmState.Open],
        [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Refused, Classic))],
        [None]
      );
  }

  lemma ConfigReqSuccess()
    ensures forall opt, proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Open),
                INextState(SsmState.Config(WaitSendConfig), Some(SsmAction.Seq(CompleteSdu, Send(L2cap6Event.ConfigRsp(SsmStatus.Success))))),
                IEvent((Message(L2cap6Event.ConfigReq(opt)), SsmCondition(proc, SsmStatus.Success))),
                IAction(Some(SsmAction.Seq(CompleteSdu, Send(L2cap6Event.ConfigRsp(SsmStatus.Success)))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Open, OsmState.Open, OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigReq(false)), Local(LocalEvent.ConfigReq(ConfigResult.Success)), Packet(PacketEvent.ConfigReq(false))],
        [None, None, Some(SendConfigRsp)]
      );
    assert OsmNextSeq(
        [OsmState.Open, OsmState.Open, OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigReq(true)), Local(LocalEvent.ConfigReq(ConfigResult.Success)), Packet(PacketEvent.ConfigReq(false))],
        [None, None, Some(SendConfigRsp)]
      );
  }

  lemma ConfigReqFailure()
    ensures forall opt, proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Open),
                INextState(SsmState.Open, Some(SsmAction.Seq(CompleteSdu, Send(L2cap6Event.ConfigRsp(SsmStatus.Failure))))),
                IEvent((Message(L2cap6Event.ConfigReq(opt)), SsmCondition(proc, SsmStatus.Failure))),
                IAction(Some(SsmAction.Seq(CompleteSdu, Send(L2cap6Event.ConfigRsp(SsmStatus.Failure)))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Open, OsmState.Open, OsmState.Open],
        [Packet(PacketEvent.ConfigReq(false)), Local(LocalEvent.ConfigRsp(Reconfig))],
        [None, Some(SendConfigRsp)]
      );
  }

  lemma DisconnectReq()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Open),
                INextState(SsmState.Closed, Some(Send(L2cap6Event.DisconnectRsp))),
                IEvent((Message(L2cap6Event.DisconnectReq), cond)),
                IAction(Some(Send(L2cap6Event.DisconnectRsp)))
              )
  {
    assert OsmNextSeq(
        [OsmState.Open, WaitLocalDisconnectResponse, Destroyed],
        [Packet(PacketEvent.DisconnectReq), Local(LocalEvent.DisconnectRsp)],
        [None, Some(SendDisconnectRsp)]
      );
  }

  lemma DisconnectRsp()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Open),
                INextState(SsmState.Open, Some(Ignore)),
                IEvent((Message(L2cap6Event.DisconnectRsp), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [OsmState.Open, OsmState.Open],
        [Packet(PacketEvent.DisconnectRsp)],
        [None]
      );
  }

  lemma Data()
    ensures forall cond, data ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Open),
                INextState(SsmState.Open, Some(ProcessPdu)),
                IEvent((Message(L2cap6Event.Data(data)), cond)),
                IAction(Some(ProcessPdu))
              )
  {
    assert OsmNextSeq(
        [OsmState.Open, OsmState.Open],
        [Packet(PacketEvent.Data)],
        [Some(ProcessPDU)]
      );
  }

  lemma Error()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Open),
                INextState(Closed, None),
                IEvent((Internal(AbstractEvent.Error), cond)),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [OsmState.Open, Destroyed],
        [Local(LocalEvent.LinkDisconnectInd)],
        [None]
      );
  }
}
