import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:vendor_store/global_variables.dart';
import 'package:vendor_store/models/order.dart';
import 'package:vendor_store/services/manage_http_response.dart';

class OrderController {
  // Method to GET order by buyer ID
  Future<List<Order>> loadOrders({required String vendorId}) async {
    try {
      // Send an http GET request to get the orders by the vendorid
      http.Response response = await http.get(
        Uri.parse('$uri/api/orders/vendors/$vendorId'),
        headers: <String, String>{
          "Content-Type": 'application/json; charset=UTF-8',
        },
      );
      // Check if the response statuscode is 200(ok)
      if (response.statusCode == 200) {
        // Paras the json response body into dynamic List
        // this convert the json data into a format that can be further processed in dart
        List<dynamic> data = jsonDecode(response.body);
        // Map the dynamic List to List of orders object using the fromJson factory method
        // this step converts the raw data into List of the orders instances, which are easier to work with

        List<Order> orders = data
            .map((order) => Order.fromJson(order))
            .toList();

        return orders;
      } else {
        // throw an exception if the responded with an error status code
        throw Exception('Failed to load Orders');
      }
    } catch (e) {
      throw Exception('errorLoading Orders');
    }
  }

  // Delete order by id
  Future<void> deleteOrder({required String id, required context}) async {
    try {
      http.Response response = await http.delete(
        Uri.parse("$uri/api/orders/$id"),
        headers: <String, String>{
          "Content-Type": "application/json; charset=UTF-8",
        },
      );

      // Handle the http request
      manageHttpResponse(
        response: response,
        context: context,
        onSuccess: () {
          showSnackBar(context, "Order Deleted Successfully");
        },
      );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }
}
