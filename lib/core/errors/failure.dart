import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

@freezed
class Failure with _$Failure {
  const factory Failure.network({
    required String message,
    int? statusCode,
  }) = NetworkFailure;

  const factory Failure.server({
    required String message,
    int? statusCode,
  }) = ServerFailure;

  const factory Failure.cache({
    required String message,
  }) = CacheFailure;

  const factory Failure.unknown({
    required String message,
  }) = UnknownFailure;
}

extension FailureX on Failure {
  String get displayMessage => when(
        network: (message, _) => 'Network error: $message',
        server: (message, code) => 'Server error${code != null ? ' ($code)' : ''}: $message',
        cache: (message) => 'Cache error: $message',
        unknown: (message) => 'Something went wrong: $message',
      );
}
