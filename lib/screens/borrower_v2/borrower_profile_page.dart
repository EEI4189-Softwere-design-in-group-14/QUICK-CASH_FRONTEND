import 'package:flutter/material.dart';
import 'borrower_api.dart';
import 'borrower_complaint_cases_page.dart';
import 'borrower_contact_page.dart';
import 'borrower_security_page.dart';
import 'borrower_support_page.dart';
import 'borrower_widgets.dart';

class BorrowerProfilePage extends StatelessWidget {
  final BorrowerApi api;
  final VoidCallback onSignOut;
  const BorrowerProfilePage({super.key, required this.api, required this.onSignOut});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('My profile')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(17),
            children: [
              const BorrowerSection('Profile & account',
                  subtitle: 'Personal information, security and support'),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: qcDeepGreen,
                    borderRadius: BorderRadius.circular(17)),
                child: Row(
                  children: [
                    const CircleAvatar(
                        backgroundColor: Color(0xFFE4F3EB),
                        radius: 27,
                        child: Icon(Icons.person,
                            color: qcGreen, size: 30)),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(api.session.name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900)),
                          const SizedBox(height: 4),
                          Text(api.session.email,
                              style: const TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 13),
              BorrowerPanel(
                child: Column(
                  children: [
                    BorrowerDataRow('Account role', api.session.role),
                    BorrowerDataRow('Name', api.session.name),
                    BorrowerDataRow('Email', api.session.email),
                    const Divider(),
                    BorrowerAsync<Map<String,dynamic>>(
                      future: api.profile(),
                      builder: (p) => Column(children: [
                        BorrowerDataRow('Phone', borrowerLabel(p['phone'])),
                        BorrowerDataRow('NIC', borrowerLabel(p['maskedNic'])),
                        BorrowerDataRow('Address', borrowerLabel(p['address'])),
                        BorrowerDataRow('Occupation', borrowerLabel(p['occupation'])),
                        BorrowerDataRow('Borrower status', borrowerLabel(p['status'])),
                      ]),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 13),
              const Text('Profile security & identity',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              const SizedBox(height: 9),
              BorrowerPanel(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.lock_outline, color: qcGreen),
                      title: const Text('Change password'),
                      subtitle: const Text('Current, new and confirm password form'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => borrowerOpen(
                          context, BorrowerSecurityPage(api: api)),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.contact_phone_outlined,
                          color: qcGreen),
                      title: const Text('Update contact information'),
                      subtitle: const Text('Phone, address and occupation form'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => borrowerOpen(
                          context, BorrowerContactPage(api: api)),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.support_agent_outlined,
                          color: qcGreen),
                      title: const Text('Submit a complaint'),
                      subtitle: const Text('Payment, staff, privacy or loan issue'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => borrowerOpen(
                          context, BorrowerSupportPage(api: api)),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.assignment_turned_in_outlined,
                          color: qcGreen),
                      title: const Text('My complaint cases'),
                      subtitle: const Text('View real saved cases'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => borrowerOpen(
                          context, BorrowerComplaintCasesPage(api: api)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const BorrowerPanel(child: Text(
                'Profile, password and complaints now use authenticated Borrower APIs. Never share your password or token in screenshots.',
              )),
              const SizedBox(height: 11),
              OutlinedButton.icon(
                onPressed: onSignOut,
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
              ),
            ],
          ),
        ),
      );
}
