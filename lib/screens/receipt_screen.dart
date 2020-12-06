import 'dart:convert';

import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:bibicard_app/resources/widgets/bounce_effect.dart';
import 'package:bibicard_app/screens/company_screen.dart';
import 'package:bibicard_app/screens/detailed_screen.dart';
import 'package:bibicard_app/screens/payments_screen.dart';
import 'package:flutter/material.dart';

class ReceiptScreen extends StatefulWidget {
  int id;

  ReceiptScreen({Key key, this.id});

  @override
  State<StatefulWidget> createState() {
    return _ReceiptScreenState();
  }
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  var payment = null;

  @override
  void initState() {
    super.initState();
    Api.Instanse.getPayment(this.widget.id).then((value) {
      setState(() {
        this.payment = value['data'];
      });
    }).catchError((error) {
      print(error);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text("Оплата", style: TextStyle(color: Colors.white, fontSize: 17)),
        backgroundColor: AppColors.flatPurple,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: this.payment != null
          ? _getView(int.parse(this.payment['type_id'].toString()))
          : Container(),
    );
  }

  Widget _sectionLabel(String title) {
    return Container(
      color: Colors.black12,
      padding: EdgeInsets.only(left: 8.0, right: 8.0, top: 12.0, bottom: 12.0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: Colors.black, fontSize: 15),
            ),
          )
        ],
      ),
    );
  }

  Widget _field(String title, String value) {
    return Container(
      padding: EdgeInsets.only(left: 8.0, right: 8.0, top: 16.0, bottom: 16.0),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        new Text(title),
        new Text(
          value,
          style: TextStyle(fontWeight: FontWeight.bold),
        )
      ]),
    );
  }

  Widget _titleCard(
      String title, String subtitle, IconData iconData, Function onClick) {
    return InkWell(
      onTap: () {
        if (onClick != null) onClick();
      },
      child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Icon(iconData, color: Colors.grey),
              Column(
                children: <Widget>[
                  Text(
                    title,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Align(
                    alignment: Alignment.topLeft,
                    child: Container(
                      child: Text(subtitle,
                          style: TextStyle(
                            fontSize: 12,
                          )),
                    ),
                  )
                ],
              ),
              onClick != null
                  ? Icon(
                      MyIcons.chevron_right,
                      size: 20,
                      color: Colors.black,
                    )
                  : Container()
            ],
          )),
    );
  }

  _invitationReceipt() {
    String name = "";
    String price = "";

    String createdAt = "";

    if (this.payment != null) {
      var dev_msg = payment['developer_message'] != null
          ? jsonDecode(payment['developer_message'])
          : null;

      name = dev_msg['username'] != null ? dev_msg['username'] : "";
      price = this.payment['summ'].toString();
      createdAt = this.payment['created_at'];
    }

    return Column(
      children: <Widget>[
        _titleCard(name, 'Приглашение друга', MyIcons.users_1, null),
        _sectionLabel("Детали"),
        _field("Оплата", price),
        _field("Дата и время", createdAt),
      ],
    );
  }

  _purchaseReceipt() {
    int companyId = null;
    String name = "";
    String address = "";
    String price = "";
    String cashback = "";
    String cashback_val = "";
    String discount = "";
    String code = "";
    String createdAt = "";

    if (this.payment != null) {
      var dev_msg = payment['developer_message'] != null
          ? jsonDecode(payment['developer_message'])
          : null;
      companyId = dev_msg['company_id'] != null
          ? int.parse(dev_msg['company_id'].toString())
          : null;
      address =
          dev_msg['company_address'] != null ? dev_msg['company_address'] : "";
      name = dev_msg['company_name'] != null ? dev_msg['company_name'] : "";
      price = this.payment['summ'].toString();
      cashback = dev_msg['cashback'].toString();
      cashback_val = dev_msg['cashback_value'].toString();
      discount = dev_msg['discount'].toString();
      code = this.payment['id'];
      createdAt = this.payment['created_at'];
    }

    return Column(
      children: <Widget>[
        _titleCard(name, address, MyIcons.shop, () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (ctx) => DetailedCompany(
                id: companyId,
              ),
            ),
          );
        }),
        _sectionLabel("Детализация транзакции"),
        _field("Оплата", price),
        _field("Скидка", discount + "%"),
        _field("Кэшбек " + cashback + "%", cashback_val),
        _sectionLabel("Реквизиты платежа"),
        _field("Дата и время", createdAt),
        _field("Номер заказа:", code),
      ],
    );
  }

  _getView(int typeId) {
    switch (typeId) {
      case 1:
        return _invitationReceipt();
      case 2:
        return _purchaseReceipt();
    }
  }
}
