import 'dart:async';

import 'package:firebase_app_installations/firebase_app_installations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../notifications/push_service.dart';
import 'ads_service.dart';

/// Temporary, nearly invisible control on the real-time home screen.
///
/// Tap copies and shows the FCM token, the Firebase installation id, and
/// how long the interstitial cooldown still has to run.
class HomeDebugChip extends StatelessWidget {
  const HomeDebugChip({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: '',
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 16, height: 16),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: Size.zero,
        padding: EdgeInsets.zero,
        foregroundColor: const Color(0x01000000),
        overlayColor: const Color(0x00000000),
      ),
      onPressed: () => unawaited(_open(context)),
      icon: const SizedBox(width: 10, height: 10),
    );
  }

  static Future<void> _open(BuildContext context) async {
    final String cooldown = _cooldown(context);
    final String fcm = await _fcm();
    final String fid = await _fid();
    final String text = 'FCM token:\n$fcm\n\n'
        'Firebase installation id:\n$fid\n\n'
        'Interstitial cooldown:\n$cooldown';
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Ad debug'),
          content: SingleChildScrollView(child: SelectableText(text)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  static Future<String> _fcm() async {
    try {
      return await PushService.instance.currentFcmToken() ?? 'unavailable';
    } catch (e) {
      return 'unavailable ($e)';
    }
  }

  static Future<String> _fid() async {
    try {
      return await FirebaseInstallations.instance.getId();
    } catch (e) {
      return 'unavailable ($e)';
    }
  }

  static String _cooldown(BuildContext context) {
    try {
      final AdsService ads = context.read<AdsService>();
      final int left = ads.interstitialCooldownRemainingSec;
      final int gapMs = ads.interstitialCooldown.inMilliseconds;
      if (left <= 0) {
        return 'ready (interstitial_cooldown_ms=$gapMs)';
      }
      return '${left}s left (interstitial_cooldown_ms=$gapMs)';
    } catch (e) {
      return 'unavailable ($e)';
    }
  }
}
