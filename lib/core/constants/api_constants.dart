class ApiConstants {
  // ─────────────────────────────────────────────────────────────────────────
  // GANTI baseUrl sesuai kondisi kamu:
  //
  //  • Emulator Android (AVD)  → 'http://10.0.2.2:3000/api'
  //  • Device fisik Android    → 'http://<IP_WIFI_KOMPUTER>:3000/api'
  //                               contoh: 'http://192.168.1.5:3000/api'
  //  • Chrome / Flutter Web    → 'http://localhost:3000/api'
  //  • iOS Simulator           → 'http://localhost:3000/api'
  // ─────────────────────────────────────────────────────────────────────────
  static const String baseUrl = 'http://localhost:3000/api';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';

  // Profile
  static const String profile = '/profile';
  static const String profileStats = '/profile/stats';

  // Categories
  static const String categories = '/categories';
  static String categoryById(int id) => '/categories/$id';

  // Products
  static const String products = '/products';
  static String productById(int id) => '/products/$id';

  // Payment Methods
  static const String payments = '/payments';
  static const String paymentsAdmin = '/payments/admin/all';

  // Transactions
  static const String checkout = '/transactions/checkout';
  static const String myTransactions = '/transactions/my';
  static String transactionById(int id) => '/transactions/$id';
  static String updateTransactionStatus(int id) => '/transactions/$id/status';
  static const String adminTransactions = '/transactions/admin/all';
  static const String adminTransactionStats = '/transactions/admin/stats';
  static const String adminExportExcel = '/transactions/admin/export/excel';

  // Upload base (sama seperti baseUrl tapi tanpa /api)
  static const String uploadsUrl = 'http://localhost:3000/uploads';
}
