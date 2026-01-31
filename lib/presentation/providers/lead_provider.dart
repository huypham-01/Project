import 'package:flutter/material.dart';
import '../../domain/entities/lead_entity.dart';
import '../../domain/usecases/get_leads_usecase.dart';

class LeadProvider extends ChangeNotifier {
  final GetLeadsUseCase getLeadsUseCase;

  LeadProvider(this.getLeadsUseCase);

  /// ===== ALL DATA =====
  List<LeadEntity> _allLeads = [];

  /// ===== LEAD HIỂN THỊ (SAU FILTER) =====
  List<LeadEntity> leadsForLead = [];
  String? departmentLeadId;

  /// ===== MEMBERS (MULTI SELECT) =====
  List<LeadEntity> leadsForMember = [];
  String? departmentMemberId;

  /// ===== MEMBER ĐƯỢC CHỌN =====
  List<LeadEntity> selectedMembers = [];

  bool isLoading = false;

  /// ===== LOAD API =====
  Future<void> loadLeads() async {
    isLoading = true;
    notifyListeners();

    _allLeads = await getLeadsUseCase();

    // init
    leadsForLead = _allLeads;
    leadsForMember = _allLeads;

    isLoading = false;
    notifyListeners();
  }

  /// ===== DANH SÁCH DEPARTMENT (KHÔNG TRÙNG) =====
  List<LeadEntity> get departments {
    final map = <String, LeadEntity>{};

    for (final e in _allLeads) {
      if (e.departmentId != null && e.departmentName != null) {
        map[e.departmentId!] = e;
      }
    }
    return map.values.toList();
  }

  /// ===== FILTER LEAD THEO DEPARTMENT =====
  void filterLeadByDepartment(String? departmentId) {
    departmentLeadId = departmentId;

    leadsForLead = departmentId == null
        ? _allLeads
        : _allLeads.where((e) => e.departmentId == departmentId).toList();

    notifyListeners();
  }

  /// ===== FILTER LEAD THEO DEPARTMENT MEMBER =====
  void filterMemberByDepartment(String? departmentId) {
    departmentMemberId = departmentId;

    leadsForMember = departmentId == null
        ? _allLeads
        : _allLeads.where((e) => e.departmentId == departmentId).toList();

    notifyListeners();
  }

  /// ===== ADD / REMOVE MEMBER =====
  void toggleMember(LeadEntity member) {
    final exists = selectedMembers.any((e) => e.value == member.value);

    if (exists) {
      selectedMembers.removeWhere((e) => e.value == member.value);
    } else {
      selectedMembers.add(member);
    }

    notifyListeners();
  }

  /// ===== CHECK MEMBER ĐÃ CHỌN CHƯA =====
  bool isSelected(LeadEntity member) {
    return selectedMembers.any((e) => e.value == member.value);
  }

  /// ===== CLEAR MEMBER (KHI RESET FORM) =====
  void reset() {
    departmentLeadId = null;
    departmentMemberId = null;

    leadsForLead = _allLeads;
    leadsForMember = _allLeads;

    selectedMembers.clear();
    notifyListeners();
  }
}
