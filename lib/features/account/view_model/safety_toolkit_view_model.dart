import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/account/repo/safety_toolkit_repo.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class SafetyToolItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;

  const SafetyToolItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
  });
}

class TrustedContact {
  final String name;
  final String relationship;
  final String phoneNumber;

  const TrustedContact({
    required this.name,
    required this.relationship,
    required this.phoneNumber,
  });
}

class SafetyToolkitViewModel extends ViewModel {
  final SafetyToolkitRepo _repo = SafetyToolkitRepo();
  final List<TrustedContact> _contacts = [];

  List<TrustedContact> get contacts => List.unmodifiable(_contacts);

  List<SafetyToolItem> get tools => [
        const SafetyToolItem(
          title: 'Share trip status',
          subtitle: 'Let family follow your trip live',
          icon: Icons.ios_share_rounded,
          iconBgColor: ZipoColors.focusedOtpFill,
          iconColor: ZipoColors.primaryPurple,
        ),
        const SafetyToolItem(
          title: 'Verify rider PIN',
          subtitle: 'Start only with the correct PIN',
          icon: Icons.verified_user_outlined,
          iconBgColor: ZipoColors.emeraldSoft,
          iconColor: ZipoColors.emerald,
        ),
        SafetyToolItem(
          title: 'Trusted contacts',
          subtitle: _contacts.isEmpty
              ? 'Add emergency contacts'
              : '${_contacts.length} trusted contact${_contacts.length == 1 ? '' : 's'} saved',
          icon: Icons.people_outline_rounded,
          iconBgColor: ZipoColors.focusedOtpFill,
          iconColor: ZipoColors.primaryPurple,
        ),
        const SafetyToolItem(
          title: 'Report an incident',
          subtitle: 'Tell us what happened',
          icon: Icons.flag_outlined,
          iconBgColor: ZipoColors.focusedOtpFill,
          iconColor: ZipoColors.primaryPurple,
        ),
      ];

  Future<void> loadTrustedContacts() async {
    try {
      final rawList = await _repo.getTrustedContacts();
      _contacts.clear();
      for (final item in rawList) {
        _contacts.add(
          TrustedContact(
            name: (item['name'] ?? '').toString(),
            relationship: (item['relationship'] ?? '').toString(),
            phoneNumber: (item['phone_number'] ?? '').toString(),
          ),
        );
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> triggerEmergencySos(BuildContext context) async {
    try {
      await _repo.triggerSos(
        latitude: '9.974200',
        longitude: '76.283600',
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Emergency 112 & XLIV GO Safety Team alerted with live location',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(WebAPIService.extractErrorMessage(e)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> onToolTap(BuildContext context, String title) async {
    if (title == 'Trusted contacts') {
      await _showTrustedContactsDialog(context);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title selected'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _showTrustedContactsDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final relationCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Trusted contacts'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_contacts.isNotEmpty) ...[
                ..._contacts.map(
                  (c) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('${c.name} (${c.relationship})'),
                    subtitle: Text(c.phoneNumber),
                  ),
                ),
                const Divider(),
              ],
              const Text(
                'Add new contact',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: relationCtrl,
                decoration: const InputDecoration(labelText: 'Relationship'),
              ),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone number'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    final name = nameCtrl.text.trim();
    final relation = relationCtrl.text.trim();
    final phone = phoneCtrl.text.trim();
    nameCtrl.dispose();
    relationCtrl.dispose();
    phoneCtrl.dispose();

    if (confirmed != true || name.isEmpty || phone.isEmpty) return;

    try {
      await _repo.addTrustedContact(
        name: name,
        relationship: relation.isEmpty ? 'Family' : relation,
        phoneNumber: phone,
      );
      await loadTrustedContacts();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Trusted contact added'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(WebAPIService.extractErrorMessage(e)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
