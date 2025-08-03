import 'package:flutter/material.dart';
import 'airplane_db.dart';
import 'airplane_form.dart';

class AirplanePage extends StatefulWidget {
  @override
  _AirplanePageState createState() => _AirplanePageState();
}

class _AirplanePageState extends State<AirplanePage> {
  List<Airplane> _airplanes = [];

  // Language state: 'en' = British English, 'fr' = French, 'ar' = Arabic
  String _selectedLanguage = 'en';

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

  // Simple translations for your texts
  String _translate(String key) {
    final translations = {
      'en': {
        'title': 'Airplanes',
        'instructionsTitle': 'Instructions',
        'instructionsContent':
        'Use the + button to add a new airplane.\nTap an airplane to edit or delete it.',
        'ok': 'OK',
        'noAirplanes': 'No airplanes found. Add one!',
        'listUpdated': 'List updated',
        'addAirplane': 'Add Airplane',
        'passengers': 'passengers',
        'speed': 'Speed',
      },
      'fr': {
        'title': 'Avions',
        'instructionsTitle': 'Instructions',
        'instructionsContent':
        'Utilisez le bouton + pour ajouter un nouvel avion.\nAppuyez sur un avion pour modifier ou supprimer.',
        'ok': 'OK',
        'noAirplanes': 'Aucun avion trouvé. Ajoutez-en un !',
        'listUpdated': 'Liste mise à jour',
        'addAirplane': 'Ajouter un avion',
        'passengers': 'passagers',
        'speed': 'Vitesse',
      },
      'ar': {
        'title': 'الطائرات',
        'instructionsTitle': 'تعليمات',
        'instructionsContent':
        'استخدم زر + لإضافة طائرة جديدة.\nاضغط على طائرة لتعديلها أو حذفها.',
        'ok': 'حسناً',
        'noAirplanes': 'لا توجد طائرات. أضف واحدة!',
        'listUpdated': 'تم تحديث القائمة',
        'addAirplane': 'أضف طائرة',
        'passengers': 'ركاب',
        'speed': 'السرعة',
      },
    };

    return translations[_selectedLanguage]?[key] ?? key;
  }

  Future<void> _showInstructions() async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(_translate('instructionsTitle')),
        content: Text(_translate('instructionsContent')),
        actions: [
          TextButton(
            child: Text(_translate('ok')),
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
        SnackBar(content: Text(_translate('listUpdated'))),
      );
    }
  }

  void _changeLanguage(String lang) {
    setState(() {
      _selectedLanguage = lang;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_translate('title')),
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: _showInstructions,
            tooltip: _translate('instructionsTitle'),
          ),
          PopupMenuButton<String>(
            onSelected: _changeLanguage,
            icon: Icon(Icons.language),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'en',
                child: Text('English (UK)'),
              ),
              PopupMenuItem(
                value: 'fr',
                child: Text('Français'),
              ),
              PopupMenuItem(
                value: 'ar',
                child: Text('العربية'),
              ),
            ],
          ),
        ],
      ),
      body: _airplanes.isEmpty
          ? Center(child: Text(_translate('noAirplanes')))
          : ListView.builder(
        itemCount: _airplanes.length,
        itemBuilder: (context, index) {
          final airplane = _airplanes[index];
          return ListTile(
            title: Row(
              children: [
                Icon(Icons.airplanemode_active, size: 30),
                SizedBox(width: 10),
                Text('${airplane.type}'),
              ],
            ),
            subtitle: Text(
                '${airplane.passengers} ${_translate('passengers')}, ${_translate('speed')}: ${airplane.speed} km/h'),
            onTap: () => _goToForm(airplane),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _goToForm(),
        child: Icon(Icons.add),
        tooltip: _translate('addAirplane'),
      ),
    );
  }
}
