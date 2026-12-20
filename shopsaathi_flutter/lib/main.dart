import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'client.dart';
import 'logic.dart';
import 'picker_web.dart' as io;

const green = Color(0xff08614f), ink = Color(0xff163832);
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(
    MaterialApp(
      title: 'ShopSaathi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: green, primary: green),
        scaffoldBackgroundColor: Color(0xfff2f6f4),
        inputDecorationTheme: InputDecorationTheme(
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      home: ValueListenableBuilder(
        valueListenable: client.auth.authInfoListenable,
        builder: (context, value, _) => value == null
            ? Scaffold(
                body: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 440),
                      child: Column(
                        children: [
                          Text(
                            'ShopSaathi',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 32,
                              color: green,
                            ),
                          ),
                          Text('Sign in to your shop'),
                          SizedBox(height: 24),
                          SignInWidget(client: client),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            : Shop(key: ValueKey(value.authUserId)),
      ),
    ),
  );
}

class Shop extends StatefulWidget {
  const Shop({super.key});
  @override
  State<Shop> createState() => _Shop();
}

class _Shop extends State<Shop> {
  Data db = initial();
  int tab = 0, rev = -1, days = 1;
  Map? current;
  bool busy = false, writing = false;
  String notice = '';
  final photos = <String, Uint8List>{};
  @override
  void initState() {
    super.initState();
    reload();
  }

  bool localScanner = false;
  void install(Map result) {
    localScanner = result['localScanner'] == true;
    db = result['data'];
    rev = result['revision'];
  }

  Future<void> reload() async {
    try {
      final result = jsonDecode(await client.store.load());
      if (!mounted) return;
      install(result);
      nav(0);
    } catch (_) {
      commit('Cannot load shop. Check connection and refresh.');
    }
  }

  List get bills => db['bills'];
  Map get stock => db['stock'];
  Map get ledger => db['ledger'];
  List get low => stock.keys.where((k) => stock[k] <= 5).toList();
  List get pending => bills.where((e) => e['saved'] != true).toList();
  void commit([String msg = '']) {
    if (mounted) setState(() => notice = msg);
  }

  Future<bool> send(Data body) async {
    if (writing) return false;
    setState(() => writing = true);
    try {
      final result = jsonDecode(
        await client.store.submit(rev, jsonEncode(body)),
      );
      if (!mounted) return false;
      if (result['conflict'] == true) {
        commit('Shop changed on another device. Refresh before continuing.');
        return false;
      }
      if (result['error'] != null) {
        commit(result['error']);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(notice)));
        return false;
      }
      final id = current?['id'];
      install(result);
      current = bills.where((b) => b['id'] == id).firstOrNull;
      commit();
      return true;
    } catch (_) {
      commit('Save not verified. Refresh and check Bills before retrying.');
      return false;
    } finally {
      if (mounted) setState(() => writing = false);
    }
  }

  Future<void> pair() async {
    final ok = await dialog(
      'Pair this shop?',
      'This replaces the current pairing. Only use your own laptop. Scans go to the paired laptop for up to four hours.',
    );
    if (!ok) return;
    try {
      final result = jsonDecode(await client.store.recognize('pair'));
      if (result['key'] == null) {
        commit(result['error']);
        return;
      }
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('Connect scanner'),
          content: SelectableText(
            'Run python scanner_worker.py in VS Code. Enter the API address below, then paste the private key. Do not share it.\n\n${client.host}',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Clipboard.setData(ClipboardData(text: client.host)),
              child: Text('Copy API URL'),
            ),
            TextButton(
              onPressed: () =>
                  Clipboard.setData(ClipboardData(text: result['key'])),
              child: Text('Copy private key'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c),
              child: Text('Done'),
            ),
          ],
        ),
      );
    } catch (_) {
      commit('Pairing failed. Try again.');
    }
  }

  Future<bool> dialog(String heading, String description) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(heading),
          content: Text(description),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text('Continue'),
            ),
          ],
        ),
      ) ??
      false;
  Future<Map> scan(String image) async {
    final job = jsonDecode(await client.store.recognize(image));
    if (job['error'] != null) throw FormatException(job['error']);
    for (int n = 0; n < (localScanner ? 450 : 130); n++) {
      await Future.delayed(Duration(milliseconds: localScanner ? 600 : 2000));
      if (!mounted) throw FormatException('Session closed');
      final result = jsonDecode(
        await client.store.recognize('status:${job["job"]}'),
      );
      if (result['error'] != null) throw FormatException(result['error']);
      if (result['items'] != null) return result;
    }
    throw FormatException('Scan timed out.');
  }

  String signature(Map b) {
    final entries = [
      for (final r in b['rows'])
        '${r["name"].trim().toLowerCase()}:${number(r["qty"])}:${cents(r["price"])}',
    ]..sort();
    return jsonEncode([b['in'], b['who'], sum(b['rows']), entries]);
  }

  DateTime get now =>
      DateTime.now().toUtc().add(Duration(hours: 5, minutes: 30));
  Future<void> order() async {
    final text = await ask('Type an order • e.g. 2 Maggi, 1 Oreo');
    if (text == null || text.isEmpty) return;
    final rows = [];
    for (final part in text.split(RegExp(r',|\band\b', caseSensitive: false))) {
      final m = RegExp(
        r'^\s*(\d+(?:\.\d+)?)\s*(?:x\s+)?(.+)$',
      ).firstMatch(part);
      if (m == null) {
        commit('Use quantity then product, e.g. 2 Maggi, 1 Oreo');
        return;
      }
      final name = match(stock, m[2]!) ?? m[2]!.trim();
      rows.add({'name': name, 'qty': m[1], 'price': db['prices'][name]});
    }
    await draft(false, {'items': rows});
  }

  void nav(int i) {
    setState(() {
      tab = i;
      current = null;
      notice = '';
    });
  }

  final loadingPhotos = <String>{};
  Future<void> loadPhoto(String id) async {
    if (photos.containsKey(id) || !loadingPhotos.add(id)) return;
    try {
      final reply = jsonDecode(await client.store.recognize('photo:$id'));
      final String image = reply['photo'];
      photos[id] = base64Decode(image.split(',').last);
    } catch (_) {
      if (mounted && current?['id'] == id)
        commit('Could not load the saved photo. Please retry.');
    } finally {
      if (mounted) setState(() => loadingPhotos.remove(id));
    }
  }

  Future<void> attachPhoto(Map b) async {
    try {
      final bytes = await io.pick(false);
      if (bytes == null || !mounted || current?['id'] != b['id']) return;
      final image = await io.jpeg(bytes);
      if (!mounted || current?['id'] != b['id']) return;
      if (!await dialog(
        'Attach this photo?',
        'Choose the original for this bill. This keeps the existing items, stock and payments unchanged.',
      ))
        return;
      final pendingRows = b['rows'];
      if (await send({'type': 'attach', 'id': b['id'], 'photo': image})) {
        photos[b['id']] = bytes;
        if (current?['id'] == b['id'] && b['saved'] != true) {
          current!.addAll(b);
          current!['hasPhoto'] = true;
          current!['rows'] = pendingRows;
        }
        commit('Photo attached.');
      }
    } catch (_) {
      commit('Choose a clear JPG, PNG or WebP under 12 MB.');
    }
  }

  void open(Map bill) {
    if (bill['hasPhoto'] == true) loadPhoto(bill['id']);
    setState(() {
      tab = 1;
      current = bill;
      notice = '';
    });
  }

  Future<void> draft(
    bool incoming,
    Map result, {
    Uint8List? bytes,
    String? jpeg,
    String? error,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final rows = detected(result);
    final bill = <String, dynamic>{
      'id': id,
      'in': incoming,
      'who': 'Walk-in',
      'paid': '',
      'rows': rows,
      'written': result['total'],
      'hash': result['hash'],
      'saved': false,
    };
    if (bytes != null) photos[id] = bytes;
    if (!await send({
      "type": "draft",
      "bill": bill,
      if (jpeg != null) "photo": jpeg,
    }))
      return;
    open(bills.firstWhere((b) => b["id"] == id));
    commit(
      error ??
          (bytes == null
              ? ''
              : rows.isEmpty
              ? 'No readable products. Retry or add a row.'
              : 'Check the detected rows against the photo before saving.'),
    );
  }

  Future<void> capture(bool incoming, bool camera) async {
    if (busy) return;
    Uint8List? bytes;
    try {
      bytes = await io.pick(camera);
      if (bytes == null || !mounted) return;
      final image = await decodeImageFromList(bytes);
      image.dispose();
    } catch (_) {
      setState(
        () => notice = 'Please use a valid JPG, PNG or WebP under 12 MB.',
      );
      return;
    }
    setState(() {
      busy = true;
      notice = '';
    });
    String? jpeg;
    try {
      jpeg = await io.jpeg(bytes);
      final result = await scan(jpeg);
      for (final b in bills) {
        if (result['hash'] != null && b['hash'] == result['hash']) {
          open(b);
          commit('Duplicate photo. Opened the existing bill instead.');
          return;
        }
      }
      await draft(incoming, result, bytes: bytes, jpeg: jpeg);
    } catch (e) {
      if (e is FormatException) {
        commit(e.message);
        return;
      }
      if (jpeg == null) {
        commit("Could not prepare photo. Try a smaller image.");
        return;
      }
      await draft(
        incoming,
        {},
        jpeg: jpeg,
        bytes: bytes,
        error:
            'Scan failed. Check the VS Code terminal. Retry from Home or enter rows manually.',
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<String?> ask(String title, {String value = ''}) async {
    String entry = value;
    return showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: TextFormField(
          initialValue: value,
          autofocus: true,
          onChanged: (v) => entry = v,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(c, entry.trim()),
            child: Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Future<void> customer() async {
    final name = await ask('New credit customer');
    if (name == null || name.isEmpty || name.toLowerCase() == 'walk-in') return;
    final key = match(ledger, name) ?? name;
    final pendingBill = current;
    if (!await send({"type": "customer", "name": key})) return;
    if (pendingBill != null) {
      pendingBill['who'] = key;
      current = pendingBill;
      await send({'type': 'draft', 'bill': pendingBill});
    }
    commit();
  }

  Future<void> save(Map b) async {
    if (number(b['written']) > 0 && cents(b['written']) != sum(b['rows'])) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('Totals differ'),
          content: Text('Use the edited total of ${money(sum(b['rows']))}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: Text('Review'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text('Use edited total'),
            ),
          ],
        ),
      );
      if (sure != true) return;
    }
    if (bills.any(
      (old) =>
          old['saved'] == true &&
          old['date'].startsWith(now.toIso8601String().split('T').first) &&
          signature(old) == signature(b),
    )) {
      if (!await dialog(
        'Possible duplicate bill',
        'Same customer or supplier type, items, amounts and day. Confirm a second transaction?',
      ))
        return;
    }
    if (!await send({'type': 'confirm', 'bill': b})) return;
    nav(0);
    commit(
      b['in'] ? 'Stock received.' : 'Sale saved. Stock and khata updated.',
    );
  }

  Widget title(String s) => Padding(
    padding: EdgeInsets.symmetric(vertical: 14),
    child: Text(
      s,
      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: ink),
    ),
  );
  Widget card(List<Widget> items, {Color color = Colors.white}) => Container(
    margin: EdgeInsets.only(bottom: 14),
    padding: EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: items,
    ),
  );
  Widget line(String a, String b) => Padding(
    padding: EdgeInsets.symmetric(vertical: 9),
    child: Row(
      children: [
        Expanded(child: Text(a)),
        Text(
          b,
          style: TextStyle(fontWeight: FontWeight.bold, color: green),
        ),
      ],
    ),
  );
  Widget action(
    String text,
    VoidCallback fn, {
    IconData icon = Icons.arrow_forward,
  }) => FilledButton.icon(
    onPressed: busy ? null : fn,
    icon: Icon(icon, size: 18),
    label: Text(text),
  );
  Widget upload(bool incoming) => card([
    Text(
      incoming ? 'Supplier invoice' : 'Customer bill',
      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
    ),
    Text(
      incoming
          ? 'Receive products into stock'
          : 'Record a sale and update khata',
    ),
    SizedBox(height: 12),
    action(
      'Scan image',
      () => capture(incoming, false),
      icon: Icons.add_photo_alternate_outlined,
    ),
    Wrap(
      alignment: WrapAlignment.spaceAround,
      children: [
        TextButton.icon(
          onPressed: busy ? null : () => capture(incoming, true),
          icon: Icon(Icons.camera_alt_outlined),
          label: Text('Camera'),
        ),
        TextButton(
          onPressed: busy ? null : () => draft(incoming, {}),
          child: Text('Manual entry'),
        ),
      ],
    ),
  ]);
  Widget field(String label, String value, Function(String) edit, {Key? key}) =>
      TextFormField(
        key: key,
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        onChanged: (s) {
          edit(s);
          commit();
        },
      );
  Widget review(Map b) {
    final rows = b['rows'] as List;
    final incoming = b['in'] == true;
    final photo = photos[b['id']];
    final locked = b['saved'] == true;
    final total = sum(rows);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => nav(1),
            icon: Icon(Icons.arrow_back),
            label: Text('All bills'),
          ),
        ),
        title(
          '${incoming ? "Supplier invoice" : "Customer bill"} · ${locked ? "Confirmed" : "Review"}',
        ),
        if (photo == null && b['hasPhoto'] != true)
          OutlinedButton.icon(
            onPressed: writing ? null : () => attachPhoto(b),
            icon: Icon(Icons.add_a_photo_outlined),
            label: Text('Attach photo'),
          ),
        if (photo == null && b['hasPhoto'] == true)
          loadingPhotos.contains(b['id'])
              ? LinearProgressIndicator()
              : TextButton(
                  onPressed: () => loadPhoto(b['id']),
                  child: Text('Retry loading photo'),
                ),
        if (photo != null)
          card([
            SizedBox(
              height: 245,
              child: InteractiveViewer(
                maxScale: 6,
                child: Image.memory(photo, fit: BoxFit.contain),
              ),
            ),
          ]),
        if (!incoming && !locked)
          card([
            DropdownButtonFormField<String>(
              key: ValueKey(b['who']),
              initialValue: b['who'],
              decoration: InputDecoration(labelText: 'Customer'),
              items: [
                for (final c in ['Walk-in', ...ledger.keys])
                  DropdownMenuItem<String>(value: c, child: Text(c)),
              ],
              onChanged: (v) {
                b['who'] = v;
                b['paid'] = '';
                commit();
              },
            ),
            TextButton(
              onPressed: customer,
              child: Text('+ New credit customer'),
            ),
          ]),
        if (locked)
          card([
            for (final r in rows)
              line("${r['name']}  ×  ${r['qty']}", money(subtotal(r))),
            line('Total', money(total)),
            if (!incoming) line(b['who'], 'Paid ${money(b['received'])}'),
          ])
        else ...[
          for (final r in rows)
            KeyedSubtree(
              key: ObjectKey(r),
              child: card([
                Row(
                  children: [
                    Expanded(
                      child: field('Product', r['name'], (s) => r['name'] = s),
                    ),
                    IconButton(
                      tooltip: 'Remove item',
                      onPressed: () {
                        rows.remove(r);
                        commit();
                      },
                      icon: Icon(Icons.delete_outline),
                    ),
                  ],
                ),
                SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: field('Qty', r['qty'], (s) => r['qty'] = s),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: field('Unit ₹', r['price'], (s) => r['price'] = s),
                    ),
                    SizedBox(width: 12),
                    Text(
                      money(subtotal(r)),
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                if (!incoming)
                  line(
                    'Available',
                    stock[match(stock, r['name'])]?.toString() ??
                        'Unknown product',
                  ),
              ]),
            ),
          OutlinedButton.icon(
            onPressed: () {
              rows.add(blank());
              commit();
            },
            icon: Icon(Icons.add),
            label: Text('Add missing item'),
          ),
          SizedBox(height: 12),
          card([
            if (number(b['written']) > 0)
              line('Written total', money(cents(b['written']))),
            if (number(b['written']) > 0 && cents(b['written']) != total)
              Text(
                'Totals differ • Check the quantities and prices.',
                style: TextStyle(color: Colors.deepOrange),
              ),
            line('Calculated total', money(total)),
            if (!incoming && b['who'] != 'Walk-in') ...[
              field(
                'Paid ₹ • blank for full payment',
                b['paid'],
                (s) => b['paid'] = s,
                key: ValueKey(b['who']),
              ),
              line(
                'New credit',
                money(b['paid'] == '' ? 0 : total - cents(b['paid'])),
              ),
            ],
            action(
              incoming ? 'Confirm and add stock' : 'Confirm sale',
              () => save(b),
              icon: Icons.check,
            ),
            TextButton(
              onPressed: () async {
                if (!await send({'type': 'discard', 'id': b['id']})) return;
                photos.remove(b['id']);
                nav(1);
                commit();
              },
              child: Text('Discard pending bill'),
            ),
          ]),
        ],
      ],
    );
  }

  Widget ticket(Map b) => Material(
    color: Colors.transparent,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: () => open(b),
      leading: Icon(b['in'] ? Icons.inventory_2_outlined : Icons.receipt_long),
      title: Text(b['in'] ? 'Supplier invoice' : b['who']),
      subtitle: Text(
        b['saved']
            ? 'Confirmed • ${b["date"].substring(0, 10)}'
            : 'Pending review',
      ),
      trailing: Text(money(sum(b['rows']))),
    ),
  );
  Future<void> repay(String name) async {
    final input = await ask('Payment from $name (₹)');
    if (input == null) return;
    final a = cents(input);
    if (a <= 0 || a > ledger[name]) {
      commit('Check the repayment amount.');
      return;
    }
    if (!await send({'type': 'repay', 'amount': a, 'name': name})) return;
    commit('Payment recorded');
  }

  @override
  Widget build(BuildContext context) {
    final sales = bills.where((b) => b['saved'] == true && !b['in']).toList();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: days - 1));
    final today = sales.where(
      (b) => !DateTime.parse(b['date']).isBefore(start),
    );
    final sold = <String, double>{};
    for (final b in today) {
      for (final r in b['rows']) {
        final k = match(stock, r['name']) ?? r['name'];
        sold[k] = (sold[k] ?? 0) + number(r['qty']);
      }
    }
    final sorted = sold.keys.toList()
      ..sort((a, b) => sold[b]!.compareTo(sold[a]!));
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'ShopSaathi',
          style: TextStyle(color: green, fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh shop',
            onPressed: busy ? null : reload,
            icon: Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              await client.auth.signOutDevice();
            },
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: busy ? null : nav,
        destinations: [
          for (final x in [
            (Icons.home_outlined, 'Home'),
            (Icons.receipt_long, 'Bills'),
            (Icons.inventory_2_outlined, 'Stock'),
            (Icons.people_outline, 'Khata'),
            (Icons.shopping_cart_outlined, 'Restock'),
          ])
            NavigationDestination(icon: Icon(x.$1), label: x.$2),
        ],
      ),
      body: AbsorbPointer(
        absorbing: writing || busy,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 850),
            child: ListView(
              key: ValueKey('$tab-${current?["id"]}'),
              padding: EdgeInsets.all(16),
              children: [
                Text(
                  'SERVERPOD   /   Shop records in PostgreSQL • Bill photos saved with records',
                  style: TextStyle(fontSize: 12, color: green),
                ),
                if (notice != '')
                  card([Text(notice)], color: Color(0xffffedbf)),
                if (busy)
                  card([
                    LinearProgressIndicator(),
                    SizedBox(height: 12),
                    Text(
                      'Reading the bill on the laptop… Keep this tab open.',
                    ),
                  ]),
                if (writing) LinearProgressIndicator(),
                if (current != null && current!['saved'] != true)
                  TextButton(
                    onPressed: () async {
                      if (await send({'type': 'draft', 'bill': current}))
                        commit('Pending changes saved.');
                    },
                    child: Text('Save pending edits'),
                  ),
                if (rev < 0)
                  Center(child: Text('Loading shop…'))
                else if (tab == 0) ...[
                  title('Phoenix General Store'),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final d in [1, 7, 30])
                        ChoiceChip(
                          label: Text(d == 1 ? 'Today' : '$d days'),
                          selected: d == days,
                          onSelected: (_) => setState(() => days = d),
                        ),
                    ],
                  ),
                  card([
                    Text(
                      'Sales • ${today.length} bills',
                      style: TextStyle(color: Colors.white70),
                    ),
                    Text(
                      money(
                        today.fold<int>(0, (v, b) => v + (b['total'] as int)),
                      ),
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 38,
                      ),
                    ),
                    Text(
                      '${money(ledger.values.fold<int>(0, (s, x) => s + (x as int)))} due     •     ${pending.length} pending     •     ${low.length} low stock',
                      style: TextStyle(color: Colors.white),
                    ),
                  ], color: green),
                  if (MediaQuery.sizeOf(context).width > 600)
                    Row(
                      children: [
                        Expanded(child: upload(false)),
                        SizedBox(width: 12),
                        Expanded(child: upload(true)),
                      ],
                    )
                  else ...[
                    upload(false),
                    upload(true),
                  ],
                  card([
                    action('Type an order', order, icon: Icons.chat_outlined),
                    Text('Try “2 Maggi, 1 Oreo”'),
                    if (localScanner)
                      const Text(
                        'Built-in laptop scanner · Use synthetic bills',
                      )
                    else ...[
                      Wrap(
                        children: [
                          TextButton(
                            onPressed: pair,
                            child: Text('Pair laptop scanner'),
                          ),
                          TextButton(
                            onPressed: () async {
                              await client.store.recognize('disconnect');
                              commit('Scanner disconnected');
                            },
                            child: Text('Disconnect'),
                          ),
                        ],
                      ),
                      Text(
                        'Use synthetic bills. Image sent to your paired laptop.',
                      ),
                    ],
                  ]),
                  if (sorted.isNotEmpty) ...[
                    title('Top sellers'),
                    card([
                      for (final k in sorted.take(5)) ...[
                        line(k, fmt(sold[k]!)),
                        LinearProgressIndicator(
                          value: sold[k]! / sold[sorted.first]!,
                        ),
                      ],
                    ]),
                  ],
                  if (bills.isNotEmpty) ...[
                    title('Recent bills'),
                    card([for (final b in bills.take(4)) ticket(b)]),
                  ],
                ],
                if (tab == 1)
                  if (current != null)
                    review(current!)
                  else ...[
                    title('Pending review · ${pending.length}'),
                    card([
                      if (pending.isEmpty)
                        Text('Scan a bill on Home to begin.'),
                      for (final b in pending) ticket(b),
                    ]),
                    title('Confirmed'),
                    for (final b in bills.where((b) => b['saved'])) ticket(b),
                  ],
                if (tab == 2) ...[
                  title('Inventory'),
                  card([
                    for (final k in stock.keys)
                      line(k, '${fmt(stock[k])} left'),
                  ]),
                  upload(true),
                ],
                if (tab == 3) ...[
                  title('Customer khata'),
                  action(
                    'Add credit customer',
                    customer,
                    icon: Icons.person_add,
                  ),
                  for (final name in ledger.keys)
                    card([
                      line(name, money(ledger[name])),
                      if (ledger[name] > 0) ...[
                        action('Record payment', () => repay(name)),
                        TextButton(
                          onPressed: () {
                            io.email(
                              'Payment reminder from Phoenix General Store',
                              'Hi $name, your outstanding balance is ${money(ledger[name])}. Please check with us if already paid.',
                            );
                            commit(
                              'Review the recipient and send in your email app. Delivery is not tracked.',
                            );
                          },
                          child: Text('Review reminder in email app'),
                        ),
                        TextButton(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text:
                                    'Hi $name, your outstanding balance at Phoenix General Store is ${money(ledger[name])}. Please check with us if already paid.',
                              ),
                            );
                            commit(
                              'Reminder copied. Review it before sending.',
                            );
                          },
                          child: Text('Copy payment reminder'),
                        ),
                      ],
                      for (final b in sales.where((b) => b['who'] == name))
                        ticket(b),
                      for (final p in db['payments'])
                        if (p['who'] == name)
                          line('Payment received', money(p['amount'])),
                    ]),
                ],
                if (tab == 4) ...[
                  title('Restock'),
                  card([
                    Text('At 5 units or fewer, replenish to 20.'),
                    for (final k in low)
                      line(
                        '$k • ${fmt(stock[k])} left',
                        'Buy ${fmt(20 - stock[k])}',
                      ),
                    if (low.isEmpty)
                      Text('Stock levels are healthy.')
                    else if (db['orders'].isEmpty)
                      action('Approve purchase list', () async {
                        if (await send({'type': 'approve'}))
                          commit('Approved. Stock updates upon receipt.');
                      }),
                  ]),
                  if (db['orders'].isNotEmpty)
                    card([
                      title('Approved list'),
                      for (final s in db['orders']) Text(s),
                      TextButton(
                        onPressed: () async {
                          await send({'type': 'close'});
                          commit();
                        },
                        child: Text('Close list'),
                      ),
                    ]),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
