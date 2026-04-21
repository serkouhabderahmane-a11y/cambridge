import 'package:canbridge_clean/src/data/models/chat_model.dart';

abstract class ChatRepo {
  Future<String?> getMyId();
  
  Future<int?> getOrCreateConversation({
    required int providerId,
  });

  Future<ChatConversationResponse?> getMessages({
    required int providerId,
    int? conversationId,
    int? afterTimestamp,
  });

  Future<SendMessageResponse?> sendMessage({
    required int providerId,
    required String content,
    String? clientMessageId,
  });

  Future<bool> markAsRead(int conversationId);

  Future<List<ChatContact>?> getChatContacts();
}
