import 'package:flutter/material.dart';
import 'customer_form.dart';
import 'customer_db.dart';

class CustomerPage extends StatefulWidget {
  @override
  _CustomerPageState createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  List<Customer> _customers = [];

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  void _loadCustomers() async {
    final data = await CustomerDB.instance.getAllCustomers();
    setState(() {
      _customers = data;
    });
  }

  void _showInstructions() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Instructions"),
        content: Text("Add, view, update or delete customers using the form."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("OK"))
        ],
      ),
    );
  }

  Future<void> _deleteCustomer(Customer customer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Confirm Delete'),
        content: Text('Are you sure you want to delete ${customer.firstName} ${customer.lastName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmed == true) {
      await CustomerDB.instance.deleteCustomer(customer.id!);
      _loadCustomers();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Customer deleted')));
    }
  }

  void _navigateToForm({Customer? customer}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerForm(customer: customer),
      ),
    );
    if (result == true) _loadCustomers();
  }

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      appBar: AppBar(
        title: Text("Customer List"),
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: _showInstructions,
          ),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _customers.length,
              itemBuilder: (_, index) {
                final customer = _customers[index];
                return ListTile(
                  title: Text("${customer.firstName} ${customer.lastName}"),
                  subtitle: Text(customer.address),
                  onTap: () {
                    if (isWideScreen) {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Row(
                            children: [
                              Icon(Icons.person, size: 30), // Profile logo
                              SizedBox(width: 10),
                              Text("Customer List"),
                            ],
                          ),
                          content: Text(
                              "Name: ${customer.firstName} ${customer.lastName}\nAddress: ${customer.address}\nDOB: ${customer.dob}"),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _navigateToForm(customer: customer);
                              },
                              child: Text("Edit"),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _deleteCustomer(customer);
                              },
                              child: Text("Delete", style: TextStyle(color: Colors.red)),
                            ),
                            TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text("Close")),
                          ],
                        ),
                      );
                    } else {
                      _navigateToForm(customer: customer);
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToForm(),
        child: Icon(Icons.add),
        tooltip: "Add Customer",
      ),
    );
  }
}
