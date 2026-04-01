import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_services.dart';
import 'login.dart';

class ProductsScreen extends StatefulWidget {
  final String? categorySlug;
  ProductsScreen({this.categorySlug});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final ApiService apiService = ApiService();
  List products = [];
  List categories = [];
  bool isLoading = true;
  String? selectedCategory;

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.categorySlug;
    fetchInitialData();
  }

  void fetchInitialData() async {
    try {
      final catResponse = await apiService.getCategories();
      final prodResponse = (selectedCategory == null)
          ? await apiService.getProducts()
          : await apiService.getProductsByCategory(selectedCategory!);

      setState(() {
        categories = catResponse.data;
        products = prodResponse.data['products'];
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void updateCategory(String? newCategory) async {
    setState(() => isLoading = true);
    try {
      final response = (newCategory == null)
          ? await apiService.getProducts()
          : await apiService.getProductsByCategory(newCategory);

      setState(() {
        selectedCategory = newCategory;
        products = response.data['products'];
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Shop"),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.red),
            onPressed: () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.remove('user_token');

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
                (route) => false,
              );
            },
          ),
          if (categories.isNotEmpty)
            DropdownButton<String?>(
              value: selectedCategory,
              hint: Text("All", style: TextStyle(color: Colors.white)),
              dropdownColor: Colors.white,
              icon: Icon(Icons.filter_list, color: Colors.white),
              underline: SizedBox(),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text("All Categories"),
                ),
                ...categories.map((cat) {
  String value;
  String name;

  if (cat is String) {
    value = cat;
    name = cat;
  } else {
    value = cat['slug'].toString();
    name = cat['name'].toString();
  }

  return DropdownMenuItem<String?>(
    value: value,
    child: Text(name),
  );
}).toList(),
              ],
              onChanged: (value) {
                updateCategory(value);
              },
            ),
          SizedBox(width: 15),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : products.isEmpty
              ? Center(child: Text("No products found"))
              : ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return Card(
                      margin: EdgeInsets.all(8),
                      child: ListTile(
                        leading: Image.network(product['thumbnail'], width: 50),
                        title: Text(product['title']),
                        subtitle: Text("\$${product['price']}"),
                      ),
                    );
                  },
                ),
    );
  }
}