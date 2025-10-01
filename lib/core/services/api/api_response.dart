class ApiResponse<T> {
  final T? data;
  final String? error;
  final bool hasError;
  final int? statusCode;

  const ApiResponse({
    this.data,
    this.error,
    this.hasError = false,
    this.statusCode,
  });

  factory ApiResponse.success(T data, {int? statusCode}) {
    return ApiResponse(
      data: data,
      hasError: false,
      statusCode: statusCode,
    );
  }

  factory ApiResponse.failure(String error, {int? statusCode}) {
    return ApiResponse(
      error: error,
      hasError: true,
      statusCode: statusCode,
    );
  }
}
