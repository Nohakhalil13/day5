import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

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
          print("Login Success ");
          print(response.data);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Login Success ")),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ProductsScreen()),
          );

        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Login Failed ")),
          );
        }

      } catch (e) {
        print("Error: $e");

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Something went wrong ")),
        );
      }

      setState(() => isLoading = false);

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

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [

              Text(
                "Welcome Back!",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 30),

              /// Username
              FormBuilderTextField(
                name: 'email',
                decoration: InputDecoration(
                  labelText: "Username",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(),
                  FormBuilderValidators.minLength(3),
                ]),
              ),

              SizedBox(height: 20),

              /// Password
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

              /// Login Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : loginUser,

                  child: isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text("Login"),
                ),
              ),

              SizedBox(height: 10),

              /// Go to Register
              TextButton(
                onPressed: () {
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
    );
  }
}