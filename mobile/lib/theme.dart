import 'package:flutter/material.dart';
class Munim{static const paper=Color(0xFFFBF6EC),ink=Color(0xFF123524),haldi=Color(0xFFE8A317),brick=Color(0xFFB3402A);
 static ThemeData theme()=>ThemeData(useMaterial3:true,scaffoldBackgroundColor:paper,colorScheme:ColorScheme.fromSeed(seedColor:ink,surface:paper),
  appBarTheme:const AppBarTheme(backgroundColor:paper,foregroundColor:ink,elevation:0),
  filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(backgroundColor:ink,foregroundColor:paper,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(4)))));}
