import 'dart:io';

class Vote {
  List<Candidate> candidates = [];

  void addCandidate(Candidate c) {
    candidates.add(c);
  }

  void castVote(String candidateName, int age) {
    if (age < 18) {
      print("Not eligible to vote.");
      return;
    }

    bool found = false;

    for (var c in candidates) {
      if (c.name == candidateName) {
        c.votes++;
        print("Vote cast for ${c.name}");
        found = true;
        break;
      }
    }

    if (!found) {
      print("Candidate not found.");
    }
  }

  void result() {
    int highestVotes = 0;
    Candidate? winnerCandidate;

    for (var c in candidates) {
      if (c.votes > highestVotes) {
        highestVotes = c.votes;
        winnerCandidate = c;
      }
    }

    if (winnerCandidate != null) {
      print("\nWinner: ${winnerCandidate.name} with ${winnerCandidate.votes} votes");
    }
  }

  void showAll() {
    print("\n--- Current Votes ---");
    for (var c in candidates) {
      print("${c.name} : ${c.votes}");
    }
  }
}

class Candidate {
  final String name;
  int votes = 0;

  Candidate(this.name);
}

void main() {
  Vote v = Vote();

  // add candidates
  v.addCandidate(Candidate("A"));
  v.addCandidate(Candidate("B"));
  v.addCandidate(Candidate("C"));

  while (true) {
    print("""
===== Voting Menu =====
1. Cast Vote
2. Show Result (Winner)
3. Show All Votes
4. Exit
Enter choice:
""");

    int choice = int.parse(stdin.readLineSync()!);

    if (choice == 1) {
      print("Enter your age:");
      int age = int.parse(stdin.readLineSync()!);

      print("Enter candidate name (A/B/C):");
      String candidateName = stdin.readLineSync()!;

      v.castVote(candidateName, age);
    }

    else if (choice == 2) {
      v.result();
    }

    else if (choice == 3) {
      v.showAll();
    }

    else if (choice == 4) {
      print("Exiting...");
      break;
    }

    else {
      print("Invalid choice!");
    }
  }
}
