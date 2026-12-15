import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uber_type_driver/features/account/repo/refer_a_driver_repo.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class ReferADriverViewModel extends ViewModel {
  final ReferADriverRepo _repo = ReferADriverRepo();

  String referralCode = '';

  final List<String> howItWorksSteps = const [
    'Share your referral code',
    'Friend signs up as a driver',
    'You both earn when they complete required trips',
  ];

  Future<void> loadReferral() async {
    try {
      final data = await _repo.getReferralInfo();
      final code =
          data['referral_code'] ?? data['code'] ?? data['my_referral_code'];
      if (code != null && code.toString().trim().isNotEmpty) {
        referralCode = code.toString().trim();
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> copyCode(BuildContext context) async {
    if (referralCode.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Referral code is not available yet'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    await Clipboard.setData(ClipboardData(text: referralCode));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Referral code $referralCode copied'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> shareReferralLink(BuildContext context) async {
    if (referralCode.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Referral code is not available yet'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    await Clipboard.setData(
      ClipboardData(
        text: 'Join XLIV GO Driver using my code $referralCode!',
      ),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Referral link copied — ready to share!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
