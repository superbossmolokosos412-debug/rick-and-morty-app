final class RequestCancelledException implements Exception {
  const RequestCancelledException([this.reason]);

  final String? reason;

  @override
  String toString() => 'RequestCancelledException(${reason ?? 'cancelled'})';
}
