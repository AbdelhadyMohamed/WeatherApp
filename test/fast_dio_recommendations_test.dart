// =============================================================================
// fast_dio — Cookbook & Recommendations
// =============================================================================
//
// هذا الملف مرجع لكل الخيارات المتاحة في fast_dio.
// انسخ منه الأنماط اللي تحتاجها في data_handler أو أي repository.
//
// تشغيل الملف:
//   flutter test test/fast_dio_recommendations_test.dart
//
// ملاحظة: أمثلة الشبكة هنا للتوثيق — مش بتضرب API حقيقي.
// =============================================================================

import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fast_dio/fast_dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('fast_dio — unit checks (بدون شبكة)', () {
    test('RequestProgressUpdate يحسب النسبة صح', () {
      final update = RequestProgressUpdate(
        count: 45,
        total: 100,
        direction: RequestProgressDirection.send,
        uri: Uri.parse('https://api.example.com/upload'),
      );

      expect(update.fraction, 0.45);
      expect(update.percentage, 45);
      expect(update.isComplete, isFalse);
      expect(update.isIndeterminate, isFalse);
    });

    test('RequestProgressUpdate — حجم غير معروف', () {
      final update = RequestProgressUpdate(
        count: 10,
        total: 0,
        direction: RequestProgressDirection.receive,
        uri: Uri.parse('https://api.example.com/file'),
      );

      expect(update.isIndeterminate, isTrue);
      expect(update.percentage, isNull);
    });

    test('Either pattern — fpdart', () {
      const Either<String, int> success = Right(42);
      const Either<String, int> failure = Left('error');

      success.match((l) => fail('should be right'), (r) => expect(r, 42));
      failure.match((l) => expect(l, 'error'), (r) => fail('should be left'));
    });

    test('أمثلة الكود بتكمبايل', () {
      expect(FastDioCookbook, isNotNull);
      expect(_exampleUserTask, isNotNull);
      expect(_exampleProgressListener, isNotNull);
      expect(_exampleGetImageBytes, isNotNull);
      expect(_exampleDownloadFile, isNotNull);
      expect(_ExampleUser.fromJson, isNotNull);
    });
  });
}

// =============================================================================
// كل الأمثلة تحت — انسخ اللي تحتاجه
// =============================================================================

/// مرجع سريع لكل خيارات fast_dio
abstract final class FastDioCookbook {
  // ---------------------------------------------------------------------------
  // 1) FastDio.initialize — الإعداد العام (مرة واحدة في main)
  // ---------------------------------------------------------------------------
  //
  // ```dart
  // FastDio.initialize(
  //   // ── Response parsing ──
  //   genericDataKey: 'data',        // مفتاح data في JSON → getObject()
  //   checkStatusKey: 'status',      // لو موجود: success = response['status'] == true
  //
  //   checkResponseIsSuccess: (response) {
  //     // business logic إضافي بعد HTTP 2xx
  //     return response['status'] == true;
  //   },
  //
  //   getErrorMessageFromResponse: (response) {
  //     if (response is! Map) return 'An error occurred';
  //     if (response['message'] != null) return response['message'].toString();
  //     if (response['data']?['message'] != null) {
  //       return response['data']['message'].toString();
  //     }
  //     return 'An error occurred';
  //   },
  //
  //   onGetResponseStatusCode: (statusCode) {
  //     switch (statusCode) {
  //       case 401:
  //         // logout / refresh token
  //         break;
  //       case 503:
  //         // server down
  //         break;
  //     }
  //   },
  //
  //   // ── Timeouts (global) ──
  //   connectTimeout: Duration(seconds: 30),  // مهلة فتح الاتصال
  //   receiveTimeout: Duration(seconds: 30),  // مهلة استقبال الرد
  //   sendTimeout: Duration(seconds: 60),     // مهلة الإرسال (مهم للـ upload)
  //
  //   // ── أو BaseOptions كامل ──
  //   baseOptions: BaseOptions(
  //     baseUrl: 'https://api.example.com/api/',
  //     connectTimeout: Duration(seconds: 30),
  //     receiveTimeout: Duration(seconds: 30),
  //     sendTimeout: Duration(seconds: 60),
  //     headers: {'Accept': 'application/json'},
  //   ),
  //
  //   // ── Logging ──
  //   enableLogging: true,           // logging داخلي (افتراضي kDebugMode)
  //   usePrettyLogger: true,         // PrettyDioLogger جاهز
  //
  //   // ── Interceptors ──
  //   interceptors: [
  //     InterceptorsWrapper(
  //       onRequest: (options, handler) => handler.next(options),
  //       onResponse: (response, handler) => handler.next(response),
  //       onError: (error, handler) => handler.next(error),
  //     ),
  //   ],
  // );
  // ```

  // ---------------------------------------------------------------------------
  // 2) FastDioHeader — Headers ثابتة وديناميكية
  // ---------------------------------------------------------------------------
  //
  // ```dart
  // final headers = FastDioHeader();
  //
  // headers.addHeader('Accept', '*/*');
  // headers.addHeader('content-type', 'application/json');
  // headers.addHeader('X-Lang', 'ar');
  //
  // headers.addDynamicHeader(
  //   'Authorization',
  //   () async => 'Bearer ${await getToken()}',
  // );
  //
  // headers.removeHeader('X-Lang');
  // headers.removeDynamicHeader('Authorization');
  // headers.clearHeaders();
  //
  // final all = await headers.getHeaders();
  // ```

  // ---------------------------------------------------------------------------
  // 3) FastDio — إضافات بعد initialize
  // ---------------------------------------------------------------------------
  //
  // ```dart
  // FastDio.dio;                    // الوصول لـ Dio مباشرة لو احتجت
  // FastDio.interceptors;           // قائمة interceptors
  // FastDio.addInterceptor(...);
  // FastDio.addInterceptors([...]);
  // FastDio.clearInterceptors();
  //
  // FastDio.addLogInterceptor(
  //   requestBody: true,
  //   responseBody: true,
  // );
  //
  // FastDio.addPrettyLogger(
  //   requestBody: true,
  //   responseBody: true,
  //   compact: true,
  // );
  //
  // // Progress عالمي لكل الطلبات
  // FastDio.progressUpdates.listen((update) {
  //   if (update.direction == RequestProgressDirection.send) {
  //     print('Upload: ${update.percentage}%');
  //   } else {
  //     print('Download: ${update.percentage}%');
  //   }
  // });
  // ```

  // ---------------------------------------------------------------------------
  // 4) RequestApi — كل الـ HTTP methods
  // ---------------------------------------------------------------------------

  /// GET
  static RequestApi exampleGet() => RequestApi.get(
        url: 'https://api.example.com/users',
        queryParameters: {'page': 1, 'limit': 20},
        headers: {'X-Custom': 'value'},
        dioOptions: _exampleDioOptions(),
      );

  /// GET بـ Uri جاهز
  static RequestApi exampleGetUri() => RequestApi.getUri(
        uri: Uri.parse('https://api.example.com/users?page=1'),
        dioOptions: _exampleDioOptions(),
      );

  /// POST JSON
  static RequestApi examplePostJson() => RequestApi.post(
        url: 'https://api.example.com/auth/login',
        body: {
          'email': 'user@example.com',
          'password': 'secret',
        },
        queryParameters: {'lang': 'ar'},
        dioOptions: _exampleDioOptions(),
      );

  /// PUT JSON
  static RequestApi examplePut() => RequestApi.put(
        url: 'https://api.example.com/users/1',
        body: {'name': 'Ahmed'},
        dioOptions: _exampleDioOptions(),
      );

  /// DELETE
  static RequestApi exampleDelete() => RequestApi.delete(
        url: 'https://api.example.com/users/1',
        dioOptions: _exampleDioOptions(),
      );

  /// Custom method (PATCH, HEAD, ...)
  static RequestApi exampleCustom() => RequestApi.customMethod(
        method: 'PATCH',
        url: 'https://api.example.com/users/1',
        body: {'active': true},
        dioOptions: _exampleDioOptions(),
      );

  /// POST multipart — ملف واحد في body
  static Future<RequestApi> exampleUploadSingleInBody({
    required String filePath,
    required void Function(int percent) onProgress,
  }) async {
    return RequestApi.post(
      url: 'https://api.example.com/files/upload',
      isMultipartRequest: true,
      body: {
        'title': 'صورة',
        'file': await MultipartFile.fromFile(
          filePath,
          filename: 'photo.jpg',
        ),
      },
      dioOptions: RequestDioOptions(
        sendTimeout: const Duration(minutes: 5),
        onSendProgress: (sent, total) {
          if (total > 0) onProgress((sent / total * 100).round());
        },
      ),
    );
  }

  /// POST multipart — ملفات في files list
  static Future<RequestApi> exampleUploadMultipleInFiles({
    required List<String> filePaths,
    required void Function(int percent) onProgress,
  }) async {
    final files = await Future.wait(
      filePaths.map(
        (path) async => RequestFile(
          field: 'files', // نفس الـ field = array تلقائياً
          file: await MultipartFile.fromFile(path),
        ),
      ),
    );

    return RequestApi.post(
      url: 'https://api.example.com/files/upload-multiple',
      isMultipartRequest: true,
      body: const {'description': 'مرفقات'},
      files: files,
      dioOptions: RequestDioOptions(
        sendTimeout: const Duration(minutes: 10),
        onSendProgress: (sent, total) {
          if (total > 0) onProgress((sent / total * 100).round());
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 5) RequestDioOptions — خيارات Dio لكل request
  // ---------------------------------------------------------------------------
  //
  // | الخيار              | الوظيفة                          |
  // |---------------------|----------------------------------|
  // | connectTimeout      | مهلة الاتصال (override global)   |
  // | receiveTimeout      | مهلة استقبال الرد                |
  // | sendTimeout         | مهلة الإرسال (مهم للـ upload)    |
  // | cancelToken         | إلغاء الطلب                      |
  // | onSendProgress      | progress الرفع (upload)          |
  // | onReceiveProgress   | progress التحميل (download)      |
  // | options             | Options إضافية من Dio            |
  //
  // ```dart
  // final cancelToken = CancelToken();
  //
  // RequestDioOptions(
  //   connectTimeout: Duration(seconds: 15),
  //   receiveTimeout: Duration(seconds: 30),
  //   sendTimeout: Duration(minutes: 5),
  //   cancelToken: cancelToken,
  //   onSendProgress: (sent, total) { /* upload % */ },
  //   onReceiveProgress: (received, total) { /* download % */ },
  //   options: Options(
  //     responseType: ResponseType.json,
  //     followRedirects: true,
  //     maxRedirects: 5,
  //     extra: {'skipAuth': true},
  //   ),
  // )
  //
  // // للـ stream response
  // RequestDioOptions.stream(
  //   onReceiveProgress: (received, total) { ... },
  // )
  //
  // // إلغاء الطلب
  // cancelToken.cancel('User left screen');
  // ```

  static RequestDioOptions _exampleDioOptions() {
    final cancelToken = CancelToken();
    return RequestDioOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 60),
      cancelToken: cancelToken,
      onSendProgress: (sent, total) {
        if (total > 0) {
          // upload: (sent / total * 100).round()
        }
      },
      onReceiveProgress: (received, total) {
        if (total > 0) {
          // download: (received / total * 100).round()
        }
      },
      options: Options(
        extra: {'tag': 'example'},
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 6) GenericRequest<T> — طرق parsing الرد
  // ---------------------------------------------------------------------------
  //
  // | Method        | بياخد إيه من الـ response                    |
  // |---------------|-----------------------------------------------|
  // | getObject()   | response[genericDataKey]  → T               |
  // | getList()     | list من data أو nested                      |
  // | getResponse() | الـ JSON كامل → T                           |
  // | getBytes()    | Uint8List (صور / ملفات في الذاكرة)          |
  // | getStream()   | ResponseBody stream                         |
  // | download()    | حفظ ملف على disk + progress                 |
  //
  // ```dart
  // GenericRequest<User>(
  //   method: RequestApi.get(url: '...'),
  //   fromMap: User.fromJson,
  // ).getObject();
  //
  // GenericRequest<User>(...).getList();
  // GenericRequest<Map>(...).getResponse();
  // GenericRequest<dynamic>(..., fromMap: (_) => null).getBytes();
  // GenericRequest<dynamic>(..., fromMap: (_) => null).getStream();
  // GenericRequest<dynamic>(..., fromMap: (_) => null).download(
  //   savePath: '/path/to/file.pdf',
  // );
  // ```

  // ---------------------------------------------------------------------------
  // 7) Error handling — ServerException + Either (fpdart)
  // ---------------------------------------------------------------------------
  //
  // ```dart
  // // النمط الأساسي (زي fast_http)
  // Future<Either<Failure, User>> getUser() async {
  //   try {
  //     final user = await GenericRequest<User>(
  //       method: RequestApi.get(url: '...'),
  //       fromMap: User.fromJson,
  //     ).getObject();
  //     return Right(user);
  //   } on ServerException catch (e) {
  //     return Left(ServerFailure(e.errorMessageModel));
  //   }
  // }
  //
  // // في Cubit
  // result.match(
  //   (failure) => emit(Error(failure.errorModel.statusMessage)),
  //   (user)    => emit(Success(user)),
  // );
  //
  // // RequestErrorModel فيه:
  // // - statusCode, statusMessage, requestApi, responseApi
  // // - expectType (object | list | response | bytes | stream | download)
  // // - validateModelName (لو parsing فشل)
  // ```

  /// مثال كامل — POST JSON + Either
  static Future<Either<Failure, Map<String, dynamic>>> examplePostJsonHandler() async {
    try {
      final data = await GenericRequest<Map<String, dynamic>>(
        method: RequestApi.post(
          url: 'https://api.example.com/auth/login',
          body: {'email': 'a@b.com', 'password': '123'},
        ),
        fromMap: (json) => Map<String, dynamic>.from(json),
      ).getResponse();

      return Right(data);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.errorMessageModel));
    }
  }

  /// مثال كامل — Upload + progress + Either
  static Future<Either<Failure, Map<String, dynamic>>> exampleUploadHandler({
    required String filePath,
    required void Function(int percent) onProgress,
  }) async {
    try {
      final data = await GenericRequest<Map<String, dynamic>>(
        method: await exampleUploadSingleInBody(
          filePath: filePath,
          onProgress: onProgress,
        ),
        fromMap: (json) => Map<String, dynamic>.from(json),
      ).getObject();

      return Right(data);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.errorMessageModel));
    }
  }

  // ---------------------------------------------------------------------------
  // 8) TaskEither — fpdart (أنظف للسلاسل)
  // ---------------------------------------------------------------------------
  //
  // ```dart
  // TaskEither<ServerFailure, User> getUserTask() {
  //   return TaskEither.tryCatch(
  //     () => GenericRequest<User>(
  //       method: RequestApi.get(url: '...'),
  //       fromMap: User.fromJson,
  //     ).getObject(),
  //     (error, _) => error is ServerException
  //         ? ServerFailure(error.errorMessageModel)
  //         : ServerFailure(RequestErrorModel.local(
  //             statusMessage: error.toString(),
  //           )),
  //   );
  // }
  //
  // // تنفيذ
  // final result = await getUserTask().run();
  // result.match(
  //   (failure) => print(failure.errorModel.statusMessage),
  //   (user) => print(user),
  // );
  //
  // // سلسلة طلبات
  // final task = loginTask().flatMap((user) => getProfileTask(user.id));
  // final result = await task.run();
  // ```

  // ---------------------------------------------------------------------------
  // 9) ModelValidation — تحقق بعد parsing
  // ---------------------------------------------------------------------------
  //
  // ```dart
  // class User implements ModelValidation {
  //   final String email;
  //   User({required this.email});
  //
  //   factory User.fromJson(Map json) => User(email: json['email'] ?? '');
  //
  //   @override
  //   String? validate() {
  //     if (email.isEmpty) return 'Email is required';
  //     return null;
  //   }
  // }
  // ```

  // ---------------------------------------------------------------------------
  // 10) Progress — 3 طرق
  // ---------------------------------------------------------------------------
  //
  // أ) Per-request callback (الأشهر):
  // ```dart
  // dioOptions: RequestDioOptions(
  //   onSendProgress: (sent, total) {
  //     if (total > 0) print('${(sent / total * 100).round()}%');
  //   },
  // )
  // ```
  //
  // ب) Global stream:
  // ```dart
  // late StreamSubscription<RequestProgressUpdate> sub;
  // sub = FastDio.progressUpdates.listen((u) {
  //   print('${u.direction.name}: ${u.percentage}%');
  // });
  // ```
  //
  // ج) RequestProgressUpdate properties:
  // - count, total, direction (send | receive)
  // - fraction (0.0–1.0), percentage (0–100)
  // - isComplete, isIndeterminate

  // ---------------------------------------------------------------------------
  // 11) Download ملف لـ Disk (ملفات كبيرة)
  // ---------------------------------------------------------------------------
  //
  // ```dart
  // try {
  //   final path = await GenericRequest<dynamic>(
  //     method: RequestApi.get(
  //       url: 'https://api.example.com/files/report.pdf',
  //       dioOptions: RequestDioOptions(
  //         onReceiveProgress: (received, total) {
  //           if (total > 0) print('${(received / total * 100).round()}%');
  //         },
  //       ),
  //     ),
  //     fromMap: (_) => null,
  //   ).download(savePath: '/tmp/report.pdf');
  // } on ServerException catch (e) { ... }
  // ```

  // ---------------------------------------------------------------------------
  // 12) getBytes — صورة / ملف في الذاكرة
  // ---------------------------------------------------------------------------
  //
  // ```dart
  // final bytes = await GenericRequest<dynamic>(
  //   method: RequestApi.get(url: 'https://cdn.example.com/avatar.jpg'),
  //   fromMap: (_) => null,
  // ).getBytes();
  // // Uint8List جاهز لـ Image.memory(bytes)
  // ```

  // ---------------------------------------------------------------------------
  // 13) Quick Reference — إمتى تستخدم إيه؟
  // ---------------------------------------------------------------------------
  //
  // | الحالة                    | الطريقة                                      |
  // |---------------------------|----------------------------------------------|
  // | Login / POST JSON         | RequestApi.post + getObject/getResponse      |
  // | GET list                  | RequestApi.get + getList()                   |
  // | رفع ملف واحد              | isMultipartRequest + onSendProgress          |
  // | رفع ملفات متعددة          | files: [RequestFile(...)] + onSendProgress   |
  // | صورة صغيرة                | getBytes()                                   |
  // | PDF / فيديو كبير          | download(savePath: ...)                      |
  // | إلغاء الطلب               | CancelToken في RequestDioOptions             |
  // | Token ديناميكي            | FastDioHeader().addDynamicHeader(...)        |
  // | Log requests              | usePrettyLogger: true                        |
  // | سلسلة requests            | TaskEither + flatMap                         |
  // | progress في UI            | onSendProgress callback أو progressUpdates   |
  //
  // ---------------------------------------------------------------------------
  // 14) نمط data_handler الموصى به (مشروعك)
  // ---------------------------------------------------------------------------
  //
  // ```dart
  // class XDataHandler {
  //   static Future<Either<Failure, T>> action(...) async {
  //     try {
  //       final result = await GenericRequest<T>(
  //         method: RequestApi.post(
  //           url: '${APIEndPoint.baseUrl}path',
  //           body: {...},
  //           dioOptions: RequestDioOptions(...), // لو محتاج
  //         ),
  //         fromMap: T.fromJson,
  //       ).getObject(); // أو getList / getResponse / getBytes
  //
  //       return Right(result);
  //     } on ServerException catch (e) {
  //       return Left(ServerFailure(e.errorMessageModel));
  //     }
  //   }
  // }
  // ```
}

/// مثال ModelValidation — للنسخ
class _ExampleUser implements ModelValidation {
  const _ExampleUser({required this.email});

  final String email;

  factory _ExampleUser.fromJson(Map<String, dynamic> json) {
    return _ExampleUser(email: json['email']?.toString() ?? '');
  }

  @override
  String? validate() {
    if (email.isEmpty) return 'Email is required';
    return null;
  }
}

/// مثال TaskEither — للنسخ
TaskEither<ServerFailure, _ExampleUser> _exampleUserTask() {
  return TaskEither.tryCatch(
    () => GenericRequest<_ExampleUser>(
      method: RequestApi.get(url: 'https://api.example.com/users/1'),
      fromMap: (json) => _ExampleUser.fromJson(Map<String, dynamic>.from(json)),
    ).getObject(),
    (error, _) => error is ServerException
        ? ServerFailure(error.errorMessageModel)
        : ServerFailure(
            RequestErrorModel.local(statusMessage: error.toString()),
          ),
  );
}

/// مثال progress stream — للنسخ
StreamSubscription<RequestProgressUpdate> _exampleProgressListener(
  void Function(int? percent, RequestProgressDirection direction) onUpdate,
) {
  return FastDio.progressUpdates.listen((update) {
    onUpdate(update.percentage, update.direction);
  });
}

/// مثال getBytes — للنسخ (مش بيتنفذ)
Future<Uint8List> _exampleGetImageBytes(String imageUrl) {
  return GenericRequest<dynamic>(
    method: RequestApi.get(url: imageUrl),
    fromMap: (_) => null,
  ).getBytes();
}

/// مثال download — للنسخ (مش بيتنفذ)
Future<String> _exampleDownloadFile(String url, String savePath) {
  return GenericRequest<dynamic>(
    method: RequestApi.get(
      url: url,
      dioOptions: RequestDioOptions(
        onReceiveProgress: (received, total) {
          if (total > 0) {
            // (received / total * 100).round()
          }
        },
      ),
    ),
    fromMap: (_) => null,
  ).download(savePath: savePath);
}
