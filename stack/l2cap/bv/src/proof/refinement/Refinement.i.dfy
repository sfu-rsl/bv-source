module Refinement {
  import opened CommonTypes

  import opened SpecStateMachine
  import opened OpsStateMachine

  /**
    * For state transitions in Specification State Machine (SSM)
    */

  ghost predicate SsmNextStep(s: SsmState, s': SsmState, e: SsmEvent, c: SsmCondition, a: Option<SsmAction>) {
    var model := ExecuteSsmModel(s, e, c);
    model.action == a && model.state == s' && s != s' // FIXME: s != s' should be removed
  }

  ghost predicate SsmNext(s: SsmState, s': SsmState, e: Option<SsmEventCondition>) {
    match e {
      case Some((e, c)) => ExecuteSsmModel(s, e, c).state == s'
      case None => s == s'
    }
  }

  /**
    * For state transitions in Operational State Machine (OSM)
    */

  ghost predicate OsmNextStep(s: OsmState, s': OsmState, e: OsmEvent, a: Option<OsmAction>) {
    var model := ExecuteOsmModel(s, e);
    model.action == a && model.state == s'
  }

  ghost predicate OsmNext(s: OsmState, s': OsmState, e: OsmEvent) {
    var model := ExecuteOsmModel(s, e);
    model.state == s'
  }

  ghost predicate OsmNextSeq(s_seq: seq<OsmState>, e_seq: seq<OsmEvent>, a_seq: seq<Option<OsmAction>>)
    requires |e_seq| == |a_seq| && |s_seq| == |e_seq| + 1
  {
    forall i :: 0 <= i < |e_seq| ==> OsmNextStep(s_seq[i], s_seq[i + 1], e_seq[i], a_seq[i])
  }

  /**
    * Refinement from SSM to OSM
    */

  // check if there exists a path in OSM that refines the state transition
  // from `s` to `s'` with event `e` and action `a`
  ghost predicate OsmNextSeqRefines(s: OsmState, s': OsmState, e: OsmEvent, a: Option<OsmAction>) {
    exists s_seq: seq<OsmState>, e_seq: seq<OsmEvent>, a_seq: seq<Option<OsmAction>> ::
      && |s_seq| > 1 && |s_seq| == |e_seq| + 1 && |e_seq| == |a_seq|
         // ensure that the sequences of states, events, and actions are valid
      && OsmNextSeq(s_seq, e_seq, a_seq)
         // ensure that the first state in the sequence matches the start state
      && s == s_seq[0]
         // ensure that the last state in the sequence matches the target state
      && s' == s_seq[|s_seq| - 1]
         // ensure that the first event in the sequence matches the input event
      && e == e_seq[0]
         // ensure that the last action in the sequence matches the output action
      && a == match a_seq[|a_seq| - 1] {
                case Some(Seq(s)) => if |s| > 0 then Some(s[0]) else None
                case None => None
                case _ => a_seq[|a_seq| - 1]
              }
  }

  /**
    * Interpretation functions of states, events, and actions from SSM to OSM
    */

  ghost function IState(s: SsmState): OsmState {
    match s {
      case Closed => Created
      case WaitConnectRsp => WaitPeerConnectResponse
      case WaitConnect => WaitLocalConnectResponse
      case Config(_) => OsmState.Config
      case Open => OsmState.Open
      case WaitDisconnect => WaitPeerDisconnectResponse
    }
  }

  ghost function ICurrentState(s: SsmState): OsmState {
    match s {
      case Closed => Created
      case _ => IState(s)
    }
  }

  ghost function INextState(s: SsmState, a: Option<SsmAction>): OsmState {
    match (s, a) {
      case (Closed, Some(Send(CommandRejectInvalidCid))) | (Closed, Some(Ignore)) => Created
      case (Closed, _) => Destroyed
      case _ => IState(s)
    }
  }

  ghost function IEvent(e: SsmEventCondition): OsmEvent {
    match e {
      case (Internal(OpenChannelReq), _) => Local(LocalEvent.OpenChannelReq)
      case (Internal(OpenChannelRsp), SsmCondition(_, Success)) => Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Success, Classic))
      case (Internal(OpenChannelRsp), SsmCondition(_, Failure)) => Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Refused, Classic))
      case (Internal(LeOpenChannelRsp), SsmCondition(_, Success)) => Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Success, Ble))
      case (Internal(LeOpenChannelRsp), SsmCondition(_, Failure)) => Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Refused, Ble))
      case (Internal(ConfigureChannelReq), _) => Local(LocalEvent.ConfigReq(ConfigResult.Success))
      case (Internal(ControllerLogicalLinkInd), SsmCondition(_, Success)) => Local(LocalEvent.ConfigRsp(ConfigResult.Success))
      case (Internal(ControllerLogicalLinkInd), _) => Local(LocalEvent.ConfigRsp(Reconfig))
      case (Internal(CloseChannelReq), _) => Local(LocalEvent.DisconnectReq)
      case (Internal(SendDataReq), _) => Local(WriteData)
      case (Internal(ReconfigureChannelReq), _) => Local(LocalEvent.ConfigReq(Reconfig))
      case (Internal(Error), _) => Local(LocalEvent.LinkDisconnectInd)
      case (Message(ConnectReq), _) => Packet(PacketEvent.ConnectReq)
      case (Message(LeConnectReq), _) => Packet(PacketEvent.ConnectReq)
      case (Message(ConnectRsp(Success)), _) => Packet(PacketEvent.ConnectRsp(ConnectRspResult.Success, Classic))
      case (Message(ConnectRsp(Pending)), _) => Packet(PacketEvent.ConnectRsp(ConnectRspResult.Pending, Classic))
      case (Message(ConnectRsp(Failure)), _) => Packet(PacketEvent.ConnectRsp(ConnectRspResult.Refused, Classic))
      case (Message(LeConnectRsp(Success)), _) => Packet(PacketEvent.ConnectRsp(ConnectRspResult.Success, Ble))
      case (Message(LeConnectRsp(Pending)), _) => Packet(PacketEvent.ConnectRsp(ConnectRspResult.Pending, Ble))
      case (Message(LeConnectRsp(Failure)), _) => Packet(PacketEvent.ConnectRsp(ConnectRspResult.Refused, Ble))
      case (Message(ConfigReq(_)), SsmCondition(Standard, Success)) => Packet(PacketEvent.ConfigReq(true))
      case (Message(ConfigReq(_)), _) => Packet(PacketEvent.ConfigReq(false))
      case (Message(ConfigRsp(_)), SsmCondition(_, Pending)) => Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))
      case (Message(ConfigRsp(Success)), _) => Packet(PacketEvent.ConfigRsp(ConfigResult.Success))
      case (Message(ConfigRsp(Failure)), _) => Packet(PacketEvent.ConfigRsp(ConfigResult.Failure(true)))
      case (Message(ConfigRsp(Pending)), _) => Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))
      case (Message(DisconnectReq), _) => Packet(PacketEvent.DisconnectReq)
      case (Message(DisconnectRsp), _) => Packet(PacketEvent.DisconnectRsp)
      case (Message(Data(_)), _) => Packet(PacketEvent.Data)
      case (Message(InformationRsp), _) => Packet(PeerInfoRsp(Classic))
      case _ => OsmEvent.Unmodeled
    }
  }

  ghost function IAction(a: Option<SsmAction>): Option<OsmAction> {
    match a {
      case Some(Send(ConnectReq)) => Some(SendConnectReq)
      case Some(Send(ConnectRsp(Success))) => Some(SendConnectRsp(ConnectRspResult.Success))
      case Some(Send(ConnectRsp(Pending))) => Some(SendConnectRsp(ConnectRspResult.Pending))
      case Some(Send(ConnectRsp(Failure))) => Some(SendConnectRsp(ConnectRspResult.Refused))
      case Some(Send(LeConnectRsp(Success))) => Some(SendConnectRsp(ConnectRspResult.Success))
      case Some(Send(LeConnectRsp(Failure))) => Some(SendConnectRsp(ConnectRspResult.Refused))
      case Some(Send(CommandRejectInvalidCid)) => Some(SendCommandReject)
      case Some(Send(DisconnectRsp)) => Some(SendDisconnectRsp)
      case Some(Send(DisconnectReq)) => Some(SendDisconnectReq)
      case Some(Send(ConfigReq(_))) => Some(SendConfigReq)
      case Some(Send(ConfigRsp(_))) => Some(SendConfigRsp)
      case Some(ProcessPdu) => Some(ProcessPDU)
      case Some(Send(Data(_))) => Some(SendData)
      case Some(Seq(CompleteSdu, Send(ConfigReq(_)))) => Some(SendConfigReq)
      case Some(Seq(CompleteSdu, Send(ConfigRsp(_)))) => Some(SendConfigRsp)
      case Some(Ignore) | None | _ => None
    }
  }

  /**
    * Abstraction functions of states, events, and actions from OSM to SSM
    */
  ghost function AbsState(s: OsmState, e: OsmEvent): SsmState {
    match s {
      case Created => Closed
      case Destroyed => Closed
      case InitiatorWaitSecurityCheck => Closed
      case AcceptorWaitSecurityCheck => Closed
      case WaitPeerConnectResponse => WaitConnectRsp
      case WaitLocalConnectResponse => WaitConnect
      case Config =>
        match e {
          case Packet(ConfigRsp(Success)) => SsmState.Config(WaitConfigRsp)
          case Local(ConfigRsp(Success)) => SsmState.Config(WaitControlInd)
          case Packet(ConfigReq(true)) => SsmState.Config(WaitConfigReq)
          case Local(ConfigReq(Success)) => SsmState.Config(WaitSendConfig)
          case Local(ConfigReq(Reconfig)) => SsmState.Config(WaitConfigReqRsp)
          case _ => SsmState.Config(WaitConfig)
        }
      case Open => SsmState.Open
      case WaitPeerDisconnectResponse => WaitDisconnect
      case WaitLocalDisconnectResponse => Closed
    }
  }

  ghost function AbsEvent(s: OsmState, e: OsmEvent): Option<SsmEventCondition> {
    match s {
      case Created =>
        match e {
          case Local(SecurityCheckComplete(Success(_, _)))
            => Some((Internal(AbstractEvent.OpenChannelReq), SsmCondition(Standard, SsmStatus.Success)))
          case _ => None
        }
      case InitiatorWaitSecurityCheck =>
        match e {
          case Local(SecurityCheckComplete(Success(_, _)))
            => Some((Internal(AbstractEvent.OpenChannelReq), SsmCondition(Standard, SsmStatus.Success)))
          case _ => None
        }
      case AcceptorWaitSecurityCheck =>
        match e {
          case Local(SecurityCheckComplete(Success(false, Classic)))
            => Some((Message(L2cap6Event.ConnectReq), SsmCondition(Standard, SsmStatus.Pending)))
          case Local(SecurityCheckComplete(Success(false, Ble)))
            => Some((Message(LeConnectReq), SsmCondition(Standard, SsmStatus.Pending)))
          case Local(SecurityCheckComplete(Success(_, CreditBased)))
            => Some((Message(LeConnectReq), SsmCondition(Standard, SsmStatus.Pending)))
          case Local(SecurityCheckComplete(Success(true, _)))
            => Some((Message(L2cap6Event.ConnectReq), SsmCondition(Standard, SsmStatus.Pending)))
          case _ => None
        }
      case WaitPeerConnectResponse =>
        match e {
          case Packet(ConnectRsp(Success, CreditBased)) | Packet(ConnectRsp(Success, Ble))
            => Some((Message(LeConnectRsp(SsmStatus.Success)), SsmCondition(Standard, SsmStatus.Success)))
          case Packet(ConnectRsp(Success, Classic))
            => Some((Message(L2cap6Event.ConnectRsp(SsmStatus.Success)), SsmCondition(Standard, SsmStatus.Success)))
          case Packet(ConnectRsp(Refused, Classic))
            => Some((Message(L2cap6Event.ConnectRsp(SsmStatus.Failure)), SsmCondition(Standard, SsmStatus.Failure)))
          case Packet(ConnectRsp(Refused, _))
            => Some((Message(LeConnectRsp(SsmStatus.Failure)), SsmCondition(Standard, SsmStatus.Failure)))
          case Packet(ConnectRsp(Pending, Classic))
            => Some((Message(L2cap6Event.ConnectRsp(SsmStatus.Pending)), SsmCondition(Standard, SsmStatus.Pending)))
          case Packet(ConnectRsp(Pending, _))
            => Some((Message(LeConnectRsp(SsmStatus.Pending)), SsmCondition(Standard, SsmStatus.Pending)))
          case Local(DisconnectReq)
            => Some((Internal(CloseChannelReq), SsmCondition(Standard, SsmStatus.Success)))
          case Local(Timeout) | Local(LinkDisconnectInd) | Local(InternalFailure)
            => Some((Internal(AbstractEvent.Error), SsmCondition(Standard, SsmStatus.Failure)))
          case _ => None
        }
      case WaitLocalConnectResponse =>
        match e {
          case Local(OpenChannelRsp(Success, CreditBased)) | Local(OpenChannelRsp(Success, Ble)) | Packet(PeerInfoRsp(Ble))
            => Some((Internal(LeOpenChannelRsp), SsmCondition(Standard, SsmStatus.Success)))
          case Local(OpenChannelRsp(Success, Classic)) | Packet(PeerInfoRsp(Classic))
            => Some((Internal(AbstractEvent.OpenChannelRsp), SsmCondition(Standard, SsmStatus.Success)))
          case Local(OpenChannelRsp(Refused, Ble)) | Local(OpenChannelRsp(Refused, CreditBased))
            => Some((Internal(LeOpenChannelRsp), SsmCondition(Standard, SsmStatus.Failure)))
          case Local(OpenChannelRsp(Refused, Classic))
            => Some((Internal(AbstractEvent.OpenChannelRsp), SsmCondition(Standard, SsmStatus.Failure)))
          case Local(DisconnectReq)
            => Some((Internal(CloseChannelReq), SsmCondition(Standard, SsmStatus.Success)))
          case Local(Timeout) | Local(LinkDisconnectInd) | Local(InternalFailure)
            => Some((Internal(AbstractEvent.Error), SsmCondition(Standard, SsmStatus.Failure)))
          case _ => None
        }
      case Config =>
        match e {
          case Packet(ConfigRsp(Success))
            => Some((Message(L2cap6Event.ConfigRsp(SsmStatus.Success)), SsmCondition(Standard, SsmStatus.Success)))
          case Local(ConfigRsp(Success))
            => Some((Internal(ControllerLogicalLinkInd), SsmCondition(Standard, SsmStatus.Success)))
          case Packet(ConfigReq(true))
            => Some((Message(L2cap6Event.ConfigReq(ConfigOption.Unspecified)), SsmCondition(Standard, SsmStatus.Success)))
          case Local(DisconnectReq)
            => Some((Internal(CloseChannelReq), SsmCondition(Standard, SsmStatus.Success)))
          case Packet(ConfigRsp(Failure(_))) | Local(ConfigRsp(Failure(_))) | Local(Timeout) | Local(InternalFailure) | Local(LinkDisconnectInd)
            => Some((Internal(AbstractEvent.Error), SsmCondition(Standard, SsmStatus.Failure)))
          case Packet(DisconnectReq)
            => Some((Message(L2cap6Event.DisconnectReq), SsmCondition(Standard, SsmStatus.Success)))
          case _ => None
        }
      case Open =>
        match e {
          case Local(ConfigReq(Success))
            => Some((Message(L2cap6Event.ConfigReq(ConfigOption.Unspecified)), SsmCondition(Standard, SsmStatus.Success)))
          case Local(ConfigReq(Reconfig))
            => Some((Internal(ReconfigureChannelReq), SsmCondition(Standard, SsmStatus.Success)))
          case Local(DisconnectReq)
            => Some((Internal(CloseChannelReq), SsmCondition(Standard, SsmStatus.Success)))
          case Packet(Credit(true)) | Local(ConfigRsp(Failure(_))) | Local(Timeout) | Local(InternalFailure) | Local(LinkDisconnectInd)
            => Some((Internal(AbstractEvent.Error), SsmCondition(Standard, SsmStatus.Failure)))
          case Packet(DisconnectReq)
            => Some((Message(L2cap6Event.DisconnectReq), SsmCondition(Standard, SsmStatus.Success)))
          case _ => None
        }
      case WaitPeerDisconnectResponse =>
        match e {
          case Packet(DisconnectRsp)
            => Some((Message(L2cap6Event.DisconnectRsp), SsmCondition(Standard, SsmStatus.Success)))
          case Packet(DisconnectReq)
            => Some((Message(L2cap6Event.DisconnectReq), SsmCondition(Standard, SsmStatus.Success)))
          case Local(Timeout) | Local(LinkDisconnectInd)
            => Some((Internal(AbstractEvent.Error), SsmCondition(Standard, SsmStatus.Failure)))
          case _ => None
        }
      case WaitLocalDisconnectResponse =>
        match e {
          case Local(Timeout) | Local(LinkDisconnectInd)
            => Some((Internal(AbstractEvent.Error), SsmCondition(Standard, SsmStatus.Failure)))
          case Packet(Data)
            => Some((Message(L2cap6Event.Data(Default)), SsmCondition(Standard, SsmStatus.Success)))
          case _ => None
        }
      case _ => None
    }
  }
}
