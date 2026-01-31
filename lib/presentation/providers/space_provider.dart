import 'package:flutter/material.dart';
import '../../core/errors/network_exception.dart';
import '../../domain/entities/space_entity.dart';
import '../../domain/usecases/spaces_usecase.dart';

enum CreateStatus { idle, loading, success, error }

class SpaceProvider extends ChangeNotifier {
  final GetSpacesUseCase getSpacesUseCase;
  final CreateSpaceUseCase createSpaceUseCase;
  final SetSpaceUsersUseCase setSpaceUsersUseCase;

  SpaceProvider(
    this.getSpacesUseCase,
    this.createSpaceUseCase,
    this.setSpaceUsersUseCase,
  );

  /// ===============================
  /// LIST STATE
  /// ===============================
  bool isLoading = false;
  bool hasMore = true;

  int _page = 1;
  String _query = '';
  final int _perPage = 10;
  final List<SpaceEntity> _spaces = [];

  String get query => _query;
  List<SpaceEntity> get spaces => List.unmodifiable(_spaces);

  /// ===============================
  /// CREATE STATE
  /// ===============================
  CreateStatus createStatus = CreateStatus.idle;
  String? errorMessage;

  /// ===============================
  /// SEARCH
  /// ===============================
  Future<void> searchSpaces(String q) async {
    final trimmed = q.trim();
    if (_query == trimmed) return;

    _query = trimmed;
    _page = 1;
    hasMore = true;
    _spaces.clear();
    notifyListeners();

    await fetchSpaces();
  }

  /// ===============================
  /// FETCH LIST
  /// ===============================
  Future<void> fetchSpaces({bool loadMore = false}) async {
    if (isLoading) return;
    if (loadMore && !hasMore) return;

    isLoading = true;
    notifyListeners();

    try {
      if (!loadMore) {
        _page = 1;
        hasMore = true;
        _spaces.clear();
      }

      final result = await getSpacesUseCase(
        page: _page,
        perPage: _perPage,
        query: _query,
      );

      if (result.length < _perPage) {
        hasMore = false;
      }

      final existingIds = _spaces.map((e) => e.uuid).toSet();
      final newItems = result
          .where((e) => !existingIds.contains(e.uuid))
          .toList();

      _spaces.addAll(newItems);
      _page++;
    } catch (_) {
      hasMore = false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// ===============================
  /// REFRESH
  /// ===============================
  Future<void> refresh() async {
    _page = 1;
    _query = '';
    hasMore = true;
    _spaces.clear();
    notifyListeners();

    await fetchSpaces();
  }

  /// ===============================
  /// CREATE SPACE (UI dùng)
  /// ===============================
  Future<void> create({
    required String name,
    required String key,
    required String typeId,
    required String leadId,
    required String status,
    required List<String> memberIds,
  }) async {
    createStatus = CreateStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      final space = await createSpaceUseCase(
        name: name,
        key: key,
        typeId: typeId,
        leadId: leadId,
        status: status,
      );

      if (memberIds.isNotEmpty) {
        await setSpaceUsersUseCase(spaceUuid: space.uuid, userIds: memberIds);
      }

      createStatus = CreateStatus.success;
    } on NetworkException catch (e) {
      errorMessage = e.message; // message từ backend
      createStatus = CreateStatus.error;
    } catch (_) {
      errorMessage = 'Unable to create space';
      createStatus = CreateStatus.error;
    } finally {
      notifyListeners();
    }
  }

  /// ===============================
  /// RESET CREATE STATE (optional)
  /// ===============================
  void resetCreateState() {
    createStatus = CreateStatus.idle;
    errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _spaces.clear();
    super.dispose();
  }
}

// class SpaceProvider extends ChangeNotifier {
//   final GetSpacesUseCase getSpacesUseCase;
//   final CreateSpaceUseCase createSpace;
//   final SetSpaceUsersUseCase setUsers;

//   SpaceProvider(this.getSpacesUseCase, this.createSpace, this.setUsers);

//   // State management
//   bool isLoading = false;
//   bool hasMore = true;
//   String? errorMessage;

//   int _page = 1;
//   String _query = '';
//   final int _perPage = 10;
//   final List<SpaceEntity> _spaces = [];

//   // Getters
//   String get query => _query;
//   List<SpaceEntity> get spaces => List.unmodifiable(_spaces);

//   /// Search với debounce handling từ UI
//   Future<void> searchSpaces(String q) async {
//     final trimmedQuery = q.trim();

//     // Không cần fetch lại nếu query giống hệt
//     if (_query == trimmedQuery) return;

//     _query = trimmedQuery;
//     _page = 1;
//     hasMore = true;
//     _spaces.clear();
//     errorMessage = null;
//     notifyListeners();

//     await fetchSpaces();
//   }

//   /// Fetch spaces với pagination
//   Future<void> fetchSpaces({bool loadMore = false}) async {
//     // Prevent concurrent requests
//     if (isLoading) return;
//     if (loadMore && !hasMore) return;

//     isLoading = true;
//     errorMessage = null;
//     notifyListeners();

//     try {
//       if (!loadMore) {
//         _page = 1;
//         hasMore = true;
//         _spaces.clear();
//       }

//       final result = await getSpacesUseCase(
//         page: _page,
//         perPage: _perPage,
//         query: _query,
//       );

//       // Check hasMore trước khi add
//       if (result.length < _perPage) {
//         hasMore = false;
//       }

//       // Prevent duplicates bằng uuid
//       final existingIds = _spaces.map((s) => s.uuid).toSet();
//       final newSpaces = result
//           .where((s) => !existingIds.contains(s.uuid))
//           .toList();

//       _spaces.addAll(newSpaces);
//       _page++;
//     } catch (e) {
//       errorMessage = e.toString();
//       hasMore = false;
//     } finally {
//       isLoading = false;
//       notifyListeners();
//     }
//   }

//   /// Reset toàn bộ state (dùng cho pull-to-refresh)
//   Future<void> refresh() async {
//     _page = 1;
//     _query = '';
//     hasMore = true;
//     _spaces.clear();
//     errorMessage = null;
//     notifyListeners();

//     await fetchSpaces();
//   }

//   //Create space
//   Future<void> create({
//     required String name,
//     required String key,
//     required String typeId,
//     required String leadId,
//     required String status,
//     required List<String> memberIds,
//   }) async {
//     try {
//       isLoading = true;
//       errorMessage = null;
//       notifyListeners();

//       final space = await createSpace(
//         name: name,
//         key: key,
//         typeId: typeId,
//         leadId: leadId,
//         status: status,
//       );
//       if (memberIds.isNotEmpty) {
//         await setUsers(spaceUuid: space.uuid, userIds: memberIds);
//       }
//     } on NetworkException catch (e) {
//       errorMessage = e.message;
//     } finally {
//       isLoading = false;
//       notifyListeners();
//     }
//   }

//   @override
//   void dispose() {
//     _spaces.clear();
//     super.dispose();
//   }
// }
