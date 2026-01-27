void main(){
  
  List<int>l=[1,2,3,4,5];
  dynamic x = l.where((c)=>c>2).toList().toString();
  print(x);
}