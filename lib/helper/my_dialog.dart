import 'package:flutter/material.dart';

import '../widget/custom_loading.dart';

class MyDialog {
  static bool _isLoadingDialogShown = false;

//info
  static void info(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.blue.withValues(alpha: 0.7),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

//success
  static void success(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.green.withValues(alpha: 0.7),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

//error
  static void error(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.redAccent.withValues(alpha: 0.7),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  //loading dialog
  static void showLoadingDialog(BuildContext context) {
    if (!_isLoadingDialogShown) {
      _isLoadingDialogShown = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CustomLoading()),
      );
    }
  }

  //hide loading dialog
  static void hideLoadingDialog(BuildContext context) {
    if (_isLoadingDialogShown && Navigator.of(context).canPop()) {
      _isLoadingDialogShown = false;
      Navigator.of(context).pop();
    }
  }
}
