import 'package:flutter/material.dart';

enum KdsStation {
  grill,
  fryer,
  prep,
  tandoor,
  dessert,
  beverages,
}

String kdsStationLabel(KdsStation station) {
  switch (station) {
    case KdsStation.grill:
      return 'Grill';
    case KdsStation.fryer:
      return 'Fryer';
    case KdsStation.prep:
      return 'Prep';
    case KdsStation.tandoor:
      return 'Tandoor';
    case KdsStation.dessert:
      return 'Dessert';
    case KdsStation.beverages:
      return 'Beverages';
  }
}

Color kdsStationColor(KdsStation station) {
  switch (station) {
    case KdsStation.grill:
      return Colors.deepOrange;
    case KdsStation.fryer:
      return Colors.amber;
    case KdsStation.prep:
      return Colors.blueGrey;
    case KdsStation.tandoor:
      return Colors.redAccent;
    case KdsStation.dessert:
      return Colors.pinkAccent;
    case KdsStation.beverages:
      return Colors.teal;
  }
}

