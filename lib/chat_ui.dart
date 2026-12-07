import 'package:flutter/material.dart';

const ink = Color(0xff153c3b);
const accent = Color(0xff18796c);
const canvas = Color(0xfff5f6f2);

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: accent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.forum_rounded, color: Colors.white, size: 23),
      ),
      const SizedBox(width: 12),
      const Text(
        'Gather',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
          color: ink,
        ),
      ),
    ],
  );
}

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.name, this.small = false});
  final String name;
  final bool small;
  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: small ? 15 : 21,
    backgroundColor: const Color(0xffdcebe5),
    foregroundColor: ink,
    child: Text(
      name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase(),
      style: TextStyle(fontWeight: FontWeight.w700, fontSize: small ? 12 : 17),
    ),
  );
}

class ChatNotice extends StatelessWidget {
  const ChatNotice({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
  });
  final IconData icon;
  final String title;
  final String detail;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 350),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: const BoxDecoration(
                color: Color(0xffe3eee8),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: accent),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xff617370), height: 1.6),
            ),
          ],
        ),
      ),
    ),
  );
}

class MessageComposer extends StatelessWidget {
  const MessageComposer({
    super.key,
    required this.controller,
    required this.sending,
    required this.onSend,
  });
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: Color(0xffe6ebe7))),
    ),
    child: ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  enabled: !sending,
                  minLines: 1,
                  maxLines: 5,
                  maxLength: 1000,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Write a message…',
                    counterText: '',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 52,
                height: 52,
                child: IconButton.filled(
                  onPressed: sending || value.text.trim().isEmpty
                      ? null
                      : onSend,
                  tooltip: sending ? 'Sending message' : 'Send message',
                  style: IconButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: sending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.arrow_upward_rounded),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'A little hello goes a long way.',
                  style: TextStyle(fontSize: 11, color: Color(0xff667773)),
                ),
              ),
              Text(
                '${value.text.length}/1000',
                style: const TextStyle(fontSize: 11, color: Color(0xff667773)),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class DateDivider extends StatelessWidget {
  const DateDivider({super.key, required this.date});
  final DateTime date;
  @override
  Widget build(BuildContext context) {
    final local = date.toLocal();
    final now = DateUtils.dateOnly(DateTime.now());
    final day = DateUtils.dateOnly(local);
    final label = day == now
        ? 'Today'
        : day == now.subtract(const Duration(days: 1))
        ? 'Yesterday'
        : MaterialLocalizations.of(context).formatMediumDate(local);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          const Expanded(child: Divider(color: Color(0xffdfe6df))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xff617370),
              ),
            ),
          ),
          const Expanded(child: Divider(color: Color(0xffdfe6df))),
        ],
      ),
    );
  }
}
