class Validators {
  static bool validaEmail(String email) {
    final pattern = RegExp(r'^.+@.+\..+$');
    return pattern.hasMatch(email);
  }
}
