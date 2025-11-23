import 'package:easy_bmi/core/colrs.dart';
import 'package:flutter/material.dart';

PreferredSizeWidget getappbarr() {
  return AppBar(
    title: Text('BMI Calculator', 
      style: TextStyle(color: buttonColor, fontWeight: FontWeight.bold, fontSize: 24)
    ),
    centerTitle: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
  );
}