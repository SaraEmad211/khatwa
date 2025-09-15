enum Status { success, error, empty }

class DialogResult {
  final String title;
  final String message;
  final Status status;

  DialogResult({required this.title,required this.message, required this.status});
}