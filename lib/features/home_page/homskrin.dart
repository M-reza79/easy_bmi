import 'package:easy_bmi/features/home_page/appbar/appbarr.dart';
import 'package:easy_bmi/features/home_page/homefil.dart';
import 'package:flutter/material.dart';

class homskrin extends StatelessWidget {
  const homskrin({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // یا هر رنگ پس‌زمینه‌ای که مد نظر است
      resizeToAvoidBottomInset: false,
      appBar: getappbarr(),
      body: SafeArea(
        // SingleChildScrollView و Column را حذف کردیم
        // حالا HomeFile می‌تواند تمام صفحه را پر کند
        child: HomeFile(),
      ),
    );
  }
}
