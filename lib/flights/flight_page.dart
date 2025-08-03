import 'package:flutter/material.dart';
import 'flight_form.dart';
import 'flight_db.dart';

class FlightPage extends StatefulWidget {
  const FlightPage({super.key});

  @override
  State<FlightPage> createState() => _FlightPageState();
}

class _FlightPageState extends State<FlightPage> {
  List<Flight> flights = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFlights();
  }

  Future<void> _loadFlights() async {
    final data = await FlightDB.instance.getAllFlights();
    setState(() {
      flights = data;
      isLoading = false;
    });
  }

  Future<void> _navigateToAddFlight() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FlightForm()),
    );
    if (result == true) {
      _loadFlights();
    }
  }

  Future<void> _navigateToEditFlight(Flight flight) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FlightForm(flight: flight)),
    );
    if (result == true) {
      _loadFlights();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Flight List"),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Instructions"),
                  content: const Text("Manage flights between cities."),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("OK"),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : flights.isEmpty
          ? const Center(child: Text("No flights found."))
          : ListView.builder(
        itemCount: flights.length,
        itemBuilder: (context, index) {
          final flight = flights[index];
          return ListTile(
            title: Row(
              children: [
                Icon(Icons.airplanemode_active, size: 30),
                SizedBox(width: 10),
                Text('${flight.departureCity} → ${flight.destinationCity}'),
              ],
            ),
            subtitle: Text('Departs: ${flight.departureTime}, Arrives: ${flight.arrivalTime}'),
            onTap: () => _navigateToEditFlight(flight),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddFlight,
        child: const Icon(Icons.add),
        tooltip: "Add Flight",
      ),
    );
  }
}
