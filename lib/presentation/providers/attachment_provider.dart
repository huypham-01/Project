import 'package:flutter/material.dart';
import '../../domain/entities/attachment_entity.dart';
import '../../domain/usecases/get_attachments_usecase.dart';

class AttachmentProvider extends ChangeNotifier {
  final GetAttachmentsUseCase useCase;

  AttachmentProvider(this.useCase);

  List<AttachmentEntity> attachments = [];
  bool loading = false;
  String? error;

  Future<void> load(String taskId) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      attachments = await useCase(taskId);
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
