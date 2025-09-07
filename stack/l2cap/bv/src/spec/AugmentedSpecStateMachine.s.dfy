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

// Augmented Specification State Machine
module AugmentedSpecStateMachine {
  import opened CommonTypes

  datatype ConfigSubstate = WaitConfig
                          | WaitSendConfig
                          | WaitConfigReqRsp
                          | WaitConfigRsp
                          | WaitConfigReq
                          | WaitIndFinalRsp
                          | WaitFinalRsp
                          | WaitControlInd

  datatype SsmState = Closed
                    | InitWaitSecRsp // NOTE: augmented
                    | AcctWaitSecRsp // NOTE: augmented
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
                         | Timeout // NOTE: augmented
                         | SecurityCheckRsp // NOTE: augmented
                         | PhysicalLinkDisconnectInd // NOTE: augmented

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
                       | InformationRsp // NOTE: augmented

  datatype SsmEvent = Internal(event: AbstractEvent)
                    | Message(packet: L2cap6Event)

  datatype ConfigProcess = Standard
                         | Lockstep

  datatype Configuration = BasicRate(process: ConfigProcess) // BR/EDR
                         | LowEnergy

  datatype SsmCondition = SsmCondition(process: ConfigProcess, status: SsmStatus)

  type SsmEventCondition = (SsmEvent, SsmCondition)

  datatype SsmAction = Send(event: L2cap6Event)
                     | Ignore
                     | ProcessPdu
                     | CompleteSdu
                     | CheckSecurity // NOTE: augmented
                     | AbortSecurityCheck // NOTE: augmented
                       /**/
                     | Seq(action1: SsmAction, action2: SsmAction)

  datatype SsmActionStatePair = SsmPair(action: Option<SsmAction>, state: SsmState)
                              | Unmodeled

  ghost function ExecuteSsmModel(state: SsmState, event: SsmEvent, condition: SsmCondition): SsmActionStatePair {
    match state {
      case Closed => table_closed(event, condition)
      case InitWaitSecRsp => table_init_wait_sec_rsp(event, condition)
      case WaitConnectRsp => table_wait_connect_rsp(event, condition)
      case AcctWaitSecRsp => table_acct_wait_sec_rsp(event, condition)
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
        SsmPair(Some(CheckSecurity), InitWaitSecRsp)
      case Internal(SecurityCheckRsp) =>
        match condition {
          case SsmCondition(_, Success) =>
            SsmPair(Some(Send(ConnectReq)), WaitConnectRsp)
          case SsmCondition(_, Pending) =>
            SsmPair(None, InitWaitSecRsp)
          case SsmCondition(_, Failure) =>
            SsmPair(None, Closed)
        }
      case Internal(PhysicalLinkDisconnectInd) | Internal(Timeout) =>
        SsmPair(None, Closed)
      case Message(event) =>
        match event {
          case ConnectReq =>
            SsmPair(Some(CheckSecurity), AcctWaitSecRsp)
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

  ghost function table_init_wait_sec_rsp(event: SsmEvent, condition: SsmCondition): SsmActionStatePair {
    match event {
      case Internal(SecurityCheckRsp) =>
        match condition {
          case SsmCondition(_, Success) =>
            SsmPair(Some(Send(ConnectReq)), WaitConnectRsp)
          case SsmCondition(_, Failure) =>
            SsmPair(None, Closed)
          case _ =>
            Unmodeled
        }
      case Internal(PhysicalLinkDisconnectInd) =>
        SsmPair(None, Closed)
      case Internal(CloseChannelReq) =>
        SsmPair(Some(AbortSecurityCheck), Closed)
      case _ =>
        Unmodeled
    }
  }

  ghost function table_wait_connect_rsp(event: SsmEvent, condition: SsmCondition): SsmActionStatePair {
    match event {
      // table 6.2
      case Internal(PhysicalLinkDisconnectInd) | Internal(Timeout) =>
        SsmPair(None, Closed)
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

  ghost function table_acct_wait_sec_rsp(event: SsmEvent, condition: SsmCondition): SsmActionStatePair {
    match event {
      case Internal(SecurityCheckRsp) =>
        match condition {
          case SsmCondition(_, Success) =>
            SsmPair(Some(Send(ConnectRsp(Success))), Config(WaitConfig))
          case SsmCondition(_, Failure) =>
            SsmPair(Some(Send(ConnectRsp(Failure))), Closed)
          case SsmCondition(_, Pending) =>
            SsmPair(Some(Send(ConnectRsp(Pending))), WaitConnect)
        }
      case Internal(CloseChannelReq)
        | Internal(Timeout) =>
        SsmPair(None, Closed)
      case Internal(PhysicalLinkDisconnectInd) =>
        SsmPair(Some(AbortSecurityCheck), Closed)
      case Message(DisconnectReq) =>
        SsmPair(Some(Seq(Send(DisconnectRsp), AbortSecurityCheck)), Closed)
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
      case Internal(PhysicalLinkDisconnectInd) =>
        SsmPair(None, Closed)
      case Internal(Timeout) =>
        SsmPair(Some(Send(ConnectRsp(Failure))), Closed)
      case Message(event) =>
        match event {
          case InformationRsp =>
            SsmPair(Some(Send(ConnectRsp(Success))), Config(WaitConfig))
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
      case (_, Internal(Timeout), _) =>
        SsmPair(Some(Send(DisconnectReq)), Closed)
      case (_, Internal(PhysicalLinkDisconnectInd), _) =>
        SsmPair(None, Closed)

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
      case Internal(Timeout) =>
        SsmPair(Some(Send(DisconnectReq)), Closed)
      case Internal(PhysicalLinkDisconnectInd) =>
        SsmPair(None, Closed)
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
      case Internal(PhysicalLinkDisconnectInd) | Internal(Timeout) =>
        SsmPair(None, Closed)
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
}
