import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_services.dart';
import 'product.dart';
import 'register.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  final ApiService apiService = ApiService();
  bool isLoading = false;

  void loginUser() async {
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      setState(() => isLoading = true);

      final formData = _formKey.currentState!.value;

      try {
        final response = await apiService.login(
          email: formData['email'],
          password: formData['password'],
        );

        if (response.statusCode == 200) {
          String token = response.data['Token']?? "";
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_token', token);

          print("Login Success: $token");

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Login Success")),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ProductsScreen()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Login Failed: Invalid Credentials")),
          );
        }
      } catch (e) {
        print("Error: $e");
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Something went wrong")),
        );
      } finally {
        setState(() => isLoading = false);
      }
    } else {
      print("Validation failed");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: FormBuilder(
          key: _formKey,
          child: SingleChildScrollView( // عشان الكيبورد لما يفتح
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 50),
                Text(
                  "Welcome Back!",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 30),
                FormBuilderTextField(
                  name: 'email',
                  decoration: InputDecoration(
                    labelText: "Username",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                  ]),
                ),
                SizedBox(height: 20),
                FormBuilderTextField(
                  name: 'password',
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Password",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock),
                  ),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                    FormBuilderValidators.minLength(5),
                  ]),
                ),
                SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    // هنا بننادي الفانكشن كدا بس
                    onPressed: isLoading ? null : loginUser, 
                    child: isLoading
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text("Login"),
                  ),
                ),
                SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    // للتسجيل بنروح لصفحة الـ Register مش الـ Categories
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => RegisterScreen()),
                    );
                  },
                  child: Text("Don't have an account? Register here"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}