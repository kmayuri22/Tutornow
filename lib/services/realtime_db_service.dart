import 'package:firebase_database/firebase_database.dart';
import '../models/chat_model.dart';

class RealtimeDbService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // 1. Live Chat Messaging
  Future<void> sendMessage(String roomId, ChatMessage message) async {
    DatabaseReference ref = _db.ref('chats/$roomId/messages').push();
    await ref.set(message.toMap());
  }

  Stream<List<ChatMessage>> streamMessages(String roomId) {
    return _db.ref('chats/$roomId/messages').orderByChild('timestamp').onValue.map((event) {
      final Map<dynamic, dynamic>? data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      
      List<ChatMessage> list = [];
      data.forEach((key, value) {
        list.add(ChatMessage.fromMap(value, key));
      });
      // Sort in ascending order by timestamp
      list.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return list;
    });
  }

  // 2. Real-time GPS Location Updates
  Future<void> updateTutorLocation(String tutorId, double latitude, double longitude) async {
    await _db.ref('tutor_locations/$tutorId').set({
      'latitude': latitude,
      'longitude': longitude,
      'lastUpdated': ServerValue.timestamp,
    });
  }

  Stream<Map<String, double>?> streamTutorLocation(String tutorId) {
    return _db.ref('tutor_locations/$tutorId').onValue.map((event) {
      final Map<dynamic, dynamic>? data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return null;
      
      return {
        'latitude': (data['latitude'] as num).toDouble(),
        'longitude': (data['longitude'] as num).toDouble(),
      };
    });
  }

  // 3. WebRTC Call Signaling (Offers, Answers, ICE Candidates)
  Future<void> createCallSession(String callId, Map<String, dynamic> offer) async {
    await _db.ref('calls/$callId').set({
      'offer': offer,
      'answer': null,
    });
  }

  Future<void> setCallAnswer(String callId, Map<String, dynamic> answer) async {
    await _db.ref('calls/$callId/answer').set(answer);
  }

  Future<void> addCallerIceCandidate(String callId, Map<String, dynamic> candidate) async {
    await _db.ref('calls/$callId/callerCandidates').push().set(candidate);
  }

  Future<void> addCalleeIceCandidate(String callId, Map<String, dynamic> candidate) async {
    await _db.ref('calls/$callId/calleeCandidates').push().set(candidate);
  }

  Stream<Map<dynamic, dynamic>?> streamCallSession(String callId) {
    return _db.ref('calls/$callId').onValue.map((event) {
      return event.snapshot.value as Map<dynamic, dynamic>?;
    });
  }

  Stream<DatabaseEvent> streamCallerCandidates(String callId) {
    return _db.ref('calls/$callId/callerCandidates').onChildAdded;
  }

  Stream<DatabaseEvent> streamCalleeCandidates(String callId) {
    return _db.ref('calls/$callId/calleeCandidates').onChildAdded;
  }

  Future<void> endCallSession(String callId) async {
    await _db.ref('calls/$callId').remove();
  }
}
