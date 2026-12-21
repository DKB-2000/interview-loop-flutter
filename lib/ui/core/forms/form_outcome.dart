/// What a create/edit form reports when it closes. Cancelling returns
/// `null` instead.
sealed class FormOutcome<T> {
  const FormOutcome();
}

/// The form saved [value] (the server's response).
final class FormSaved<T> extends FormOutcome<T> {
  const FormSaved(this.value);

  final T value;
}

/// The record was deleted from the form.
final class FormDeleted<T> extends FormOutcome<T> {
  const FormDeleted();
}

/// The record (or its parent) no longer exists (404). The caller should
/// reload.
final class FormTargetMissing<T> extends FormOutcome<T> {
  const FormTargetMissing();
}
