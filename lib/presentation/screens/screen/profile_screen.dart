import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../generated/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: Text(
          t.settings_title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),

          /// ===== ACCOUNT SECTION =====
          _section(
            title: t.settings_section_account,
            children: [
              _item(
                icon: Icons.lock_outline,
                title: t.settings_change_password,
                onTap: () {
                  Navigator.pushReplacementNamed(context, '/changePassword');
                },
              ),
            ],
          ),

          const SizedBox(height: 12),

          /// ===== SYSTEM SECTION =====
          _section(
            title: t.settings_section_system,
            children: [
              _item(
                icon: Icons.language,
                title: t.language,
                onTap: () => _showLanguagePicker(context),
              ),
              const Divider(indent: 20, endIndent: 20),
              _item(
                icon: Icons.logout,
                title: t.settings_logout,
                color: Colors.red,
                onTap: () async {
                  final authProvider = context.read<AuthProvider>();
                  await authProvider.logout();

                  if (!context.mounted) return;
                  Navigator.of(
                    context,
                    rootNavigator: true,
                  ).pushNamedAndRemoveUntil('/login', (_) => false);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showLanguagePicker(BuildContext context) {
    final langProvider = context.read<LanguageProvider>();
    final t = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text(
              t.settings_select_language,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),

            _langItem(
              context,
              title: t.language_english,
              locale: const Locale('en'),
              current: langProvider.locale,
            ),
            _langItem(
              context,
              title: t.language_vietnamese,
              locale: const Locale('vi'),
              current: langProvider.locale,
            ),
            _langItem(
              context,
              title: t.language_chinese_simplified,
              locale: const Locale('zh', 'CN'),
              current: langProvider.locale,
            ),
            _langItem(
              context,
              title: t.language_chinese_traditional,
              locale: const Locale('zh', 'TW'),
              current: langProvider.locale,
            ),

            const SizedBox(height: 12),
          ],
        );
      },
    );
  }

  Widget _section({required String title, required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _item({
    required IconData icon,
    required String title,
    Color color = Colors.black87,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color)),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _langItem(
    BuildContext context, {
    required String title,
    required Locale locale,
    required Locale current,
  }) {
    final isSelected =
        locale.languageCode == current.languageCode &&
        locale.countryCode == current.countryCode;

    return ListTile(
      title: Text(title),
      trailing: isSelected ? const Icon(Icons.check, color: Colors.blue) : null,
      onTap: () {
        context.read<LanguageProvider>().change(locale);
        Navigator.pop(context);
      },
    );
  }
}
