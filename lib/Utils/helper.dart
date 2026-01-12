import 'package:flutter/material.dart';
import 'package:toast/toast.dart';

void alertDialog(BuildContext context, String msg) {
  ToastContext().init(context);
  Toast.show(msg, duration: Toast.lengthLong, gravity: Toast.bottom);
}

bool validateEmail(String email) {
  final emailRegex = RegExp(
      r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$');
  return emailRegex.hasMatch(email);
}
