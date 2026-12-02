/// The four levels a teacher can teach and a student can be in.
class AcademicLevels {
  static const all = ['Grade 10', 'Grade 11', 'Grade 12', 'Bachelor'];

  /// Turns a student's class level into one of the four levels above.
  /// AS Level counts as Grade 11 and A2 Level counts as Grade 12.
  static String fromClassLevel(String classLevel) {
    switch (classLevel) {
      case 'AS Level':
        return 'Grade 11';
      case 'A2 Level':
        return 'Grade 12';
      default:
        return classLevel;
    }
  }
}