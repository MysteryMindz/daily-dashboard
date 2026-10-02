import 'package:flutter/material.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key, required this.onOpen});
  final ValueChanged<int> onOpen;
  @override
  Widget build(BuildContext context) {
    const items = <({String label, IconData icon, int index})>[
      (label: 'Calendar', icon: Icons.calendar_month_outlined, index: 2),
      (label: 'Money', icon: Icons.account_balance_wallet_outlined, index: 4),
      (label: 'Notes', icon: Icons.sticky_note_2_outlined, index: 5),
      (label: 'Journal', icon: Icons.menu_book_outlined, index: 6),
      (label: 'Insights', icon: Icons.insights_outlined, index: 7),
      (label: 'Settings', icon: Icons.settings_outlined, index: 8),
    ];
    return ListView(
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        Text(
          'More',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 5),
        Text(
          'Everything else, still close at hand',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 22),
        GridView.count(
          crossAxisCount: MediaQuery.sizeOf(context).width > 600 ? 3 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.3,
          children: items
              .map(
                (item) => Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => onOpen(item.index),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Icon(
                            item.icon,
                            size: 30,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  item.label,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              const Icon(Icons.arrow_forward_rounded, size: 18),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
