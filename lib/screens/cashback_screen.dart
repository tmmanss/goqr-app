import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/widgets/grid_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CashbackScreen extends StatefulWidget {
  @override
  _DashBoardScreenState createState() => _DashBoardScreenState();
}

class _DashBoardScreenState extends State<CashbackScreen>
    with TickerProviderStateMixin {
  TabController _tabController;
  final fontSize1 = 13.0;

  @override
  void initState() {
    _tabController = TabController(length: 12, vsync: this);

    super.initState();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        elevation: 0,
        title: Container(
          width: 400,
          decoration: BoxDecoration(
              color: Color.fromRGBO(240, 240, 240, 1),
              borderRadius: BorderRadius.all(Radius.circular(10.0))),
          child: TextField(
            maxLines: null,
            onChanged: (value) {},
            onEditingComplete: () {},
            inputFormatters: [
              LengthLimitingTextInputFormatter(71),
            ],
            style: TextStyle(fontSize: 15),
            cursorColor: Colors.orange,
            decoration: InputDecoration(
                hintText: "Поиск",
                prefixIcon: Icon(MyIcons.magnifier, color: Colors.orange),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 15.0, horizontal: 5.0),
                border: InputBorder.none),
          ),
        ),
        bottom: TabBar(
            isScrollable: true,
            unselectedLabelColor: Colors.white.withOpacity(0.3),
            indicatorColor: Colors.orange,
            labelColor: Colors.orange,
            controller: _tabController,
            tabs: [
              Tab(
                child: Text('Все категории'),
              ),
              Tab(
                child: Text('Красота'),
              ),
              Tab(
                child: Text('Мода'),
              ),
              Tab(
                child: Text('Спорт'),
              ),
              Tab(
                child: Text('Отдых'),
              ),
              Tab(
                child: Text('Для дома'),
              ),
              Tab(
                child: Text('Услуги'),
              ),
              Tab(
                child: Text('Еда'),
              ),
              Tab(
                child: Text('Авто'),
              ),
              Tab(
                child: Text('Здоровье'),
              ),
              Tab(
                child: Text('Детям'),
              ),
              Tab(
                child: Text('Туризм'),
              ),
            ]),
      ),
      body: TabBarView(
        physics: NeverScrollableScrollPhysics(),
        children: [
          GridViewWidget(),
          GridViewWidget(),
          GridViewWidget(),
          GridViewWidget(),
          GridViewWidget(),
          GridViewWidget(),
          GridViewWidget(),
          GridViewWidget(),
          GridViewWidget(),
          GridViewWidget(),
          GridViewWidget(),
          GridViewWidget(),
        ],
        dragStartBehavior: DragStartBehavior.start,
        controller: _tabController,
      ),
    );
  }
}
