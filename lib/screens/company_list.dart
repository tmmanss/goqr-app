import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/models/Company.dart';
import 'package:flutter/cupertino.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:bibicard_app/screens/detailed_screen.dart';
import 'package:flutter/material.dart';

class CompanyList extends StatefulWidget {
  int categoryId;

  CompanyList({Key key, this.categoryId}) : super(key: key);

  @override
  _CompanyListState createState() => _CompanyListState();
}

class _CompanyListState extends State<CompanyList> {
  List<dynamic> companies = [];

  @override
  void initState() {
    _loadCompanies();
    super.initState();
  }

  _loadCompanies() {
    Api.Instanse.getCompanies(categoryId: widget.categoryId).then((value) {
      setState(() {
        this.companies = value['data'];
      });
    });
  }

  _companyImage(item) {
    if (item['images'] != null && item['images'].length > 0)
      return CachedNetworkImage(
        imageUrl: Api.Instanse.getCompanyImageUrl(item['images'][0]['guid']),
        placeholder: (context, url) => Center(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.grayTwo,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: CircularProgressIndicator(
              backgroundColor: AppColors.primaryColor,
            ),
          ),
        ),
        errorWidget: (context, url, error) =>
            Center(child: Icon(MyIcons.warning, color: Colors.red)),
        imageBuilder: (context, imageProvider) => Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            image: DecorationImage(
              image: imageProvider,
              fit: BoxFit.cover,
            ),
          ),
        ),
      );
    return Container(
      child: Text(
        "Нет рисунка",
        style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: AppColors.grayOne),
      ),
    );
  }

  _emptyImage() {
    return Container();
  }

  @override
  Widget build(BuildContext context) {
    return this.companies.length > 0
        ? GridView.count(
            crossAxisCount: 2,
            scrollDirection: Axis.vertical,
            addAutomaticKeepAlives: true,
            shrinkWrap: true,
            padding: EdgeInsets.all(5),
            children: this.companies.map<Widget>((e) {
              return CompanyCard(context, e);
            }).toList())
        : Container();
  }

  Widget CompanyCard(context, item) {
    return Container(
      color: Colors.grey[100],
      child: Card(
        elevation: 3,
        color: Colors.white,
        child: InkWell(
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) =>
                      DetailedCompany(id: int.parse(item['id'])))),
          splashColor: Colors.orangeAccent,
          child: Stack(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(
                    top: 10, bottom: 60, left: 5, right: 5),
                child: Center(child: _companyImage(item)),
              ),
              Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(50)),
                    child: IconButton(
                        iconSize: 20,
                        icon: Icon(MyIcons.heart_2),
                        color: Colors.grey,
                        onPressed: () {
                          print('like company');
                        }),
                  )),
              Positioned(
                top: 110,
                left: 0,
                right: 0,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    SizedBox(
                      height: 25,
                    ),
                    Text(
                      item['name'],
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                    Container(
                      height: 5,
                      width: 20,
                      margin: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          "КЭШБЕК ",
                          style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                        Text(
                          item['cashback'] + "%",
                          style: TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
