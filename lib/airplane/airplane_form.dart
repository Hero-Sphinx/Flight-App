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

  String _selectedLanguage = 'en';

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

  void _changeLanguage(String lang) {
    setState(() {
      _selectedLanguage = lang;
    });
  }

  String _translate(String key) {
    final translations = {
      'en': {
        'edit': 'Edit Airplane',
        'add': 'Add Airplane',
        'type': 'Type (e.g., Boeing 777)',
        'passengers': 'Passengers',
        'speed': 'Speed (km/h)',
        'range': 'Range (km)',
        'required': 'Required',
        'save': 'Save',
        'update': 'Update',
        'delete': 'Delete',
        'added': 'Airplane added',
        'updated': 'Airplane updated',
      },
      'fr': {
        'edit': 'Modifier l\'avion',
        'add': 'Ajouter un avion',
        'type': 'Type (ex : Boeing 777)',
        'passengers': 'Passagers',
        'speed': 'Vitesse (km/h)',
        'range': 'Autonomie (km)',
        'required': 'Requis',
        'save': 'Enregistrer',
        'update': 'Mettre à jour',
        'delete': 'Supprimer',
        'added': 'Avion ajouté',
        'updated': 'Avion mis à jour',
      },
      'ar': {
        'edit': 'تعديل الطائرة',
        'add': 'إضافة طائرة',
        'type': 'النوع (مثال: Boeing 777)',
        'passengers': 'عدد الركاب',
        'speed': 'السرعة (كم/س)',
        'range': 'المدى (كم)',
        'required': 'مطلوب',
        'save': 'حفظ',
        'update': 'تحديث',
        'delete': 'حذف',
        'added': 'تمت إضافة الطائرة',
        'updated': 'تم تحديث الطائرة',
      },
    };

    return translations[_selectedLanguage]?[key] ?? key;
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_translate('added'))),
        );
      } else {
        await AirplaneDB.instance.updateAirplane(airplane);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_translate('updated'))),
        );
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
        title: Text(_translate(isUpdate ? 'edit' : 'add')),
        actions: [
          PopupMenuButton<String>(
            onSelected: _changeLanguage,
            icon: Icon(Icons.language),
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
          child: Column(
            children: [
              TextFormField(
                controller: _typeController,
                decoration: InputDecoration(labelText: _translate('type')),
                validator: (v) => v == null || v.isEmpty ? _translate('required') : null,
              ),
              TextFormField(
                controller: _passengersController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: _translate('passengers')),
                validator: (v) => v == null || v.isEmpty ? _translate('required') : null,
              ),
              TextFormField(
                controller: _speedController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: _translate('speed')),
                validator: (v) => v == null || v.isEmpty ? _translate('required') : null,
              ),
              TextFormField(
                controller: _rangeController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: _translate('range')),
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
