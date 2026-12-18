import 'package:firebase_core/firebase_core.dart';

String firebaseMessage(FirebaseException error) {
  switch (error.code) {
    case 'permission-denied':
      return 'Anda tidak memiliki izin untuk tindakan ini';
    case 'unavailable':
    case 'network-request-failed':
    case 'deadline-exceeded':
      return 'Tidak dapat terhubung ke server. Periksa koneksi internet';
    case 'not-found':
      return 'Data tidak ditemukan';
    case 'aborted':
      return 'Terjadi bentrok data. Silakan coba lagi';
    default:
      return 'Terjadi kesalahan (${error.code})';
  }
}