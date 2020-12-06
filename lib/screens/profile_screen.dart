import 'dart:convert';
import 'dart:io';

import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/common/auth.dart';
import 'package:bibicard_app/common/common_utils.dart';
import 'package:bibicard_app/models/User.dart';
import 'package:bibicard_app/models/UserFile.dart';
import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:bibicard_app/resources/widgets/circle_avatar.dart';
import 'package:bibicard_app/screens/company_screen.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share/share.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'detailed_screen.dart';

class ProfileScreen extends StatefulWidget {
  @override
  ProfileState createState() => ProfileState();
}

class ProfileState extends State<ProfileScreen> {
  String profile_img_guid = null;

  @override
  void initState() {
    super.initState();
    if (CurrentUser == null) _loadProfile();
    profile_img_guid = CurrentUser.profile_img_guid;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Container(
              padding:
                  EdgeInsets.only(left: 10, right: 10, bottom: 10, top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text("Профиль", style: AppTextTheme.titleSemiBoldBlack),
                  // BounceButton(
                  //   isServiceButton: false,
                  //   onPressed: () {
                  //   },
                  //   icon: Icon(MyIcons.cog_1,),
                  // ),
                ],
              ),
            ),
            Padding(
                padding: EdgeInsets.only(left: 10, right: 10, top: 10),
                child: Row(
                  children: <Widget>[
                    OnlinePersonAction(
                        personImagePath:
                            Api().getUserImageUrl(profile_img_guid),
                        actColor: Colors.green,
                        onPressed: () => _showModalBottomSheet(context),
                        shadowLevel: 5.0),
                    Padding(
                      padding: const EdgeInsets.only(left: 15),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            CurrentUser.username,
                            style: AppTextTheme.titleSemiBoldBlack,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 5, bottom: 5),
                            child: InkWell(
                              onTap: () {
                                //_editProfile();
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Text(
                                "Редактировать профиль",
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                          ),
                          Text(
                            "Ваш баланс: ",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "0",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 19,
                                color: Colors.orange),
                          ),
                        ],
                      ),
                    )
                  ],
                )),
            SizedBox(
              height: 30,
            ),
            _setOption(context)
          ],
        ),
      ),
    );
  }

  _loadProfile() async {
    new AuthService().loadCurrentUser();
  }

  _editProfile() {
    print(CurrentUser.companyId);
    print("_editProfile");
  }

  Container _setOption(BuildContext context) {
    return Container(
      child: Column(
        children: <Widget>[
          Divider(),
          CurrentUser.isPartner
              ? menuItem("Моя компания", () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => CurrentUser.companyId != null
                              ? DetailedCompany(
                                  id: CurrentUser.companyId,
                                )
                              : CompanyScreen(id: null)));
                })
              : new Container(),
          CurrentUser.isPartner ? Divider() : Container(),
          menuItem("Оплаты", null),
          Divider(),
          menuItem("Сообщения", null),
          Divider(),
          menuItem("Избранное", null),
          Container(
            color: Colors.grey[200],
            width: MediaQuery.of(context).size.width,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
              child: Text(
                "Информация",
                style: TextStyle(
                    color: Colors.black54,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
          InkWell(
            onTap: () {},
            child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text("Связаться с нами"),
                    Icon(
                      MyIcons.chevron_right,
                      size: 20,
                      color: Colors.black,
                    )
                  ],
                )),
          ),
          Divider(),
          InkWell(
              onTap: () {},
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text("Помощь"),
                    Icon(
                      MyIcons.chevron_right,
                      size: 20,
                      color: Colors.black,
                    )
                  ],
                ),
              )),
          Divider(),
          InkWell(
              onTap: () {},
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text("О нас"),
                    Icon(
                      MyIcons.chevron_right,
                      size: 20,
                      color: Colors.black,
                    )
                  ],
                ),
              )),
          Divider(),
          InkWell(
              onTap: () {
                AuthService().signOut();
              },
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text("Выход"),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget menuItem(String title, Function onClick) {
    return InkWell(
      onTap: () {
        if (onClick != null) onClick();
      },
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(title),
            Icon(
              MyIcons.chevron_right,
              size: 20,
              color: Colors.black,
            )
          ],
        ),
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
                Divider(
                  color: Colors.black,
                ),
                new ListTile(
                  leading: new Icon(Icons.delete),
                  title: new Text('Удалить фото'),
                  onTap: () => {},
                ),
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
  }
}
