import 'package:flutter/material.dart';
import 'package:flutter_login_signup_sqflite_app/Utils/encryption.dart';
import 'package:flutter_login_signup_sqflite_app/Utils/helper.dart';
import 'package:flutter_login_signup_sqflite_app/Utils/logger.dart';
import 'package:flutter_login_signup_sqflite_app/data/db_helper.dart';
import 'package:flutter_login_signup_sqflite_app/screens/home_form.dart';
import 'package:flutter_login_signup_sqflite_app/screens/signup_form.dart';
import 'package:flutter_login_signup_sqflite_app/widget/generate_text_form_field_widget.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

class LoginForm extends StatefulWidget {
  const LoginForm({Key? key}) : super(key: key);

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final formKey = GlobalKey<FormState>();
  final txtUserName = TextEditingController();
  final txtPassword = TextEditingController();
  final log = logger(LoginForm);

  late DbHelper dbHelper;
  String decryptedPwd = "";

  @override
  void initState() {
    super.initState();
    dbHelper = DbHelper();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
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
                      image: AssetImage('assets/images/3d-flame-258.png'),
                      fit: BoxFit.cover,
                      height: 230,
                    ),
                    const SizedBox(height: 30),
                    GenTextFormField(
                        controller: txtUserName,
                        hintName: "User Name",
                        icon: Icons.person),
                    const SizedBox(height: 10),
                    GenTextFormField(
                        controller: txtPassword,
                        hintName: "Password",
                        icon: Icons.lock,
                        obscureText: true),
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.all(30),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: ElevatedButton(
                        onPressed: () {
                          login();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                        ),
                        child: const Text(
                          "Login",
                          style: TextStyle(color: Colors.white, fontSize: 20),
                        ),
                      ),
                    ),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Does not have account?"),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const SignUpForm()));
                            },
                            child: const Text(
                              "Sign Up",
                              style: TextStyle(
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ])
                  ]),
            )),
      ),
    );
  }

  Future<void> login() async {
    final form = formKey.currentState;
    if (form!.validate()) {
      await dbHelper.getUserByUserName(txtUserName.text).then((userData) {
        if (userData != null) {
          try {
            String pwd = userData.password!;
            decryptedPwd =
                Encryption.decryptFernet(encrypt.Key.fromBase64(pwd));
          } catch (e) {
            log.e(e.toString());
            log.e("Error in decrypting password");
            if (!mounted) return;
            alertDialog(context, "error: login failed");
            return;
          }
          if (decryptedPwd.toLowerCase() == txtPassword.text.toLowerCase()) {
            if (!mounted) return;
            Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomeForm()),
                (Route<dynamic> route) => false);
          } else {
            if (!mounted) return;
            showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text("Login Failed"),
                    content: const Text("Please check your user name and password"),
                    actions: <Widget>[
                      TextButton(
                        child: const Text("Close"),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      )
                    ],
                  );
                });
          }
        } else {
          if (!mounted) return;
          showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: const Text("Login Failed"),
                  content: const Text("Please check your user name and password"),
                  actions: <Widget>[
                    TextButton(
                      child: const Text("Close"),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    )
                  ],
                );
              });
        }
      }).catchError((e) {
        log.e(e.toString());
        if (!mounted) return;
        alertDialog(context, "error: login failed");
      });
    }
  }

  void clear() {
    txtUserName.clear();
    txtPassword.clear();
  }
}
