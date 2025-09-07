module LivenessPlayground {
  import opened OpsStateMachine

  /**
    * Pseudo-Liveness
    */

  lemma PseudoLivenessInitiatorOpen() returns (states: seq<OsmState>, events: seq<OsmEvent>)
    ensures |events| > 0
    ensures events[0] == Local(OpenChannelReq)
    ensures |states| == |events| + 1
    ensures states[0] == Created
    ensures states[|states| - 1] == Open
    ensures forall i :: 0 <= i < |events| ==> ExecuteOsmModel(states[i], events[i]).state == states[i + 1]
  {
    states := [
      Created,
      InitiatorWaitSecurityCheck,
      WaitPeerConnectResponse,
      Config,
      Open
    ];
    events := [
      Local(OpenChannelReq),
      Local(SecurityCheckComplete(CheckResult.Success(false, Classic))),
      Packet(ConnectRsp(ConnectRspResult.Success, Classic)),
      Packet(PacketEvent.ConfigRsp(ConfigResult.Success))
    ];
  }

  lemma PseudoLivenessAcceptorOpen() returns (states: seq<OsmState>, events: seq<OsmEvent>)
    ensures |events| > 0
    ensures events[0] == Packet(ConnectReq)
    ensures |states| == |events| + 1
    ensures states[0] == Created
    ensures states[|states| - 1] == Open
    ensures forall i :: 0 <= i < |events| ==> ExecuteOsmModel(states[i], events[i]).state == states[i + 1]
  {
    states := [
      Created,
      AcceptorWaitSecurityCheck,
      WaitLocalConnectResponse,
      Config,
      Open
    ];
    events := [
      Packet(ConnectReq),
      Local(SecurityCheckComplete(CheckResult.Success(false, Classic))),
      Local(OpenChannelRsp(ConnectRspResult.Success, Classic)),
      Packet(PacketEvent.ConfigRsp(ConfigResult.Success))
    ];
  }

  lemma PseudoLivenessInitiatorDestroyed() returns (states: seq<OsmState>, events: seq<OsmEvent>)
    ensures |events| > 0
    ensures events[0] == Local(OpenChannelReq)
    ensures |states| == |events| + 1
    ensures states[0] == Created
    ensures states[|states| - 1] == Destroyed
    ensures forall i :: 0 <= i < |events| ==> ExecuteOsmModel(states[i], events[i]).state == states[i + 1]
  {
    states := [
      Created,
      InitiatorWaitSecurityCheck,
      WaitPeerConnectResponse,
      Config,
      Open,
      WaitLocalDisconnectResponse,
      Destroyed
    ];
    events := [
      Local(OpenChannelReq),
      Local(SecurityCheckComplete(CheckResult.Success(false, Classic))),
      Packet(ConnectRsp(ConnectRspResult.Success, Classic)),
      Packet(PacketEvent.ConfigRsp(ConfigResult.Success)),
      Packet(PacketEvent.DisconnectReq),
      Local(LocalEvent.DisconnectRsp)
    ];
  }

  lemma PseudoLivenessAcceptorDestroyed() returns (states: seq<OsmState>, events: seq<OsmEvent>)
    ensures |events| > 0
    ensures events[0] == Packet(ConnectReq)
    ensures |states| == |events| + 1
    ensures states[0] == Created
    ensures states[|states| - 1] == Destroyed
    ensures forall i :: 0 <= i < |events| ==> ExecuteOsmModel(states[i], events[i]).state == states[i + 1]
  {
    states := [
      Created,
      AcceptorWaitSecurityCheck,
      Destroyed
    ];
    events := [
      Packet(ConnectReq),
      Local(SecurityCheckComplete(CheckResult.Failure))
    ];
  }

  /**
    * Liveness
    */
  ghost predicate Init(s: OsmState) {
    s == Created
  }

  ghost predicate Valid(s: OsmState) {
    && s != Destroyed
  }

  ghost predicate Next(s: OsmState, s': OsmState) {
    && Valid(s)
    && exists e: OsmEvent :: ExecuteOsmModel(s, e).state == s'
  }

  ghost predicate NextStep(s: OsmState, e: OsmEvent, s': OsmState) {
    && ExecuteOsmModel(s, e).state == s'
  }

  ghost predicate Progress(s: OsmState, s': OsmState) {
    && s != s'
    && Next(s, s')
    && ((s == Config && s' == Open) || !Next(s, s'))
  }

  type Trace = nat -> OsmState

  ghost predicate WeakFairness(trace: Trace) {
    forall i: nat {:trigger Valid(trace(i))}
      :: (
           (forall j: nat :: (j >= i ==> Valid(trace(j))))
           ==>
             (exists k: nat :: k > i && Next(trace(i), trace(k)) && order(trace(k)) > order(trace(i)))
         )
  }

  ghost predicate IsTrace(trace: Trace) {
    && Init(trace(0))
    && (forall i: nat :: Next(trace(i), trace(i + 1)))
    && WeakFairness(trace)
  }

  ghost predicate IsProgress(trace: Trace, n: nat, n': nat)
    requires IsTrace(trace)
  {
    && n' > n
    && order(trace(n')) > order(trace(n)) // Progress(trace(n), trace(n'))
  }

  lemma ProgressNext(trace: Trace, n: nat) returns (n': nat)
    requires IsTrace(trace)
    requires Valid(trace(n))
    ensures IsProgress(trace, n, n')
  {
    if (forall m: nat :: m >= n ==> Valid(trace(m))) {
      assert exists k: nat :: k > n && Next(trace(n), trace(k)) && order(trace(k)) > order(trace(n))  by {
        assert Valid(trace(n));
        assert
          (forall i : nat :: i >= n ==> Valid(trace(i))) ==>
            (exists j: nat :: j > n && Next(trace(n), trace(j)) && order(trace(j)) > order(trace(n)));
      }

      var r :| r > n && Next(trace(n), trace(r)) && order(trace(r)) > order(trace(n));
      assert order(trace(r)) > order(trace(n));
      n' := r;
    } else {
      assert !(forall m: nat :: m >= n ==> Valid(trace(m)));
      assert exists r: nat :: r > n && !Valid(trace(r));
      var r :| r > n && !Valid(trace(r));
      assert trace(r) == Destroyed;
      n' := r;
    }
  }

  lemma Eventually(trace: Trace)
    requires IsTrace(trace)
    ensures exists n: nat :: trace(n) == Destroyed
  {
    var n := 0;
    while trace(n) != Destroyed
      decreases order(Destroyed) - order(trace(n))
    {
      var n' := ProgressNext(trace, n);
      n := n';
    }
  }

  ghost function order(s: OsmState): int {
    match s {
      case Created => 0
      case InitiatorWaitSecurityCheck => 1
      case AcceptorWaitSecurityCheck => 1
      case WaitPeerConnectResponse => 2
      case WaitLocalConnectResponse => 2
      case Config => 3
      case Open => 4
      case WaitPeerDisconnectResponse => 5
      case WaitLocalDisconnectResponse => 5
      case Destroyed => 6
    }
  }
}
