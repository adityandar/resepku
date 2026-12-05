# Dokumentasi Error Handling — `resepku-app`

Dokumen ini menjelaskan mekanisme *error handling* secara *end-to-end* pada `resepku-app`, mulai dari response error backend, intersepsi jaringan di Dio, pemetaan exception, pembungkusan di Repository & Use Case dengan `Either`, hingga penanganan dan penyajian error di lapisan Presentation (Cubit & UI).

---

## 1. Ringkasan Arsitektur

`resepku-app` menerapkan pendekatan **functional error handling** menggunakan `Either<BaseException, T>` (dari package `dart_either`) yang dipadukan dengan `Interceptor` Dio dan `BlocPresentationMixin`.

Prinsip utamanya:
1. **Service layer tidak menangani `try-catch`** — error dibiarkan terlempar (`DioException` atau exception Dart lainnya).
2. **Error jaringan dinormalisasi sedini mungkin** oleh `ErrorInterceptor` menjadi turunan `BaseNetworkException` yang disematkan pada `DioException`.
3. **Repository layer menangkap semua error** menggunakan `Either.tryCatchAsync` + `ExceptionWrapper`, sehingga tidak ada exception mentah yang bocor ke Domain maupun Presentation layer.
4. **Use Case & Cubit** menerima `Either<BaseException, T>` dan mengekstrak pesan ramah pengguna melalui `exception.message`.

### Alur Error End-to-End

```mermaid
flowchart TD
    A["Backend / Local Storage / Service"] -->|"Throws DioException / Object"| B{"Asal Error?"}
    B -->|"HTTP / Network (Dio)"| C["ErrorInterceptor.onError"]
    C -->|"Cek mapData['error'] via BaseResponse"| D{"Ada pesan backend?"}
    D -->|"Ya"| E["MessageNetworkException(msg)"]
    D -->|"Tidak"| F["Mapping DioExceptionType & Status Code"]
    E --> G["DioExceptionMapper.toDioException"]
    F --> G
    G -->|"response.data = BaseNetworkException"| H["Either.tryCatchAsync (Repository)"]
    B -->|"Non-Dio Error (Storage, Parsing, dll)"| H
    H -->|"errorMapper: ExceptionWrapper().call"| I{"error is DioException?"}
    I -->|"Ya"| J["DioExceptionMapper.toAppException"]
    I -->|"Tidak"| K["FallbackException"]
    J --> L["Left(BaseException)"]
    K --> L
    L -->|"Short-circuiting via thenFlatMapEither / thenMapEither"| M["Use Case -> Cubit (.fold)"]
    M -->|"One-off event (Snackbar)"| N["emitPresentation(LoginFailed(l.message))"]
    M -->|"Persistent UI state (opsional)"| O["DataState.failure(message: l.message)"]
```

---

## 2. Daftar File Kunci

| Layer | File | Peran |
| :--- | :--- | :--- |
| **Exceptions** | `lib/core/exceptions/base_exception.dart` | Kontrak dasar seluruh exception (`message`). |
| **Exceptions** | `lib/core/exceptions/common_exception.dart` | Exception umum/non-network (`MessageException`, `FallbackException`). |
| **Exceptions** | `lib/core/exceptions/network_exception.dart` | Hierarki `BaseNetworkException` untuk error jaringan & HTTP status code. |
| **Exceptions** | `lib/core/exceptions/dio_exception_mapper.dart` | Konversi dua arah antara `DioException` dan `BaseException`. |
| **Exceptions** | `lib/core/exceptions/exception_wrapper.dart` | Mapper utama yang mengubah `Object error` menjadi `BaseException`. |
| **Network** | `lib/core/network/app_api_client.dart` | Konfigurasi `Dio` dan pendaftaran `ErrorInterceptor`. |
| **Network** | `lib/core/network/models/base_response.dart` | Wrapper `Response` Dio yang mengekstrak `mapData`, `listData`, dan `errorData`. |
| **Network** | `lib/core/network/interceptors/error_interceptor.dart` | Interceptor Dio untuk mengubah `DioException` menjadi `BaseNetworkException`. |
| **Data** | `lib/features/auth/data/repositories/auth_repository_impl.dart` | Implementasi repository yang membungkus service dengan `Either.tryCatchAsync`. |
| **Domain** | `lib/features/auth/domain/use_cases/get_local_user_and_token.dart` | Contoh chaining `Future<Either>` dengan *automatic short-circuiting*. |
| **State** | `lib/core/state/data_state.dart` | Generic state (`initial`, `loading`, `success`, `failure`) untuk UI state. |
| **Presentation** | `lib/features/login/presentation/view_models/login_cubit.dart` | Penanganan `Either` dengan `.fold` dan `emitPresentation`. |
| **Presentation** | `lib/features/login/presentation/view_models/listeners/login_event_listener.dart` | Menampilkan `RspSnackbar` saat event error diterima UI. |

---

## 3. Hierarki Exception (`lib/core/exceptions/`)

Seluruh exception aplikasi mengimplementasikan atau menurunkan `BaseException` (`lib/core/exceptions/base_exception.dart`):

```dart
abstract class BaseException {
  String get message;
}
```

### A. `CommonException` (`common_exception.dart`)
`sealed class` untuk error umum di luar layer jaringan:
- **`MessageException(String msg)`** — Membawa pesan error kustom.
- **`FallbackException()`** — Digunakan ketika terjadi error tak terduga (non-Dio). Mengembalikan pesan:
  `'oops... Something went wrong'`

### B. `BaseNetworkException` (`network_exception.dart`)
`sealed class` yang mengimplementasikan `BaseException` khusus untuk error jaringan dan HTTP:

| Class | Kapan Digunakan | Pesan (`message`) |
| :--- | :--- | :--- |
| `MessageNetworkException(msg)` | Backend mengirimkan JSON dengan field `error` | Nilai `msg` dari backend |
| `ConnectionTimedOutException` | `connectionTimeout`, `sendTimeout`, `receiveTimeout` | `'Connection timed out. Please try again.'` |
| `NoInternetException` | `DioExceptionType.connectionError` | `'No internet connection. Check your network.'` |
| `BadRequestException` | HTTP `400` (tanpa field `error`) | `'Bad request.'` |
| `UnauthorizedException` | HTTP `401` (tanpa field `error`) | `'Unauthorized. Please log in again.'` |
| `AccessForbiddenException` | HTTP `403` (tanpa field `error`) | `'Access forbidden.'` |
| `NotFoundException` | HTTP `404` (tanpa field `error`) | `'Not found.'` |
| `InternalServerException(code)` | Status code lainnya pada `badResponse` (default `500`) | `'Internal Server Error (<code ?? 500>).'` |
| `FallbackNetworkException` | Tipe `DioException` lain atau gagal ekstrak `BaseException` | `'something wrong happened'` |

> Karena `CommonException` dan `BaseNetworkException` bertipe `sealed class`, caller tetap bisa melakukan *exhaustive pattern matching* (`switch`) bila suatu saat ingin menangani jenis exception tertentu secara spesifik di UI.

---

## 4. Network Layer & `ErrorInterceptor`

### Registrasi di `AppApiClient`
Pada `lib/core/network/app_api_client.dart`, `Dio` dikonfigurasi dengan timeout (`connectTimeout: 5s`, `receiveTimeout: 3s`) dan interceptor secara berurutan:
1. `AuthInterceptor` — menyisipkan header `Authorization: Bearer <token>`.
2. `AppAlice.getDioInterceptor()` — logging HTTP untuk debugging.
3. `ErrorInterceptor` — normalisasi error HTTP/jaringan.

### Cara Kerja `ErrorInterceptor`
Saat `Dio` mengalami kegagalan request, `ErrorInterceptor.onError(DioException err, ErrorInterceptorHandler handler)` menjalankan langkah berikut:

1. **Prioritaskan pesan error dari backend**:
   Memanggil `_getErrorMessageFromResponse(err.response)` yang membungkus `err.response` menggunakan `BaseResponse.fromResponse(response)` (`lib/core/network/models/base_response.dart`).
   `BaseResponse` mem-parsing `response.data` menjadi `Map<String, dynamic>?` (via `ValueParser.orNull.map`) lalu mengambil `mapData?['error']` sebagai `errorData`.
   - Pada `resepku-backend`, endpoint mengembalikan format konsisten seperti:
     `{ "error": "Email atau password salah" }`.
   - Jika `backendErrorMessage` tidak null dan tidak kosong, `ErrorInterceptor` langsung membungkusnya ke dalam `MessageNetworkException(backendErrorMessage!)`.

2. **Fallback ke pemetaan `DioExceptionType` & HTTP Status Code**:
   Jika tidak ada pesan `error` di body response (misal timeout, offline, atau response non-JSON dari proxy/server), `ErrorInterceptor` memetakan `err.type`:
   - `connectionTimeout`, `sendTimeout`, `receiveTimeout` -> `ConnectionTimedOutException()`
   - `connectionError` -> `NoInternetException()`
   - `badResponse` -> `_handleStatusCode(err.response?.statusCode ?? 500)` (`400`, `401`, `403`, `404`, atau `InternalServerException(statusCode)`)
   - Lainnya (seperti `cancel`, `badCertificate`, `unknown`) -> `FallbackNetworkException()`

3. **Menyematkan `BaseNetworkException` ke `DioException`**:
   `ErrorInterceptor` tidak melempar custom exception langsung (karena kontrak `onError` Dio mengharapkan `DioException` atau resolve/reject melalui `handler`). Sebagai gantinya, ia memanggil `DioExceptionMapper.toDioException(err, networkException)` yang melakukan `copyWith` pada `DioException` dengan mengisi `response.data` menjadi objek `BaseException`:
   ```dart
   oldDioException.copyWith(
     response: Response<BaseException>(
       requestOptions: oldDioException.requestOptions,
       data: exception,
     ),
   )
   ```
   Lalu meneruskannya lewat `handler.next(...)`.

---

## 5. `ExceptionWrapper` & `DioExceptionMapper`

Ketika exception akhirnya sampai ke blok `catch` di Repository, `ExceptionWrapper` (`lib/core/exceptions/exception_wrapper.dart`) bertugas mengonversi `Object error` menjadi `BaseException`:

```dart
class ExceptionWrapper {
  BaseException call(Object error, StackTrace stackTrace) {
    if (error is DioException) {
      return DioExceptionMapper.toAppException(error);
    }

    return FallbackException();
  }
}
```

- Jika `error is DioException`: `DioExceptionMapper.toAppException(error)` memeriksa apakah `dioException.response?.data is BaseException`. Jika ya (hasil kerja `ErrorInterceptor`), objek tersebut langsung dikembalikan. Jika tidak, dikembalikan `FallbackNetworkException()`.
- Jika `error` bukan `DioException` (misal error `SharedPreferences`, `FormatException` dari `jsonDecode`, atau `TypeError` saat parsing model JSON): `ExceptionWrapper` mengembalikan `FallbackException()`.

---

## 6. Pola di Data & Domain Layer

### Data Layer (`AuthRepositoryImpl`)
Pada `lib/features/auth/data/repositories/auth_repository_impl.dart`, setiap metode (baik remote maupun local) menggunakan `Either.tryCatchAsync` dari `dart_either`:

```dart
@override
Future<Either<BaseException, UserAndToken>> login({
  required String email,
  required String password,
}) {
  return Either.tryCatchAsync(
    action: () async {
      final userAndToken = await _remoteService.login(
        email: email,
        password: password,
      );

      return userAndToken.toUserAndToken();
    },
    errorMapper: ExceptionWrapper().call,
  );
}
```

Manfaat pola ini:
- `RemoteAuthService` dan `LocalAuthService` tetap bersih tanpa `try-catch` berulang.
- Setiap error yang terjadi di dalam `action` otomatis tertangkap, dipetakan oleh `ExceptionWrapper().call`, dan dikembalikan sebagai `Left<BaseException, T>`.

### Domain Layer (Use Case Chaining)
Pada Use Case yang menggabungkan beberapa panggilan repository (contoh: `lib/features/auth/domain/use_cases/get_local_user_and_token.dart` dan `set_local_user_and_token.dart`), digunakan operator `thenFlatMapEither` dan `thenMapEither`:

```dart
return repository.getLocalToken().thenFlatMapEither(
  (token) => repository.getLocalUser().thenMapEither(
    (user) => user != null && token != null
        ? UserAndToken(user: user, token: token)
        : null,
  ),
);
```

- **`thenFlatMapEither`**: dipakai ketika langkah berikutnya juga mengembalikan `Future<Either>` (berpotensi gagal).
- **`thenMapEither`**: dipakai untuk transformasi hasil sukses (`Right`) yang tidak punya jalur kegagalan baru.
- **Automatic short-circuiting**: jika langkah pertama mengembalikan `Left(BaseException)`, langkah berikutnya tidak dijalankan dan `Left` langsung diteruskan ke pemanggil.

---

## 7. Penanganan di Presentation Layer (Cubit & UI)

Di Cubit, hasil `Either<BaseException, T>` ditangani dengan `.fold(ifLeft: ..., ifRight: ...)`. Ada dua mekanisme penyampaian error ke UI di codebase ini:

### A. One-off Presentation Event (Toast / Snackbar / Navigasi)
Digunakan untuk aksi seperti submit form (contoh: `LoginCubit` di `lib/features/login/presentation/view_models/login_cubit.dart`):

1. `LoginCubit` menggunakan `BlocPresentationMixin<LoginState, LoginCubitEvent>`.
2. Saat `result.fold` masuk ke `ifLeft: (l)`:
   - `submitState` direset ke `DataInitial()` (menghentikan state loading).
   - Event `LoginFailed(l.message)` dikirim via `emitPresentation(...)`.
3. Di `LoginView` (`lib/features/login/presentation/screens/login_screen.dart`), `BlocPresentationListener` memanggil `LoginEventListener.listen`, yang menampilkan snackbar melalui `RspSnackbar.show(context, message: message)`.

Contoh lain pada `SessionCubit.load()` (`lib/core/cubits/session/session_cubit.dart`):
- Saat `ifLeft: (l)` terjadi ketika memuat sesi lokal, `SessionCubit` memanggil `_setToUnauthenticated()` yang mengubah state ke `Unauthenticated()` dan mengirim event `ChangedToUnauthenticated()` sehingga `SessionEventListener` mengarahkan router ke `AppRoutes.login`.

### B. Persistent UI State (`DataState<T>`)
`lib/core/state/data_state.dart` menyediakan state `DataState.failure({@Default('') String message})` beserta getter `isFailure` dan `errorOrNull`. Pola ini ditujukan untuk error yang perlu tampil menetap di layar (misalnya inline error banner atau halaman error dengan tombol *retry*), berbeda dengan snackbar yang bersifat sekali muncul (*one-off*).

---

## 8. Panduan Menambah Fitur Baru dengan Pola Ini

Saat membuat fitur baru (misalnya `recipes`):
1. **Service**: Langsung `await _client.get(...)` / `post(...)` dan kembalikan model tanpa `try-catch`.
2. **Repository Interface**: Deklarasikan return type `Future<Either<BaseException, ReturnType>>`.
3. **Repository Implementation**: Bungkus pemanggilan service dengan:
   ```dart
   return Either.tryCatchAsync(
     action: () async { ... },
     errorMapper: ExceptionWrapper().call,
   );
   ```
4. **Use Case**: Gunakan `thenFlatMapEither` / `thenMapEither` jika merangkai lebih dari satu `Either`.
5. **Cubit & UI**:
   - Gunakan `.fold(ifLeft: ..., ifRight: ...)`.
   - Gunakan `emitPresentation(...)` + `BlocPresentationListener` untuk error berupa snackbar/dialog/navigasi.
   - Gunakan `DataState.failure(message: l.message)` jika error harus dirender sebagai bagian dari widget tree.

---

## 9. Catatan Teknis & Hal yang Perlu Diperhatikan

Berdasarkan implementasi saat ini di codebase, ada beberapa detail penting yang perlu diperhatikan pengembang:

1. **Tipe field `error` pada `BaseResponse`**:
   Di `lib/core/network/models/base_response.dart`, `errorData` dibaca dengan `final errorData = mapData?['error'];` dan bertipe `String?`. Pastikan backend selalu mengirim field `error` bertipe `String` (bukan `Map` atau `List`). Jika tipe tidak sesuai, konversi di `BaseResponse.fromResponse` akan melempar `TypeError` saat runtime.
2. **Error selain `DioException` selalu menjadi `FallbackException`**:
   `ExceptionWrapper` saat ini hanya memeriksa `error is DioException`. Error dari `SharedPreferencesLocalStorage` atau kegagalan parsing JSON (`UserModel.fromJson`, `jsonDecode`) akan menghasilkan pesan generik `'oops... Something went wrong'`. Untuk keperluan debugging, pertimbangkan logging `error` dan `stackTrace` di `ExceptionWrapper.call` (atau `Either.tryCatchAsync`) pada mode debug.
3. **Pemanggilan `Either` yang tidak di-`await` / di-`fold`**:
   Di `LoginCubit.submitLogin()`, pemanggilan `_setLocalUserAndToken.call(result);` saat ini tidak di-`await` dan tidak di-`fold`, sehingga jika penyimpanan token/user ke local storage gagal (`Left`), kegagalan tersebut tidak terlihat oleh `LoginCubit` sebelum `di<SessionCubit>().load()` dijalankan.
