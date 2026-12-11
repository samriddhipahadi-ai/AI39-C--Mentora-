import 'package:flutter/foundation.dart';

/// A tiny signal that means "the classes changed, please reload".
/// The Create page sends it after saving a class, the class list sends it
/// after an edit or delete, and the home dashboard and class list listen to it.
class ClassChanges {
  static final ValueNotifier<int> version = ValueNotifier<int>(0);

  static void notify() => version.value++;
}