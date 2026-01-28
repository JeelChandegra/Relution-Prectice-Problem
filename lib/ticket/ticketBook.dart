import 'package:reluition/ticket/ticketHelper.dart';

void main() {
  final db = DatabaseHelper();

  db.resetDatabase();

  db.createSeat('A1');
  db.createSeat('A2');
  db.createSeat('A3');
  db.createSeat('B1');
  db.createSeat('B2');



  db.lockSeat(1);
  db.bookSeat(1);
  db.bookSeat(1);
  print(db.getAllSeats());










  db.close();
}
