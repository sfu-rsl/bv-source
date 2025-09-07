module ConfigRefinement {
  import opened CommonTypes

  import opened SpecStateMachine
  import opened OpsStateMachine
  import opened Refinement

  lemma ConfigRefinementNextStep(s: SsmState, s': SsmState, e: SsmEvent, c: SsmCondition, a: Option<SsmAction>)
    requires match s {
               case Config(_) => true
               case _ => false
             }
    requires SsmNextStep(s, s', e, c, a)
    ensures OsmNextSeqRefines(
              ICurrentState(s),
              INextState(s', a),
              IEvent((e, c)),
              IAction(a)
            )
  {
    match (s, s', e, c, a) {
      /* table 6.4 (part 1) */
      case (Config(WaitConfig), Config(WaitConfigReqRsp), Internal(ConfigureChannelReq), _, Some(Send(ConfigReq(_)))) =>
        Success_WaitConfig_ConfigureChannelReq();
      case (Config(WaitConfig), Config(WaitSendConfig), Message(ConfigReq(_)), SsmCondition(Standard, Pending), Some(Send(ConfigRsp(Success)))) =>
        Success_WaitConfig_ConfigReq_Standard();
      case (Config(WaitConfig), Config(WaitSendConfig), Message(ConfigReq(_)), SsmCondition(Lockstep, Pending), Some(Send(ConfigRsp(Pending)))) =>
        Success_WaitConfig_ConfigReq_Lockstep();
      case (Config(WaitConfigReqRsp), Config(WaitConfigRsp), Message(ConfigReq(_)), SsmCondition(_, Pending), Some(Send(ConfigRsp(Success)))) =>
        Success_WaitConfigReqRsp_ConfigReq();
      case (Config(WaitConfigReqRsp), Config(WaitConfigReq), Message(ConfigRsp(Success)), SsmCondition(_, Pending), None) =>
        Success_WaitConfigReqRsp_ConfigRsp();
      case (Config(WaitConfigReq), Open, Message(ConfigReq(_)), SsmCondition(Standard, Success), Some(Send(ConfigRsp(Success)))) =>
        Success_WaitConfigReq_ConfigReq_Standard();
      case (Config(WaitConfigReq), Config(WaitIndFinalRsp), Message(ConfigReq(_)), SsmCondition(Lockstep, Success), Some(Send(ConfigRsp(Pending)))) =>
        Success_WaitConfigReq_ConfigReq_Lockstep();
      case (Config(WaitSendConfig), Config(WaitConfigRsp), Internal(ConfigureChannelReq), _, Some(Send(ConfigReq(Unspecified)))) =>
        Success_WaitSendConfig_ConfigureChannelReq();
      /* table 6.4 (part 2) */
      case (Config(WaitConfigRsp), Open, Message(ConfigRsp(Success)), SsmCondition(Standard, Success), None) =>
        Success_WaitConfigRsp_ConfigRsp_Standard();
      case (Config(WaitConfigRsp), Config(WaitIndFinalRsp), Message(ConfigRsp(Success)), SsmCondition(Lockstep, Pending), None) =>
        Success_WaitConfigRsp_ConfigRsp_Lockstep();
      case (Config(WaitIndFinalRsp), Config(WaitConfig), Internal(ControllerLogicalLinkInd), SsmCondition(_, Failure), Some(Send(ConfigRsp(Failure)))) =>
        Failure_WaitIndFinalRsp_ControllerLogicalLinkInd();
      case (Config(WaitIndFinalRsp), Config(WaitFinalRsp), Internal(ControllerLogicalLinkInd), SsmCondition(_, Pending), Some(Send(ConfigRsp(Success)))) =>
        Success_WaitIndFinalRsp_ControllerLogicalLinkInd();
      case (Config(WaitIndFinalRsp), Config(WaitConfig), Message(ConfigRsp(Failure)), SsmCondition(_, Pending), None) =>
        Failure_WaitIndFinalRsp_ConfigRsp();
      case (Config(WaitIndFinalRsp), Config(WaitControlInd), Message(ConfigRsp(Success)), SsmCondition(_, Pending), None) =>
        Success_WaitIndFinalRsp_ConfigRsp();
      case (Config(WaitFinalRsp), Config(WaitConfig), Message(ConfigRsp(Failure)), SsmCondition(_, Pending), None) =>
        Failure_WaitFinalRsp_ConfigRsp();
      case (Config(WaitFinalRsp), Open, Message(ConfigRsp(Success)), SsmCondition(_, Success), None) =>
        Success_WaitFinalRsp_ConfigRsp();
      case (Config(WaitControlInd), Config(WaitConfig), Internal(ControllerLogicalLinkInd), SsmCondition(_, Failure), Some(Send(ConfigRsp(Failure)))) =>
        Failure_WaitControlInd_ControllerLogicalInd();
      case (Config(WaitControlInd), Open, Internal(ControllerLogicalLinkInd), SsmCondition(_, Success), Some(Send(ConfigRsp(Success)))) =>
        Success_WaitControlInd_ControllerLogicalInd();
      /* table 6.5 */
      case (Config(WaitConfig), Config(WaitConfig), Message(ConfigReq(_)), SsmCondition(_, Failure), Some(Send(ConfigRsp(Failure)))) =>
        Failure_WaitConfig_ConfigReq();
      case (Config(WaitConfig), Config(WaitConfig), Message(ConfigRsp(_)), SsmCondition(_, Pending), Some(Ignore)) =>
        WaitConfig_ConfigRsp();
      case (Config(WaitSendConfig), Config(WaitSendConfig), Message(ConfigRsp(_)), SsmCondition(_, Pending), Some(Ignore)) =>
        WaitSendConfig_ConfigRsp();
      case (Config(WaitConfigReqRsp), Config(WaitConfigReqRsp), Message(ConfigReq(_)), SsmCondition(_, Failure), Some(Send(ConfigRsp(Failure)))) =>
        WaitConfigReqRsp_ConfigReq();
      case (Config(WaitConfigReqRsp), Config(WaitConfigReqRsp), Message(ConfigRsp(Failure)), SsmCondition(_, Pending), Some(Send(ConfigReq(NewOpts)))) =>
        Failure_WaitConfigReqRsp_ConfigRsp();
      case (Config(WaitConfigReq), Config(WaitConfigReq), Message(ConfigReq(_)), SsmCondition(_, Failure), Some(Send(ConfigRsp(Failure)))) =>
        WaitConfigReq_ConfigReq();
      case (Config(WaitConfigReq), Config(WaitConfigReq), Message(ConfigRsp(_)), SsmCondition(_, Pending), Some(Ignore)) =>
        WaitConfigReq_ConfigRsp();
      case (Config(WaitConfigRsp), Config(WaitConfigRsp), Message(ConfigRsp(Failure)), SsmCondition(_, Pending), Some(Send(ConfigReq(NewOpts)))) =>
        Failure_WaitConfigRsp_ConfigRsp();
      /* table 6.6 */
      case (Config(_), WaitDisconnect, Internal(CloseChannelReq), _, Some(Send(DisconnectReq))) =>
        CloseChannelReq();
      case (Config(_), Closed, Message(DisconnectReq), _, Some(Send(DisconnectRsp))) =>
        DisconnectReq();
      case (Config(s1), Config(s2), Message(DisconnectRsp), _, Some(Ignore)) =>
        DisconnectRsp();
      case (Config(s1), Config(s2), Message(Data(_)), _, Some(ProcessPdu)) =>
        Data();
      case (Config(_), Closed, Internal(Error), _, None) =>
        Error();
    }
  }

  lemma Success_WaitConfig_ConfigureChannelReq()
    ensures forall cond, opt ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitConfig)),
                INextState(SsmState.Config(WaitConfigReqRsp), Some(Send(L2cap6Event.ConfigReq(opt)))),
                IEvent((Internal(ConfigureChannelReq), cond)),
                IAction(Some(Send(L2cap6Event.ConfigReq(opt))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Local(LocalEvent.ConfigReq(ConfigResult.Success))],
        [Some(SendConfigReq)]
      );
  }

  lemma Success_WaitConfig_ConfigReq_Standard()
    ensures forall opt ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitConfig)),
                INextState(SsmState.Config(WaitSendConfig), Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Success)))),
                IEvent((Message(L2cap6Event.ConfigReq(opt)), SsmCondition(Standard, SsmStatus.Pending))),
                IAction(Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Success))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigReq(false))],
        [Some(SendConfigRsp)]
      );
  }

  lemma Success_WaitConfig_ConfigReq_Lockstep()
    ensures forall opt ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitConfig)),
                INextState(SsmState.Config(WaitSendConfig), Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Pending)))),
                IEvent((Message(L2cap6Event.ConfigReq(opt)), SsmCondition(Lockstep, SsmStatus.Pending))),
                IAction(Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Pending))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigReq(false))],
        [Some(SendConfigRsp)]
      );
  }

  lemma Success_WaitConfigReqRsp_ConfigReq()
    ensures forall opt, proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitConfigReqRsp)),
                INextState(SsmState.Config(WaitConfigRsp), Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Success)))),
                IEvent((Message(L2cap6Event.ConfigReq(opt)), SsmCondition(proc, SsmStatus.Pending))),
                IAction(Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Success))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigReq(false))],
        [Some(SendConfigRsp)]
      );
  }

  lemma Success_WaitConfigReqRsp_ConfigRsp()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitConfigReqRsp)),
                INextState(SsmState.Config(WaitConfigReq), None),
                IEvent((Message(L2cap6Event.ConfigRsp(SsmStatus.Success)), SsmCondition(proc, SsmStatus.Pending))),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))],
        [None]
      );
  }

  lemma Success_WaitConfigReq_ConfigReq_Standard()
    ensures forall opt ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitConfigReq)),
                INextState(SsmState.Open, Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Success)))),
                IEvent((Message(L2cap6Event.ConfigReq(opt)), SsmCondition(Standard, SsmStatus.Success))),
                IAction(Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Success))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Open],
        [Packet(PacketEvent.ConfigReq(true))],
        [Some(SendConfigRsp)]
      );
  }

  lemma Success_WaitConfigReq_ConfigReq_Lockstep()
    ensures forall opt ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitConfigReq)),
                INextState(SsmState.Config(WaitIndFinalRsp), Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Pending)))),
                IEvent((Message(L2cap6Event.ConfigReq(opt)), SsmCondition(Lockstep, SsmStatus.Success))),
                IAction(Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Pending))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigReq(false))],
        [Some(SendConfigRsp)]
      );
  }

  lemma Success_WaitSendConfig_ConfigureChannelReq()
    ensures forall cond ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitSendConfig)),
                INextState(SsmState.Config(WaitConfigRsp), Some(Send(L2cap6Event.ConfigReq(ConfigOption.Unspecified)))),
                IEvent((Internal(ConfigureChannelReq), cond)),
                IAction(Some(Send(L2cap6Event.ConfigReq(ConfigOption.Unspecified))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Local(LocalEvent.ConfigReq(ConfigResult.Success))],
        [Some(SendConfigReq)]
      );
  }

  lemma Success_WaitConfigRsp_ConfigRsp_Standard()
    ensures OsmNextSeqRefines(
              ICurrentState(SsmState.Config(WaitConfigRsp)),
              INextState(SsmState.Open, None),
              IEvent((Message(L2cap6Event.ConfigRsp(SsmStatus.Success)), SsmCondition(Standard, SsmStatus.Success))),
              IAction(None)
            )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Open],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Success))],
        [None]
      );
  }

  lemma Success_WaitConfigRsp_ConfigRsp_Lockstep()
    ensures OsmNextSeqRefines(
              ICurrentState(SsmState.Config(WaitConfigRsp)),
              INextState(SsmState.Config(WaitIndFinalRsp), None),
              IEvent((Message(L2cap6Event.ConfigRsp(SsmStatus.Success)), SsmCondition(Lockstep, SsmStatus.Pending))),
              IAction(None)
            )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))],
        [None]
      );
  }

  lemma Failure_WaitIndFinalRsp_ControllerLogicalLinkInd()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitIndFinalRsp)),
                INextState(SsmState.Config(WaitConfig), Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Failure)))),
                IEvent((Internal(ControllerLogicalLinkInd), SsmCondition(proc, SsmStatus.Failure))),
                IAction(Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Failure))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Local(LocalEvent.ConfigRsp(Reconfig))],
        [Some(SendConfigRsp)]
      );
  }

  lemma Success_WaitIndFinalRsp_ControllerLogicalLinkInd()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitIndFinalRsp)),
                INextState(SsmState.Config(WaitFinalRsp), Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Success)))),
                IEvent((Internal(ControllerLogicalLinkInd), SsmCondition(proc, SsmStatus.Pending))),
                IAction(Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Success))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Local(LocalEvent.ConfigRsp(Reconfig))],
        [Some(SendConfigRsp)]
      );
  }

  lemma Failure_WaitIndFinalRsp_ConfigRsp()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitIndFinalRsp)),
                INextState(SsmState.Config(WaitConfig), None),
                IEvent((Message(L2cap6Event.ConfigRsp(SsmStatus.Failure)), SsmCondition(proc, SsmStatus.Pending))),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))],
        [None]
      );
  }

  lemma Success_WaitIndFinalRsp_ConfigRsp()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitIndFinalRsp)),
                INextState(SsmState.Config(WaitControlInd), None),
                IEvent((Message(L2cap6Event.ConfigRsp(SsmStatus.Success)), SsmCondition(proc, SsmStatus.Pending))),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))],
        [None]
      );
  }

  lemma Failure_WaitFinalRsp_ConfigRsp()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitFinalRsp)),
                INextState(SsmState.Config(WaitConfig), None),
                IEvent((Message(L2cap6Event.ConfigRsp(SsmStatus.Failure)), SsmCondition(proc, SsmStatus.Pending))),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))],
        [None]
      );
  }

  lemma Success_WaitFinalRsp_ConfigRsp()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitFinalRsp)),
                INextState(SsmState.Open, None),
                IEvent((Message(L2cap6Event.ConfigRsp(SsmStatus.Success)), SsmCondition(proc, SsmStatus.Success))),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Open],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Success))],
        [None]
      );
  }

  lemma Failure_WaitControlInd_ControllerLogicalInd()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitControlInd)),
                INextState(SsmState.Config(WaitConfig), Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Failure)))),
                IEvent((Internal(ControllerLogicalLinkInd), SsmCondition(proc, SsmStatus.Failure))),
                IAction(Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Failure))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Local(LocalEvent.ConfigRsp(Reconfig))],
        [Some(SendConfigRsp)]
      );
  }

  lemma Success_WaitControlInd_ControllerLogicalInd()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitControlInd)),
                INextState(SsmState.Open, Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Success)))),
                IEvent((Internal(ControllerLogicalLinkInd), SsmCondition(proc, SsmStatus.Success))),
                IAction(Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Success))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Open],
        [Local(LocalEvent.ConfigRsp(ConfigResult.Success))],
        [Some(SendConfigRsp)]
      );
  }

  lemma Failure_WaitConfig_ConfigReq()
    ensures forall proc, opt ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitConfig)),
                INextState(SsmState.Config(WaitConfig), Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Failure)))),
                IEvent((Message(L2cap6Event.ConfigReq(opt)), SsmCondition(proc, SsmStatus.Failure))),
                IAction(Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Failure))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigReq(false))],
        [Some(SendConfigRsp)]
      );
  }

  lemma WaitConfig_ConfigRsp()
    ensures forall status, proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitConfig)),
                INextState(SsmState.Config(WaitConfig), Some(Ignore)),
                IEvent((Message(L2cap6Event.ConfigRsp(status)), SsmCondition(proc, SsmStatus.Pending))),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))],
        [None]
      );
  }

  lemma WaitSendConfig_ConfigRsp()
    ensures forall status, proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitSendConfig)),
                INextState(SsmState.Config(WaitSendConfig), Some(Ignore)),
                IEvent((Message(L2cap6Event.ConfigRsp(status)), SsmCondition(proc, SsmStatus.Pending))),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))],
        [None]
      );
  }

  lemma WaitConfigReqRsp_ConfigReq()
    ensures forall proc, opt ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitConfigReqRsp)),
                INextState(SsmState.Config(WaitConfigReqRsp), Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Failure)))),
                IEvent((Message(L2cap6Event.ConfigReq(opt)), SsmCondition(proc, SsmStatus.Failure))),
                IAction(Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Failure))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigReq(false))],
        [Some(SendConfigRsp)]
      );
  }

  lemma Failure_WaitConfigReqRsp_ConfigRsp()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitConfigReqRsp)),
                INextState(SsmState.Config(WaitConfigReqRsp), Some(Send(L2cap6Event.ConfigReq(NewOpts)))),
                IEvent((Message(L2cap6Event.ConfigRsp(SsmStatus.Failure)), SsmCondition(proc, SsmStatus.Pending))),
                IAction(Some(Send(L2cap6Event.ConfigReq(NewOpts))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending)), Local(LocalEvent.ConfigReq(Reconfig))],
        [None, Some(SendConfigReq)]
      );
  }

  lemma WaitConfigReq_ConfigReq()
    ensures forall opt, proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitConfigReq)),
                INextState(SsmState.Config(WaitConfigReq), Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Failure)))),
                IEvent((Message(L2cap6Event.ConfigReq(opt)), SsmCondition(proc, SsmStatus.Failure))),
                IAction(Some(Send(L2cap6Event.ConfigRsp(SsmStatus.Failure))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigReq(false))],
        [Some(SendConfigRsp)]
      );
  }

  lemma WaitConfigReq_ConfigRsp()
    ensures forall status, proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitConfigReq)),
                INextState(SsmState.Config(WaitConfigReq), None),
                IEvent((Message(L2cap6Event.ConfigRsp(status)), SsmCondition(proc, SsmStatus.Pending))),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))],
        [None]
      );
  }

  lemma Failure_WaitConfigRsp_ConfigRsp()
    ensures forall proc ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(WaitConfigRsp)),
                INextState(SsmState.Config(WaitConfigRsp), Some(Send(L2cap6Event.ConfigReq(NewOpts)))),
                IEvent((Message(L2cap6Event.ConfigRsp(SsmStatus.Failure)), SsmCondition(proc, SsmStatus.Pending))),
                IAction(Some(Send(L2cap6Event.ConfigReq(NewOpts))))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending)), Local(LocalEvent.ConfigReq(Reconfig))],
        [None, Some(SendConfigReq)]
      );
  }

  lemma CloseChannelReq()
    ensures forall substate, cond ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(substate)),
                INextState(WaitDisconnect, Some(Send(L2cap6Event.DisconnectReq))),
                IEvent((Internal(AbstractEvent.CloseChannelReq), cond)),
                IAction(Some(Send(L2cap6Event.DisconnectReq)))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, WaitPeerDisconnectResponse],
        [Local(LocalEvent.DisconnectReq)],
        [Some(SendDisconnectReq)]
      );
  }

  lemma DisconnectReq()
    ensures forall substate, cond ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(substate)),
                INextState(Closed, Some(Send(L2cap6Event.DisconnectRsp))),
                IEvent((Message(L2cap6Event.DisconnectReq), cond)),
                IAction(Some(Send(L2cap6Event.DisconnectRsp)))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, WaitLocalDisconnectResponse, Destroyed],
        [Packet(PacketEvent.DisconnectReq), Local(LocalEvent.DisconnectRsp)],
        [None, Some(SendDisconnectRsp)]
      );
  }

  lemma DisconnectRsp()
    ensures forall substate, cond ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(substate)),
                INextState(SsmState.Config(substate), Some(Ignore)),
                IEvent((Message(L2cap6Event.DisconnectRsp), cond)),
                IAction(Some(Ignore))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.DisconnectRsp)],
        [None]
      );
  }

  lemma Data()
    ensures forall substate, cond, data ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(substate)),
                INextState(SsmState.Config(substate), Some(ProcessPdu)),
                IEvent((Message(L2cap6Event.Data(data)), cond)),
                IAction(Some(ProcessPdu))
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, OsmState.Config],
        [Packet(PacketEvent.Data)],
        [Some(ProcessPDU)]
      );
  }

  lemma Error()
    ensures forall substate, cond ::
              OsmNextSeqRefines(
                ICurrentState(SsmState.Config(substate)),
                INextState(Closed, None),
                IEvent((Internal(AbstractEvent.Error), cond)),
                IAction(None)
              )
  {
    assert OsmNextSeq(
        [OsmState.Config, Destroyed],
        [Local(LocalEvent.LinkDisconnectInd)],
        [None]
      );
  }
}
