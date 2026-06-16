import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../../services/webrtc_service.dart';

class VideoCallView extends StatefulWidget {
  final String callId;
  final bool isCaller;

  const VideoCallView({
    Key? key,
    required this.callId,
    required this.isCaller,
  }) : super(key: key);

  @override
  _VideoCallViewState createState() => _VideoCallViewState();
}

class _VideoCallViewState extends State<VideoCallView> {
  final WebRTCService _webrtcService = WebRTCService();
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();

  bool _isMuted = false;
  bool _isCameraOff = false;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _setupCall();
  }

  void _setupCall() async {
    // 1. Initialize video renderers
    await _webrtcService.initRenderers(_localRenderer, _remoteRenderer);
    
    // 2. Start local camera and audio stream
    await _webrtcService.startLocalStream(_localRenderer);
    
    setState(() {});

    // Listen for remote stream addition to update overlay status
    _webrtcService.onRemoteStreamAdded = (stream) {
      setState(() {
        _isConnected = true;
      });
    };

    // 3. Initiate or Join peer connection signaling
    if (widget.isCaller) {
      await _webrtcService.createOffer(widget.callId, _localRenderer, _remoteRenderer);
    } else {
      await _webrtcService.joinCall(widget.callId, _localRenderer, _remoteRenderer);
    }
  }

  void _toggleMute() {
    if (_webrtcService.localStream != null) {
      var audioTracks = _webrtcService.localStream!.getAudioTracks();
      if (audioTracks.isNotEmpty) {
        bool currentMute = audioTracks[0].enabled;
        audioTracks[0].enabled = !currentMute;
        setState(() => _isMuted = currentMute);
      }
    }
  }

  void _toggleCamera() {
    if (_webrtcService.localStream != null) {
      var videoTracks = _webrtcService.localStream!.getVideoTracks();
      if (videoTracks.isNotEmpty) {
        bool currentCam = videoTracks[0].enabled;
        videoTracks[0].enabled = !currentCam;
        setState(() => _isCameraOff = currentCam);
      }
    }
  }

  void _endCall() async {
    await _webrtcService.cleanUp(widget.callId);
    _localRenderer.srcObject = null;
    _remoteRenderer.srcObject = null;
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _localRenderer.dispose();
    _remoteRenderer.dispose();
    super.dispose();
  }

  @override
  Widget build(context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Remote Fullscreen Video
          Positioned.fill(
            child: _isConnected
                ? RTCVideoView(_remoteRenderer, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover)
                : Container(
                    color: Colors.grey[900],
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(color: Colors.white),
                          const SizedBox(height: 16),
                          Text(
                            widget.isCaller ? 'Waiting for tutor to connect...' : 'Connecting to session...',
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),

          // 2. Floating Local Camera Overlay (Top Right Corner)
          Positioned(
            top: 48,
            right: 20,
            width: 120,
            height: 160,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24, width: 2),
                color: Colors.black54,
              ),
              clipBehavior: Clip.antiAlias,
              child: _isCameraOff
                  ? const Center(child: Icon(Icons.videocam_off, color: Colors.white))
                  : RTCVideoView(_localRenderer, mirror: true, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover),
            ),
          ),

          // 3. Floating Call Controls (Bottom Center Overlay)
          Positioned(
            bottom: 36,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Audio mute
                CircleAvatar(
                  radius: 26,
                  backgroundColor: _isMuted ? Colors.red : Colors.white24,
                  child: IconButton(
                    icon: Icon(_isMuted ? Icons.mic_off : Icons.mic, color: Colors.white),
                    onPressed: _toggleMute,
                  ),
                ),
                const SizedBox(width: 20),
                
                // End Call button
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.red,
                  child: IconButton(
                    icon: const Icon(Icons.call_end, color: Colors.white, size: 28),
                    onPressed: _endCall,
                  ),
                ),
                const SizedBox(width: 20),

                // Video mute
                CircleAvatar(
                  radius: 26,
                  backgroundColor: _isCameraOff ? Colors.red : Colors.white24,
                  child: IconButton(
                    icon: Icon(_isCameraOff ? Icons.videocam_off : Icons.videocam, color: Colors.white),
                    onPressed: _toggleCamera,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
