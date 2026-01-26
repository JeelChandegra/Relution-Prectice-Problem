class Book {
  final String name;
  String status;

  Book(this.name, [this.status = "available"]);
}

class Library {
    List<Book> books = [];

    void addBook(Book book) {
      books.add(book);
    }

    void removeBook(Book book) {
      books.remove(book);
    }

    void getBook(String name) {
      bool found = false;

      for (var book in books) {
        if (book.name == name && book.status == "available") {
          print("Book is available");
          book.status="unavailable";
          found = true;
          break;
        }
      }

      if (!found) {
        print("Book not available");
      }
    }

    void returnBook(String name){

      for (var book in books) {
        if (book.name == name && book.status == "unavailable") {

          book.status="available";

          break;
        }
      }


    }
    void allStatus(){
      for (var book in books) {
        print(book.name);
        print(book.status);
        print("--------------------------------");
      }
    }


  }
void main(){
  Library l= new Library();
  l.addBook(Book("the stranger"));
  l.addBook(Book("the book"));
  l.addBook(Book("the book1"));
  l.getBook("the book");
  l.getBook("the book");

  l.getBook("the book1");
  l.allStatus();
  l.returnBook("the book");
  l.allStatus();




}