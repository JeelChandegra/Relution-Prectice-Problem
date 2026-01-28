
import 'package:reluition/PrecticeSet_2/%20POS_Refund/ReturnHelper.dart';

void main(){
  final db= ReturnHelper();
  db.resetInventoryTable();

  db.addInventory("Pen", 10);
  db.addInventory("Pencil", 10);
  db.addInventory("Eraser", 10);


  db.showInventory();
  db.buyItem("John", "Pen", 3, 10, 0.1);
  db.showInventory();
  db.showPurchases();
  db.returnItem(1, 2);
  db.showInventory();
  db.showRefunds();






}