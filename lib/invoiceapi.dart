import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';

class OrderApiService {
  static Future<Map<String, dynamic>> updateOrderInvoice({
    required int orderId,
    required int invoiceTotal,
    required List<File> Files,
  }) async {
    const String apiUrl = 'https://adhimeds.in/api/v2/order/invoiceupdate';
    final uri = Uri.parse(apiUrl);

    var request = http.MultipartRequest('POST', uri);

    request.fields['order_id'] = orderId.toString();
    request.fields['invoice_total'] = invoiceTotal.toStringAsFixed(2);

    for (var file in Files) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'image[]',
          file.path,
          filename: basename(file.path),
        ),
      );
    }

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body) as Map<String, dynamic>;
        print('Invoice update successful: $responseData');
        return responseData;
      } else {
        print('Failed to update invoice. Status: ${response.statusCode}');
        print('Response body: ${response.body}');
        throw Exception(
          'Failed to update invoice. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('An error occurred during invoice update: $e');
      throw Exception('An error occurred: $e');
    }
  }
}
