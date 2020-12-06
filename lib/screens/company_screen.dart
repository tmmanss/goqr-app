import 'dart:convert';
import 'dart:io';

import 'package:carousel_pro/carousel_pro.dart';
import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/models/Company.dart';
import 'package:bibicard_app/models/CompanyImage.dart';
import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:bibicard_app/resources/widgets/bounce_effect.dart';
import 'package:bibicard_app/resources/widgets/form_text_field.dart';
import 'package:bibicard_app/resources/widgets/primary_button.dart';
import 'package:bibicard_app/screens/profile_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:bibicard_app/common/common_utils.dart';
import 'package:image_picker/image_picker.dart';

class CompanyScreen extends StatefulWidget {
  int id;

  CompanyScreen({this.id});

  @override
  _CompanyScreenState createState() => _CompanyScreenState();
}

class _CompanyScreenState extends State<CompanyScreen> {
  Company company = Company.createEmpty();

  File file = null;

  final _formKey = GlobalKey<FormState>();

  final idCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  final descriptionCtrl = TextEditingController();
  final cashbackCtrl = TextEditingController();
  final discountCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final avgCheckCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Api.Instanse.getCompany(CurrentUser.companyId).then((value) {
      setState(() {
        company = Company.GetCompany(value);
        nameCtrl.text = company.name;
        descriptionCtrl.text = company.description;
        avgCheckCtrl.text = company.avgCheck.toString();
        cashbackCtrl.text = company.cashback.toString();
        discountCtrl.text = company.discount.toString();
        addressCtrl.text = company.address;
        phoneCtrl.text = company.phone;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Company page",
      home: Scaffold(
          appBar: AppBar(
            title: Text(
                this.widget.id != null
                    ? "Редактировать компанию "
                    : "Создать компанию",
                style: TextStyle(color: Colors.white, fontSize: 17)),
            backgroundColor: AppColors.flatPurple,
            actions: <Widget>[
              BounceButton(
                  icon: Icon(
                    MyIcons.cross,
                    color: Colors.white,
                    size: 27,
                  ),
                  shadowLevel: 3,
                  isServiceButton: false,
                  onPressed: () {
                    Navigator.pop(context);
                  }),
            ],
          ),
          body: SingleChildScrollView(
              padding: EdgeInsets.all(8),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    FormTextField(
                      "Наименование",
                      nameCtrl,
                      isRequired: true,
                      isAutofocus: true,
                    ),
                    FormTextField("Описание", descriptionCtrl,
                        isRequired: true, isMultiline: true),
                    FormTextField("Средний чек", avgCheckCtrl,
                        isRequired: true, isNumeric: true),
                    FormTextField("Кэшбек", cashbackCtrl,
                        isRequired: true, isNumeric: true),
                    FormTextField("Скидка", discountCtrl,
                        isRequired: true, isNumeric: true),
                    FormTextField("Адрес", addressCtrl, isRequired: true),
                    FormTextField("Телефон", phoneCtrl, isRequired: true),
                    _buildSubmitBtn(),
                  ],
                ),
              ))),
    );
  }

  _appBar() {
    return SliverAppBar(
        expandedHeight: 250.0,
        floating: false,
        pinned: true,
        backgroundColor: AppColors.flatPurple,
        leading: IconButton(
            icon: Icon(MyIcons.chevron_left),
            onPressed: () => Navigator.pop(context)),
        flexibleSpace: FlexibleSpaceBar(
          centerTitle: false,
          title: Text("Белая Роза",
              textAlign: TextAlign.start,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.0,
              )),
          collapseMode: CollapseMode.pin,
        ));
  }

  Builder _buildSubmitBtn() {
    return Builder(
      builder: (ctx) => PrimaryButton(
        isLoading: false,
        color: AppColors.flatOrange,
        buttonText: 'Сохранить',
        height: 40,
        width: double.infinity,
        onPressed: () {
          saveCompany(ctx);
        },
      ),
    );
  }

  Company getData() {
    Company company = new Company();
    company.name = nameCtrl.text;
    company.description = descriptionCtrl.text;
    company.cashback = int.parse(cashbackCtrl.text);
    company.discount = int.parse(discountCtrl.text);
    company.address = addressCtrl.text;
    company.avgCheck = int.parse(avgCheckCtrl.text);
    company.phone = phoneCtrl.text;
    company.userId = CurrentUser.id;
    return company;
  }

  saveCompany(ctx) {
    if (_formKey.currentState.validate()) {
      var company = getData();
      if (this.widget.id != null) {
        company.id = this.widget.id;
        Api.Instanse.updateCompany(company).then((value) {
          showSuccess(ctx, "Данные успешно сохранены");
          //Navigator.pop(ctx);
        }).catchError((obj) {
          showDioError(ctx, obj);
        });
      } else {
        Api.Instanse.createCompany(company).then((value) {
          showSuccess(ctx, "Данные успешно сохранены");
        }).catchError((obj) {
          showDioError(ctx, obj);
        });
      }
    }
  }
}
