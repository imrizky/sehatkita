class ApiResult<T> {
  const ApiResult({required this.success, required this.message, this.data});
  final bool success;
  final String message;
  final T? data;
  factory ApiResult.fromJson(Map<String, dynamic> json) => ApiResult<T>(
        success: json['success'] == true,
        message: json['message']?.toString() ?? 'Terjadi kesalahan.',
        data: json['data'] as T?,
      );
}
