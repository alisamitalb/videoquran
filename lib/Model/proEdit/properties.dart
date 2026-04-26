import 'package:flutter/material.dart';

class Properties {
Font font ;
Properties ({
  Font?fon
}):
    font=fon??Font();

}
class Font{
   String         name                  ;
   double        size             ;
   Color        color            ;
   bool      strokeS             ;
   bool        shadowS                ;
   Stroke      stroke               ;
   Shadow shadow;

  Font({
    this.name=""               ,
    this.size=20.0              ,
    this.color = Colors.white    ,
    this.strokeS = false            ,
    this.shadowS = false          ,
   Stroke?st ,Shadow?sh

  }):
       stroke=st??Stroke(),
   shadow=sh ??Shadow();

}
class Stroke {
   Color color ;
   double width;
  Stroke({
   this.color = Colors.blueGrey,
  this.width = 2,
});
}
class Shadow{
   Color color;
   double blur ;
   double spread ;
   Offset displacement;
  Shadow ({
   this.color   = Colors.red,
   this.blur  = 2,
   this.spread    = 2,
   this.displacement  =const Offset(0, 0)
});
}

