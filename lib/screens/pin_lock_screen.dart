import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class PinLockScreen extends StatefulWidget {
  final bool isRegistration; // true if setting a new PIN
  const PinLockScreen({super.key, this.isRegistration = false});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final TextEditingController pinCtrl = TextEditingController();
  final settingsBox = Hive.box('settingsBox');

  void submitPin() {
    final pin = pinCtrl.text.trim();

    if (pin.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("PIN must be 4 digits")),
      );
      return;
    }

    if (widget.isRegistration) {
      // Register new PIN
      settingsBox.put('pin', pin);
      Navigator.pop(context, true); // Registration successful
    } else {
      // Verify existing PIN
      final savedPin = settingsBox.get('pin');
      if (pin == savedPin) {
        Navigator.pop(context, true); // Verified
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Incorrect PIN")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Image.asset("assets/icons/backicon.png", width: 24, height: 24),
          onPressed: () => Navigator.pop(context, false),
        ),
        title: Text(widget.isRegistration ? "Set 4-digit PIN" : "Enter PIN"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              "assets/icons/lock.png",
              width: 80,
              height: 80,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: pinCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: const InputDecoration(
                labelText: "Enter 4-digit PIN",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: submitPin,
              child: Text(widget.isRegistration ? "Set PIN" : "Unlock"),
            ),
          ],
        ),
      ),
    );
  }
}
