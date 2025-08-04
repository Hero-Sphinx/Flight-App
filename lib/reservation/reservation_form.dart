import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'reservation_db.dart';

class ReservationForm extends StatefulWidget {
  final Reservation? reservation;

  const ReservationForm({Key? key, this.reservation}) : super(key: key);

  @override
  State<ReservationForm> createState() => _ReservationFormState();
}

class _ReservationFormState extends State<ReservationForm> {
  final _formKey = GlobalKey<FormState>();
  final _customerIdController = TextEditingController();
  final _flightIdController = TextEditingController();
  final _dateController = TextEditingController();
  final _nameController = TextEditingController();

  String currentLang = 'en';

  final Map<String, Map<String, String>> translations = {
    'en': {
      'editReservation': 'Edit Reservation',
      'addReservation': 'Add Reservation',
      'customerId': 'Customer ID',
      'flightId': 'Flight ID',
      'date': 'Date',
      'name': 'Reservation Name',
      'required': 'Required',
      'save': 'Save',
      'update': 'Update',
      'delete': 'Delete',
      'reservationAdded': 'Reservation added',
      'reservationUpdated': 'Reservation updated',
      'language': 'Change Language',
      'english': 'English',
      'yoruba': 'Yoruba',
      'pickDate': 'Pick a date'
    },
    'yo': {
      'editReservation': 'Ṣàtúnṣe Ìforúkọsílẹ̀',
      'addReservation': 'Fi Ìforúkọsílẹ̀ Kun',
      'customerId': 'ID Olùgbà',
      'flightId': 'ID Ọkọ̀ òfurufú',
      'date': 'Ọjọ́',
      'name': 'Orúkọ Ìforúkọsílẹ̀',
      'required': 'Pátápátá ni',
      'save': 'Fipamọ́',
      'update': 'Ṣàtúnṣe',
      'delete': 'Pa Nu',
      'reservationAdded': 'Ìforúkọsílẹ̀ ti fipamọ́',
      'reservationUpdated': 'Ìforúkọsílẹ̀ ti ṣe àtúnṣe',
      'language': 'Yí Èdè Padà',
      'english': 'Gẹ̀ẹ́sì',
      'yoruba': 'Yorùbá',
      'pickDate': 'Yan Ọjọ́'
    },
  };

  String t(String key) => translations[currentLang]![key]!;

  @override
  void initState() {
    super.initState();
    _loadPreviousInput();

    if (widget.reservation != null) {
      _customerIdController.text = widget.reservation!.customerId.toString();
      _flightIdController.text = widget.reservation!.flightId.toString();
      _dateController.text = widget.reservation!.date;
      _nameController.text = widget.reservation!.name;
    }
  }

  Future<void> _loadPreviousInput() async {
    final prefs = await SharedPreferences.getInstance();
    _customerIdController.text = prefs.getString('prev_customerId') ?? '';
    _flightIdController.text = prefs.getString('prev_flightId') ?? '';
    _dateController.text = prefs.getString('prev_date') ?? '';
    _nameController.text = prefs.getString('prev_name') ?? '';
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('prev_customerId', _customerIdController.text);
    await prefs.setString('prev_flightId', _flightIdController.text);
    await prefs.setString('prev_date', _dateController.text);
    await prefs.setString('prev_name', _nameController.text);
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final reservation = Reservation(
        id: widget.reservation?.id,
        customerId: int.parse(_customerIdController.text),
        flightId: int.parse(_flightIdController.text),
        date: _dateController.text,
        name: _nameController.text,
      );

      await _saveToPrefs();

      if (widget.reservation == null) {
        await ReservationDB.instance.insertReservation(reservation);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('reservationAdded'))),
        );
      } else {
        await ReservationDB.instance.updateReservation(reservation);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('reservationUpdated'))),
        );
      }

      Navigator.pop(context, true);
    }
  }

  Future<void> _delete() async {
    if (widget.reservation != null) {
      await ReservationDB.instance.deleteReservation(widget.reservation!.id!);
      Navigator.pop(context, true);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      helpText: t('pickDate'),
    );
    if (selected != null) {
      setState(() {
        _dateController.text = selected.toIso8601String().split('T').first;
      });
    }
  }

  @override
  void dispose() {
    _customerIdController.dispose();
    _flightIdController.dispose();
    _dateController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUpdate = widget.reservation != null;

    return Theme(
      data: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(t(isUpdate ? 'editReservation' : 'addReservation')),
          actions: [
            IconButton(
              icon: const Icon(Icons.language),
              tooltip: t('language'),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(t('language')),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          title: Text(t('english')),
                          onTap: () {
                            setState(() => currentLang = 'en');
                            Navigator.pop(context);
                          },
                        ),
                        ListTile(
                          title: Text(t('yoruba')),
                          onTap: () {
                            setState(() => currentLang = 'yo');
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              elevation: 6,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: _customerIdController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: t('customerId'),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (v) =>
                        v == null || v.isEmpty ? t('required') : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _flightIdController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: t('flightId'),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (v) =>
                        v == null || v.isEmpty ? t('required') : null,
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: _pickDate,
                        child: AbsorbPointer(
                          child: TextFormField(
                            controller: _dateController,
                            decoration: InputDecoration(
                              labelText: t('date'),
                              border: const OutlineInputBorder(),
                              suffixIcon: const Icon(Icons.calendar_today),
                            ),
                            validator: (v) => v == null || v.isEmpty
                                ? t('required')
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: t('name'),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (v) =>
                        v == null || v.isEmpty ? t('required') : null,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (isUpdate)
                            TextButton(
                              onPressed: _delete,
                              child: Text(
                                t('delete'),
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          ElevatedButton.icon(
                            onPressed: _save,
                            icon: const Icon(Icons.save),
                            label: Text(t(isUpdate ? 'update' : 'save')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
