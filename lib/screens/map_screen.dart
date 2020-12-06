import 'dart:async';
import 'package:bibicard_app/common/api.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Completer<GoogleMapController> _controller = Completer();

  static const LatLng _center = const LatLng(51.1605, 71.4704);

  final Set<Marker> _markers = {};

  void _onMapCreated(GoogleMapController controller) {
    _controller.complete(controller);
    _markers.clear();
    Api.Instanse.getCompanies(hasGeo: true).then((value) {
      print('ura map');
      setState(() {
        _markers.addAll(
            value['data'].map<Marker>((item) => getMarker(item)).toList());
      });
    }).catchError((error) {
      print(error);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GoogleMap(
        onMapCreated: _onMapCreated,
        initialCameraPosition: CameraPosition(
          target: _center,
          zoom: 15.0,
        ),
        markers: _markers,
      ),
    );
  }

  Marker getMarker(item) {
    var geoArr = item['lat_lng'].toString().split(',');
    return Marker(
        markerId: MarkerId(item['id']),
        position: LatLng(double.parse(geoArr[0]), double.parse(geoArr[1])),
        infoWindow: InfoWindow(
          title: item['name'],
          snippet: item['category_name'],
        ),
        icon: BitmapDescriptor.defaultMarker,
        onTap: () {
          print(item);
        });
  }
}
