import 'package:freezed_annotation/freezed_annotation.dart';
import 'message.dart';

part 'chat.freezed.dart';
part 'chat.g.dart';

@freezed
class Chat with _$Chat {
  const factory Chat({
    required String id,
    required String modelId,
    required String title,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default([]) List<Message> messages,
    String? systemPrompt,
  }) = _Chat;

  factory Chat.fromJson(Map<String, dynamic> json) => _$ChatFromJson(json);
}
