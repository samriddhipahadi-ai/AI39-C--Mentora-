import 'package:flutter/material.dart';

import '../../services/admin_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/admin_logic.dart';

/// Listens to several collections and builds once all of them have arrived.
class AdminData extends StatefulWidget {
  const AdminData({
    super.key,
    required this.collections,
    required this.builder,
  });

  final List<String> collections;
  final Widget Function(BuildContext context, Map<String, List<AdminDoc>> data)
  builder;

  @override
  State<AdminData> createState() => _AdminDataState();
}

class _AdminDataState extends State<AdminData> {
  final _data = <String, List<AdminDoc>>{};
  final _subscriptions = [];
  Object? _error;

  @override
  void initState() {
    super.initState();
    for (final name in widget.collections) {
      _subscriptions.add(
        AdminRepository.instance
            .watch(name)
            .listen(
              (docs) => setState(() => _data[name] = docs),
          onError: (Object e) => setState(() => _error = e),
        ),
      );
    }
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Could not load data. Check your internet and the Firestore rules.'
                '\n\n$_error',
            textAlign: TextAlign.center,
            style: AppText.body,
          ),
        ),
      );
    }
    if (_data.length < widget.collections.length) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.navy),
      );
    }
    return widget.builder(context, _data);
  }
}

/// Runs a database change and shows a message if it fails.
Future<void> adminAction(
    BuildContext context,
    Future<void> Function() action,
    ) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('Could not save the change: $e')),
    );
  }
}

/// A scrolling page with the same padding on every admin screen.
class AdminPage extends StatelessWidget {
  const AdminPage({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
    children: children,
  );
}

class AdminHeading extends StatelessWidget {
  const AdminHeading(this.title, this.subtitle, {super.key});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppText.sectionTitle.copyWith(fontSize: 22)),
        const SizedBox(height: 6),
        Text(subtitle, style: AppText.body),
      ],
    ),
  );
}

/// Two buttons at the top of a screen, e.g. "Requests" and "User List".
class AdminSubTabs extends StatefulWidget {
  const AdminSubTabs({
    super.key,
    required this.labels,
    required this.pages,
    this.index,
    this.onChanged,
  });

  /// Leave both empty to let the widget remember the selected tab itself.
  final int? index;
  final ValueChanged<int>? onChanged;

  final List<String> labels;
  final List<Widget> pages;

  @override
  State<AdminSubTabs> createState() => _AdminSubTabsState();
}

class _AdminSubTabsState extends State<AdminSubTabs> {
  int _own = 0;

  void _select(int i) {
    setState(() => _own = i);
    widget.onChanged?.call(i);
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.index ?? _own;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < widget.labels.length; i++)
                i == selected
                    ? AdminButton(widget.labels[i], onPressed: () {})
                    : AdminButton.light(
                  widget.labels[i],
                  onPressed: () => _select(i),
                ),
            ],
          ),
        ),
        Expanded(
          child: IndexedStack(index: selected, children: widget.pages),
        ),
      ],
    );
  }
}

/// Navy button, or a white one with [AdminButton.light].
class AdminButton extends StatelessWidget {
  const AdminButton(this.label, {super.key, required this.onPressed})
      : light = false;

  const AdminButton.light(this.label, {super.key, required this.onPressed})
      : light = true;

  final String label;
  final VoidCallback? onPressed;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const size = Size(88, 44);
    if (light) {
      return OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: size,
          shape: shape,
          backgroundColor: Colors.white,
          foregroundColor: AppColors.navy,
          side: const BorderSide(color: AppColors.border),
        ),
        onPressed: onPressed,
        child: Text(label, style: AppText.button),
      );
    }
    return FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: size,
        shape: shape,
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFF7A8796),
        disabledForegroundColor: Colors.white,
      ),
      onPressed: onPressed,
      child: Text(label, style: AppText.button),
    );
  }
}

/// Small coloured pill such as "approved" or "pending".
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key, this.color});

  final String status;

  /// Leave empty to pick green or orange from the status.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    const good = ['active', 'approved', 'published', 'forwarded'];
    final color =
        this.color ??
            (good.contains(status) ? AppColors.success : const Color(0xFFB4622A));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status, style: AppText.chip.copyWith(color: color)),
    );
  }
}

/// Square with the person's initials.
class InitialsBox extends StatelessWidget {
  const InitialsBox(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.tint,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      AdminLogic.initials(name),
      style: AppText.bodyDark.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.navy),
          const SizedBox(height: 12),
          Text(label, style: AppText.body),
          const SizedBox(height: 5),
          Text(value, style: AppText.sectionTitle),
          const SizedBox(height: 4),
          Text(caption, style: AppText.body),
        ],
      ),
    );
  }
}