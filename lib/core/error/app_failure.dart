sealed class AppFailure implements Exception {
  final String message;
  const AppFailure(this.message);
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure([super.message = "No Connection or server error"]);
}

final class CacheFailure extends AppFailure {
  const CacheFailure([super.message = "Local Storage Error"]);
}
