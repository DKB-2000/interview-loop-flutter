import 'package:flutter/foundation.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../utils/command.dart';

/// View model for 15 회원 탈퇴. On success, or when the session ends, the
/// session state changes and the app replaces this screen.
class DeleteAccountViewModel extends ChangeNotifier {
  DeleteAccountViewModel({required this._authRepository}) {
    delete = Command0(_authRepository.deleteAccount);
  }

  final AuthRepository _authRepository;

  late final Command0<void> delete;

  bool _agreed = false;

  /// The account's email, or `null` when unknown.
  late final String? email = _authRepository.savedEmail;

  /// Whether the confirmation is checked.
  bool get agreed => _agreed;

  bool get deleting => delete.running;

  bool get canDelete => _agreed && !deleting;

  void setAgreed({required bool agreed}) {
    if (deleting) return;
    _agreed = agreed;
    notifyListeners();
  }

  @override
  void dispose() {
    delete.dispose();
    super.dispose();
  }
}
