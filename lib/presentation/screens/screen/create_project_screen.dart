import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:todo/domain/entities/lead_entity.dart';
import 'package:todo/domain/entities/status_entity.dart';
import 'package:todo/domain/entities/type_entity.dart';
import 'package:todo/presentation/providers/lead_provider.dart';
import 'package:todo/presentation/providers/status_provider.dart';
import 'package:todo/presentation/providers/type_provider.dart';

import '../../../generated/app_localizations.dart';
import '../../providers/space_provider.dart';

class CreateProjectScreen extends StatefulWidget {
  const CreateProjectScreen({super.key});

  @override
  State<CreateProjectScreen> createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends State<CreateProjectScreen> {
  final _nameController = TextEditingController();
  final _keyController = TextEditingController();

  final _nameFocus = FocusNode();
  final _keyFocus = FocusNode();

  bool _keyManuallyEdited = false;

  String? _typeValue;
  String? _statusValue;
  String? _departmentId;
  String? _departmentMemberId;
  String? _leadId;

  bool get _canCreate =>
      _nameController.text.trim().isNotEmpty &&
      _keyController.text.trim().isNotEmpty &&
      _typeValue != null &&
      _leadId != null &&
      _statusValue != null &&
      _departmentMemberId != null;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_handleNameChange);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _keyController.dispose();
    _nameFocus.dispose();
    _keyFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final typeProvider = context.watch<TypeProvider>();
    final statusProvider = context.watch<StatusProvider>();
    final leadProvider = context.watch<LeadProvider>();
    final t = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F5F7),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            t.project_create_title,
            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black),
          ),
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () {
              context.read<LeadProvider>().reset();
              Navigator.pop(context);
            },
          ),
          actions: [
            TextButton(
              onPressed: _canCreate ? _onCreate : null,
              child: Text(
                t.common_create,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _canCreate ? Colors.blue : Colors.grey,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              /// ===== BASIC INFO =====
              _section(
                child: Column(
                  children: [
                    _field(
                      label: t.project_field_name,
                      child: _input(
                        controller: _nameController,
                        hint: t.project_hint_name,
                        focusNode: _nameFocus,
                        onChanged: (_) => setState(() {}),
                        onEditingComplete: () {
                          FocusScope.of(context).requestFocus(_keyFocus);
                        },
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _field(
                            label: t.project_field_key,
                            child: _input(
                              controller: _keyController,
                              hint: t.project_hint_key,
                              focusNode: _keyFocus,
                              textCapitalization: TextCapitalization.characters,
                              onChanged: (_) {
                                _keyManuallyEdited = true;
                                setState(() {});
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _field(
                            label: t.project_field_type,
                            child: typeProvider.isLoading
                                ? _loadingBox()
                                : _typeSelector(
                                    hint: t.project_select_type,
                                    items: typeProvider.types,
                                    value: _typeValue,
                                    onChanged: (v) =>
                                        setState(() => _typeValue = v),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              /// ===== DEPARTMENT & LEAD =====
              _section(
                child: Row(
                  children: [
                    Expanded(
                      child: _field(
                        label: t.project_field_lead,
                        child: leadProvider.isLoading
                            ? _loadingBox()
                            : _departmentSelector(
                                provider: leadProvider,
                                value: _departmentId,
                                onChanged: (id) {
                                  setState(() {
                                    _departmentId = id;
                                    _leadId = null;
                                  });
                                  leadProvider.filterLeadByDepartment(id);
                                },
                              ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _field(
                        label: '',
                        child: _leadSelector(
                          provider: leadProvider,
                          departmentSelected: _departmentId != null,
                          value: _leadId,
                          onChanged: (id) => setState(() => _leadId = id),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              /// ===== DEPARTMENT & MEMBERS =====
              _section(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// ===== DEPARTMENT =====
                    _field(
                      label: t.project_field_members,
                      child: leadProvider.isLoading
                          ? _loadingBox()
                          : _departmentSelector(
                              provider: leadProvider,
                              value: _departmentMemberId,
                              onChanged: (id) {
                                setState(() {
                                  _departmentMemberId = id;
                                });

                                /// filter members theo department
                                leadProvider.filterMemberByDepartment(id);
                              },
                            ),
                    ),

                    const SizedBox(height: 8),

                    /// ===== MEMBERS =====
                    _field(
                      label: t.project_field_members,
                      child: _memberPicker(context),
                    ),
                  ],
                ),
              ),

              /// ===== STATUS =====
              _section(
                child: _field(
                  label: t.project_field_status,
                  child: statusProvider.isLoading
                      ? _loadingBox()
                      : _statusSelector(
                          hint: t.project_select_status,
                          items: statusProvider.statuses,
                          value: _statusValue,
                          onChanged: (v) => setState(() => _statusValue = v),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleNameChange() {
    if (_keyManuallyEdited) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _keyController.text = '';
      return;
    }

    final key = name
        .replaceAll(RegExp(r'[^a-zA-Z0-9 ]'), '')
        .split(' ')
        .where((e) => e.isNotEmpty)
        .map((e) => e[0])
        .join()
        .toUpperCase();

    _keyController.text = key;
  }

  void _onCreate() async {
    final spaceProvider = context.read<SpaceProvider>();
    final leadProvider = context.read<LeadProvider>();
    final t = AppLocalizations.of(context)!;

    await spaceProvider.create(
      name: _nameController.text.trim(),
      key: _keyController.text.trim(),
      typeId: _typeValue!,
      leadId: _leadId!,
      status: _statusValue!,
      memberIds: leadProvider.selectedMembers.map((e) => e.value).toList(),
    );
    if (!mounted) return;
    if (spaceProvider.createStatus == CreateStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(spaceProvider.errorMessage ?? t.common_unknown_error),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (spaceProvider.createStatus == CreateStatus.success) {
      leadProvider.reset();
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Space created successfully')),
      );
    }
  }

  // ================= UI HELPERS =================

  Widget _loadingBox() => const SizedBox(
    height: 48,
    child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
  );

  Widget _section({required Widget child}) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );

  Widget _field({required String label, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black54,
              ),
              children: _buildLabelSpans(label),
            ),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }

  List<TextSpan> _buildLabelSpans(String label) {
    final parts = label.split('*');

    if (parts.length == 1) {
      return [TextSpan(text: label)];
    }

    return [
      TextSpan(text: parts[0]),
      const TextSpan(
        text: '*',
        style: TextStyle(color: Colors.red),
      ),
      if (parts.length > 1) TextSpan(text: parts[1]),
    ];
  }

  Widget _input({
    required TextEditingController controller,
    required String hint,
    TextCapitalization textCapitalization = TextCapitalization.none,
    ValueChanged<String>? onChanged,
    FocusNode? focusNode,
    VoidCallback? onEditingComplete,
  }) => TextField(
    controller: controller,
    focusNode: focusNode,
    textCapitalization: textCapitalization,
    onChanged: onChanged,
    onEditingComplete: onEditingComplete,
    decoration: InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF7F8FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      isDense: true,
    ),
  );

  // ================= SELECTORS =================

  Widget _typeSelector({
    required String hint,
    required List<TypeEntity> items,
    required ValueChanged<String?> onChanged,
    String? value,
  }) => _bottomSheetSelector<TypeEntity>(
    title: AppLocalizations.of(context)!.project_select_type,
    hint: hint,
    value: value,
    items: items,
    idOf: (e) => e.value,
    labelOf: (e) => e.label,
    onChanged: onChanged,
  );

  Widget _statusSelector({
    required String hint,
    required List<StatusEntity> items,
    required ValueChanged<String?> onChanged,
    String? value,
  }) => _bottomSheetSelector<StatusEntity>(
    title: AppLocalizations.of(context)!.project_select_status,
    hint: hint,
    value: value,
    items: items,
    idOf: (e) => e.value,
    labelOf: (e) => e.label,
    onChanged: onChanged,
  );

  Widget _departmentSelector({
    required LeadProvider provider,
    required ValueChanged<String?> onChanged,
    String? value,
  }) => _bottomSheetSelector<LeadEntity>(
    title: AppLocalizations.of(context)!.project_field_lead,
    hint: AppLocalizations.of(context)!.project_select_department,
    value: value,
    items: provider.departments,
    idOf: (e) => e.departmentId!,
    labelOf: (e) => e.departmentName!,
    onChanged: onChanged,
  );

  Widget _leadSelector({
    required LeadProvider provider,
    required bool departmentSelected,
    required ValueChanged<String?> onChanged,
    String? value,
  }) => _bottomSheetSelector<LeadEntity>(
    title: AppLocalizations.of(context)!.project_select_lead,
    hint: departmentSelected
        ? AppLocalizations.of(context)!.project_select_lead
        : AppLocalizations.of(context)!.project_select_lead,
    value: value,
    disabled: !departmentSelected,
    items: provider.leadsForLead,
    idOf: (e) => e.value,
    labelOf: (e) => e.username,
    onChanged: onChanged,
  );

  Widget _bottomSheetSelector<T>({
    required String title,
    required String hint,
    required List<T> items,
    required String Function(T) idOf,
    required String Function(T) labelOf,
    required ValueChanged<String?> onChanged,
    String? value,
    bool disabled = false,
  }) {
    final selected = items
        .where((e) => idOf(e) == value)
        .map(labelOf)
        .firstOrNull;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: disabled
          ? null
          : () async {
              final String? selectedId = await showModalBottomSheet<String>(
                context: context,
                backgroundColor: Colors.white,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                builder: (_) => _BottomSheetList(
                  title: title,
                  items: items
                      .map((e) => _BottomSheetItem(idOf(e), labelOf(e)))
                      .toList(),
                  selectedId: value,
                ),
              );

              if (selectedId != null) onChanged(selectedId);
            },
      child: _selectorBox(
        text: selected ?? hint,
        disabled: disabled,
        selected: value != null,
      ),
    );
  }

  Widget _selectorBox({
    required String text,
    required bool selected,
    bool disabled = false,
  }) => Container(
    height: 48,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: disabled ? Colors.grey[200] : const Color(0xFFF7F8FA),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: disabled
                  ? Colors.grey
                  : selected
                  ? Colors.black
                  : Colors.grey,
            ),
          ),
        ),
        const Icon(Icons.arrow_drop_down),
      ],
    ),
  );
}

Widget _memberPicker(BuildContext context) {
  final provider = context.watch<LeadProvider>();

  return Wrap(
    spacing: 4,
    runSpacing: 4,
    children: [
      /// ===== SELECTED MEMBERS =====
      ...provider.selectedMembers.map(
        (member) => Chip(
          backgroundColor: Colors.white,
          label: Text(member.username),
          deleteIcon: const Icon(Icons.close, size: 18),
          onDeleted: () => provider.toggleMember(member),
        ),
      ),

      /// ===== ADD MEMBER =====
      ActionChip(
        backgroundColor: Colors.grey[100],
        avatar: const Icon(Icons.add, size: 18),
        label: Text(AppLocalizations.of(context)!.project_add_member),
        onPressed: provider.leadsForLead.isEmpty
            ? null
            : () => _showMemberBottomSheet(context),
      ),
    ],
  );
}

void _showMemberBottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent, // để bo góc đẹp
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.85,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: const _MemberSelectSheet(),
      ),
    ),
  );
}

/// ================= BOTTOM SHEET =================

class _BottomSheetItem {
  final String id;
  final String label;

  _BottomSheetItem(this.id, this.label);
}

class _BottomSheetList extends StatelessWidget {
  final String title;
  final List<_BottomSheetItem> items;
  final String? selectedId;

  const _BottomSheetList({
    required this.title,
    required this.items,
    this.selectedId,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: items.map((e) {
                return ListTile(
                  title: Text(e.label),
                  trailing: selectedId == e.id
                      ? const Icon(Icons.check, color: Colors.blue)
                      : null,
                  onTap: () => Navigator.pop(context, e.id),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberSelectSheet extends StatelessWidget {
  const _MemberSelectSheet();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LeadProvider>();
    final t = AppLocalizations.of(context)!;

    return SafeArea(
      child: Column(
        children: [
          /// ===== DRAG HANDLE =====
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          const SizedBox(height: 12),

          /// ===== HEADER =====
          Text(
            t.project_select_members,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),

          /// ===== MEMBER LIST (GIẢM SÁT TRÊN / DƯỚI) =====
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 0),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 0),
                itemCount: provider.leadsForMember.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, indent: 56),
                itemBuilder: (_, index) {
                  final member = provider.leadsForMember[index];
                  final selected = provider.isSelected(member);

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    leading: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.grey[200],
                      child: Text(
                        member.username[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    title: Text(
                      member.username,
                      style: const TextStyle(fontSize: 14),
                    ),
                    subtitle: member.departmentName != null
                        ? Text(
                            member.departmentName!,
                            style: const TextStyle(fontSize: 12),
                          )
                        : null,
                    trailing: Checkbox(
                      value: selected,
                      activeColor: Colors.grey[700],
                      onChanged: (_) => provider.toggleMember(member),
                    ),
                    onTap: () => provider.toggleMember(member),
                  );
                },
              ),
            ),
          ),

          /// ===== DONE BUTTON (MÀU XÁM, JIRA STYLE) =====
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  foregroundColor: Colors.black87,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  t.common_done,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
