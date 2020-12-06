import 'package:cached_network_image/cached_network_image.dart';
import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:flutter/material.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';

class HorizontalScrollItem extends StatelessWidget {
  String courseImage;
  String courseTitle;
  Function onTapped;

  HorizontalScrollItem({this.courseImage, this.courseTitle, this.onTapped});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          splashColor: Colors.orange,
          onTap: onTapped,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Flexible(
                flex: 4,
                child: Container(
                  height: 100,
                  width: MediaQuery.of(context).size.width / 2,
                  child: CachedNetworkImage(
                    imageUrl: courseImage,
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
                  ),
                ),
              ),
              SizedBox(
                  width: 200,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10, left: 5),
                    child: Wrap(children: <Widget>[
                      Text(
                        courseTitle,
                        // softWrap: true,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.regularTextPurple,
                      ),
                    ]),
                  ))
            ],
          ),
        ),
      ),
    );
  }
}
