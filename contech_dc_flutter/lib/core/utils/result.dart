import '../error/failures.dart';

class Result<T> {
  final T? data;
  final Failure? failure;
  final bool isSuccess;

  const Result._({this.data, this.failure, required this.isSuccess});

  factory Result.success(T data) => Result._(data: data, isSuccess: true);
  factory Result.error(Failure failure) => Result._(failure: failure, isSuccess: false);

  R fold<R>({
    required R Function(Failure failure) onError,
    required R Function(T data) onSuccess,
  }) {
    if (isSuccess && data != null) {
      return onSuccess(data as T);
    } else {
      return onError(failure ?? const ServerFailure('Unknown error occurred'));
    }
  }
}
