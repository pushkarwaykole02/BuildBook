import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../domain/expense_model.dart';

final expensesRepositoryProvider = Provider<ExpensesRepository>((ref) {
  return ExpensesRepository(ref.watch(dioProvider));
});

class ExpensesRepository {
  ExpensesRepository(this._dio);

  final Dio _dio;

  Future<ExpenseModel> createExpense({
    required int siteId,
    required String itemName,
    required int amountPaise,
    required String date,
    required String shopName,
    required String category,
    String? billPhotoUrl,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/expenses',
        data: {
          'siteId': siteId,
          'itemName': itemName.trim(),
          'amountPaise': amountPaise,
          'date': date,
          'shopName': shopName.trim(),
          'category': category.trim(),
          'billPhotoUrl': (billPhotoUrl == null || billPhotoUrl.trim().isEmpty)
              ? null
              : billPhotoUrl.trim(),
        },
      );
      return ExpenseModel.fromJson(
        res.data!['expense'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<ExpenseModel> updateExpense({
    required int expenseId,
    required int siteId,
    required String itemName,
    required int amountPaise,
    required String date,
    required String shopName,
    required String category,
    String? billPhotoUrl,
  }) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '/expenses/$expenseId',
        data: {
          'siteId': siteId,
          'itemName': itemName.trim(),
          'amountPaise': amountPaise,
          'date': date,
          'shopName': shopName.trim(),
          'category': category.trim(),
          'billPhotoUrl': (billPhotoUrl == null || billPhotoUrl.trim().isEmpty)
              ? null
              : billPhotoUrl.trim(),
        },
      );
      return ExpenseModel.fromJson(
        res.data!['expense'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> deleteExpense(int expenseId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/expenses/$expenseId');
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
