import 'package:flutter/material.dart';
import 'airplane_db.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AirplaneForm extends StatefulWidget {
  final Airplane? airplane;

  const AirplaneForm({Key? key, this.airplane}) : super(key: key);

  @override
  State<AirplaneForm> createState() => _AirplaneFormState();
}

class _AirplaneFormState extends State<AirplaneForm> {
  final _formKey = GlobalKey<FormState>();
  final _typeController = TextEditingController();
  final _passengersController = TextEditingController();
  final _speedController = TextEditingController();
  final _rangeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPreviousInput();

    if (widget.airplane != null) {
      _typeController.text = widget.airplane!.type;
      _passengersController.text = widget.airplane!.passengers.toString();
      _speedController.text = widget.airplane!.speed.toString();
      _rangeController.text = widget.airplane!.range.toString();
    }
  }

  Future<void> _loadPreviousInput() async {
    final prefs = await SharedPreferences.getInstance();
    _typeController.text = prefs.getString('prev_type') ?? '';
    _passengersController.text = prefs.getString('prev_passengers') ?? '';
    _speedController.text = prefs.getString('prev_speed') ?? '';
    _rangeController.text = prefs.getString('prev_range') ?? '';
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('prev_type', _typeController.text);
    await prefs.setString('prev_passengers', _passengersController.text);
    await prefs.setString('prev_speed', _speedController.text);
    await prefs.setString('prev_range', _rangeController.text);
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final airplane = Airplane(
        id: widget.airplane?.id,
        type: _typeController.text,
        passengers: int.parse(_passengersController.text.replaceAll(',', '')),
        speed: double.parse(_speedController.text),
        range: double.parse(_rangeController.text),
      );

      await _saveToPrefs();

      if (widget.airplane == null) {
        await AirplaneDB.instance.insertAirplane(airplane);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Airplane added")));
      } else {
        await AirplaneDB.instance.updateAirplane(airplane);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Airplane updated")));
      }

      Navigator.pop(context, true);
    }
  }

  Future<void> _delete() async {
    if (widget.airplane != null) {
      await AirplaneDB.instance.deleteAirplane(widget.airplane!.id!);
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUpdate = widget.airplane != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isUpdate ? "Edit Airplane" : "Add Airplane"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _typeController,
                decoration: InputDecoration(labelText: "Type (e.g., Boeing 777)"),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _passengersController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: "Passengers"),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _speedController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: "Speed (km/h)"),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _rangeController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: "Range (km)"),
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
