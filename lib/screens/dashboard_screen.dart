import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/widgets/grid_view.dart';
import 'package:bibicard_app/resources/widgets/search_field.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'company_list.dart';

class DashBoardScreen extends StatefulWidget {
  @override
  _DashBoardScreenState createState() => _DashBoardScreenState();
}

class _DashBoardScreenState extends State<DashBoardScreen>
    with TickerProviderStateMixin {
  TabController _tabController;
  final fontSize1 = 13.0;
  List<Widget> categories = [];
  List<Widget> tabViews = [];

  @override
  void initState() {
    _tabController = TabController(length: 0, vsync: this);
    super.initState();
    _loadCategories();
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
          child: SearchField(),
        ),
        bottom: TabBar(
            isScrollable: true,
            unselectedLabelColor: Colors.white.withOpacity(0.3),
            indicatorColor: Colors.orange,
            labelColor: Colors.orange,
            controller: _tabController,
            tabs: categories),
      ),
      body: TabBarView(
        physics: NeverScrollableScrollPhysics(),
        children: tabViews,
        dragStartBehavior: DragStartBehavior.start,
        controller: _tabController,
      ),
    );
  }

  _loadCategories() {
    Api.Instanse.getRootCategories().then((value) {
      setState(() {
        categories = value['data'].map<Widget>((c) {
          return new Tab(
            child: Text(c['name']),
          );
        }).toList();
        tabViews = value['data']
            .map<Widget>((c) => CompanyList(
                  categoryId: int.parse(c['id']),
                ))
            .toList();
        _tabController = TabController(length: tabViews.length, vsync: this);
      });
    });
  }

  _search(value) {
    print('search: ' + value);
  }
}
