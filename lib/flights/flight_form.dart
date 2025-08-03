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

  String _selectedLanguage = 'en';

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

  void _changeLanguage(String lang) {
    setState(() {
      _selectedLanguage = lang;
    });
  }

  String _translate(String key) {
    final translations = {
      'en': {
        'edit': 'Edit Flight',
        'add': 'Add Flight',
        'departure_city': 'Departure City',
        'destination_city': 'Destination City',
        'departure_time': 'Departure Time',
        'arrival_time': 'Arrival Time',
        'required': 'Required',
        'save': 'Save',
        'update': 'Update',
        'delete': 'Delete',
        'added': 'Flight added',
        'updated': 'Flight updated',
      },
      'fr': {
        'edit': 'Modifier le vol',
        'add': 'Ajouter un vol',
        'departure_city': 'Ville de départ',
        'destination_city': 'Ville de destination',
        'departure_time': 'Heure de départ',
        'arrival_time': 'Heure d\'arrivée',
        'required': 'Requis',
        'save': 'Enregistrer',
        'update': 'Mettre à jour',
        'delete': 'Supprimer',
        'added': 'Vol ajouté',
        'updated': 'Vol mis à jour',
      },
      'ar': {
        'edit': 'تعديل الرحلة',
        'add': 'إضافة رحلة',
        'departure_city': 'مدينة المغادرة',
        'destination_city': 'مدينة الوصول',
        'departure_time': 'وقت المغادرة',
        'arrival_time': 'وقت الوصول',
        'required': 'مطلوب',
        'save': 'حفظ',
        'update': 'تحديث',
        'delete': 'حذف',
        'added': 'تمت إضافة الرحلة',
        'updated': 'تم تحديث الرحلة',
      },
    };

    return translations[_selectedLanguage]?[key] ?? key;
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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_translate('added'))));
      } else {
        await FlightDB.instance.updateFlight(flight);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_translate('updated'))));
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
        title: Text(_translate(isUpdate ? 'edit' : 'add')),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.language),
            onSelected: _changeLanguage,
            itemBuilder: (_) => [
              PopupMenuItem(value: 'en', child: Text('English (UK)')),
              PopupMenuItem(value: 'fr', child: Text('Français')),
              PopupMenuItem(value: 'ar', child: Text('العربية')),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _departureCityController,
                decoration: InputDecoration(labelText: _translate('departure_city')),
                validator: (v) => v == null || v.isEmpty ? _translate('required') : null,
              ),
              TextFormField(
                controller: _destinationCityController,
                decoration: InputDecoration(labelText: _translate('destination_city')),
                validator: (v) => v == null || v.isEmpty ? _translate('required') : null,
              ),
              TextFormField(
                controller: _departureTimeController,
                decoration: InputDecoration(labelText: _translate('departure_time')),
                validator: (v) => v == null || v.isEmpty ? _translate('required') : null,
              ),
              TextFormField(
                controller: _arrivalTimeController,
                decoration: InputDecoration(labelText: _translate('arrival_time')),
                validator: (v) => v == null || v.isEmpty ? _translate('required') : null,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _save,
                child: Text(_translate(isUpdate ? 'update' : 'save')),
              ),
              if (isUpdate)
                TextButton(
                  onPressed: _delete,
                  child: Text(
                    _translate('delete'),
                    style: TextStyle(color: Colors.red),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
