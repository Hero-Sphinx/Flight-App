import 'package:flutter/material.dart';
import 'flight_db.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FlightForm extends StatefulWidget {
  final Flight? flight;

  const FlightForm({Key? key, this.flight}) : super(key: key);

  @override
  State<FlightForm> createState() => _FlightFormState();
}

class _FlightFormState extends State<FlightForm> {
  final _formKey = GlobalKey<FormState>();
  final _departureCityController = TextEditingController();
  final _destinationCityController = TextEditingController();
  final _departureTimeController = TextEditingController();
  final _arrivalTimeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPreviousInput();

    if (widget.flight != null) {
      _departureCityController.text = widget.flight!.departureCity;
      _destinationCityController.text = widget.flight!.destinationCity;
      _departureTimeController.text = widget.flight!.departureTime;
      _arrivalTimeController.text = widget.flight!.arrivalTime;
    }
  }

  Future<void> _loadPreviousInput() async {
    final prefs = await SharedPreferences.getInstance();
    _departureCityController.text = prefs.getString('prev_departureCity') ?? '';
    _destinationCityController.text = prefs.getString('prev_destinationCity') ?? '';
    _departureTimeController.text = prefs.getString('prev_departureTime') ?? '';
    _arrivalTimeController.text = prefs.getString('prev_arrivalTime') ?? '';
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('prev_departureCity', _departureCityController.text);
    await prefs.setString('prev_destinationCity', _destinationCityController.text);
    await prefs.setString('prev_departureTime', _departureTimeController.text);
    await prefs.setString('prev_arrivalTime', _arrivalTimeController.text);
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final flight = Flight(
        id: widget.flight?.id,
        departureCity: _departureCityController.text,
        destinationCity: _destinationCityController.text,
        departureTime: _departureTimeController.text,
        arrivalTime: _arrivalTimeController.text,
      );

      await _saveToPrefs();

      if (widget.flight == null) {
        await FlightDB.instance.insertFlight(flight);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Flight added")));
      } else {
        await FlightDB.instance.updateFlight(flight);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Flight updated")));
      }

      Navigator.pop(context, true);
    }
  }

  Future<void> _delete() async {
    if (widget.flight != null) {
      await FlightDB.instance.deleteFlight(widget.flight!.id!);
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _departureCityController.dispose();
    _destinationCityController.dispose();
    _departureTimeController.dispose();
    _arrivalTimeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUpdate = widget.flight != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isUpdate ? "Edit Flight" : "Add Flight"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _departureCityController,
                decoration: InputDecoration(labelText: "Departure City"),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _destinationCityController,
                decoration: InputDecoration(labelText: "Destination City"),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _departureTimeController,
                decoration: InputDecoration(labelText: "Departure Time"),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _arrivalTimeController,
                decoration: InputDecoration(labelText: "Arrival Time"),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _save,
                child: Text(isUpdate ? "Update" : "Save"),
              ),
              if (isUpdate)
                TextButton(
                  onPressed: _delete,
                  child: Text("Delete", style: TextStyle(color: Colors.red)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
