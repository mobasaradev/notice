/// Failures the UI is allowed to know about. The data layer maps every
/// low-level error (Dio, JSON, ...) into one of these, so no raw error
/// text can ever reach the screen.
sealed class Failure implements Exception {
  const Failure();
}

final class NetworkFailure extends Failure {
  const NetworkFailure();
}

final class ServerFailure extends Failure {
  const ServerFailure();
}

final class UnknownFailure extends Failure {
  const UnknownFailure();
}
