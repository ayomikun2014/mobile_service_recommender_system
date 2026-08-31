import '../models/chat_thread.dart';
import '../models/message_model.dart';

import '../services/chat_service.dart';



class ChatRepository {

  ChatRepository(this._chatService);



  final ChatService _chatService;



  Future<ChatThread> getOrCreateChat({

    required String userIdA,

    required String userIdB,

  }) =>

      _chatService.getOrCreateChat(userIdA: userIdA, userIdB: userIdB);



  Future<MessageModel> sendText({

    required String chatId,

    required String senderId,

    required String text,

  }) =>

      _chatService.sendText(chatId: chatId, senderId: senderId, text: text);



  Future<MessageModel> sendImage({

    required String chatId,

    required String senderId,

    required String imageUrl,

  }) =>

      _chatService.sendImage(

        chatId: chatId,

        senderId: senderId,

        imageUrl: imageUrl,

      );



  Future<void> markRead({required String chatId, required String userId}) =>

      _chatService.markRead(chatId: chatId, userId: userId);



  Future<void> setTyping({

    required String chatId,

    required String userId,

    required bool isTyping,

  }) =>

      _chatService.setTyping(

        chatId: chatId,

        userId: userId,

        isTyping: isTyping,

      );



  Stream<List<MessageModel>> streamMessages(String chatId) =>

      _chatService.streamMessages(chatId);



  Stream<List<ChatThread>> streamThreadsForUser(String userId) =>

      _chatService.streamThreadsForUser(userId);

}

