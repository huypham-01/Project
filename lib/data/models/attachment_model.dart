class AttachmentModel {
  final String uuid;
  final String filename;
  final String url;
  final String mimeType;
  final int size;
  final String createdDate;

  AttachmentModel.fromJson(Map<String, dynamic> json)
    : uuid = json['uuid'],
      filename = json['filename'],
      url = json['url'],
      mimeType = json['mime_type'],
      size = json['size'],
      createdDate = json['created_date'];
}
