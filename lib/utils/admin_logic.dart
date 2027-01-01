import '../services/admin_repository.dart';

/// Small rules used by the admin screens. No widgets here, so easy to test.
class AdminLogic {
  static List<AdminDoc> withRole(List<AdminDoc> users, String role) =>
      users.where((u) => u.text('role') == role).toList();

  /// A teacher nobody has reviewed yet counts as pending.
  static String approval(AdminDoc doc) => doc.text('approvalStatus', 'pending');

  /// A student is active unless Admin suspended the account.
  static String account(AdminDoc user) => user.text('accountStatus', 'active');

  static List<AdminDoc> pendingApproval(List<AdminDoc> docs) =>
      docs.where((d) => approval(d) == 'pending').toList();

  static List<AdminDoc> pendingEnrolments(List<AdminDoc> enrolments) =>
      enrolments
          .where((e) => e.text('status', 'pending') == 'pending')
          .toList();

  /// Search by name or email, ignoring capital letters.
  static List<AdminDoc> search(List<AdminDoc> users, String query) {
    final q = query.trim().toLowerCase();
    return users
        .where(
          (u) =>
          '${u.text('name')} ${u.text('email')}'.toLowerCase().contains(q),
    )
        .toList();
  }

  /// "Parbati Duwadi" -> "PD", "sita" -> "S".
  static String initials(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (words.isEmpty) return '?';
    return words.take(2).map((w) => w[0].toUpperCase()).join();
  }

  /// 1500 -> "Rs. 1,500".
  static String rupees(int amount) {
    final digits = amount.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
          (m) => '${m[1]},',
    );
    return 'Rs. $digits';
  }
}