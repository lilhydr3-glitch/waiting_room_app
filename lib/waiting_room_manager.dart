/// Business logic for the local waiting room queue.
///
/// This class is independent of the UI so it can be unit tested on its own.
class WaitingRoomManager {
  final List<String> _clients = [];

  List<String> get clients => _clients;

  void addClient(String name) {
    _clients.add(name);
  }

  void removeClient(String name) {
    _clients.remove(name);
  }
}
