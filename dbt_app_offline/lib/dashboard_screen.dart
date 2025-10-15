import 'package:flutter/material.dart';
import 'package:csv/csv.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';

class DashboardScreen extends StatefulWidget {
  final String role; // Citizen or Officer
  const DashboardScreen({super.key, required this.role});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> beneficiaries = [];
  List<Map<String, dynamic>> claims = [];

  String beneficiarySearch = '';
  String claimSearch = '';
  String claimStatusFilter = 'All';

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(_controller);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ---------------- Beneficiary CRUD ----------------
  void _addBeneficiary({Map<String, dynamic>? b}) {
    String name = b?['name'] ?? '';
    String aadhaar = b?['aadhaar'] ?? '';
    String caste = b?['caste'] ?? '';
    String address = b?['address'] ?? '';
    String bank = b?['bank_account'] ?? '';
    String dob = b?['dob'] ?? '';
    String gender = b?['gender'] ?? '';
    List<String> documents = List<String>.from(b?['documents'] ?? []);

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (context, setStateDialog) {
        return AlertDialog(
          title: Text(b == null ? "Add Beneficiary" : "Edit Beneficiary"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                    decoration: const InputDecoration(labelText: "Name"),
                    controller: TextEditingController(text: name),
                    onChanged: (v) => name = v),
                TextField(
                    decoration: const InputDecoration(labelText: "Aadhaar"),
                    controller: TextEditingController(text: aadhaar),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => aadhaar = v),
                TextField(
                    decoration: const InputDecoration(labelText: "Caste"),
                    controller: TextEditingController(text: caste),
                    onChanged: (v) => caste = v),
                TextField(
                    decoration: const InputDecoration(labelText: "Address"),
                    controller: TextEditingController(text: address),
                    onChanged: (v) => address = v),
                TextField(
                    decoration: const InputDecoration(labelText: "Bank Account"),
                    controller: TextEditingController(text: bank),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => bank = v),
                TextField(
                    decoration:
                        const InputDecoration(labelText: "Date of Birth (DD/MM/YYYY)"),
                    controller: TextEditingController(text: dob),
                    onChanged: (v) => dob = v),
                DropdownButtonFormField<String>(
                  value: gender.isEmpty ? 'Male' : gender,
                  items: ['Male', 'Female', 'Other']
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) => gender = v!,
                  decoration: const InputDecoration(labelText: "Gender"),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () async {
                    FilePickerResult? result = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['pdf', 'jpg', 'png'],
                    );
                    if (result != null) {
                      setStateDialog(() {
                        documents.add(result.files.single.path!);
                      });
                    }
                  },
                  icon: const Icon(Icons.upload_file),
                  label: const Text("Upload Document"),
                ),
                const SizedBox(height: 5),
                if (documents.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: documents
                        .map((doc) => Text("Uploaded: ${doc.split('/').last}"))
                        .toList(),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
                onPressed: () {
                  setState(() {
                    if (b == null) {
                      beneficiaries.add({
                        'name': name,
                        'aadhaar': aadhaar,
                        'caste': caste,
                        'address': address,
                        'bank_account': bank,
                        'dob': dob,
                        'gender': gender,
                        'documents': documents,
                      });
                    } else {
                      int index = beneficiaries.indexOf(b);
                      beneficiaries[index] = {
                        'name': name,
                        'aadhaar': aadhaar,
                        'caste': caste,
                        'address': address,
                        'bank_account': bank,
                        'dob': dob,
                        'gender': gender,
                        'documents': documents,
                      };
                    }
                  });
                  Navigator.pop(context);
                },
                child: const Text("Submit"))
          ],
        );
      }),
    );
  }

  void _deleteBeneficiary(Map<String, dynamic> b) {
    setState(() => beneficiaries.remove(b));
  }

  // ---------------- Claims CRUD ----------------
  void _addClaim({Map<String, dynamic>? c}) {
    if (beneficiaries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Add at least one beneficiary first")));
      return;
    }

    int beneficiaryIndex = 0;
    double amount = c?['amount'] ?? 0;
    String purpose = c?['purpose'] ?? '';
    String status = c?['status'] ?? 'Pending';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(c == null ? "Add Claim" : "Edit Claim"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              DropdownButtonFormField<int>(
                value: beneficiaryIndex,
                decoration: const InputDecoration(labelText: "Select Beneficiary"),
                items: beneficiaries.asMap().entries.map((entry) {
                  int idx = entry.key;
                  Map b = entry.value;
                  return DropdownMenuItem(
                    value: idx,
                    child: Text("${b['name']} (${b['aadhaar']})"),
                  );
                }).toList(),
                onChanged: (v) => beneficiaryIndex = v!,
              ),
              TextField(
                controller: TextEditingController(text: amount.toString()),
                decoration: const InputDecoration(labelText: "Amount"),
                keyboardType: TextInputType.number,
                onChanged: (v) => amount = double.tryParse(v) ?? 0,
              ),
              TextField(
                controller: TextEditingController(text: purpose),
                decoration: const InputDecoration(labelText: "Purpose"),
                onChanged: (v) => purpose = v,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
              onPressed: () {
                setState(() {
                  if (c == null) {
                    claims.add({
                      'beneficiary': beneficiaries[beneficiaryIndex],
                      'amount': amount,
                      'purpose': purpose,
                      'status': 'Pending',
                    });
                  } else {
                    int index = claims.indexOf(c);
                    claims[index] = {
                      'beneficiary': beneficiaries[beneficiaryIndex],
                      'amount': amount,
                      'purpose': purpose,
                      'status': c['status'],
                    };
                  }
                });
                Navigator.pop(context);
              },
              child: const Text("Submit"))
        ],
      ),
    );
  }

  void _deleteClaim(Map<String, dynamic> c) {
    setState(() => claims.remove(c));
  }

  void _approveClaim(Map<String, dynamic> c) {
    setState(() => c['status'] = 'Approved');
  }

  // ---------------- Export CSV ----------------
  Future<void> exportCSV(List<Map<String, dynamic>> data, String filename) async {
    if (data.isEmpty) return;
    List<List<String>> csvData = [];
    csvData.add(data.first.keys.map((k) => k.toString()).toList());
    for (var row in data) {
      csvData.add(row.values.map((v) => v.toString()).toList());
    }
    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/$filename");
    await file.writeAsString(const ListToCsvConverter().convert(csvData));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("CSV exported to ${file.path}")));
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text("DBT Dashboard (${widget.role})"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Beneficiaries"),
              Tab(text: "Claims"),
            ],
          ),
          actions: [
            IconButton(
              tooltip: "Export Beneficiaries CSV",
              icon: const Icon(Icons.file_download_outlined),
              onPressed: () => exportCSV(beneficiaries, "beneficiaries.csv"),
            ),
            IconButton(
              tooltip: "Export Claims CSV",
              icon: const Icon(Icons.file_download_outlined),
              onPressed: () => exportCSV(claims, "claims.csv"),
            ),
          ],
        ),
        body: FadeTransition(
          opacity: _fadeAnimation,
          child: TabBarView(
            children: [
              // Beneficiaries Tab
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: TextField(
                      decoration:
                          const InputDecoration(labelText: "Search Beneficiaries"),
                      onChanged: (v) => setState(() => beneficiarySearch = v),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: beneficiaries.length,
                      itemBuilder: (_, i) {
                        final b = beneficiaries[i];
                        if (beneficiarySearch.isNotEmpty &&
                            !b['name']
                                .toString()
                                .toLowerCase()
                                .contains(beneficiarySearch.toLowerCase())) {
                          return const SizedBox();
                        }
                        return Card(
                          child: ListTile(
                            title: Text(b['name']),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    "Aadhaar: ${b['aadhaar']}, Caste: ${b['caste']}, Gender: ${b['gender']}, DOB: ${b['dob']}"),
                                if ((b['documents'] ?? []).isNotEmpty)
                                  Text(
                                      "Documents: ${(b['documents'] as List).map((d) => d.split('/').last).join(', ')}"),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => _addBeneficiary(b: b),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteBeneficiary(b),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: ElevatedButton.icon(
                      onPressed: () => _addBeneficiary(),
                      icon: const Icon(Icons.add),
                      label: const Text("Add Beneficiary"),
                    ),
                  ),
                ],
              ),

              // Claims Tab
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: const InputDecoration(labelText: "Search Claims"),
                            onChanged: (v) => setState(() => claimSearch = v),
                          ),
                        ),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: claimStatusFilter,
                          items: ['All', 'Pending', 'Approved']
                              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (v) => setState(() => claimStatusFilter = v!),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: claims.length,
                      itemBuilder: (_, i) {
                        final c = claims[i];
                        String beneficiaryName = c['beneficiary']['name'];
                        if (claimSearch.isNotEmpty &&
                            !beneficiaryName
                                .toLowerCase()
                                .contains(claimSearch.toLowerCase())) {
                          return const SizedBox();
                        }
                        if (claimStatusFilter != 'All' &&
                            c['status'] != claimStatusFilter) {
                          return const SizedBox();
                        }
                        Color statusColor =
                            c['status'] == 'Approved' ? Colors.green : Colors.orange;
                        return Card(
                          child: ListTile(
                            title: Text("$beneficiaryName | ₹${c['amount']}"),
                            subtitle: Text(
                                "Purpose: ${c['purpose']} | Status: ${c['status']}"),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (c['status'] != 'Approved')
                                  IconButton(
                                    icon: Icon(Icons.check_circle, color: Colors.green),
                                    onPressed: () => _approveClaim(c),
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => _addClaim(c: c),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteClaim(c),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: ElevatedButton.icon(
                      onPressed: () => _addClaim(),
                      icon: const Icon(Icons.add),
                      label: const Text("Add Claim"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

