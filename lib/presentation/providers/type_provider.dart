import 'package:flutter/material.dart';
import 'package:todo/domain/entities/type_entity.dart';
import 'package:todo/domain/usecases/get_types_usecase.dart';

class TypeProvider extends ChangeNotifier {
  final GetTypesUseCase getTypesUseCase;

  TypeProvider(this.getTypesUseCase);

  List<TypeEntity> types = [];
  bool isLoading = false;

  Future<void> loadTypes() async {
    isLoading = true;
    notifyListeners();

    try {
      types = await getTypesUseCase();
    } catch (e) {
      debugPrint(e.toString());
    }

    isLoading = false;
    notifyListeners();
  }
}