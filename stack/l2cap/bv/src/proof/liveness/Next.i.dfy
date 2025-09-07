module LivenessNext {
  import opened OpsStateMachine

  ghost predicate NextStep(s: OsmState, e: OsmEvent, s': OsmState) {
    && ExecuteOsmModel(s, e).state == s'
  }

  ghost predicate Next(s: OsmState, s': OsmState) {
    exists e: OsmEvent :: NextStep(s, e, s')
  }

  lemma CreatedNext()
    ensures Next(Created, InitiatorWaitSecurityCheck)
    ensures Next(Created, AcceptorWaitSecurityCheck)
    ensures Next(Created, WaitPeerConnectResponse)
    ensures !Next(Created, WaitLocalConnectResponse)
    ensures !Next(Created, Config)
    ensures !Next(Created, Open)
    ensures !Next(Created, WaitPeerDisconnectResponse)
    ensures Next(Created, Destroyed)
  {
    assert NextStep(Created, Local(OpenChannelReq), InitiatorWaitSecurityCheck);
    assert NextStep(Created, Packet(ConnectReq), AcceptorWaitSecurityCheck);
    assert NextStep(Created, Local(SecurityCheckComplete(CheckResult.Success(false, Classic))), WaitPeerConnectResponse);
    assert NextStep(Created, Local(Timeout), Destroyed);
  }

  lemma InitiatorWaitSecurityCheckNext()
    ensures !Next(InitiatorWaitSecurityCheck, Created)
    ensures !Next(InitiatorWaitSecurityCheck, AcceptorWaitSecurityCheck)
    ensures Next(InitiatorWaitSecurityCheck, WaitPeerConnectResponse)
    ensures !Next(InitiatorWaitSecurityCheck, WaitLocalConnectResponse)
    ensures !Next(InitiatorWaitSecurityCheck, Config)
    ensures !Next(InitiatorWaitSecurityCheck, Open)
    ensures !Next(InitiatorWaitSecurityCheck, WaitPeerDisconnectResponse)
    ensures Next(InitiatorWaitSecurityCheck, Destroyed)

  {
    assert NextStep(InitiatorWaitSecurityCheck, Local(SecurityCheckComplete(CheckResult.Success(false, Classic))), WaitPeerConnectResponse);
    assert NextStep(InitiatorWaitSecurityCheck, Local(Timeout), Destroyed);
  }

  lemma AcceptorWaitSecurityCheckNext()
    ensures !Next(AcceptorWaitSecurityCheck, Created)
    ensures !Next(AcceptorWaitSecurityCheck, InitiatorWaitSecurityCheck)
    ensures !Next(AcceptorWaitSecurityCheck, WaitPeerConnectResponse)
    ensures Next(AcceptorWaitSecurityCheck, WaitLocalConnectResponse)
    ensures !Next(AcceptorWaitSecurityCheck, Config)
    ensures !Next(AcceptorWaitSecurityCheck, Open)
    ensures !Next(AcceptorWaitSecurityCheck, WaitPeerDisconnectResponse)
    ensures Next(AcceptorWaitSecurityCheck, Destroyed)
  {
    assert NextStep(AcceptorWaitSecurityCheck, Local(SecurityCheckComplete(CheckResult.Success(true, Classic))), WaitLocalConnectResponse);
    assert NextStep(AcceptorWaitSecurityCheck, Local(Timeout), Destroyed);
  }

  lemma WaitPeerConnectResponseNext()
    ensures !Next(WaitPeerConnectResponse, Created)
    ensures !Next(WaitPeerConnectResponse, InitiatorWaitSecurityCheck)
    ensures !Next(WaitPeerConnectResponse, AcceptorWaitSecurityCheck)
    ensures !Next(WaitPeerConnectResponse, WaitLocalConnectResponse)
    ensures Next(WaitPeerConnectResponse, Config)
    ensures Next(WaitPeerConnectResponse, Open)
    ensures Next(WaitPeerConnectResponse, WaitPeerDisconnectResponse)
    ensures Next(WaitPeerConnectResponse, Destroyed)
  {
    assert NextStep(WaitPeerConnectResponse, Packet(ConnectRsp(ConnectRspResult.Success, Classic)), Config);
    assert NextStep(WaitPeerConnectResponse, Packet(ConnectRsp(ConnectRspResult.Success, Ble)), Open);
    assert NextStep(WaitPeerConnectResponse, Local(LocalEvent.DisconnectReq), WaitPeerDisconnectResponse);
    assert NextStep(WaitPeerConnectResponse, Local(Timeout), Destroyed);
  }

  lemma WaitLocalConnectResponseNext()
    ensures !Next(WaitLocalConnectResponse, Created)
    ensures !Next(WaitLocalConnectResponse, InitiatorWaitSecurityCheck)
    ensures !Next(WaitLocalConnectResponse, AcceptorWaitSecurityCheck)
    ensures !Next(WaitLocalConnectResponse, WaitPeerConnectResponse)
    ensures Next(WaitLocalConnectResponse, Config)
    ensures Next(WaitLocalConnectResponse, Open)
    ensures Next(WaitLocalConnectResponse, WaitPeerDisconnectResponse)
    ensures Next(WaitLocalConnectResponse, Destroyed)
  {
    assert NextStep(WaitLocalConnectResponse, Local(OpenChannelRsp(ConnectRspResult.Success, Classic)), Config);
    assert NextStep(WaitLocalConnectResponse, Local(OpenChannelRsp(ConnectRspResult.Success, Ble)), Open);
    assert NextStep(WaitLocalConnectResponse, Local(LocalEvent.DisconnectReq), WaitPeerDisconnectResponse);
    assert NextStep(WaitLocalConnectResponse, Local(Timeout), Destroyed);
  }

  lemma ConfigNext()
    ensures !Next(Config, Created)
    ensures !Next(Config, InitiatorWaitSecurityCheck)
    ensures !Next(Config, AcceptorWaitSecurityCheck)
    ensures !Next(Config, WaitPeerConnectResponse)
    ensures !Next(Config, WaitLocalConnectResponse)
    ensures Next(Config, Open)
    ensures Next(Config, WaitPeerDisconnectResponse)
    ensures Next(Config, Destroyed)
  {
    assert NextStep(Config, Packet(PacketEvent.ConfigRsp(ConfigResult.Success)), Open);
    assert NextStep(Config, Local(LocalEvent.DisconnectReq), WaitPeerDisconnectResponse);
    assert NextStep(Config, Local(Timeout), Destroyed);
  }

  lemma OpenNext()
    ensures !Next(Open, Created)
    ensures !Next(Open, InitiatorWaitSecurityCheck)
    ensures !Next(Open, AcceptorWaitSecurityCheck)
    ensures !Next(Open, WaitPeerConnectResponse)
    ensures !Next(Open, WaitLocalConnectResponse)
    ensures Next(Open, Config)
    ensures Next(Open, WaitPeerDisconnectResponse)
    ensures Next(Open, Destroyed)
  {
    assert NextStep(Open, Local(LocalEvent.ConfigReq(Reconfig)), Config);
    assert NextStep(Open, Local(LocalEvent.DisconnectReq), WaitPeerDisconnectResponse);
    assert NextStep(Open, Local(Timeout), Destroyed);
  }

  lemma Test()
    ensures Next(Created, WaitPeerConnectResponse)
    ensures Next(InitiatorWaitSecurityCheck, WaitPeerConnectResponse)
    ensures !Next(AcceptorWaitSecurityCheck, WaitPeerConnectResponse)
    ensures !Next(Config, WaitPeerConnectResponse)
    ensures !Next(Open, WaitPeerConnectResponse)
    ensures !Next(WaitPeerDisconnectResponse, WaitPeerConnectResponse)
    ensures !Next(WaitLocalDisconnectResponse, WaitPeerConnectResponse)
    ensures !Next(Destroyed, WaitPeerConnectResponse)
  {
    assert NextStep(Created, Local(SecurityCheckComplete(CheckResult.Success(false, Classic))), WaitPeerConnectResponse);
    assert NextStep(InitiatorWaitSecurityCheck, Local(SecurityCheckComplete(CheckResult.Success(false, Classic))), WaitPeerConnectResponse);
  }
}