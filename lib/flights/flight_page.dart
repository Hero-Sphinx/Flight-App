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
  String _selectedLanguage = 'en';

  @override
  void initState() {
    super.initState();
    _loadFlights();
  }

  void _changeLanguage(String lang) {
    setState(() {
      _selectedLanguage = lang;
    });
  }

  String _translate(String key) {
    final translations = {
      'en': {
        'title': 'Flight List',
        'instructions_title': 'Instructions',
        'instructions_content': 'Manage flights between cities.',
        'ok': 'OK',
        'no_flights': 'No flights found.',
        'add_flight_tooltip': 'Add Flight',
      },
      'fr': {
        'title': 'Liste des vols',
        'instructions_title': 'Instructions',
        'instructions_content': 'Gérez les vols entre les villes.',
        'ok': 'OK',
        'no_flights': 'Aucun vol trouvé.',
        'add_flight_tooltip': 'Ajouter un vol',
      },
      'ar': {
        'title': 'قائمة الرحلات',
        'instructions_title': 'تعليمات',
        'instructions_content': 'إدارة الرحلات بين المدن.',
        'ok': 'حسناً',
        'no_flights': 'لا توجد رحلات.',
        'add_flight_tooltip': 'إضافة رحلة',
      },
    };
    return translations[_selectedLanguage]?[key] ?? key;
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
        title: Text(_translate('title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(_translate('instructions_title')),
                  content: Text(_translate('instructions_content')),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(_translate('ok')),
                    ),
                  ],
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            onSelected: _changeLanguage,
            itemBuilder: (_) => [
              PopupMenuItem(value: 'en', child: Text('English (UK)')),
              PopupMenuItem(value: 'fr', child: Text('Français')),
              PopupMenuItem(value: 'ar', child: Text('العربية')),
            ],
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : flights.isEmpty
          ? Center(child: Text(_translate('no_flights')))
          : ListView.builder(
        itemCount: flights.length,
        itemBuilder: (context, index) {
          final flight = flights[index];
          return ListTile(
            title: Row(
              children: [
                const Icon(Icons.airplanemode_active, size: 30),
                const SizedBox(width: 10),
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
        tooltip: _translate('add_flight_tooltip'),
      ),
    );
  }
}
