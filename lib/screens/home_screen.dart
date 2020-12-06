import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:bibicard_app/resources/widgets/animated_transition.dart';
import 'package:bibicard_app/screens/cashback_screen.dart';
import 'package:bibicard_app/screens/dashboard_screen.dart';
import 'package:bibicard_app/screens/map_screen.dart';
import 'package:bibicard_app/screens/messages_screen.dart';
import 'package:bibicard_app/screens/payments_screen.dart';
import 'package:bibicard_app/screens/profile_screen.dart';
import 'package:bibicard_app/screens/qr_scanner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/svg.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return HomeState();
  }
}

class HomeState extends State<HomeScreen> {
  int selectedIndex =
      0; //to handle which item is currently selected in the bottom app bar

  List<Widget> _mainScreens = [
    DashBoardScreen(),
    MessagesScreen(),
    MapScreen(),
    ProfileScreen()
  ];

  @override
  initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        child: _mainScreens[selectedIndex],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      //specify the location of the FAB
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: Colors.orange[200],
            width: 5,
          ),
        ),
        child: FloatingActionButton(
          backgroundColor: Colors.orangeAccent,
          onPressed: () async {
            Navigator.push(context, ScaleRoute(widget: QRViewExample()));
          },
          tooltip: "Qr Scanner",
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(60.0),
            side: BorderSide(color: Colors.orange),
          ),
          child: Container(
            margin: EdgeInsets.all(15.0),
            child: SvgPicture.asset(
              'assets/images/qr_scanner.svg',
              color: Colors.purple,
            ),
          ),
          elevation: 4.0,
          disabledElevation: 10.0,
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        elevation: 10,
        child: Container(
          margin: EdgeInsets.only(left: 5.0, right: 5.0, bottom: 5),
          child: Row(
            // mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    onPressed: () {
                      setState(() {
                        selectedIndex = 0;
                      });
                    },
                    iconSize: 25.0,
                    icon: Icon(
                      MyIcons.home,
                      color: selectedIndex == 0
                          ? AppColors.flatOrange
                          : Colors.grey.shade700,
                    ),
                  ),
                  Text(
                    "Покупки",
                    style: TextStyle(
                        color: selectedIndex == 0
                            ? AppColors.flatOrange
                            : Colors.grey.shade400,
                        fontSize: 11),
                  )
                ],
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    onPressed: () {
                      setState(() {
                        selectedIndex = 1;
                      });
                    },
                    iconSize: 25.0,
                    icon: Icon(
                      MyIcons.envelope,
                      color: selectedIndex == 1
                          ? AppColors.flatOrange
                          : Colors.grey.shade700,
                    ),
                  ),
                  Text(
                    "Сообщения",
                    style: TextStyle(
                        color: selectedIndex == 1
                            ? AppColors.flatOrange
                            : Colors.grey.shade400,
                        fontSize: 11),
                  )
                ],
              ),
              SizedBox(
                width: 50.0,
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    onPressed: () {
                      setState(() {
                        selectedIndex = 2;
                      });
                    },
                    iconSize: 25.0,
                    icon: Icon(
                      MyIcons.map,
                      color: selectedIndex == 2
                          ? AppColors.flatOrange
                          : Colors.grey.shade700,
                    ),
                  ),
                  Text(
                    "Карта",
                    style: TextStyle(
                        color: selectedIndex == 2
                            ? AppColors.flatOrange
                            : Colors.grey.shade400,
                        fontSize: 11),
                  )
                ],
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    onPressed: () async {
                      setState(() {
                        selectedIndex = 3;
                      });
                    },
                    iconSize: 23.0,
                    icon: Icon(
                      MyIcons.user_1,
                      color: selectedIndex == 3
                          ? AppColors.flatOrange
                          : Colors.grey.shade700,
                    ),
                  ),
                  Text(
                    "Профиль",
                    style: TextStyle(
                        color: selectedIndex == 3
                            ? AppColors.flatOrange
                            : Colors.grey.shade400,
                        fontSize: 11),
                  )
                ],
              ),
            ],
          ),
        ),
        shape: CircularNotchedRectangle(),
        color: Colors.white,
      ),
    );
  }
}
