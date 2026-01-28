import 'package:reluition/PrecticeSet_2/Multi-Terminal%20POS%20Inventory%20Lock/inventory_helper.dart';

void main(){
  final db = InventoryHelper();
  db.resetDatabase();
  db.addData("Pen", 10);
  db.addData("Pencil", 10);
  db.addData("Eraser", 10);

  db.initiatePayment("Pen", 3);

  db.showData();
  db.confirmSale("Pen");
  db.showData();

  db.initiatePayment("Pen", 4);
  db.showData();






}