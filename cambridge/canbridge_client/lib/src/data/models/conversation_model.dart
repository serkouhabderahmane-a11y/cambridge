import 'dart:convert';

class Conversation {
  final int id;
  final int participantAId;
  final int participantBId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Conversation({
    required this.id,
    required this.participantAId,
    required this.participantBId,
    required this.createdAt,
    required this.updatedAt,
  });

  static int computeConversationKey(int userA, int userB) {
    final sorted = [userA, userB]..sort();
    return sorted[0].hashCode ^ sorted[1].hashCode;
  }

  int get conversationKey => computeConversationKey(participantAId, participantBId);

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] ?? 0,
      participantAId: json['participant_a_id'] ?? 0,
      participantBId: json['participant_b_id'] ?? 0,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'participant_a_id': participantAId,
    'participant_b_id': participantBId,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}

class ChatMessage {
  final int id;
  final String content;
  final int senderId;
  final int receiverId;
  final DateTime createdAt;
  final bool isRead;
  final int conversationId;

  ChatMessage({
    required this.id,
    required this.content,
    required this.senderId,
    required this.receiverId,
    required this.createdAt,
    required this.isRead,
    required this.conversationId,
  });

  bool isMine(int myUserId) => senderId == myUserId;

  factory ChatMessage.fromJson(Map<String, dynamic> json, int conversationId, int currentUserId) {
    final senderData = json['sender'];
    final receiverData = json['receiver'];
    
    return ChatMessage(
      id: _parseInt(senderData?['id']) ?? 
           _parseInt(json['sender_id']) ?? 
           json['id'] ?? 0,
      content: json['content'] ?? '',
      senderId: _parseInt(senderData?['id']) ?? _parseInt(json['sender_id']) ?? 0,
      receiverId: _parseInt(receiverData?['id']) ?? _parseInt(json['receiver_id']) ?? 0,
      createdAt: DateTime.tryParse(json['created_at'] ?? json['created_at_full'] ?? '') ?? DateTime.now(),
      isRead: json['is_read'] == 1 || json['is_read'] == true,
      conversationId: conversationId,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'content': content,
    'sender_id': senderId,
    'receiver_id': receiverId,
    'created_at': createdAt.toIso8601String(),
    'is_read': isRead ? 1 : 0,
    'conversation_id': conversationId,
  };
}

class ChatContact {
  final int conversationId;
  final int otherUserId;
  final String otherUserName;
  final String otherUserProfileImage;
  final String lastMessage;
  final DateTime lastMessageTime;
  final bool hasUnreadMessages;
  final int lastMessageSenderId;

  ChatContact({
    required this.conversationId,
    required this.otherUserId,
    required this.otherUserName,
    required this.otherUserProfileImage,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.hasUnreadMessages,
    required this.lastMessageSenderId,
  });

  factory ChatContact.fromJson(Map<String, dynamic> json, int currentUserId) {
    final messages = json['messages'] as List? ?? [];
    final lastMessage = messages.isNotEmpty ? messages.last : null;
    
    final customer = json['customer'];
    final provider = json['provider'];
    
    final isCurrentUserCustomer = currentUserId == _parseInt(customer?['id']);
    
    final otherUser = isCurrentUserCustomer ? provider : customer;
    final currentUser = isCurrentUserCustomer ? customer : provider;
    
    final lastMessageSenderId = _parseInt(lastMessage?['sender']?['id']) ?? 0;
    final isRead = lastMessage?['is_read'] == 1 || lastMessageSenderId == currentUserId;

    return ChatContact(
      conversationId: json['id'] ?? 0,
      otherUserId: _parseInt(otherUser?['id']) ?? 0,
      otherUserName: otherUser?['full_name'] ?? 'Unknown',
      otherUserProfileImage: otherUser?['profile_picture'] ?? '',
      lastMessage: lastMessage?['content'] ?? '',
      lastMessageTime: DateTime.tryParse(lastMessage?['created_at'] ?? '') ?? DateTime.now(),
      hasUnreadMessages: !isRead,
      lastMessageSenderId: lastMessageSenderId,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class ConversationResponse {
  final Conversation? conversation;
  final List<ChatMessage>? messages;
  final String? error;
  final bool success;

  ConversationResponse({
    this.conversation,
    this.messages,
    this.error,
    required this.success,
  });

  factory ConversationResponse.success({
    Conversation? conversation,
    List<ChatMessage>? messages,
  }) {
    return ConversationResponse(
      conversation: conversation,
      messages: messages,
      success: true,
    );
  }

  factory ConversationResponse.failure(String error) {
    return ConversationResponse(
      error: error,
      success: false,
    );
  }

  factory ConversationResponse.fromJson(Map<String, dynamic> json, int currentUserId) {
    final data = json.containsKey('data') && json['data'] is Map
        ? json['data'] as Map<String, dynamic>
        : json;

    if (data['id'] == null) {
      return ConversationResponse.failure('Invalid response: missing conversation ID');
    }

    final conversation = Conversation.fromJson(data);
    final messagesData = data['messages'] as List? ?? [];
    final messages = messagesData
        .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>, conversation.id, currentUserId))
        .toList();

    return ConversationResponse.success(
      conversation: conversation,
      messages: messages,
    );
  }
}

class SendMessageResult {
  final bool success;
  final ChatMessage? message;
  final String? error;

  SendMessageResult({
    required this.success,
    this.message,
    this.error,
  });

  factory SendMessageResult.success(ChatMessage? message) {
    return SendMessageResult(success: true, message: message);
  }

  factory SendMessageResult.failure(String error) {
    return SendMessageResult(success: false, error: error);
  }

  factory SendMessageResult.fromJson(Map<String, dynamic> json, int conversationId, int currentUserId) {
    final statusCode = json['status_code'] ?? 200;
    
    if (statusCode >= 200 && statusCode < 300) {
      final data = json.containsKey('data') && json['data'] is Map
          ? json['data'] as Map<String, dynamic>
          : json;
      
      if (data['id'] != null && data['content'] != null) {
        final message = ChatMessage.fromJson(data, conversationId, currentUserId);
        return SendMessageResult.success(message);
      }
      
      return SendMessageResult.success(null);
    }
    
    return SendMessageResult.failure(json['error'] ?? json['message'] ?? 'Unknown error');
  }
}
