import 'package:dio/dio.dart';
import 'package:fast_dio/fast_dio.dart';
import 'package:template/utilities/api_end_point.dart';

class LoginDataHandler {
  static Future<Either<Failure, bool>> login({
    required String emailOrPhone,
    required String password,
  }) async {
    try {
      final response = await GenericRequest<bool>(
        method: RequestApi.post(
          url: '${APIEndPoint.baseUrl}auth/login',
          body: {
            'emailOrPhone': emailOrPhone,
            'password': password,
          },
        ),
        fromMap: (_) => true,
      ).getResponse();

      return Right(response);
    } on ServerException catch (failure) {
      return Left(ServerFailure(failure.errorMessageModel));
    }
  }

  static Future<Either<Failure, Map<String, dynamic>>> uploadSingleFile({
    required String filePath,
    required void Function(int percent) onProgress,
  }) async {
    try {
      final result = await GenericRequest<Map<String, dynamic>>(
        method: RequestApi.post(
          url: '${APIEndPoint.baseUrl}files/upload',
          isMultipartRequest: true,
          body: {
            'file': await MultipartFile.fromFile(filePath),
          },
          dioOptions: RequestDioOptions(
            sendTimeout: const Duration(minutes: 5),
            onSendProgress: (sent, total) {
              if (total > 0) onProgress((sent / total * 100).round());
            },
          ),
        ),
        fromMap: (json) => Map<String, dynamic>.from(json),
      ).getObject();

      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(failure.errorMessageModel));
    }
  }

  static Future<Either<Failure, List<dynamic>>> uploadMultipleFiles({
    required List<String> filePaths,
    required void Function(int percent) onProgress,
  }) async {
    try {
      final files = await Future.wait(
        filePaths.map(
          (path) async => RequestFile(
            field: 'files',
            file: await MultipartFile.fromFile(path),
          ),
        ),
      );

      final result = await GenericRequest<dynamic>(
        method: RequestApi.post(
          url: '${APIEndPoint.baseUrl}files/upload-multiple',
          isMultipartRequest: true,
          body: const {'description': 'مرفقات'},
          files: files,
          dioOptions: RequestDioOptions(
            sendTimeout: const Duration(minutes: 10),
            onSendProgress: (sent, total) {
              if (total > 0) onProgress((sent / total * 100).round());
            },
          ),
        ),
        fromMap: (json) => json,
      ).getList();

      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(failure.errorMessageModel));
    }
  }
}
