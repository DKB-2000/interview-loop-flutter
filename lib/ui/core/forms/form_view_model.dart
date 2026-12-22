import 'package:flutter/foundation.dart';

import '../../../domain/models/app_exception.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// A form field that may receive server validation messages.
abstract interface class FormFieldKey {
  /// The request body field name used in ProblemDetail `errors`, or `null`
  /// when the field has no own server field (e.g. the time half of a
  /// date-time).
  String? get apiName;
}

/// Why a field is invalid. Views turn this into Korean copy.
sealed class FieldIssue {
  const FieldIssue();
}

/// A required value is missing.
final class RequiredIssue extends FieldIssue {
  const RequiredIssue();
}

/// The text is longer than [max] (UTF-16 code units, like Java's
/// `String.length()` used by `@Size`).
final class TooLongIssue extends FieldIssue {
  const TooLongIssue(this.max);

  final int max;
}

/// A number is below [min].
final class TooSmallIssue extends FieldIssue {
  const TooSmallIssue(this.min);

  final int min;
}

/// The value has the wrong format (e.g. not a usable link).
final class InvalidFormatIssue extends FieldIssue {
  const InvalidFormatIssue();
}

/// The chosen value no longer exists on the server (e.g. a deleted
/// category).
final class MissingReferenceIssue extends FieldIssue {
  const MissingReferenceIssue();
}

/// A message from the server's 400 ProblemDetail `errors`, shown verbatim.
final class ServerIssue extends FieldIssue {
  const ServerIssue(this.message);

  final String message;
}

/// Why the last save did not succeed.
enum FormSubmitError {
  /// Client validation failed or the server returned field errors; the
  /// fields show them.
  invalidInput,

  /// The record (or its parent) no longer exists (404).
  notFound,

  /// Anything else (network, 5xx, 400 without known field errors). The form
  /// shows a banner.
  failed,
}

/// Shared state and save flow for create/edit forms (06, 08, 10).
///
/// Subclasses hold the field values, implement [validate], [isDirty] and
/// [submit]. Client errors appear after the first save attempt and then
/// update live; a server message for a field is cleared when that field
/// changes.
abstract class FormViewModel<F extends FormFieldKey, T> extends ChangeNotifier {
  FormViewModel() {
    save = Command0(_save);
  }

  /// Validates, then calls [submit]. Ends with `Ok` only when saved.
  late final Command0<T> save;

  bool _submitted = false;
  Map<String, String> _serverErrors = const {};
  List<String> _unmappedServerMessages = const [];
  FormSubmitError? _submitError;
  bool _saved = false;
  bool _disposed = false;

  /// Fields in display order (the first one with an issue gets focus).
  @protected
  List<F> get fields;

  /// Client-side check of one field, or `null` when valid.
  @protected
  FieldIssue? validate(F field);

  /// Sends the valid form to the repository.
  @protected
  Future<Result<T>> submit();

  /// Whether the user changed anything since the form opened.
  bool get isDirty;

  /// Whether this form edits an existing record.
  bool get isEdit;

  /// Whether a save is running.
  bool get saving => save.running;

  /// Whether the form was saved (closing no longer needs a confirmation).
  bool get saved => _saved;

  /// Whether the 저장 action is available. Edit forms need a change first;
  /// create forms stay enabled so a tap can reveal missing fields.
  bool get canSave => !saving && (!isEdit || isDirty);

  /// Whether leaving should ask before discarding changes.
  bool get needsDiscardConfirmation => isDirty && !_saved;

  /// Why the last save failed, or `null`.
  FormSubmitError? get submitError => _submitError;

  /// Server 400 messages that do not belong to a visible field (shown in the
  /// banner).
  List<String> get unmappedServerMessages => _unmappedServerMessages;

  /// The issue to show under [field], or `null`.
  FieldIssue? issueFor(F field) {
    final apiName = field.apiName;
    if (apiName != null) {
      if (_serverErrors[apiName] case final message?) {
        return ServerIssue(message);
      }
    }
    return _submitted ? validate(field) : null;
  }

  /// How many items show an issue (for the "확인이 필요한 항목이 {n}개
  /// 있어요." SnackBar). Forms whose fields form one item (date + time)
  /// override this.
  int get issueCount => fields.where((f) => issueFor(f) != null).length;

  /// The first field (in display order) that shows an issue.
  F? get firstFieldWithIssue {
    for (final field in fields) {
      if (issueFor(field) != null) return field;
    }
    return null;
  }

  /// Call after a field value changes.
  @protected
  void fieldChanged(F field) {
    final apiName = field.apiName;
    if (apiName != null && _serverErrors.containsKey(apiName)) {
      _serverErrors = Map.of(_serverErrors)..remove(apiName);
    }
    notify();
  }

  /// Hides the form-level banner (e.g. after another action fails).
  @protected
  void setSubmitError(FormSubmitError? error) {
    _submitError = error;
    _unmappedServerMessages = const [];
    notify();
  }

  /// Marks the form as finished (saved or deleted).
  @protected
  void markSaved() => _saved = true;

  Future<Result<T>> _save() async {
    _submitted = true;
    _serverErrors = const {};
    _unmappedServerMessages = const [];
    _submitError = null;
    if (fields.any((field) => validate(field) != null)) {
      _submitError = FormSubmitError.invalidInput;
      notify();
      return const Result.error(ValidationException());
    }
    notify();

    final result = await submit();
    switch (result) {
      case Ok():
        _saved = true;
      case Error(error: ValidationException(:final fieldErrors)):
        final known = {for (final field in fields) ?field.apiName};
        _serverErrors = {
          for (final entry in fieldErrors.entries)
            if (known.contains(entry.key)) entry.key: entry.value,
        };
        _unmappedServerMessages = [
          for (final entry in fieldErrors.entries)
            if (!known.contains(entry.key)) entry.value,
        ];
        _submitError = _serverErrors.isEmpty
            ? FormSubmitError.failed
            : FormSubmitError.invalidInput;
      case Error(error: NotFoundException()):
        _submitError = FormSubmitError.notFound;
      case Error():
        _submitError = FormSubmitError.failed;
    }
    notify();
    return result;
  }

  /// Notifies listeners unless disposed (a save may finish after close).
  @protected
  void notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    save.dispose();
    super.dispose();
  }
}

/// Validates a required text: blank → [RequiredIssue], longer than [max]
/// (after trimming) → [TooLongIssue].
FieldIssue? validateText(String value, {required bool required, int? max}) {
  final trimmed = value.trim();
  if (required && trimmed.isEmpty) return const RequiredIssue();
  if (max != null && trimmed.length > max) return TooLongIssue(max);
  return null;
}
