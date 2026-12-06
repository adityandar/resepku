sealed class FormSubmissionEvent {}

class FormStillInvalid implements FormSubmissionEvent {
  const FormStillInvalid();
}

class SubmissionFailed implements FormSubmissionEvent {
  final String message;
  const SubmissionFailed(this.message);
}

class SubmissionSuccess implements FormSubmissionEvent {
  const SubmissionSuccess();
}
