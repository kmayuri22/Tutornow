import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'realtime_db_service.dart';

class WebRTCService {
  final RealtimeDbService _dbService = RealtimeDbService();
  
  RTCPeerConnection? peerConnection;
  MediaStream? localStream;
  MediaStream? remoteStream;

  Function(MediaStream)? onRemoteStreamAdded;

  final Map<String, dynamic> _configuration = {
    'iceServers': [
      {
        'urls': [
          'stun:stun1.l.google.com:19302',
          'stun:stun2.l.google.com:19302',
        ]
      }
    ]
  };

  // Initialize WebRTC and Local Media
  Future<void> initRenderers(RTCVideoRenderer local, RTCVideoRenderer remote) async {
    await local.initialize();
    await remote.initialize();
  }

  Future<void> startLocalStream(RTCVideoRenderer local) async {
    final Map<String, dynamic> mediaConstraints = {
      'audio': true,
      'video': {
        'mandatory': {
          'minWidth': '640',
          'minHeight': '480',
          'minFrameRate': '30',
        },
        'facingMode': 'user',
        'optional': [],
      }
    };

    localStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
    local.srcObject = localStream;
  }

  // Create call session (Caller side)
  Future<String> createOffer(String callId, RTCVideoRenderer local, RTCVideoRenderer remote) async {
    peerConnection = await createPeerConnection(_configuration);
    
    // Add local tracks
    localStream?.getTracks().forEach((track) {
      peerConnection?.addTrack(track, localStream!);
    });

    // Handle remote track
    peerConnection?.onTrack = (RTCTrackEvent event) {
      if (event.streams.isNotEmpty) {
        remoteStream = event.streams[0];
        remote.srcObject = remoteStream;
        if (onRemoteStreamAdded != null) {
          onRemoteStreamAdded!(remoteStream!);
        }
      }
    };

    // Gather ICE Candidates and push them to Realtime Database
    peerConnection?.onIceCandidate = (RTCIceCandidate candidate) {
      _dbService.addCallerIceCandidate(callId, {
        'candidate': candidate.candidate,
        'sdpMid': candidate.sdpMid,
        'sdpMLineIndex': candidate.sdpMLineIndex,
      });
    };

    // Create SDP Offer
    RTCSessionDescription offer = await peerConnection!.createOffer();
    await peerConnection!.setLocalDescription(offer);

    await _dbService.createCallSession(callId, {
      'type': offer.type,
      'sdp': offer.sdp,
    });

    // Listen to Callee Answer
    _dbService.streamCallSession(callId).listen((data) async {
      if (data != null && data['answer'] != null && peerConnection != null) {
        var answer = RTCSessionDescription(
          data['answer']['sdp'],
          data['answer']['type'],
        );
        await peerConnection!.setRemoteDescription(answer);
      }
    });

    // Listen to Callee ICE Candidates
    _dbService.streamCalleeCandidates(callId).listen((event) {
      final Map<dynamic, dynamic>? data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null && peerConnection != null) {
        peerConnection!.addCandidate(
          RTCIceCandidate(
            data['candidate'],
            data['sdpMid'],
            data['sdpMLineIndex'],
          ),
        );
      }
    });

    return callId;
  }

  // Answer call session (Callee side)
  Future<void> joinCall(String callId, RTCVideoRenderer local, RTCVideoRenderer remote) async {
    peerConnection = await createPeerConnection(_configuration);

    // Add local tracks
    localStream?.getTracks().forEach((track) {
      peerConnection?.addTrack(track, localStream!);
    });

    // Handle remote track
    peerConnection?.onTrack = (RTCTrackEvent event) {
      if (event.streams.isNotEmpty) {
        remoteStream = event.streams[0];
        remote.srcObject = remoteStream;
        if (onRemoteStreamAdded != null) {
          onRemoteStreamAdded!(remoteStream!);
        }
      }
    };

    // Gather ICE Candidates and push them to Realtime Database
    peerConnection?.onIceCandidate = (RTCIceCandidate candidate) {
      _dbService.addCalleeIceCandidate(callId, {
        'candidate': candidate.candidate,
        'sdpMid': candidate.sdpMid,
        'sdpMLineIndex': candidate.sdpMLineIndex,
      });
    };

    // Fetch and set caller offer
    var sessionSnapshot = await _dbService.streamCallSession(callId).first;
    if (sessionSnapshot != null && sessionSnapshot['offer'] != null) {
      var offer = RTCSessionDescription(
        sessionSnapshot['offer']['sdp'],
        sessionSnapshot['offer']['type'],
      );
      await peerConnection!.setRemoteDescription(offer);

      // Create answer
      RTCSessionDescription answer = await peerConnection!.createAnswer();
      await peerConnection!.setLocalDescription(answer);

      await _dbService.setCallAnswer(callId, {
        'type': answer.type,
        'sdp': answer.sdp,
      });
    }

    // Listen to Caller ICE Candidates
    _dbService.streamCallerCandidates(callId).listen((event) {
      final Map<dynamic, dynamic>? data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null && peerConnection != null) {
        peerConnection!.addCandidate(
          RTCIceCandidate(
            data['candidate'],
            data['sdpMid'],
            data['sdpMLineIndex'],
          ),
        );
      }
    });
  }

  // Clean up references
  Future<void> cleanUp(String callId) async {
    await localStream?.dispose();
    await remoteStream?.dispose();
    await peerConnection?.close();
    peerConnection = null;
    await _dbService.endCallSession(callId);
  }
}
