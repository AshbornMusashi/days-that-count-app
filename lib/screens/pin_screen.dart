import 'package:flutter/material.dart';
import '../services/pin_service.dart';

class PinScreen extends StatefulWidget {
  final VoidCallback onUnlocked;

  const PinScreen({super.key, required this.onUnlocked});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  final PinService _pinService = PinService();

  String _entered = '';
  String? _firstPin; // used only while creating a new PIN
  bool _hasPin = false;
  bool _loading = true;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final has = await _pinService.hasPin();
    if (!mounted) return;
    setState(() {
      _hasPin = has;
      _loading = false;
    });
  }

  String get _title {
    if (_hasPin) return 'Enter your PIN';
    if (_firstPin == null) return 'Create a 4-digit PIN';
    return 'Confirm your PIN';
  }

  void _onDigit(String digit) {
    if (_entered.length >= 4) return;
    setState(() {
      _entered += digit;
      _message = '';
    });
    if (_entered.length == 4) _onComplete();
  }

  void _onDelete() {
    if (_entered.isEmpty) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  Future<void> _onComplete() async {
    if (_hasPin) {
      // Unlock mode: check the PIN
      final ok = await _pinService.checkPin(_entered);
      if (!mounted) return;
      if (ok) {
        widget.onUnlocked();
      } else {
        setState(() {
          _entered = '';
          _message = 'Wrong PIN, try again';
        });
      }
    } else if (_firstPin == null) {
      // Create mode, first entry
      setState(() {
        _firstPin = _entered;
        _entered = '';
      });
    } else if (_firstPin == _entered) {
      // Create mode, confirmation matches
      await _pinService.savePin(_entered);
      if (!mounted) return;
      widget.onUnlocked();
    } else {
      // Create mode, confirmation does not match
      setState(() {
        _firstPin = null;
        _entered = '';
        _message = 'PINs did not match, start again';
      });
    }
  }

  Widget _dot(bool filled) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? Colors.blue.shade700 : Colors.transparent,
        border: Border.all(color: Colors.blue.shade700, width: 2),
      ),
    );
  }

  Widget _key(String label, {VoidCallback? onTap, IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: SizedBox(
        width: 72,
        height: 72,
        child: TextButton(
          style: TextButton.styleFrom(
            shape: const CircleBorder(),
            backgroundColor: onTap == null ? null : Colors.blue.shade50,
          ),
          onPressed: onTap,
          child: icon != null
              ? Icon(icon, color: Colors.blue.shade700)
              : Text(
                  label,
                  style: TextStyle(fontSize: 26, color: Colors.blue.shade900),
                ),
        ),
      ),
    );
  }

  Widget _row(List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: digits.map((d) => _key(d, onTap: () => _onDigit(d))).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, size: 48, color: Colors.blue.shade700),
              const SizedBox(height: 16),
              Text(
                _title,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade900,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) => _dot(i < _entered.length)),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 24,
                child:
                    Text(_message, style: const TextStyle(color: Colors.red)),
              ),
              const SizedBox(height: 12),
              _row(['1', '2', '3']),
              _row(['4', '5', '6']),
              _row(['7', '8', '9']),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _key('', onTap: null),
                  _key('0', onTap: () => _onDigit('0')),
                  _key('', onTap: _onDelete, icon: Icons.backspace_outlined),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
