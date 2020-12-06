import 'dart:convert';

import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/common/common_utils.dart';
import 'package:bibicard_app/models/Payment.dart';
import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:bibicard_app/screens/receipt_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class PaymentsScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _PaymentsScreenState();
  }
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  List<dynamic> payments = [];

  @override
  void initState() {
    super.initState();
    _loadUserPayments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text("История",
              style: TextStyle(color: Colors.white, fontSize: 17)),
          backgroundColor: AppColors.flatPurple,
        ),
        body: ListView.separated(
            separatorBuilder: (ctx, index) => Divider(
                  color: Colors.black12,
                ),
            itemBuilder: (ctx, i) {
              return _getListTile(
                  this.payments[i]['type_id'], this.payments[i]);
            },
            itemCount: this.payments.length));
  }

  void _loadUserPayments() {
    Api.Instanse.getUserPayments(CurrentUser.id).then((value) {
      print(value);
      setState(() {
        this.payments = value['data'];
      });
    });
  }

  _purchaseTile(payment) {
    var dev_msg = payment['developer_message'] != null
        ? jsonDecode(payment['developer_message'])
        : null;
    var name = dev_msg['company_name'];
    return ListTile(
      title: Text(name),
      leading: Container(
          margin: EdgeInsets.only(left: 6.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[Icon(MyIcons.shop, color: Colors.grey)],
          )),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            payment['summ'],
            style: TextStyle(fontSize: 14, color: Colors.red),
          ),
          Text(
            '+45',
            style: TextStyle(fontSize: 14, color: Colors.green),
          )
        ],
      ),
      subtitle: Text('Покупка'),
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
              builder: (ctx) => ReceiptScreen(
                id: int.tryParse(payment['id']),
              ),
            ));
      },
    );
  }

  _invitationTile(payment) {
    var developer_message = jsonDecode(payment['developer_message']);
    return ListTile(
      title: Text(developer_message['username']),
      leading: Container(
          margin: EdgeInsets.only(left: 6.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[Icon(MyIcons.users_1, color: Colors.grey)],
          )),
      trailing: Text(
        '+' + payment['summ'],
        style: TextStyle(color: Colors.green),
      ),
      subtitle: Text("Вознаграждение"),
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
              builder: (ctx) => ReceiptScreen(
                id: int.tryParse(payment['id']),
              ),
            ));
      },
    );
  }

  _getListTile(typeId, payment) {
    switch (typeId) {
      case '1':
        return _invitationTile(payment);
      case '2':
        return _purchaseTile(payment);
    }
  }
}
