enum Type { text, image }

class Message {
  Message({
    required this.toId,
    required this.msg,
    required this.read,
    required this.type,
    required this.fromId,
    required this.sent,
  });

  late final String toId;
  late final String msg;
  late final String read;
  late final String fromId;
  late final String sent;
  late final Type type;

  Message.fromJson(Map<String, dynamic> json) {
    toId = json['toId'] ?? '';
    msg = json['msg'] ?? '';
    read = json['read'] ?? '';
    type = json['type'] == Type.image.name ? Type.image : Type.text;
    fromId = json['fromId'] ?? '';
    sent = json['sent'] ?? '';
  }

  Map<String, dynamic> toJson() {
    return {
      'toId': toId,
      'msg': msg,
      'read': read,
      'type': type.name,
      'fromId': fromId,
      'sent': sent,
    };
  }
}
