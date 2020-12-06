import 'package:cached_network_image/cached_network_image.dart';
import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/common/common_utils.dart';
import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:bibicard_app/resources/widgets/app_bar.dart';
import 'package:bibicard_app/resources/widgets/bounce_effect.dart';
import 'package:bibicard_app/screens/detailed_screen.dart';
import 'package:bibicard_app/screens/home_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class MessageDetailsScreen extends StatefulWidget {
  int id;

  MessageDetailsScreen({this.id});

  @override
  State<StatefulWidget> createState() {
    return _MessageDetailsScreenState();
  }
}

class _MessageDetailsScreenState extends State<MessageDetailsScreen> {
  dynamic message = null;

  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _loadMessage(this.widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: _appBar(),
      body: message != null
          ? Column(
              children: <Widget>[_date(), _details(message)],
            )
          : _emptyData(),
    );
  }

  _loadMessage(int id) {
    Api.Instanse.getMessage(id).then((value) {
      setState(() {
        message = value['data'];
      });
    }).catchError((error) {
      print(error);
    });
  }

  _date() {
    return Card(
        color: AppColors.grayOne,
        child: Padding(
            padding: EdgeInsets.all(2.0),
            child: Text(this.message['created_at'],
                style: TextStyle(fontSize: 12))));
  }

  _details(item) {
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: double.infinity, minHeight: 100.0),
      child: Card(
          child: Padding(
        padding: EdgeInsets.all(10.0),
        child: Text(item['text']),
      )),
    );
  }

  _emptyData() {
    return Container();
  }

  _appBar() {
    String companyName =
        this.message != null ? this.message['company_name'] : "";
    String cashback = this.message != null ? this.message['cashback'] : "";
    String discount = this.message != null ? this.message['discount'] : "";
    int companyId =
        this.message != null ? int.parse(this.message['company_id']) : null;
    return AppBar(
      elevation: 3,
      centerTitle: false,
      backgroundColor: Colors.white,
      leading: Padding(
        padding: const EdgeInsets.all(3.0),
        child: InkWell(
          child: _companyImage(),
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailedCompany(id: companyId),
                ));
          },
        ),
      ),
      title: InkWell(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            Text(
              companyName,
              style: TextStyle(color: Colors.black, fontSize: 17),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                Text(
                  cashback != "" ? "Кэшбэк " + cashback + "%" : "",
                  style: TextStyle(color: Colors.green, fontSize: 13),
                ),
                Text(
                  discount != ""
                      ? "Скидка " + this.message['discount'] + "%"
                      : "",
                  style: TextStyle(color: Colors.red, fontSize: 13),
                ),
              ],
            )
          ],
        ),
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailedCompany(id: companyId),
              ));
        },
      ),
      actions: <Widget>[
        BounceButton(
            icon: Icon(
              MyIcons.cross,
              color: Colors.grey,
              size: 27,
            ),
            shadowLevel: 3,
            isServiceButton: false,
            onPressed: () {
              Navigator.pop(context);
            }),
      ],
    );
  }

  _companyImage() {
    if (this.message != null && this.message['company_img_guid'] != null)
      return CachedNetworkImage(
        imageUrl:
            Api.Instanse.getCompanyImageUrl(this.message['company_img_guid']),
        placeholder: (context, url) => Center(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.grayTwo,
              borderRadius: BorderRadius.circular(50),
            ),
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircularProgressIndicator(
                backgroundColor: AppColors.primaryColor,
              ),
            ),
          ),
        ),
        errorWidget: (context, url, error) =>
            Center(child: Icon(MyIcons.warning, color: Colors.red)),
        imageBuilder: (context, imageProvider) => Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            image: DecorationImage(
              image: imageProvider,
              fit: BoxFit.cover,
            ),
          ),
        ),
      );
    return appLogo();
  }
}
