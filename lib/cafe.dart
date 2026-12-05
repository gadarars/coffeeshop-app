/// Lab 6 Task 4: a place you can check in at.
class Cafe {
  final String name;
  final double lat;
  final double lng;

  const Cafe({required this.name, required this.lat, required this.lng});
}

// PLACEHOLDERS near the Faculty of Engineering, Abbassia.
// Replace with real places near you: Google Maps -> right-click a place ->
// click the numbers to copy "lat, lng".
const cafes = [
  Cafe(name: 'Bean There', lat: 30.0650, lng: 31.2790),
  Cafe(name: 'The Corner Café', lat: 30.0700, lng: 31.2810),
  Cafe(name: 'Qahwa House', lat: 30.0760, lng: 31.2850),
  Cafe(name: 'Library Café', lat: 30.0900, lng: 31.2950),
];
