import 'dart:developer';

import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:bibicard_app/screens/qr_result_screen.dart';
import 'package:flutter/material.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:qr_code_scanner/qr_scanner_overlay_shape.dart';

void main() => runApp(MaterialApp(home: QRViewExample()));

const flash_on = "FLASH ON";
const flash_off = "FLASH OFF";
const front_camera = "FRONT CAMERA";
const back_camera = "BACK CAMERA";

class QRViewExample extends StatefulWidget {
  const QRViewExample({
    Key key,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => _QRViewExampleState();
}

class _QRViewExampleState extends State<QRViewExample> {
  var qrText = "";
  var flashState = flash_on;
  var cameraState = front_camera;
  QRViewController controller;
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: <Widget>[
        QRView(
          key: qrKey,
          onQRViewCreated: _onQRViewCreated,
          overlay: QrScannerOverlayShape(
            borderColor: Colors.red,
            borderRadius: 10,
            borderLength: 30,
            borderWidth: 10,
            cutOutSize: 300,
          ),
        ),
        Positioned(
            bottom: 70,
            right: 20,
            left: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                IconButton(
                    onPressed: () {
                      if (controller != null) {
                        controller.flipCamera();
                        if (_isBackCamera(cameraState)) {
                          setState(() {
                            cameraState = front_camera;
                          });
                        } else {
                          setState(() {
                            cameraState = back_camera;
                          });
                        }
                      }
                    },
                    icon: Icon(
                      MyIcons.camera,
                      color: AppColors.flatOrange,
                      size: 30,
                    )),
                IconButton(
                    onPressed: () {
                      if (controller != null) {
                        controller.toggleFlash();
                        if (_isFlashOn(flashState)) {
                          setState(() {
                            flashState = flash_off;
                          });
                        } else {
                          setState(() {
                            flashState = flash_on;
                          });
                        }
                      }
                    },
                    icon: Icon(
                      flashState != flash_off
                          ? MyIcons.flash_outline
                          : MyIcons.flash,
                      color: AppColors.flatOrange,
                      size: 30,
                    ))
              ],
            )),
        Positioned(
          bottom: 10,
          left: 10,
          right: 10,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    MyIcons.cross,
                    color: AppColors.grayThree,
                    size: 40,
                  )),
            ],
          ),
        )
      ]),
    );
  }

  _isFlashOn(String current) {
    return flash_on == current;
  }

  _isBackCamera(String current) {
    return back_camera == current;
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    int counterScanner = 0;
    controller.scannedDataStream.listen((scanData) {
      log("$scanData");
      counterScanner++;
      if (scanData.length != 0 && counterScanner == 1) {
        log("$counterScanner");

        Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => QrResultScreen(scanData: scanData)))
            .whenComplete(() {
          counterScanner = 0;
        }).whenComplete(() {
          controller?.dispose();
        });
      }
    });
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }
}
