import 'package:cached_network_image/cached_network_image.dart';
import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/common/common_utils.dart';
import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:bibicard_app/resources/widgets/app_bar.dart';
import 'package:bibicard_app/resources/widgets/search_field.dart';
import 'package:bibicard_app/screens/detailed_screen.dart';
import 'package:bibicard_app/screens/home_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SearchResultScreen extends StatefulWidget {
  String searchStr;

  SearchResultScreen({this.searchStr});

  _SearchResultScreenState createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen> {
  List<dynamic> companies = [];

  @override
  void initState() {
    super.initState();
    _loadCompanies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomPadding: false,
        appBar: MyAppBar(
            title: "Результаты: " + this.widget.searchStr, context: context),
        body: SingleChildScrollView(
          child: Column(
              children: this.companies != null && this.companies.length > 0
                  ? this.companies.map<Widget>((e) => _getListTile(e)).toList()
                  : [_noData()]),
        ));
  }

  _loadCompanies() {
    Api.Instanse.getCompanies(search: this.widget.searchStr).then((value) {
      print(value);
      setState(() {
        this.companies = value['data'];
      });
    }).catchError((error) {
      print(error);
    });
  }

  _noData() {
    return Padding(
      padding: EdgeInsets.all(20.0),
      child: Align(
        alignment: Alignment.center,
        // Align however you like (i.e .centerRight, centerLeft)
        child: Text("Нет результатов"),
      ),
    );
  }

  Card _getListTile(item) {
    return Card(
      child: InkWell(
        child: ListTile(
            leading: _image(item),
            title: Text(item['name']),
            subtitle: Row(
              children: <Widget>[
                _rating("4.9"),
                Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Row(
                      children: <Widget>[
                        Text(
                          String.fromCharCode(0x2022),
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                        Text(" " + item['category_name'])
                      ],
                    ))
              ],
            )),
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailedCompany(
                  id: int.parse(item['id']),
                ),
              ));
        },
      ),
    );
  }

  _rating(val) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(val),
        SizedBox(
          width: 4,
        ),
        Icon(
          MyIcons.star,
          size: 15,
          color: Colors.orange,
        )
      ],
    );
  }

  _image(item) {
    if (item['images'] != null && item['images'].length > 0) {
      print(item['images'][0]['guid']);
      return Image.network(
        Api.Instanse.getCompanyImageUrl(item['images'][0]['guid']),
        width: 50,
      );
    }
    return Image.asset(
      'assets/images/logo.png',
      width: 56,
    );
  }
}
