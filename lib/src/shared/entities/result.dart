class Result<T> {
  final bool success;
  final String? error;
  final T? data;

  const Result._({
    required this.success,
    this.error,
    this.data,
  });

  factory Result.success(T data) {
    return Result._(
      success: true,
      data: data,
    );
  }

  factory Result.failure(String error) {
    return Result._(
      success: false,
      error: error,
    );
  }

  bool get isSuccess => success;
  bool get isFailure => !success;
}
