import 'dart:async';
import 'package:get/get.dart';
import 'package:canbridge_clean/src/data/models/conversation_model.dart';
import 'package:canbridge_clean/src/data/repositories/deterministic_chat_repo.dart';

class DeterministicChatContactsController extends GetxController {
  final DeterministicChatRepo _chatRepo;

  DeterministicChatContactsController({required DeterministicChatRepo chatRepo}) : _chatRepo = chatRepo;

  final RxList<ChatContact> contacts = <ChatContact>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  Timer? _pollingTimer;
  int _consecutiveEmptyPolls = 0;

  static const Duration _normalPollingInterval = Duration(seconds: 5);
  static const Duration _idlePollingInterval = Duration(seconds: 15);

  String get _timestamp => DateTime.now().toIso8601String().substring(11, 19);

  void _log(String prefix, String message) {
    print('[$_timestamp] [DET CONTACTS $prefix] $message');
  }

  @override
  void onClose() {
    _stopPolling();
    super.onClose();
  }

  void setScreenVisible(bool visible) {
    if (visible) {
      fetchContacts();
      _startPolling();
    } else {
      _stopPolling();
    }
  }

  void _startPolling() {
    _stopPolling();
    _pollingTimer = Timer.periodic(_normalPollingInterval, (_) => _pollContacts());
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  Future<void> _pollContacts() async {
    try {
      final newContacts = await _chatRepo.getAllConversations();

      if (newContacts.isEmpty) {
        _consecutiveEmptyPolls++;
        _adjustPollingForIdle();
        return;
      }

      _consecutiveEmptyPolls = 0;
      
      if (_hasContactsChanged(newContacts)) {
        contacts.value = newContacts;
      }
    } catch (e) {
      _consecutiveEmptyPolls++;
      _adjustPollingForIdle();
    }
  }

  bool _hasContactsChanged(List<ChatContact> newContacts) {
    if (contacts.length != newContacts.length) return true;
    
    for (int i = 0; i < contacts.length; i++) {
      final existing = contacts[i];
      final incoming = newContacts[i];
      
      if (existing.conversationId != incoming.conversationId ||
          existing.lastMessage != incoming.lastMessage ||
          existing.hasUnreadMessages != incoming.hasUnreadMessages) {
        return true;
      }
    }
    
    return false;
  }

  void _adjustPollingForIdle() {
    if (_consecutiveEmptyPolls >= 3 && _pollingTimer?.isActive == true) {
      _log('POLLING', 'Switching to idle mode');
      _pollingTimer?.cancel();
      _pollingTimer = Timer.periodic(_idlePollingInterval, (_) => _pollContacts());
    }
  }

  Future<void> fetchContacts() async {
    if (isLoading.value) return;

    isLoading.value = true;
    error.value = '';

    try {
      final result = await _chatRepo.getAllConversations();

      if (result.isNotEmpty) {
        contacts.value = result;
      } else {
        error.value = '';
      }
    } catch (e) {
      error.value = 'Failed to load chats';
    } finally {
      isLoading.value = false;
    }
  }

  void refreshContacts() {
    _consecutiveEmptyPolls = 0;
    if (_pollingTimer?.isActive != true) {
      _startPolling();
    }
    fetchContacts();
  }

  int get unreadCount => contacts.where((c) => c.hasUnreadMessages).length;
}
