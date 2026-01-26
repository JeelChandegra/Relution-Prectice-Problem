class Person {
  int id;
  String name;
  int age;

  Person(this.id, this.name, this.age);

  @override
  String toString() {
    return "Person(id: $id, name: $name, age: $age)";
  }
}

class Parser {
  final String files;
  Parser(this.files);

  late List<String> data = files.split("\n");
  List<Person> record = [];

  void parse() {
    for (var line in data) {
      // skip empty lines
      if (line.trim().isEmpty) continue;

      List<String> temp = line.split(",");

      // check field count
      if (temp.length != 3) {
        print("Invalid record (missing fields): $line");
        continue;
      }

      String idStr = temp[0].trim();
      String name = temp[1].trim();
      String ageStr = temp[2].trim();

      int? id = int.tryParse(idStr);
      int? age = int.tryParse(ageStr);

      // validate data
      if (id == null || age == null || name.isEmpty) {
        print("Invalid or missing  record (data error): $line");
        continue;
      }

      // add valid object
      record.add(Person(id, name, age));
    }

    print("\n--- Valid Records ---");
    print(record);
  }
}
class Json_Parsar{
  final String files;
  Json_Parsar(this.files);
  late List<String> data = files.split("\n");
  List<Person> record = [];

  void parse(){
    for (var line in data) {
      List<String>colondata=line.split(";");
      Map<String, String> map = {};

      // split key-value pairs
      List<String> pairs = line.split(";");

      for (var pair in pairs) {
        List<String> kv = pair.split("=");
        if (kv.length == 2) {
          map[kv[0].trim()] = kv[1].trim();
        }
      }



    }
  }

}


class KeyValueParser {
  List<Person> parse(String rawData) {
    List<Person> persons = [];

    // split records by new line
    List<String> lines = rawData.split("\n");

    for (var line in lines) {
      if (line.trim().isEmpty) continue;

      Map<String, String> map = {};

      // split key-value pairs
      List<String> pairs = line.split(";");

      for (var pair in pairs) {
        List<String> kv = pair.split("=");
        if (kv.length == 2) {
          map[kv[0].trim()] = kv[1].trim();
        }
      }

      // validation
      int? id = int.tryParse(map["id"] ?? "");
      int? age = int.tryParse(map["age"] ?? "");
      String name = map["name"] ?? "";

      if (id == null || age == null || name.isEmpty) {
        print("Invalid record: $line");
        continue;
      }

      persons.add(Person(id, name, age));
    }

    return persons;
  }
}

void main() {
  String rawData = """
id=1;name=John;age=20
id=2;name=Alice;age=25
id=3;name=Bob;age=abc
id=4;name=;age=30
id=5;name=Emma;age=22
""";

  KeyValueParser parser = KeyValueParser();
  List<Person> result = parser.parse(rawData);

  print("\n--- Valid Records ---");
  for (var p in result) {
    print(p);
  }
}
