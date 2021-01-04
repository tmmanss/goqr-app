import 'package:cached_network_image/cached_network_image.dart';
import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:flutter/material.dart';

class OnlinePersonAction extends StatefulWidget {
  final String personImagePath;
  final Color actColor;
  final Function onPressed;
  final double shadowLevel;

  const OnlinePersonAction({
    Key key,
    this.personImagePath,
    @required this.actColor,
    @required this.onPressed,
    @required this.shadowLevel,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => _OnlinePersonAction();
}

class _OnlinePersonAction extends State<OnlinePersonAction>
    with TickerProviderStateMixin<OnlinePersonAction> {
  String onlineImagePath;
  Function showStory;
  double shadowLevel;

  double _scale;
  AnimationController _controller;

  @override
  void initState() {
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 120),
      lowerBound: 0.0,
      upperBound: 0.2,
    )..addListener(() {
        setState(() {});
      });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _scale = 1 - _controller.value;

    return GestureDetector(
        onTap: () {
          _controller.forward().then((val) {
            _controller.reverse().then((val) {
              widget.onPressed();
            });
          });
        },
        child: Transform.scale(
            scale: _scale,
            child: Stack(
              overflow: Overflow.visible,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 5.0),
                  child: Container(
                    padding: const EdgeInsets.all(3.0),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50.0),
                        gradient: LinearGradient(
                            colors: [
                              AppColors.flatOrange,
                              AppColors.primaryColor
                            ],
                            begin: const FractionalOffset(0.0, 0.0),
                            end: const FractionalOffset(1.0, 0.0),
                            stops: [0.0, 1.0],
                            tileMode: TileMode.mirror),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black38,
                            offset: Offset(
                              1.0,
                              1.0,
                            ),
                            blurRadius: widget.shadowLevel,
                          )
                        ]),
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        border: Border.all(
                          width: 2.0,
                          color: Colors.white,
                        ),
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(50.0),
                        // child: Icon(MyIcons.user_1,color: Colors.white,),
                        child: CachedNetworkImage(
                          imageUrl: this.widget.personImagePath != null
                              ? this.widget.personImagePath
                              : "https://picsum.photos/id/277/500/300",
                          placeholder: (context, url) => Center(
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.grayTwo,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.center,
                              child: CircularProgressIndicator(
                                backgroundColor: AppColors.flatDeepPurple,
                              ),
                            ),
                          ),
                          errorWidget: (context, url, error) => Center(
                              child: Icon(MyIcons.warning, color: Colors.red)),
                          imageBuilder: (context, imageProvider) => Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              image: DecorationImage(
                                image: imageProvider,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
