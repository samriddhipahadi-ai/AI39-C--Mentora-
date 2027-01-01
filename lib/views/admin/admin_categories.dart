import 'package:flutter/material.dart';

import '../../services/admin_repository.dart';
import '../widgets/empty_state.dart';
import 'admin_widgets.dart';

/// Add and remove subject categories.
class AdminCategories extends StatefulWidget {
  const AdminCategories({super.key});

  @override
  State<AdminCategories> createState() => _AdminCategoriesState();
}

class _AdminCategoriesState extends State<AdminCategories> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _add(List<AdminDoc> existing) {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final taken = existing.any(
          (c) => c.text('name').toLowerCase() == name.toLowerCase(),
    );
    if (taken) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"$name" is already in the list.')),
      );
      return;
    }
    _name.clear();
    adminAction(
      context,
          () => AdminRepository.instance.add('categories', {'name': name}),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminData(
      collections: const ['categories'],
      builder: (context, data) {
        final categories = data['categories']!;
        return AdminPage(
          children: [
            const AdminHeading(
              'Subjects',
              'Categories that classes are grouped under.',
            ),
            TextField(
              controller: _name,
              decoration: const InputDecoration(hintText: 'New subject'),
              onSubmitted: (_) => _add(categories),
            ),
            const SizedBox(height: 8),
            AdminButton('Add subject', onPressed: () => _add(categories)),
            const SizedBox(height: 16),
            if (categories.isEmpty)
              const EmptyState(
                title: 'No subjects yet',
                message: 'Add the first one above.',
              ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in categories)
                  InputChip(
                    label: Text(c.text('name')),
                    onDeleted: () => adminAction(
                      context,
                          () => AdminRepository.instance.delete('categories', c.id),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}