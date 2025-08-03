import 'package:flutter/material.dart';
import 'airplane_db.dart';
import 'airplane_form.dart';

class AirplanePage extends StatefulWidget {
 // const AirplanePage({Key? key}) : super(key: key);

  @override
  _AirplanePageState createState() => _AirplanePageState();
}

class _AirplanePageState extends State<AirplanePage> {
  List<Airplane> _airplanes = [];

  @override
  void initState() {
    super.initState();
    _loadAirplanes();
  }

  Future<void> _loadAirplanes() async {
    final airplanes = await AirplaneDB.instance.getAllAirplanes();
    setState(() {
      _airplanes = airplanes;
    });
  }

  Future<void> _showInstructions() async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Instructions'),
        content: Text('Use the + button to add a new airplane.\n'
            'Tap an airplane to edit or delete it.'),
        actions: [
          TextButton(
            child: Text('OK'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _goToForm([Airplane? airplane]) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AirplaneForm(airplane: airplane),
      ),
    );
    if (result == true) {
      _loadAirplanes();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('List updated')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Airplanes'),
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: _showInstructions,
          ),
        ],
      ),
      body: _airplanes.isEmpty
          ? Center(child: Text('No airplanes found. Add one!'))
          : ListView.builder(
        itemCount: _airplanes.length,
        itemBuilder: (context, index) {
          final airplane = _airplanes[index];
          return ListTile(
            title: Row(
              children: [
                Icon(Icons.airplanemode_active, size: 30),
                SizedBox(width: 10),
                Text('${airplane.type}'), // or whatever label makes sense
              ],
            ),
            subtitle: Text(
                '${airplane.passengers} passengers, Speed: ${airplane.speed} km/h'),
            onTap: () => _goToForm(airplane),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _goToForm(),
        child: Icon(Icons.add),
        tooltip: 'Add Airplane',
      ),
    );
  }
}
