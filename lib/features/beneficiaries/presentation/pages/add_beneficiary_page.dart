import 'package:financeassignment/features/beneficiaries/domain/usecases/beneficiary_rules.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/add_beneficiary_bloc.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/add_beneficiary_event.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/add_beneficiary_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddBeneficiaryPage extends StatefulWidget {
  const AddBeneficiaryPage({super.key});

  @override
  State<AddBeneficiaryPage> createState() => _AddBeneficiaryPageState();
}

class _AddBeneficiaryPageState extends State<AddBeneficiaryPage> {
  final _nicknameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _nicknameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<AddBeneficiaryBloc>().add(
      AddBeneficiarySubmitted(
        nickname: _nicknameController.text,
        phoneNumber: _phoneController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add beneficiary')),
      body: BlocConsumer<AddBeneficiaryBloc, AddBeneficiaryState>(
        listener: (context, state) {
          if (state.status == AddBeneficiaryStatus.success) {
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          final isSaving = state.status == AddBeneficiaryStatus.saving;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _nicknameController,
                maxLength: BeneficiaryRules.maxNicknameLength,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Nickname',
                  border: const OutlineInputBorder(),
                  errorText: state.isNicknameInvalid
                      ? 'Enter a nickname of up to 20 characters.'
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Mobile number',
                  hintText: '050 555 0142',
                  border: const OutlineInputBorder(),
                  errorText: state.isPhoneInvalid
                      ? 'Enter a UAE mobile number, like 050 555 0142.'
                      : null,
                ),
              ),
              const SizedBox(height: 24),
              if (state.errorMessage.isNotEmpty) ...[
                Text(
                  state.errorMessage,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 16),
              ],
              FilledButton(
                onPressed: isSaving ? null : _submit,
                child: Text(isSaving ? 'Saving…' : 'Save'),
              ),
            ],
          );
        },
      ),
    );
  }
}
