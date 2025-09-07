/*
All Rights Reserved.

Use of this specification by anyone who is not a member of Bluetooth SIG is prohibited and is an
infringement of the intellectual property rights of Bluetooth SIG and its members.

See the LICENSE file for more details.

Copyright © 1999–2021. All copyrights in the Bluetooth Specifications themselves are owned by
Apple Inc., Ericsson AB, Intel Corporation, Lenovo (Singapore) Pte. Ltd., Microsoft Corporation,
Nokia Corporation, and Toshiba Corporation. The Bluetooth word mark and logos are owned by
Bluetooth SIG, Inc. Other third-party brands and names are the property of their respective
owners.
*/

// Specification State Machine based on tables in Bluetooth Core Specification 5.4 - Vol 3, Part A, Section 6
module TableSpecStateMachine {
  import opened CommonTypes

  datatype SsmResult<T> = Ssm(res : T) | Unspecified

  datatype ConfigSubstate = WaitConfig
                          | WaitSendConfig
                          | WaitConfigReqRsp
                          | WaitConfigRsp
                          | WaitConfigReq
                          | WaitIndFinalRsp
                          | WaitFinalRsp
                          | WaitControlInd

  datatype SsmState = Closed
                    | WaitConnectRsp
                    | WaitConnect
                    | Config(substate: ConfigSubstate)
                    | Open
                    | WaitDisconnect

  datatype AbstractEvent = OpenChannelReq
                         | OpenChannelRsp
                         | ConfigureChannelReq
                         | CloseChannelReq
                         | SendDataReq
                         | ReconfigureChannelReq
                         | ControllerLogicalLinkInd

  // type definition provided in chapter 4
  datatype L2cap4Event = CommandRejectRsp /* 0x01 */ /* 0x0001 and 0x0005 */
                       | ConnectionReq /* 0x02 */ /* 0x0001 */
                       | ConnectionRsp /* 0x03 */ /* 0x0001 */
                       | ConfigurationReq /* 0x04 */ /* 0x0001 */
                       | ConfigurationRsp /* 0x05 */ /* 0x0001 */
                       | DisconnectionReq /* 0x06 */ /* 0x0001 and 0x0005 */
                       | DisconnectionRsp /* 0x07 */ /* 0x0001 and 0x0005 */
                       | EchoReq /* 0x08 */ /* 0x0001 */
                       | EchoRsp /* 0x09 */ /* 0x0001 */
                       | InformationReq /* 0x0a */ /* 0x0001 */
                       | InformationRsp /* 0x0b */ /* 0x0001 */
                         // 0x0c to 0x11
                       | ConnectionParameterUpdateReq /* 0x12 */ /* 0x0005 */
                       | ConnectionParameterUpdateRsp /* 0x13 */ /* 0x0005 */
                       | LeCreditBasedConnectionReq /* 0x14 */ /* 0x0005 */
                       | LeCreditBasedConnectionRsp /* 0x15 */ /* 0x0005 */
                       | FlowControlCreditInd /* 0x16 */ /* 0x0001 and 0x0005 */
                       | CreditBasedConnectionReq /* 0x17 */ /* 0x0001 and 0x0005 */
                       | CreditBasedConnectionRsp /* 0x18 */ /* 0x0001 and 0x0005 */
                       | CreditBasedReconfigureReq /* 0x19 */ /* 0x0001 and 0x0005 */
                       | CreditBasedReconfigureRsp /* 0x1a */ /* 0x0001 and 0x0005 */

  datatype ConfigOption = ExtFlowSpecPlusOtherOpts
                        | NewOpts
                        | Unspecified

  datatype SsmStatus = Success
                     | Pending
                     | Failure

  datatype DataPacket = Default // packet according to configured mode

  // type definition provided in chapter 6
  datatype L2cap6Event = ConnectReq
                       | ConnectRsp(status: SsmStatus)
                       | ConfigReq(option: ConfigOption)
                       | ConfigRsp(status: SsmStatus)
                       | DisconnectReq
                       | DisconnectRsp
                       | Data(data: DataPacket)
                       | CommandRejectInvalidCid

  datatype SsmEvent = Internal(event: AbstractEvent)
                    | Message(packet: L2cap6Event)

  datatype ConfigProcess = Standard
                         | Lockstep

  datatype Configuration = BasicRate(process: ConfigProcess) // BR/EDR
                         | LowEnergy

  datatype SsmCondition = SsmCondition(process: ConfigProcess, status: SsmStatus)

  datatype SsmAction = Send(event: L2cap6Event)
                     | Ignore
                     | ProcessPdu
                     | CompleteSdu
                       /**/
                     | Seq(action1: SsmAction, action2: SsmAction)

  datatype SsmActionStatePair = SsmPair(action: Option<SsmAction>, state: SsmState)
                              | Unmodeled

  ghost function ExecuteSsmModel(state: SsmState, event: SsmEvent, condition: SsmCondition): SsmActionStatePair {
    match state {
      case Closed => table_closed(event, condition)
      case WaitConnectRsp => table_wait_connect_rsp(event, condition)
      case WaitConnect => table_wait_connect(event, condition)
      case Config(config) => subtable_config(config, event, condition)
      case Open => table_open(event, condition)
      case WaitDisconnect => table_wait_disconnect(event, condition)
    }
  }

  ghost function table_closed(event: SsmEvent, condition: SsmCondition): SsmActionStatePair {
    match event {
      // table 6.1
      case Internal(OpenChannelReq) =>
        SsmPair(Some(Send(ConnectReq)), WaitConnectRsp)
      case Message(event) =>
        match event {
          case ConnectReq =>
            match condition {
              case SsmCondition(_, Success) =>
                SsmPair(Some(Send(ConnectRsp(Success))), Config(WaitConfig))
              case SsmCondition(_, Pending) =>
                SsmPair(Some(Send(ConnectRsp(Pending))), WaitConnect)
              case SsmCondition(_, Failure) =>
                SsmPair(Some(Send(ConnectRsp(Failure))), Closed)
            }
          case ConnectRsp(_) =>
            SsmPair(Some(Ignore), Closed)
          case ConfigReq(_) =>
            SsmPair(Some(Send(CommandRejectInvalidCid)), Closed)
          case ConfigRsp(_) =>
            SsmPair(Some(Ignore), Closed)
          case DisconnectReq =>
            SsmPair(Some(Send(DisconnectRsp)), Closed)
          case DisconnectRsp =>
            SsmPair(Some(Ignore), Closed)
          case Data(_) =>
            SsmPair(Some(Ignore), Closed)
          case _ =>
            Unmodeled
        }
      case _ =>
        Unmodeled
    }
  }

  ghost function table_wait_connect_rsp(event: SsmEvent, condition: SsmCondition): SsmActionStatePair {
    match event {
      // table 6.2
      case Message(event) =>
        match event {
          case ConnectRsp(Success) =>
            SsmPair(Some(Send(ConfigReq(ConfigOption.Unspecified))), Config(WaitConfig))
          case ConnectRsp(Pending) =>
            SsmPair(None, WaitConnectRsp)
          case ConnectRsp(Failure) =>
            SsmPair(None, Closed)
          case ConfigReq(_) =>
            SsmPair(Some(Send(CommandRejectInvalidCid)), WaitConnectRsp)
          case ConfigRsp(_) =>
            SsmPair(Some(Ignore), WaitConnectRsp)
          case DisconnectRsp =>
            SsmPair(Some(Ignore), WaitConnectRsp)
          case Data(_) =>
            SsmPair(Some(Ignore), WaitConnectRsp)
          case _ =>
            Unmodeled
        }
      case _ =>
        Unmodeled
    }
  }

  ghost function table_wait_connect(event: SsmEvent, condition: SsmCondition): SsmActionStatePair {
    match event {
      // table 6.3
      case Internal(OpenChannelRsp) =>
        match condition {
          case SsmCondition(_, Success) =>
            SsmPair(Some(Send(ConnectRsp(Success))), Config(WaitConfig))
          case SsmCondition(_, Failure) =>
            SsmPair(Some(Send(ConnectRsp(Failure))), Closed)
          case _ =>
            Unmodeled
        }
      case Message(event) =>
        match event {
          case ConnectRsp(_) =>
            SsmPair(Some(Ignore), WaitConnect)
          case ConfigRsp(_) =>
            SsmPair(Some(Ignore), WaitConnect)
          case DisconnectRsp =>
            SsmPair(Some(Ignore), WaitConnect)
          case Data(_) =>
            SsmPair(Some(Ignore), WaitConnect)
          case _ =>
            Unmodeled
        }
      case _ =>
        Unmodeled
    }
  }

  ghost function subtable_config(substate: ConfigSubstate, event: SsmEvent, condition: SsmCondition): SsmActionStatePair {
    match(substate, event, condition) {
      // table 6.4(part 1)
      case (WaitConfig, Internal(ConfigureChannelReq), SsmCondition(Standard, _)) =>
        SsmPair(Some(Send(ConfigReq(ConfigOption.Unspecified))), Config(WaitConfigReqRsp))
      case (WaitConfig, Internal(ConfigureChannelReq), SsmCondition(Lockstep, _)) =>
        SsmPair(Some(Send(ConfigReq(ExtFlowSpecPlusOtherOpts))), Config(WaitConfigReqRsp))
      case (WaitConfig, Message(ConfigReq(_)), SsmCondition(Standard, Pending)) =>
        SsmPair(Some(Send(ConfigRsp(Success))), Config(WaitSendConfig))
      case (WaitConfig, Message(ConfigReq(_)), SsmCondition(Lockstep, Pending)) =>
        SsmPair(Some(Send(ConfigRsp(Pending))), Config(WaitSendConfig))
      case (WaitConfigReqRsp, Message(ConfigReq(_)), SsmCondition(_, Pending)) =>
        SsmPair(Some(Send(ConfigRsp(Success))), Config(WaitConfigRsp))
      case (WaitConfigReqRsp, Message(ConfigRsp(Success)), SsmCondition(_, Pending)) =>
        SsmPair(None, Config(WaitConfigReq))
      case (WaitConfigReq, Message(ConfigReq(_)), SsmCondition(Standard, Success)) =>
        SsmPair(Some(Send(ConfigRsp(Success))), Open)
      case (WaitConfigReq, Message(ConfigReq(_)), SsmCondition(Lockstep, Success)) =>
        SsmPair(Some(Send(ConfigRsp(Pending))), Config(WaitIndFinalRsp))
      case (WaitSendConfig, Internal(ConfigureChannelReq), _) =>
        SsmPair(Some(Send(ConfigReq(ConfigOption.Unspecified))), Config(WaitConfigRsp))

      // table 6.4(part 2)
      case (WaitConfigRsp, Message(ConfigRsp(Success)), SsmCondition(Standard, Success)) =>
        SsmPair(None, Open)
      case (WaitConfigRsp, Message(ConfigRsp(Success)), SsmCondition(Lockstep, Pending)) =>
        SsmPair(None, Config(WaitIndFinalRsp))
      case (WaitIndFinalRsp, Internal(ControllerLogicalLinkInd), SsmCondition(_ /* FIXME: potential ambiguity: only standard or also lockstep? */, Failure)) =>
        SsmPair(Some(Send(ConfigRsp(Failure))), Config(WaitConfig))
      case (WaitIndFinalRsp, Internal(ControllerLogicalLinkInd), SsmCondition(_ /* FIXME: potential ambiguity: only standard or also lockstep? */, Pending)) =>
        SsmPair(Some(Send(ConfigRsp(Success))), Config(WaitFinalRsp))
      case (WaitIndFinalRsp, Message(ConfigRsp(Failure)), SsmCondition(_, Pending)) =>
        SsmPair(None, Config(WaitConfig))
      case (WaitIndFinalRsp, Message(ConfigRsp(Success)), SsmCondition(_, Pending)) =>
        SsmPair(None, Config(WaitControlInd))
      case (WaitFinalRsp, Message(ConfigRsp(Failure)), SsmCondition(_, Pending)) =>
        SsmPair(None, Config(WaitConfig))
      case (WaitFinalRsp, Message(ConfigRsp(Success)), SsmCondition(_, Success)) =>
        SsmPair(None, Open)
      case (WaitControlInd, Internal(ControllerLogicalLinkInd), SsmCondition(_ /* FIXME: potential ambiguity: only standard or also lockstep? */, Failure)) =>
        SsmPair(Some(Send(ConfigRsp(Failure))), Config(WaitConfig))
      case (WaitControlInd, Internal(ControllerLogicalLinkInd), SsmCondition(_ /* FIXME: potential ambiguity: only standard or also lockstep? */, Success)) =>
        SsmPair(Some(Send(ConfigRsp(Success))), Open)

      // table 6.5
      case (WaitConfig, Message(ConfigReq(_)), SsmCondition(_, Failure /* FIXME: exhaustivity? */)) =>
        SsmPair(Some(Send(ConfigRsp(Failure))), Config(WaitConfig))
      case (WaitConfig, Message(ConfigRsp(_)), SsmCondition(_, Pending)) =>
        SsmPair(Some(Ignore), Config(WaitConfig))
      case (WaitSendConfig, Message(ConfigRsp(_)), SsmCondition(_, Pending)) =>
        SsmPair(Some(Ignore), Config(WaitSendConfig))
      case (WaitConfigReqRsp, Message(ConfigReq(_)), SsmCondition(_, Failure)) =>
        SsmPair(Some(Send(ConfigRsp(Failure))), Config(WaitConfigReqRsp))
      case (WaitConfigReqRsp, Message(ConfigRsp(Failure)), SsmCondition(_, Pending)) =>
        SsmPair(Some(Send(ConfigReq(NewOpts))), Config(WaitConfigReqRsp))
      case (WaitConfigReq, Message(ConfigReq(_)), SsmCondition(_, Failure)) =>
        SsmPair(Some(Send(ConfigRsp(Failure))), Config(WaitConfigReq))
      case (WaitConfigReq, Message(ConfigRsp(_)), SsmCondition(_, Pending)) =>
        SsmPair(Some(Ignore), Config(WaitConfigReq))
      case (WaitConfigRsp, Message(ConfigRsp(Failure)), SsmCondition(_, Pending)) =>
        SsmPair(Some(Send(ConfigReq(NewOpts))), Config(WaitConfigRsp))

      // table 6.6
      case (_, Internal(CloseChannelReq), _ /* NOTE: ``Any internal reason to stop'' */) =>
        SsmPair(Some(Send(DisconnectReq)), WaitDisconnect)
      case (_, Message(DisconnectReq), _) =>
        SsmPair(Some(Send(DisconnectRsp)), Closed)
      case (_, Message(DisconnectRsp), _) =>
        SsmPair(Some(Ignore), Config(substate))
      case (_, Message(Data(_)), _) =>
        SsmPair(Some(ProcessPdu), Config(substate))

      //
      case _ =>
        Unmodeled
    }
  }

  ghost function table_open(event: SsmEvent, condition: SsmCondition): SsmActionStatePair {
    match event {
      // table 6.7
      case Internal(SendDataReq) =>
        SsmPair(Some(Send(Data(Default))), Open)
      case Internal(ReconfigureChannelReq) =>
        SsmPair(Some(Seq(CompleteSdu, Send(ConfigReq(ConfigOption.Unspecified)))), Config(WaitConfigReqRsp))
      case Internal(CloseChannelReq) =>
        SsmPair(Some(Send(DisconnectReq)), WaitDisconnect)
      case Message(event) =>
        match event {
          case ConnectRsp(_) =>
            SsmPair(Some(Ignore), Open)
          case ConfigReq(_) =>
            match condition {
              case SsmCondition(_, Success) =>
                SsmPair(Some(Seq(CompleteSdu, Send(ConfigRsp(Success) /* NOTE: ambiguous "ok" treated as success */))), Config(WaitSendConfig))
              case SsmCondition(_, Failure) =>
                SsmPair(Some(Seq(CompleteSdu, Send(ConfigRsp(Failure)))), Open)
              case _ =>
                Unmodeled
            }
          case DisconnectReq =>
            SsmPair(Some(Send(DisconnectRsp)), Closed)
          case DisconnectRsp =>
            SsmPair(Some(Ignore), Open)
          case Data(_) =>
            SsmPair(Some(ProcessPdu), Open)
          case _ =>
            Unmodeled
        }
      case _ =>
        Unmodeled
    }
  }

  ghost function table_wait_disconnect(event: SsmEvent, condition: SsmCondition): SsmActionStatePair {
    match event {
      case Message(event) =>
        match event {
          // table 6.8(part 1)
          case ConnectRsp(_) =>
            SsmPair(Some(Ignore), WaitDisconnect)
          case ConfigReq(_) =>
            SsmPair(Some(Send(CommandRejectInvalidCid)), WaitDisconnect)
          case ConfigRsp(_) =>
            SsmPair(Some(Ignore), WaitDisconnect)
          case DisconnectReq =>
            SsmPair(Some(Send(DisconnectRsp)), Closed)
          // table 6.8(part 2)
          case DisconnectRsp =>
            SsmPair(None, Closed)
          case Data(_) =>
            SsmPair(Some(Ignore), WaitDisconnect)
          case _ =>
            Unmodeled
        }
      case _ =>
        Unmodeled
    }
  }

  /**
    * State machine executiont tests
    */

  type SsmEventCondition = (SsmEvent, SsmCondition)

  ghost function execute_step(state: SsmState, event_cond: SsmEventCondition): SsmActionStatePair {
    var (event, condition) := event_cond;
    match state {
      case Closed => table_closed(event, condition)
      case WaitConnectRsp => table_wait_connect_rsp(event, condition)
      case WaitConnect => table_wait_connect(event, condition)
      case Config(config) => subtable_config(config, event, condition)
      case Open => table_open(event, condition)
      case WaitDisconnect => table_wait_disconnect(event, condition)
    }
  }

  ghost function execute_seq(state: SsmState, event_cond: seq<SsmEventCondition>): SsmResult<seq<Option<SsmAction>>>
    decreases |event_cond|
  {
    if event_cond == [] then
      Ssm([])
    else
      match execute_step(state, event_cond[0]) {
        case SsmPair(act, state) =>
          match execute_seq(state, event_cond[1..]) {
            case Ssm(acts) => Ssm([act] + acts)
            case Unspecified => SsmResult.Unspecified
          }
        case Unmodeled => SsmResult.Unspecified
      }
  }

  lemma test_execute_step()
    ensures
      execute_step(Closed,(Message(ConnectReq), SsmCondition(Standard, Pending))) != Unmodeled
  {}

  ghost function map_ev(event_cond: SsmEventCondition, action: SsmAction): Option<SsmEventCondition> {
    match(event_cond, action) {
      case ((_, cond), Send(event)) => Some((Message(event), cond))
      case ((_, cond), Seq(CompleteSdu, Send(event))) => Some((Message(event), cond))
      case _ => None
    }
  }

  ghost function execute_seq0(state1: SsmState, state2: SsmState, event_cond: SsmEventCondition, step: int): (SsmResult<(SsmState, SsmState)>, int)
    decreases step
  {
    if step<= 0 then
      (Ssm((state1, state2)), step)
    else
      match execute_step(state1, event_cond) {
        case SsmPair(Some(action), state1) =>
          match map_ev(event_cond, action) {
            case Some(event_cond) => execute_seq0(state2, state1, event_cond, step - 1)
            case None => (Ssm((state1, state2)), step)
          }
        case Unmodeled => (SsmResult.Unspecified, step)
        case _ => (Ssm((state1, state2)), step)
      }
  }

  lemma test_execute_seq0()
    ensures
      forall step_in ::
        forall step_out ::
          step_in <= 100 ==>
            execute_seq0(Closed, Closed,(Message(ConnectReq), SsmCondition(Standard, Pending)), step_in) != (SsmResult.Unspecified, step_out)
  {}
}