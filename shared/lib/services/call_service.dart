import '../models/call_request.dart';
import '../models/room_meta.dart';

/// Call scheduling and Agora channel contract.
abstract class CallService {
  Stream<List<CallRequest>> watchCallRequestsForMember(String memberId);

  Stream<List<CallRequest>> watchCallRequestsForTrainer(String trainerId);

  Future<CallRequest> requestCall({
    required String memberId,
    required String trainerId,
    required DateTime scheduledFor,
    required String note,
  });

  Future<CallRequest> approveCall(String callRequestId);

  Future<CallRequest> declineCall(String callRequestId);

  Future<CallRequest> cancelCall(String callRequestId);

  Future<RoomMeta> createRoomForCall(String callRequestId);

  Future<RoomMeta?> getRoomMeta(String callRequestId);
}
