enum Type { text, image, video, file }

class Message {
  Message({
    required this.toId,
    required this.msg,
    required this.read,
    required this.type,
    required this.fromId,
    required this.sent,
    this.fileName,
    this.deletedBy,
  });

  late final String toId;
  late final String msg;
  late final bool read;
  late final String fromId;
  late final String sent;
  late final Type type;

  final String? fileName;

  List<String>? deletedBy;

  Message.fromJson(Map<String, dynamic> json)
    : toId = json['toId'] ?? '',
      msg = json['msg'] ?? '',
      read = _parseRead(json['read']),
      fromId = json['fromId'] ?? '',
      sent = json['sent'] ?? '',
      fileName = json['fileName'] ?? '',
      deletedBy = (json['deletedBy'] as List?)?.cast<String>() ?? [] {
    switch (json['type']) {
      case 'image':
        type = Type.image;
        break;
      case 'video':
        type = Type.video;
        break;
      case 'file':
        type = Type.file;
        break;
      default:
        type = Type.text;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'toId': toId,
      'msg': msg,
      'read': read,
      'type': type.name,
      'fromId': fromId,
      'sent': sent,
      'fileName': fileName,
      'deletedBy': deletedBy ?? [],
    };
  }
}

bool _parseRead(dynamic value) {
  if (value == true) return true;
  if (value is String && value.isNotEmpty) return true;
  return false;
}
