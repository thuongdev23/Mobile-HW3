import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'chat_ui.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? startupError;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    startupError =
        'Connect your Firebase project using the steps in README.md, '
        'then restart the app.';
  }
  runApp(MessengerApp(startupError: startupError));
}

class MessengerApp extends StatelessWidget {
  const MessengerApp({super.key, this.startupError});
  final String? startupError;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Gather · Realtime Messenger',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        primary: accent,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: canvas,
      useMaterial3: true,
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: ink, fontSize: 14, height: 1.5),
        bodyLarge: TextStyle(color: ink, fontSize: 16),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xfff4f7f4),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xffdce5df)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xffdce5df)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: accent, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 54),
          backgroundColor: accent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Roboto',
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
    home: startupError == null
        ? const JoinScreen()
        : Scaffold(
            appBar: AppBar(title: const Text('Realtime Messenger')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(startupError!, textAlign: TextAlign.center),
              ),
            ),
          ),
  );
}

String? validateName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty || name.length > 30) {
    return 'Enter a name (1–30 characters).';
  }
  return null;
}

String? validateRoom(String? value) {
  if (!RegExp(r'^[a-zA-Z0-9-]{3,40}$').hasMatch(value?.trim() ?? '')) {
    return 'Use 3–40 letters, numbers, or hyphens.';
  }
  return null;
}

class JoinScreen extends StatefulWidget {
  const JoinScreen({super.key});
  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _room = TextEditingController();
  bool _joining = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _room.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    if (_joining || !_form.currentState!.validate()) return;
    setState(() {
      _joining = true;
      _error = null;
    });
    try {
      final auth = FirebaseAuth.instance;
      final user = auth.currentUser ?? (await auth.signInAnonymously()).user!;
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChatScreen(
            uid: user.uid,
            name: _name.text.trim(),
            room: _room.text.trim().toLowerCase(),
          ),
        ),
      );
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(
          () => _error = error.code == 'operation-not-allowed'
              ? 'Enable Anonymous sign-in in Firebase Authentication.'
              : 'Could not sign in. Check your connection and try again.',
        );
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not join. Please try again.');
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 1100;
          final form = Container(
            padding: EdgeInsets.all(wide ? 40 : 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xffe1e8e1)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x08153c3b),
                  blurRadius: 32,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'YOUR NEXT CONVERSATION',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Start a conversation',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Pick a name, share a room code, and you’re in.',
                    style: TextStyle(color: Color(0xff617370), height: 1.6),
                  ),
                  const SizedBox(height: 30),
                  TextFormField(
                    controller: _name,
                    validator: validateName,
                    maxLength: 30,
                    enabled: !_joining,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: const InputDecoration(
                      labelText: 'Your name',
                      hintText: 'e.g. Alice',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _room,
                    validator: validateRoom,
                    maxLength: 40,
                    enabled: !_joining,
                    autocorrect: false,
                    textInputAction: TextInputAction.go,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    onFieldSubmitted: (_) => _join(),
                    decoration: const InputDecoration(
                      labelText: 'Room code',
                      hintText: 'e.g. weekend-plans',
                      prefixIcon: Icon(Icons.tag_rounded),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Use the same code as the person you want to chat with.',
                    style: TextStyle(fontSize: 12, color: Color(0xff617370)),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 26),
                  FilledButton(
                    onPressed: _joining ? null : _join,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_joining)
                          const Padding(
                            padding: EdgeInsets.only(right: 12),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        Text(_joining ? 'Joining…' : 'Join chat'),
                        if (!_joining) ...[
                          const SizedBox(width: 12),
                          const Icon(Icons.arrow_forward_rounded, size: 19),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: Color(0xff617370),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Rooms are shared spaces. Anyone with the code can join.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xff617370),
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
          return Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(wide ? 48 : 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Brand(),
                    SizedBox(height: wide ? 64 : 32),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 70),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xffe2ece5),
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    child: const Text(
                                      'A SPACE TO CONNECT',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.5,
                                        color: accent,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  const Text(
                                    'Good chats.\nCloser connections.',
                                    style: TextStyle(
                                      fontSize: 52,
                                      height: 1.12,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -2.5,
                                      color: ink,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  const Text(
                                    'From a quick hello to a long catch-up.\nMake room for the people who matter.',
                                    style: TextStyle(
                                      fontSize: 16,
                                      height: 1.7,
                                      color: Color(0xff617370),
                                    ),
                                  ),
                                  const SizedBox(height: 34),
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.bolt_rounded,
                                        color: accent,
                                        size: 19,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Real-time messages',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: ink,
                                        ),
                                      ),
                                      SizedBox(width: 24),
                                      Icon(
                                        Icons.person_outline_rounded,
                                        color: accent,
                                        size: 19,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'No password needed',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: ink,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 440, child: form),
                        ],
                      )
                    else
                      form,
                    const SizedBox(height: 32),
                    const Text(
                      'GATHER  /  A little closer, wherever you are.',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1,
                        color: Color(0xff617370),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.uid,
    required this.name,
    required this.room,
  });
  final String uid;
  final String name;
  final String room;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _message = TextEditingController();
  late final CollectionReference<Map<String, dynamic>> _messages;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _messages = FirebaseFirestore.instance
        .collection('rooms')
        .doc(widget.room)
        .collection('messages');
    _stream = _messages
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots(includeMetadataChanges: true);
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (_sending || text.isEmpty) return;
    if (text.length > 1000) return;
    setState(() => _sending = true);
    try {
      await _messages.add({
        'senderId': widget.uid,
        'senderName': widget.name,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) _message.clear();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Message was not sent. Check your connection and Firebase rules.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _copyRoom() async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.room));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Room code copied. Share it to invite someone.'),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not copy. You can select the room code from room details.',
            ),
          ),
        );
      }
    }
  }

  void _showRoom() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Invite someone in',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Share this code. They can enter it on the welcome screen to join your conversation.',
            ),
            const SizedBox(height: 20),
            SelectableText(
              widget.room,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _copyRoom,
              icon: const Icon(Icons.copy_rounded),
              label: const Text('Copy room code'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Anyone with this code can read and send messages in this room.',
              style: TextStyle(fontSize: 12, color: Color(0xff617370)),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(bottom: BorderSide(color: Color(0xffe2e8e1))),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: 'Leave room',
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xffe2eee7),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.tag_rounded, color: accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.room,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                          Text(
                            'You’re here as ${widget.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xff617370),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _showRoom,
                      tooltip: 'Room details and invite',
                      icon: const Icon(
                        Icons.person_add_alt_1_outlined,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _stream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const ChatNotice(
                        icon: Icons.cloud_off_rounded,
                        title: 'Messages couldn’t load',
                        detail: 'Check your connection, then leave and rejoin the room to try again.',
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final docs = snapshot.data!.docs;
                    final cached = snapshot.data!.metadata.isFromCache;
                    return Column(
                      children: [
                        Container(
                          width: double.infinity,
                          color: cached
                              ? const Color(0xfffff0d5)
                              : const Color(0xffedf3ed),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                cached
                                    ? Icons.cloud_off_outlined
                                    : Icons.sync_rounded,
                                size: 13,
                                color: cached
                                    ? const Color(0xff825c22)
                                    : accent,
                              ),
                              const SizedBox(width: 7),
                              Flexible(
                                child: Text(
                                  cached
                                      ? 'Connecting · showing saved messages'
                                      : 'Messages are up to date',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: docs.isEmpty
                              ? const ChatNotice(
                                  icon: Icons.waving_hand_outlined,
                                  title: 'Every chat starts with hello.',
                                  detail: 'Send the first message, then use the invite button above to share your room code.',
                                )
                              : ListView.builder(
                                  reverse: true,
                                  keyboardDismissBehavior:
                                      ScrollViewKeyboardDismissBehavior.onDrag,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                  itemCount: docs.length,
                                  itemBuilder: (context, index) {
                                    final doc = docs[index];
                                    final data = doc.data();
                                    final date =
                                        (data['createdAt'] as Timestamp?)
                                            ?.toDate();
                                    final olderDate = index + 1 < docs.length
                                        ? (docs[index + 1].data()['createdAt']
                                                  as Timestamp?)
                                              ?.toDate()
                                        : null;
                                    final showDate =
                                        date != null &&
                                        (olderDate == null ||
                                            !DateUtils.isSameDay(
                                              date.toLocal(),
                                              olderDate.toLocal(),
                                            ));
                                    return Column(
                                      key: ValueKey(doc.id),
                                      children: [
                                        if (showDate) DateDivider(date: date),
                                        MessageBubble(
                                          text: data['text'] as String? ?? '',
                                          name:
                                              data['senderName'] as String? ??
                                              'Unknown',
                                          mine: data['senderId'] == widget.uid,
                                          time: date,
                                          pending:
                                              doc.metadata.hasPendingWrites,
                                        ),
                                      ],
                                    );
                                  },
                                ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              MessageComposer(
                controller: _message,
                sending: _sending,
                onSend: _send,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.text,
    required this.name,
    required this.mine,
    required this.time,
    required this.pending,
  });
  final String text;
  final String name;
  final bool mine;
  final DateTime? time;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final clock = time == null
        ? ''
        : TimeOfDay.fromDateTime(time!.toLocal()).format(context);
    final foreground = mine ? Colors.white : ink;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          mainAxisAlignment: mine
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!mine) ...[
              PersonAvatar(name: name, small: true),
              const SizedBox(width: 8),
            ],
            Container(
              constraints: BoxConstraints(
                maxWidth: (constraints.maxWidth - 40) * .85,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: mine ? accent : Colors.white,
                border: mine
                    ? null
                    : Border.all(color: const Color(0xffe1e8df)),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(mine ? 18 : 4),
                  bottomRight: Radius.circular(mine ? 4 : 18),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mine ? '$name (you)' : name,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: mine ? const Color(0xffd0eee0) : accent,
                    ),
                  ),
                  const SizedBox(height: 5),
                  SelectableText(
                    text,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: foreground,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        pending ? 'Sending…' : clock,
                        style: TextStyle(
                          fontSize: 10,
                          color: mine
                              ? const Color(0xffd0eee0)
                              : const Color(0xff617370),
                        ),
                      ),
                      if (mine && !pending) ...[
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: Color(0xffd0eee0),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
