import 'package:dio/dio.dart';


class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com/auth/',
      receiveDataWhenStatusError: true,
    ),
  );

  Future<Response> login({required String email, required String password}) async {
  return await _dio.post(
    'login',
    data: {
      'username': email, // خليها username حتى لو المتغير اسمه email
      'password': password,
    },
  );
}

  Future<Response> register({
    required String name,
    required String email,
    required String password,
  }) async {
    return await _dio.post(
      'users/add',
      data: {
        "firstName": name,
        "username": email,
        "password": password,
      },
    );
  }
 
Future<Response> getProducts() async {
    return await _dio.get('https://dummyjson.com/products');
  }

  Future<Response> getCategories() async {
    return await _dio.get('https://dummyjson.com/products/categories');
  }

  Future<Response> getProductsByCategory(String categoryName) async {
    return await _dio.get('https://dummyjson.com/products/category/$categoryName');
  }

}
