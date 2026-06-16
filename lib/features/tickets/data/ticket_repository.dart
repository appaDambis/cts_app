import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../models/ticket_model.dart';

/// Repository for ticket CRUD operations against the REST API.
class TicketRepository {
  final DioClient _dioClient;

  TicketRepository(this._dioClient);

  /// GET /tickets
  Future<List<TicketModel>> getTickets() async {
    try {
      final response = await _dioClient.dio.get(ApiConstants.tickets);
      final data = response.data;

      if (data is List) {
        return data
            .map((e) => TicketModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw ApiException(
        message: e.response?.data?['message']?.toString() ?? 'Failed to load tickets',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// POST /tickets
  Future<TicketModel> createTicket(String title, String description) async {
    try {
      final response = await _dioClient.dio.post(
        ApiConstants.tickets,
        data: {'title': title, 'description': description},
      );
      return TicketModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException(
        message: e.response?.data?['message']?.toString() ?? 'Failed to create ticket',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
