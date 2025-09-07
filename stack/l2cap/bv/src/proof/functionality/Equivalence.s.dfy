module Equivalence {
  import opened CommonTypes

  import opened SpecStateMachine
  import opened OpsStateMachine

  ghost predicate equal_start_state_event(
    spec_state: SsmState, spec_event_condition: SsmEventCondition,
    impl_state: OsmState, impl_event: seq<OsmEvent>
  ) {
    match (spec_state, impl_state) {
      // event mappings for CLOSED state
      case (Closed, Created) =>
        match spec_event_condition {
          case (Internal(OpenChannelReq), _) => impl_event == [Local(LocalEvent.OpenChannelReq), Local(SecurityCheckComplete(CheckResult.Success(false, Classic)))]
          case (Internal(Error), _) => impl_event == [Local(LocalEvent.LinkDisconnectInd)]

          case (Message(ConnectReq), SsmCondition(_, status)) =>
            match status {
              case Success => impl_event == [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Success(false, Classic))), Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Success, Classic))]
              case Pending => impl_event == [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Success(true, Classic)))]
              case Failure => impl_event == [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Failure))]
            }
          case (Message(LeConnectReq), SsmCondition(_, status)) =>
            match status {
              case Success => impl_event == [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Success(false, Ble))), Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Success, Ble))]
              case Pending => impl_event == [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Success(false, CreditBased)))]
              case Failure => impl_event == [Packet(PacketEvent.ConnectReq), Local(SecurityCheckComplete(CheckResult.Failure))]
            }
          case (Message(ConnectRsp(status)), _) =>
            match status {
              case Success => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Success, Classic))]
              case Pending => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Pending, Classic))]
              case Failure => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Refused, Classic))]
            }
          case (Message(ConfigReq(_)), _) => impl_event == [Packet(PacketEvent.ConfigReq(false))]
          case (Message(ConfigRsp(status)), _) =>
            match status {
              case Success => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Success))]
              case Pending => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))]
              case Failure => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Failure(true)))]
            }
          case (Message(DisconnectReq), _) => impl_event == [Packet(PacketEvent.DisconnectReq)]
          case (Message(DisconnectRsp), _) => impl_event == [Packet(PacketEvent.DisconnectRsp)]
          case (Message(Data(_)), _) => impl_event == [Packet(PacketEvent.Data)]

          case _ => impl_event == [Unmodeled]
        }

      // event mappings for WAIT_CONNECT_RSP state
      case (WaitConnectRsp, WaitPeerConnectResponse) =>
        match spec_event_condition {
          case (Internal(Error), _) => impl_event == [Local(LocalEvent.LinkDisconnectInd)]
          case (Internal(CloseChannelReq), _) => impl_event == [Local(LocalEvent.DisconnectReq)]
          case (Message(ConnectRsp(Success)), _) => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Success, Classic)), Local(LocalEvent.ConfigReq(ConfigResult.Success))]
          case (Message(ConnectRsp(Pending)), _) => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Pending, Classic))]
          case (Message(ConnectRsp(Failure)), _) => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Refused, Classic))]
          case (Message(LeConnectRsp(Success)), _) => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Success, Ble))]
          case (Message(LeConnectRsp(Pending)), _) => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Pending, Ble))]
          case (Message(LeConnectRsp(Failure)), _) => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Refused, Ble))]
          case (Message(ConfigReq(_)), _) => impl_event == [Packet(PacketEvent.ConfigReq(false))]
          case (Message(ConfigRsp(Success)), _) => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Success))]
          case (Message(ConfigRsp(Pending)), _) => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))]
          case (Message(ConfigRsp(Failure)), _) => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Failure(true)))]
          case (Message(DisconnectRsp), _) => impl_event == [Packet(PacketEvent.DisconnectRsp)]
          case (Message(Data(_)), _) => impl_event == [Packet(PacketEvent.Data)]

          case _ => impl_event == [Unmodeled]
        }

      // event mappings for WAIT_CONNECT state
      case (WaitConnect, WaitLocalConnectResponse) =>
        match spec_event_condition {
          case (Internal(OpenChannelRsp), SsmCondition(_, Success)) => impl_event == [Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Success, Classic))]
          case (Internal(OpenChannelRsp), SsmCondition(_, Failure)) => impl_event == [Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Refused, Classic))]
          case (Internal(LeOpenChannelRsp), SsmCondition(_, Success)) => impl_event == [Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Success, Ble))]
          case (Internal(LeOpenChannelRsp), SsmCondition(_, Failure)) => impl_event == [Local(LocalEvent.OpenChannelRsp(ConnectRspResult.Refused, Ble))]
          case (Internal(Error), _) => impl_event == [Local(LocalEvent.LinkDisconnectInd)]
          case (Internal(CloseChannelReq), _) => impl_event == [Local(LocalEvent.DisconnectReq)]
          case (Message(ConnectRsp(status)), _) =>
            match status {
              case Success => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Success, Classic))]
              case Pending => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Pending, Classic))]
              case Failure => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Refused, Classic))]
            }
          case (Message(ConfigRsp(status)), _) =>
            match status {
              case Success => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Success))]
              case Failure => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Failure(true)))]
              case Pending => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))]
            }
          case (Message(DisconnectRsp), _) => impl_event == [Packet(PacketEvent.DisconnectRsp)]
          case (Message(Data(_)), _) => impl_event == [Packet(PacketEvent.Data)]

          case _ => impl_event == [Unmodeled]
        }

      // event mappings for CONFIG state
      case (Config(substate), Config) =>
        match (substate, spec_event_condition) {
          /* table 6.4 (part 1) */
          case (WaitConfig, (Internal(ConfigureChannelReq), SsmCondition(Standard, _))) => impl_event == [Local(LocalEvent.ConfigReq(ConfigResult.Success))]
          case (WaitConfig, (Internal(ConfigureChannelReq), SsmCondition(Lockstep, _))) => impl_event == [Local(LocalEvent.ConfigReq(ConfigResult.Success))]
          case (WaitConfig, (Message(ConfigReq(_)), SsmCondition(Standard, Pending))) => impl_event == [Packet(PacketEvent.ConfigReq(false))]
          case (WaitConfig, (Message(ConfigReq(_)), SsmCondition(Lockstep, Pending))) => impl_event == [Packet(PacketEvent.ConfigReq(false))]
          case (WaitConfigReqRsp, (Message(ConfigReq(_)), SsmCondition(_, Pending))) => impl_event == [Packet(PacketEvent.ConfigReq(false))]
          case (WaitConfigReqRsp, (Message(ConfigRsp(Success)), SsmCondition(_, Pending))) => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))]
          case (WaitConfigReq, (Message(ConfigReq(_)), SsmCondition(Standard, Success))) => impl_event == [Packet(PacketEvent.ConfigReq(true))]
          case (WaitConfigReq, (Message(ConfigReq(_)), SsmCondition(Lockstep, Success))) => impl_event == [Packet(PacketEvent.ConfigReq(false))]
          case (WaitSendConfig, (Internal(ConfigureChannelReq), _)) => impl_event == [Local(LocalEvent.ConfigReq(ConfigResult.Success))]
          /* table 6.4 (part 2) */
          case (WaitConfigRsp, (Message(ConfigRsp(Success)), SsmCondition(Standard, Success))) => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Success))]
          case (WaitConfigRsp, (Message(ConfigRsp(Success)), SsmCondition(Lockstep, Pending))) => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))]
          case (WaitIndFinalRsp, (Internal(ControllerLogicalLinkInd), SsmCondition(_, Failure))) => impl_event == [Local(LocalEvent.ConfigRsp(Reconfig))]
          case (WaitIndFinalRsp, (Internal(ControllerLogicalLinkInd), SsmCondition(_, Pending))) => impl_event == [Local(LocalEvent.ConfigRsp(Reconfig))]
          case (WaitIndFinalRsp, (Message(ConfigRsp(Failure)), SsmCondition(_, Pending))) => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))]
          case (WaitIndFinalRsp, (Message(ConfigRsp(Success)), SsmCondition(_, Pending))) => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))]
          case (WaitFinalRsp, (Message(ConfigRsp(Failure)), SsmCondition(_, Pending))) => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))]
          case (WaitFinalRsp, (Message(ConfigRsp(Success)), SsmCondition(_, Success))) => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Success))]
          case (WaitControlInd, (Internal(ControllerLogicalLinkInd), SsmCondition(_, Failure))) => impl_event == [Local(LocalEvent.ConfigRsp(Reconfig))]
          case (WaitControlInd, (Internal(ControllerLogicalLinkInd), SsmCondition(_, Success))) => impl_event == [Local(LocalEvent.ConfigRsp(ConfigResult.Success))]
          /* table 6.5 */
          case (WaitConfig, (Message(ConfigReq(_)), SsmCondition(_, Failure))) => impl_event == [Packet(PacketEvent.ConfigReq(false))]
          case (WaitConfig, (Message(ConfigRsp(_)), SsmCondition(_, Pending))) => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))]
          case (WaitSendConfig, (Message(ConfigRsp(_)), SsmCondition(_, Pending))) => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))]
          case (WaitConfigReqRsp, (Message(ConfigReq(_)), SsmCondition(_, Failure))) => impl_event == [Packet(PacketEvent.ConfigReq(false))]
          case (WaitConfigReqRsp, (Message(ConfigRsp(Failure)), SsmCondition(_, Pending))) => impl_event == [Packet(PacketEvent.ConfigRsp(Reconfig))]
          case (WaitConfigReq, (Message(ConfigReq(_)), SsmCondition(_, Failure))) => impl_event == [Packet(PacketEvent.ConfigReq(false))]
          case (WaitConfigReq, (Message(ConfigRsp(_)), SsmCondition(_, Pending))) => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))]
          case (WaitConfigRsp, (Message(ConfigRsp(Failure)), SsmCondition(_, Pending))) => impl_event == [Packet(PacketEvent.ConfigRsp(Reconfig))]
          /* table 6.6 */
          case (_, (Internal(CloseChannelReq), _)) => impl_event == [Local(LocalEvent.DisconnectReq)]
          case (_, (Message(DisconnectReq), _)) => impl_event == [Packet(PacketEvent.DisconnectReq), Local(LocalEvent.DisconnectRsp)]
          case (_, (Message(DisconnectRsp), _)) => impl_event == [Packet(PacketEvent.DisconnectRsp)]
          case (_, (Message(Data(_)), _)) => impl_event == [Packet(PacketEvent.Data)]
          case (_, (Internal(Error), _)) => impl_event == [Local(LocalEvent.LinkDisconnectInd)]

          case _ => impl_event == [Unmodeled]
        }

      // event mappings for OPEN state
      case (Open, Open) =>
        match spec_event_condition {
          case (Internal(SendDataReq), _) => impl_event == [Local(WriteData)]
          case (Internal(ReconfigureChannelReq), _) => impl_event == [Local(LocalEvent.ConfigReq(Reconfig))]
          case (Internal(CloseChannelReq), _) => impl_event == [Local(LocalEvent.DisconnectReq)]
          case (Internal(Error), _) => impl_event == [Local(LocalEvent.LinkDisconnectInd)]
          case (Message(ConnectRsp(status)), _) =>
            match status {
              case Success => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Success, Classic))]
              case Pending => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Pending, Classic))]
              case Failure => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Refused, Classic))]
            }
          case (Message(ConfigReq(_)), SsmCondition(_, Success)) => impl_event == [Packet(PacketEvent.ConfigReq(false)), Local(LocalEvent.ConfigReq(ConfigResult.Success)), Packet(PacketEvent.ConfigReq(false))]
          case (Message(ConfigReq(_)), SsmCondition(_, Failure)) => impl_event == [Packet(PacketEvent.ConfigReq(false)), Local(LocalEvent.ConfigRsp(Reconfig))]
          case (Message(DisconnectReq), _) => impl_event == [Packet(PacketEvent.DisconnectReq), Local(LocalEvent.DisconnectRsp)]
          case (Message(DisconnectRsp), _) => impl_event == [Packet(PacketEvent.DisconnectRsp)]
          case (Message(Data(_)), _) => impl_event == [Packet(PacketEvent.Data)]

          case _ => impl_event == [Unmodeled]
        }

      // event mappings for WAIT_DISCONNECT state
      case (WaitDisconnect, WaitPeerDisconnectResponse) =>
        match spec_event_condition {
          case (Internal(Error), _) => impl_event == [Local(LocalEvent.LinkDisconnectInd)]
          case (Message(ConnectRsp(status)), _) =>
            match status {
              case Success => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Success, Classic))]
              case Pending => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Pending, Classic))]
              case Failure => impl_event == [Packet(PacketEvent.ConnectRsp(ConnectRspResult.Refused, Classic))]
            }
          case (Message(ConfigReq(_)), _) => impl_event == [Packet(PacketEvent.ConfigReq(false))]
          case (Message(ConfigRsp(status)), _) =>
            match status {
              case Success => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Success))]
              case Failure => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Failure(true)))]
              case Pending => impl_event == [Packet(PacketEvent.ConfigRsp(ConfigResult.Pending))]
            }
          case (Message(DisconnectReq), _) => impl_event == [Packet(PacketEvent.DisconnectReq)]
          case (Message(DisconnectRsp), _) => impl_event == [Packet(PacketEvent.DisconnectRsp)]
          case (Message(Data(_)), _) => impl_event == [Packet(PacketEvent.Data)]

          case _ => impl_event == [Unmodeled]
        }

      case _ => false
    }
  }

  ghost predicate equal_end_state(spec: SsmState, impl: OsmState) {
    match (spec, impl) {
      case (Closed, Created) => true
      case (Closed, Destroyed) => true
      case (WaitConnectRsp, WaitPeerConnectResponse) => true
      case (WaitConnect, WaitLocalConnectResponse) => true
      case (Config(_), Config) => true
      case (Open, Open) => true
      case (WaitDisconnect, WaitPeerDisconnectResponse) => true
      case _ => false
    }
  }

  ghost predicate equal_action(spec: Option<SsmAction>, impl: Option<OsmAction>) {
    match (spec, impl) {
      case (Some(Send(ConnectReq)), Some(SendConnectReq)) => true
      case (Some(Send(ConnectRsp(Success))), Some(SendConnectRsp(Success))) => true
      case (Some(Send(ConnectRsp(Pending))), Some(SendConnectRsp(Pending))) => true
      case (Some(Send(ConnectRsp(Failure))), Some(SendConnectRsp(Refused))) => true
      case (Some(Send(LeConnectRsp(Success))), Some(SendConnectRsp(Success))) => true
      case (Some(Send(LeConnectRsp(Failure))), Some(SendConnectRsp(Refused))) => true
      case (Some(Send(CommandRejectInvalidCid)), Some(SendCommandReject)) => true
      case (Some(Send(DisconnectRsp)), Some(SendDisconnectRsp)) => true
      case (Some(Send(ConfigReq(_))), Some(SendConfigReq)) => true
      case (Some(Send(ConfigRsp(_))), Some(SendConfigRsp)) => true
      case (Some(Send(DisconnectReq)), Some(SendDisconnectReq)) => true
      case (Some(ProcessPdu), Some(ProcessPDU)) => true
      case (Some(Send(Data(_))), Some(SendData)) => true
      case (Some(Seq(CompleteSdu, Send(ConfigReq(_)))), Some(SendConfigReq)) => true
      case (Some(Seq(CompleteSdu, Send(ConfigRsp(_)))), Some(SendConfigRsp)) => true

      // general action mappings
      case (Some(Ignore), None) => true
      case (None, None) => true

      case _ => false
    }
  }
}
