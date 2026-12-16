import 'dart:math';
import 'package:flutter/material.dart';
import 'app_scope.dart';

Future<bool> verifyParentLock(BuildContext context) async {
  final settings = AppScope.of(context).settingsService.settings;
  if (!settings.parentLockEnabled) return true;

  final hasCustomPin = settings.parentPin.trim().isNotEmpty;
  final rng = Random();
  final a = rng.nextInt(7) + 4; // 4..10
  final b = rng.nextInt(5) + 3; // 3..7
  final c = rng.nextInt(9) + 2; // 2..10
  final expectedAnswer = hasCustomPin ? settings.parentPin : '${a * b + c}';

  final controller = TextEditingController();
  String? errorText;

  final unlocked = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            title: Row(
              children: [
                const Text('🔐 ', style: TextStyle(fontSize: 24)),
                Expanded(
                  child: Text(
                    'অভিভাবক সুরক্ষা (Parent Lock)',
                    style: settings.displayStyle(size: 17),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasCustomPin
                      ? 'এডিট, ডিলিট বা সেটিংসে প্রবেশ করতে আপনার পিন কোড দিন:'
                      : 'ভুলবশত কিছু মুছে যাওয়া ঠেকাতে নিচের সহজ হিসাবটি দিন:',
                  style: settings.bodyStyle(size: 14),
                ),
                const SizedBox(height: 12),
                if (!hasCustomPin)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: settings.palette.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        '($a × $b) + $c = ?',
                        style: settings.displayStyle(
                          size: 22,
                          color: settings.palette.primary,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  obscureText: hasCustomPin,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: hasCustomPin ? 'পিন কোড লিখুন' : 'উত্তর লিখুন',
                    errorText: errorText,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('বাতিল'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: settings.palette.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  if (controller.text.trim() == expectedAnswer) {
                    Navigator.pop(ctx, true);
                  } else {
                    setState(() {
                      errorText = 'সঠিক হয়নি, আবার চেষ্টা করুন!';
                    });
                  }
                },
                child: const Text('খুলুন'),
              ),
            ],
          );
        },
      );
    },
  );

  return unlocked ?? false;
}
