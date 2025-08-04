import 'package:flutter/material.dart';
import 'reservation_form.dart';
import 'reservation_db.dart';

class ReservationPage extends StatefulWidget {
  const ReservationPage({super.key});

  @override
  State<ReservationPage> createState() => _ReservationPageState();
}

class _ReservationPageState extends State<ReservationPage> {
  List<Reservation> reservations = [];
  bool isLoading = true;
  String currentLang = 'en'; // 'yo' for Yoruba

  final Map<String, Map<String, String>> translations = {
    'en': {
      'title': 'Reservation List',
      'instructions': 'Instructions',
      'instructionsDetail': 'Create and manage flight reservations.',
      'ok': 'OK',
      'noReservations': 'No reservations found.',
      'addReservation': 'Add Reservation',
      'changeLang': 'Change Language',
      'english': 'English',
      'yoruba': 'Yoruba',
      'flight': 'Flight',
      'customer': 'Customer',
      'loading': 'Loading...',
    },
    'yo': {
      'title': 'Àtòjọ ìforúkọsílẹ̀',
      'instructions': 'Àkọsílẹ̀',
      'instructionsDetail': 'Ṣẹda àti ṣakoso ìforúkọsílẹ̀ ọkọ ofurufu.',
      'ok': 'O DÁ',
      'noReservations': 'Kò sí ìforúkọsílẹ̀ kankan.',
      'addReservation': 'Fi ìforúkọsílẹ̀ kun',
      'changeLang': 'Ṣe yí èdè padà',
      'english': 'Gẹ̀ẹ́sì',
      'yoruba': 'Yorùbá',
      'flight': 'Ọkọ̀ òfurufú',
      'customer': 'Olùgbà',
      'loading': 'N ń kó...',
    },
  };

  // Safe translation function
  String t(String key) {
    final langMap = translations[currentLang];
    if (langMap == null) return '[$key]';
    return langMap[key] ?? '[$key]';
  }

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    final data = await ReservationDB.instance.getAllReservations();
    setState(() {
      reservations = data;
      isLoading = false;
    });
  }

  Future<void> _navigateToAddReservation() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReservationForm()),
    );
    if (result == true) {
      _loadReservations(); // reload after adding
    }
  }

  Future<void> _navigateToEditReservation(Reservation reservation) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ReservationForm(reservation: reservation)),
    );
    if (result == true) {
      _loadReservations(); // reload after update/delete
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(t('title')),
          actions: [
            IconButton(
              icon: const Icon(Icons.translate),
              tooltip: t('changeLang'),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(t('changeLang')),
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
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(t('instructions')),
                    content: Text(t('instructionsDetail')),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(t('ok')),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        body: isLoading
            ? Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 12),
              Text(t('loading')),
            ],
          ),
        )
            : reservations.isEmpty
            ? Center(
          child: Text(
            t('noReservations'),
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: reservations.length,
          itemBuilder: (context, index) {
            final reservation = reservations[index];
            return Card(
              elevation: 4,
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                title: Text(
                  reservation.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  "${t('flight')}: ${reservation.flightId} | ${t('customer')}: ${reservation.customerId}",
                  style: const TextStyle(color: Colors.black54),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _navigateToEditReservation(reservation),
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _navigateToAddReservation,
          tooltip: t('addReservation'),
          backgroundColor: Colors.deepPurple,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
