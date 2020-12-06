import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_pro/carousel_pro.dart';
import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/common/common_utils.dart';
import 'package:bibicard_app/models/Company.dart';
import 'package:bibicard_app/models/CompanyImage.dart';
import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:bibicard_app/resources/widgets/bounce_effect.dart';
import 'package:bibicard_app/resources/widgets/single_img_view.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'company_screen.dart';

class DetailedCompany extends StatefulWidget {
  final int id;

  DetailedCompany({Key key, this.id}) : super(key: key);

  @override
  _MainCollapsingToolbarState createState() => _MainCollapsingToolbarState();
}

class _MainCollapsingToolbarState extends State<DetailedCompany> {
  Company company = Company.createEmpty();

  @override
  void initState() {
    super.initState();
    _loadCompany(this.widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DefaultTabController(
        length: 2,
        child: NestedScrollView(
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return <Widget>[
              SliverAppBar(
                  expandedHeight: 250.0,
                  floating: false,
                  pinned: true,
                  backgroundColor: AppColors.flatPurple,
                  actions: <Widget>[
                    company.userId == CurrentUser.id
                        ? BounceButton(
                            icon: Icon(MyIcons.camera),
                            shadowLevel: 3,
                            isServiceButton: false,
                            onPressed: () {
                              _showModalBottomSheet(context);
                            })
                        : Container(),
                    company.userId == CurrentUser.id
                        ? BounceButton(
                            icon: Icon(
                              MyIcons.pencil_1,
                              size: 24,
                            ),
                            shadowLevel: 3,
                            isServiceButton: false,
                            onPressed: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        CompanyScreen(id: company.id),
                                  )).then((value) {
                                _loadCompany(CurrentUser.companyId);
                              });
                            })
                        : Container(),
                    company.userId != CurrentUser.id
                        ? BounceButton(
                            icon: Icon(MyIcons.heart_1),
                            shadowLevel: 3,
                            isServiceButton: false,
                            onPressed: () {
                              print('like');
                              print('current user id: ' +
                                  CurrentUser.id.toString());
                              print('companyID: ' + company.userId.toString());
                            })
                        : Container()
                  ],
                  leading: IconButton(
                      icon: Icon(MyIcons.chevron_left),
                      onPressed: () => Navigator.pop(context)),
                  flexibleSpace: FlexibleSpaceBar(
                      collapseMode: CollapseMode.pin,
                      background: Stack(
                        children: <Widget>[
                          this.company.images != null &&
                                  this.company.images.length > 0
                              ? _gallery()
                              : Container(),
                          Positioned(
                              left: 0,
                              bottom: 50,
                              child: Container(
                                height: 50,
                                width: 150,
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.only(
                                        topRight: const Radius.circular(50.0),
                                        bottomRight:
                                            const Radius.circular(50.0)),
                                    boxShadow: [
                                      BoxShadow(
                                          color: Colors.grey,
                                          blurRadius: 5,
                                          spreadRadius: 1,
                                          offset: Offset(1.0, 1.0))
                                    ]),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: <Widget>[
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        Text(
                                          "СКИДКА:",
                                          style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          company.discount.toString() + "%",
                                          style: TextStyle(
                                              color: Colors.redAccent,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold),
                                        )
                                      ],
                                    ),
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        Text(
                                          "КЭШБЭК:",
                                          style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          company.cashback.toString() + "%",
                                          style: TextStyle(
                                              color: Colors.green,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold),
                                        )
                                      ],
                                    )
                                  ],
                                ),
                              )),
                        ],
                      ))),
            ];
          },
          body: CustomScrollView(slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              company.name,
                              style:
                                  TextStyle(color: Colors.black, fontSize: 18),
                            ),
                          ),
                          Column(
                            children: <Widget>[
                              Text("Рейтинг",
                                  style: TextStyle(
                                      color: Colors.black45,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text("5.0",
                                      style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                                  SizedBox(
                                    width: 5,
                                  ),
                                  Icon(
                                    MyIcons.star,
                                    size: 15,
                                    color: Colors.orange,
                                  )
                                ],
                              ),
                            ],
                          )
                        ],
                      ),
                      SizedBox(
                        height: 30,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: <Widget>[
                          Icon(MyIcons.location),
                          SizedBox(
                            width: 10,
                          ),
                          Text(
                            company.address,
                            style: TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 40,
                      ),
                      RichText(
                          text: TextSpan(
                              text: 'Средний чек: ',
                              style:
                                  TextStyle(color: Colors.black, fontSize: 14),
                              children: <TextSpan>[
                            TextSpan(
                                text:
                                    '  - ' + company.avgCheck.toString() + ' ₸',
                                style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16))
                          ])),
                      SizedBox(
                        height: 40,
                      ),
                      Center(
                        child: Text(
                          company.name,
                          style: TextStyle(
                              fontSize: 20,
                              color: Colors.black,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        alignment: WrapAlignment.center,
                        children: <Widget>[
                          Text(
                            company.description,
                            style: TextStyle(fontSize: 15),
                            textAlign: TextAlign.justify,
                          )
                        ],
                      ),
                    ],
                  )),
            ),
          ]),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
          selectedFontSize: 10,
          unselectedItemColor: Colors.deepPurple,
          selectedItemColor: Colors.deepPurple,
          elevation: 15,
          items: [
            BottomNavigationBarItem(
                icon: GestureDetector(
                    onTap: () {}, child: Icon(MyIcons.phone_handset)),
                title: Text("Позвонить")),
            BottomNavigationBarItem(
                icon: GestureDetector(onTap: () {}, child: Icon(MyIcons.map)),
                title: Text("Маршрут")),
            BottomNavigationBarItem(
                icon: GestureDetector(onTap: () {}, child: Icon(MyIcons.truck)),
                title: Text("Машина"))
          ]),
    );
  }

  _getImages() {
    return this.company.images.map((item) {
      return CachedNetworkImage(
          imageUrl: Api.Instanse.getCompanyImageUrl(item['guid']),
          placeholder: (context, url) => Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.grayTwo,
                  ),
                  alignment: Alignment.center,
                  child: CircularProgressIndicator(
                    backgroundColor: AppColors.primaryColor,
                  ),
                ),
              ),
          errorWidget: (context, url, error) =>
              Center(child: Icon(MyIcons.warning, color: Colors.red)),
          imageBuilder: (context, imageProvider) => GestureDetector(
                child: Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: imageProvider,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                onTap: () {
                  print(item);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        fullscreenDialog: true,
                        builder: (context) => SingleImageView(
                            Api.Instanse.getCompanyImageUrl(item['guid'])),
                      ));
                  _loadCompany(this.widget.id);
                },
              ));
    }).toList();
  }

  _loadCompany(int companyId) {
    Api.Instanse.getCompany(companyId).then((value) {
      setState(() {
        company = Company.GetCompany(value);
      });
    });
  }

  _gallery() {
    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      bottom: 0,
      child: Carousel(
        boxFit: BoxFit.cover,
        autoplay: false,
        animationCurve: Curves.easeIn,
        animationDuration: Duration(milliseconds: 500),
        dotSize: 6.0,
        overlayShadowColors: Colors.grey,
        dotIncreasedColor: Colors.orange,
        dotBgColor: Colors.transparent,
        dotPosition: DotPosition.bottomRight,
        overlayShadow: true,
        showIndicator: true,
        indicatorBgPadding: 5.0,
        images: _getImages(),
      ),
    );
  }

  void _showModalBottomSheet(context) {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext bc) {
          return Container(
            child: new Wrap(
              children: <Widget>[
                new ListTile(
                  leading: new Icon(Icons.camera_enhance),
                  title: new Text('Камера'),
                  onTap: () {
                    Navigator.pop(context);
                    _choose(ImageSource.camera);
                  },
                ),
                new ListTile(
                  leading: new Icon(Icons.add_photo_alternate),
                  title: new Text('Из галереи'),
                  onTap: () {
                    Navigator.pop(context);
                    _choose(ImageSource.gallery);
                  },
                ),
                Divider(color: Colors.transparent),
              ],
            ),
          );
        });
  }

  Future<void> _choose(ImageSource imageSource) async {
    var pf = await ImagePicker().getImage(
      source: imageSource,
    );
    _upload(File(pf.path));
  }

  void _upload(File file) {
    if (file == null) return;

    var companyImage = new CompanyImage();
    companyImage.companyId = this.widget.id;
    companyImage.base64Str = base64Encode(file.readAsBytesSync());
    companyImage.filename = file.path.split("/").last;
    companyImage.userId = CurrentUser.id;

    Api.Instanse.createCompanyImage(companyImage).then((value) {
      print(value);
      _loadCompany(this.widget.id);
      //showSuccess(ctx, "Данные успешно сохранены");
      //Navigator.pop(ctx);
    }).catchError((obj) {
      print(obj);
      //showDioError(ctx, obj);
    });
/*
    var userFile = new UserFile();
    userFile.base64Str = base64Encode(file.readAsBytesSync());
    userFile.filename = file.path.split("/").last;
    userFile.userId = CurrentUser.id;

    Api.Instanse.createUserFile(userFile).then((value) {
      setState(() {
        this.profile_img_guid = value['data'];
      });
      AuthService().reloadCurrentUser().then((val2) {
        print(val2);
      }).catchError((obj2) {
        print(obj2);
      });
    }).catchError((obj) {
      print(obj);
    });
    */
  }
}
