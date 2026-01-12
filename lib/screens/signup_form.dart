import 'package:flutter/material.dart';
import 'package:flutter_login_signup_sqflite_app/Utils/helper.dart';
import 'package:flutter_login_signup_sqflite_app/data/db_helper.dart';
import 'package:flutter_login_signup_sqflite_app/model/user_model.dart';
import 'package:flutter_login_signup_sqflite_app/screens/login_form.dart';
import 'package:flutter_login_signup_sqflite_app/widget/generate_text_form_field_widget.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_login_signup_sqflite_app/Utils/encryption.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({Key? key}) : super(key: key);

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final formKey = GlobalKey<FormState>();
  final txtUserName = TextEditingController();
  final txtPassword = TextEditingController();
  final txtConfirmPassword = TextEditingController();
  final txtEmail = TextEditingController();

  late DbHelper dbHelper;
  encrypt.Encrypted? encryptedPwd;

  @override
  void initState() {
    super.initState();
    dbHelper = DbHelper();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Signup'),
        ),
        body: Form(
          key: formKey,
          child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Center(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      const Image(
                        image: AssetImage(
                            'assets/images/business-3d-recruiter-found-an-employee.png'),
                        fit: BoxFit.cover,
                        height: 230,
                      ),
                      const SizedBox(height: 30),
                      GenTextFormField(
                          controller: txtUserName,
                          hintName: "User Name",
                          inputType: TextInputType.name,
                          icon: Icons.person),
                      const SizedBox(height: 10),
                      GenTextFormField(
                          controller: txtEmail,
                          inputType: TextInputType.emailAddress,
                          hintName: "Email",
                          icon: Icons.email),
                      const SizedBox(height: 10),
                      GenTextFormField(
                          controller: txtPassword,
                          obscureText: true,
                          hintName: "Password",
                          icon: Icons.lock),
                      const SizedBox(height: 10),
                      GenTextFormField(
                          controller: txtConfirmPassword,
                          obscureText: true,
                          hintName: "Confirm Password",
                          icon: Icons.lock),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.all(30),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: ElevatedButton(
                          onPressed: () {
                            signUp();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30)),
                          ),
                          child: const Text(
                            "Signup",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Does you have account?"),
                            TextButton(
                              onPressed: () {
                                Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const LoginForm()),
                                    (Route<dynamic> route) => false);
                              },
                              child: const Text(
                                "Sign In",
                                style: TextStyle(
                                  color: Colors.green,
                                ),
                              ),
                            ),
                          ]),
                    ]),
              )),
        ));
  }

  Future<void> signUp() async {
    final form = formKey.currentState;

    if (form!.validate()) {
      if (txtPassword.text.toLowerCase() !=
          txtConfirmPassword.text.toLowerCase()) {
        alertDialog(context, "Password not match");
      } else {
        formKey.currentState!.save();

        try {
          encryptedPwd = Encryption.encryptFernet(txtPassword.text);
        } catch (e) {
          debugPrint(e.toString());
          if (!mounted) return;
          alertDialog(context, "error: save failed");
          return;
        }

        UserModel user = UserModel(
            userName: txtUserName.text,
            email: txtEmail.text,
            password: encryptedPwd?.base64 ?? txtPassword.text);
        await dbHelper.saveUser(user).then((userData) {
          if (!mounted) return;
          alertDialog(context, "Successfully Signup");
          Navigator.push(
              context, MaterialPageRoute(builder: (_) => const LoginForm()));
        }).catchError((e) {
          debugPrint(e.toString());
          if (!mounted) return;
          alertDialog(context, "error: save failed");
        });
      }
    }
  }

  void clear() {
    txtUserName.clear();
    txtEmail.clear();
    txtPassword.clear();
    txtConfirmPassword.clear();
  }
}
