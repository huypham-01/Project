class AttachmentEntity {
  final String uuid;
  final String filename;
  final String url;
  final String mimeType;
  final int size;
  final String createdDate;

  AttachmentEntity({
    required this.uuid,
    required this.filename,
    required this.url,
    required this.mimeType,
    required this.size,
    required this.createdDate,
  });
}