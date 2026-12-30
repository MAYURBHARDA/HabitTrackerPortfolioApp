import 'package:habit_tracker_portfolio_app/core/error/app_failure.dart';

sealed class AppResult<T> {
  const AppResult();
}

final class Ok<T> extends AppResult<T> {
  final T value;
  const Ok(this.value);
}

final class Err<T> extends AppResult<T> {
  final AppFailure failure;
  const Err(this.failure);
}
