import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class ReferADriverViewModel extends ViewModel {
  final String referralCode = 'DRIVE-DANIEL';

  final List<String> howItWorksSteps = const [
    'Share your referral code',
    'Friend signs up as a driver',
    'You both earn when they hit 20 trips',
  ];

  Future<void> copyCode(BuildContext context) async {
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
    await Clipboard.setData(
      ClipboardData(
        text:
            'Join XLIV GO Driver using my code $referralCode and earn ₹1,000 after 20 trips!',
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
