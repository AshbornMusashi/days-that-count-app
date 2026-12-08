import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/date_helpers.dart';
import '../core/theme.dart';
import '../models/birthday.dart';
import '../services/birthday_store.dart';
import '../services/link_service.dart';
import '../widgets/common_widgets.dart';

// ADD TAB (manual or request link)

class AddScreen extends StatelessWidget {
  const AddScreen({super.key});

  void _showLinkSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const LinkSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add a birthday')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const Text(
            'How would you like to add it?',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          _OptionCard(
            icon: Icons.edit_calendar_rounded,
            title: 'Add manually',
            subtitle: 'Type in a name and date yourself.',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AddBirthdayScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _OptionCard(
            icon: Icons.link_rounded,
            title: 'Request via link',
            subtitle: 'Send a link. They fill in their own birthday.',
            onTap: () => _showLinkSheet(context),
          ),
        ],
      ),
    );
  }
}

class LinkSheet extends StatefulWidget {
  const LinkSheet({super.key});

  @override
  State<LinkSheet> createState() => _LinkSheetState();
}

class _LinkSheetState extends State<LinkSheet> {
  String? _token;
  String? _url;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final token = await LinkService.getOrCreateActiveToken();
      if (!mounted) return;
      setState(() {
        _token = token;
        _url = LinkService.urlFor(token);
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error =
            "Couldn't create your link. Check your connection and try again.";
      });
    }
  }

  Future<void> _turnOff() async {
    final token = _token;
    if (token == null) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      await LinkService.deactivate(token);
      nav.pop();
      messenger.showSnackBar(
        const SnackBar(
            content: Text('Link turned off. A new one is made next time.')),
      );
    } catch (_) {
      if (mounted) setState(() => _busy = false);
      messenger.showSnackBar(
        const SnackBar(
            content: Text("Couldn't turn it off. Please try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = _url;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your sharing link',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Send this to friends or family. They enter their name and birthday, '
            'and it appears in your list automatically. They can\'t see anything else.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 18),
          if (_error != null) ...[
            Text(_error!, style: const TextStyle(color: AppColors.error)),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                setState(() => _error = null);
                _load();
              },
              child: const Text('Try again'),
            ),
          ] else if (url == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: SelectableText(
                url,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: url));
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text('Link copied. Paste it into WhatsApp or SMS.')),
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 20),
              label: const Text('Copy link'),
            ),
            const SizedBox(height: 6),
            Center(
              child: TextButton(
                onPressed: _busy ? null : _turnOff,
                child: const Text(
                  'Turn off this link',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppColors.primary, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.textSecondary),
        ],
      ),
    );
  }
}

// ADD / EDIT FORM (name, month + day, notes)

class AddBirthdayScreen extends StatefulWidget {
  const AddBirthdayScreen({super.key, this.existing});
  final Birthday? existing;

  @override
  State<AddBirthdayScreen> createState() => _AddBirthdayScreenState();
}

class _AddBirthdayScreenState extends State<AddBirthdayScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _notes;
  int? _month;
  int? _day;
  String? _dateError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    if (e != null) {
      _month = e.month;
      _day = e.day;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final formOk = _formKey.currentState!.validate();
    setState(() {
      _dateError = (_month == null || _day == null)
          ? 'Please choose a month and day'
          : null;
    });
    if (!formOk || _month == null || _day == null) return;

    final name = _name.text.trim();
    final existing = widget.existing;
    if (store.exists(name, _day!, _month!, ignoreId: existing?.id)) {
      setState(() => _dateError = 'You already saved $name with this date');
      return;
    }

    final notes = _notes.text.trim();
    final b = Birthday(
      id: existing?.id ?? '',
      name: name,
      day: _day!,
      month: _month!,
      notes: notes.isEmpty ? null : notes,
    );

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      final op = existing == null ? store.add(b) : store.update(b);
      await op.timeout(const Duration(seconds: 10));
      nav.pop();
      messenger.showSnackBar(
        SnackBar(
            content: Text(existing == null ? '$name added' : 'Changes saved')),
      );
    } on TimeoutException {
      nav.pop();
      messenger.showSnackBar(
        const SnackBar(
            content: Text("Saved. It will sync when you're back online.")),
      );
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't save. Please try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    final maxDay = _month == null ? 31 : daysInMonth[_month! - 1];

    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit birthday' : 'New birthday')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Center(
                child: GestureDetector(
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Photo upload arrives with the backend'),
                    ),
                  ),
                  child: Stack(
                    children: [
                      AnimatedBuilder(
                        animation: _name,
                        builder: (_, __) => Avatar(name: _name.text, size: 96),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const FieldLabel('Name'),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration:
                    const InputDecoration(hintText: 'e.g. Nomsa Dlamini'),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return 'Please enter a name';
                  if (t.length > 80) return 'Name is too long';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const FieldLabel('Birthday'),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: InputDecorator(
                      isEmpty: _month == null,
                      decoration: const InputDecoration(
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _month,
                          isExpanded: true,
                          hint: const Text('Month'),
                          dropdownColor: Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          items: List.generate(
                            12,
                            (i) => DropdownMenuItem<int>(
                              value: i + 1,
                              child: Text(monthNames[i]),
                            ),
                          ),
                          onChanged: (v) => setState(() {
                            _month = v;
                            _dateError = null;
                            if (v != null &&
                                _day != null &&
                                _day! > daysInMonth[v - 1]) {
                              _day = null;
                            }
                          }),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: InputDecorator(
                      isEmpty: _day == null,
                      decoration: const InputDecoration(
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _day,
                          isExpanded: true,
                          hint: const Text('Day'),
                          dropdownColor: Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          items: List.generate(
                            maxDay,
                            (i) => DropdownMenuItem<int>(
                              value: i + 1,
                              child: Text('${i + 1}'),
                            ),
                          ),
                          onChanged: (v) => setState(() {
                            _day = v;
                            _dateError = null;
                          }),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_dateError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 4),
                  child: Text(
                    _dateError!,
                    style:
                        const TextStyle(color: AppColors.error, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 20),
              const FieldLabel('Notes (optional)'),
              TextFormField(
                controller: _notes,
                maxLines: 3,
                maxLength: 500,
                decoration: const InputDecoration(
                  hintText: 'Gift ideas, favourite cake...',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(editing ? 'Save changes' : 'Save birthday'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
