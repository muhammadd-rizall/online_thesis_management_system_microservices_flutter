import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/submission_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/utils/token_storage.dart';

class SubmissionFormScreen extends StatefulWidget {
  final VoidCallback onSubmissionSuccess;

  const SubmissionFormScreen({Key? key, required this.onSubmissionSuccess}) : super(key: key);

  @override
  _SubmissionFormScreenState createState() => _SubmissionFormScreenState();
}

class _SubmissionFormScreenState extends State<SubmissionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _abstractController = TextEditingController(); // New controller for abstract
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _abstractController.dispose();
    super.dispose();
  }

  void _submitForm() async {
  if (_formKey.currentState!.validate()) {
    setState(() {
      _isLoading = true;
    });

    try {
      String? token = await TokenStorage.getToken();
      if (token == null) {
        throw Exception("Token not found");
      }

      final Map<String, dynamic> result =
          await SubmissionService().createSubmission(
        token,
        _titleController.text,
        _abstractController.text.isEmpty
            ? null
            : _abstractController.text,
      );

      if (!mounted) return;

      widget.onSubmissionSuccess();
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Submission created successfully! Ticket: ${result['ticket_number']}",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to create submission: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Buat Pengajuan Baru"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: "Judul Skripsi",
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Judul Skripsi tidak boleh kosong';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField( // New Abstract field
                controller: _abstractController,
                decoration: InputDecoration(
                  labelText: "Abstrak",
                  border: OutlineInputBorder(),
                ),
                maxLines: 5,
                keyboardType: TextInputType.multiline,
              ),
              SizedBox(height: 24),
              _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _submitForm,
                      child: Text("Ajukan Skripsi"),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        textStyle: TextStyle(fontSize: 18),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
