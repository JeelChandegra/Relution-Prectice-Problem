import 'package:reluition/PrecticeSet_2/DynamicPricingSystem/DynamicHelper.dart';

void main(){
  final db = DynamicHelper();


  db.addItem("Pen",10, 10);
  db.addItem("Pencil",10, 10);
  db.addItem("Eraser",10, 10);
  db.showInventory();
  for(var i=0;i<10;i++){
    db.increaseDemand("Pen");
  }
  db.showInventory();
  db.buyItem("Pen",10);
  db.showInventory();
  db.showPriceHistory();









}