import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'customer_db.dart';

class CustomerForm extends StatefulWidget {
  final Customer? customer;

  const CustomerForm({Key? key, this.customer}) : super(key: key);

  @override
  State<CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends State<CustomerForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _addressController;
  late TextEditingController _dobController;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _addressController = TextEditingController();
    _dobController = TextEditingController();

    _loadPreviousInput();

    if (widget.customer != null) {
      _firstNameController.text = widget.customer!.firstName;
      _lastNameController.text = widget.customer!.lastName;
      _addressController.text = widget.customer!.address;
      _dobController.text = widget.customer!.dob;
    }
  }

  Future<void> _loadPreviousInput() async {
    final prefs = await SharedPreferences.getInstance();
    _firstNameController.text = prefs.getString('prev_firstName') ?? '';
    _lastNameController.text = prefs.getString('prev_lastName') ?? '';
    _addressController.text = prefs.getString('prev_address') ?? '';
    _dobController.text = prefs.getString('prev_dob') ?? '';
  }

  Future<void> _saveInputToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('prev_firstName', _firstNameController.text);
    await prefs.setString('prev_lastName', _lastNameController.text);
    await prefs.setString('prev_address', _addressController.text);
    await prefs.setString('prev_dob', _dobController.text);
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final customer = Customer(
        id: widget.customer?.id,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        address: _addressController.text,
        dob: _dobController.text,
      );

      await _saveInputToPrefs();

      if (widget.customer == null) {
        await CustomerDB.instance.insertCustomer(customer);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Customer added")));
      } else {
        await CustomerDB.instance.updateCustomer(customer);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Customer updated")));
      }

      Navigator.pop(context, true);
    }
  }

  Future<void> _delete() async {
    if (widget.customer != null) {
      await CustomerDB.instance.deleteCustomer(widget.customer!.id!);
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _addressController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUpdate = widget.customer != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isUpdate ? "Edit Customer" : "Add Customer"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _firstNameController,
                decoration: InputDecoration(labelText: "First Name"),
                validator: (val) => val == null || val.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _lastNameController,
                decoration: InputDecoration(labelText: "Last Name"),
                validator: (val) => val == null || val.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(labelText: "Address"),
                validator: (val) => val == null || val.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _dobController,
                decoration: InputDecoration(labelText: "Date of Birth"),
                validator: (val) => val == null || val.isEmpty ? "Required" : null,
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
