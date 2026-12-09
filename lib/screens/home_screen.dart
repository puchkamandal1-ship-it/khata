import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../format.dart';
import '../l10n/lang_notifier.dart';
import '../models/khata.dart';
import '../services/update_service.dart';
import '../storage/khata_store.dart';
import '../theme.dart';
import 'person_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Person> _people = [];
  String _query = '';
  bool _loading = true;
  KhataFilter _filter = KhataFilter.all;
  AppUpdate? _update;
  bool _checkingUpdate = false;

  String t(String key) => languageNotifier.t(key);

  KhataSummary get _summary => summarize(_people);

  List<Person> get _visible {
    var list = filterPeople(_people, _filter);
    if (_query.trim().isNotEmpty) {
      list = searchPeople(list, _query);
    }
    return sortedByBalance(list);
  }

  @override
  void initState() {
    super.initState();
    _load();
    _checkUpdate();
  }

  /// App ke andar update: naya release mile to banner dikhao.
  Future<void> _checkUpdate({bool manual = false}) async {
    if (_checkingUpdate) return;
    setState(() => _checkingUpdate = true);
    final update = await UpdateService.checkForUpdate(kAppVersion);
    if (!mounted) return;
    setState(() {
      _checkingUpdate = false;
      _update = update;
    });
    if (manual) {
      _snack(
        update == null
            ? '${t('appUpToDate')} (v$kAppVersion) ✅'
            : '${t('versionWord')} ${update.version} ${t('nayaVersionMilGaya')}',
      );
    }
  }

  Future<void> _openUpdateDownload() async {
    final update = _update;
    if (update == null) return;
    try {
      final ok = await launchUrl(
        Uri.parse(update.downloadUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) throw Exception('no app');
    } catch (_) {
      _snack(t('downloadLinkNahi'));
    }
  }

  void _openSettings() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t('settings'), style: displayStyle(size: 20, height: 1.15)),
              const SizedBox(height: 4),
              Text(
                t('language'),
                style: const TextStyle(fontSize: 12, color: kMuted),
              ),
              const SizedBox(height: 10),
              for (final lang in AppLanguage.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    languageNotifier.language == lang
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: languageNotifier.language == lang ? kBrand : kMuted,
                  ),
                  title: Text(lang.label),
                  onTap: () async {
                    await languageNotifier.setLanguage(lang);
                    if (!mounted) return;
                    Navigator.pop(ctx);
                    _snack(languageNotifier.t('languageChanged'));
                  },
                ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.system_update_rounded, color: kBrand),
                title: Text(t('updateCheckKaro')),
                subtitle: Text('v$kAppVersion'),
                trailing: _checkingUpdate
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right_rounded, color: kMuted),
                onTap: _checkingUpdate
                    ? null
                    : () {
                        Navigator.pop(ctx);
                        _checkUpdate(manual: true);
                      },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _updateBanner() {
    final update = _update!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFB35A22), Color(0xFFE07A3C)],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Text('🎉', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('updateAayaHai'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${t('versionWord')} ${update.version} ${t('updateTapKarke')}',
                    style: const TextStyle(
                      color: Color(0xFFFFE8D9),
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _checkingUpdate ? null : _openUpdateDownload,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF9A4A16),
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                t('updateButton'),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _load() async {
    final people = await KhataStore.load();
    if (!mounted) return;
    setState(() {
      _people = people;
      _loading = false;
    });
  }

  Future<void> _save() => KhataStore.save(_people);

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _addPerson() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(t('nayaKhataTitle')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: t('naamStar'),
                hintText: t('naamHint'),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: t('phoneOptional'),
                hintText: t('phoneHint'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t('addKaro')),
          ),
        ],
      ),
    );
    final name = nameCtrl.text.trim();
    if (ok != true) return;
    if (name.isEmpty) {
      _snack(t('naamZaroori'));
      return;
    }
    // Ek hi naam ka dusra khata banne se roko.
    final exists = _people.any(
      (p) => p.name.toLowerCase() == name.toLowerCase(),
    );
    if (exists) {
      _snack(t('naamPehleSeHai'));
      return;
    }
    setState(() {
      _people = [
        ..._people,
        Person(
          id: newId(),
          name: name,
          phone: phoneCtrl.text.trim(),
          createdAt: DateTime.now(),
          transactions: const [],
        ),
      ];
    });
    await _save();
    _snack('$name ${t('khataBanGaya')}');
  }

  Future<void> _openPerson(Person person) async {
    final updated = await Navigator.push<List<Transaction>>(
      context,
      MaterialPageRoute(builder: (_) => PersonDetailScreen(person: person)),
    );
    if (updated == null) return;
    setState(() {
      _people = [
        for (final p in _people)
          if (p.id == person.id) p.copyWith(transactions: updated) else p,
      ];
    });
    await _save();
  }

  String _digitsOnly(String s) => s.replaceAll(RegExp(r'[^0-9]'), '');

  Future<void> _launchUrl(String url) async {
    try {
      final ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) throw Exception('no app');
    } catch (_) {
      _snack(t('linkNahiKhula'));
    }
  }

  Future<void> _editPerson(Person person) async {
    final nameCtrl = TextEditingController(text: person.name);
    final phoneCtrl = TextEditingController(text: person.phone);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(t('editKhata')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: t('naamStar')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: t('phoneOptional')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t('saveKaro')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final name = nameCtrl.text.trim();
    if (name.isEmpty) {
      _snack(t('naamKhaaliNahi'));
      return;
    }
    final duplicate = _people.any(
      (p) => p.id != person.id && p.name.toLowerCase() == name.toLowerCase(),
    );
    if (duplicate) {
      _snack(t('naamPehleSeHai'));
      return;
    }
    setState(() {
      _people = [
        for (final p in _people)
          if (p.id == person.id)
            p.copyWith(name: name, phone: phoneCtrl.text.trim())
          else
            p,
      ];
    });
    await _save();
    _snack(t('khataUpdateHoGaya'));
  }

  Future<void> _callPerson(Person person) async {
    final digits = _digitsOnly(person.phone);
    if (digits.isEmpty) {
      _snack(t('phoneNahiHai'));
      return;
    }
    await _launchUrl('tel:+91$digits');
  }

  Future<void> _whatsappPerson(Person person) async {
    final digits = _digitsOnly(person.phone);
    final text = Uri.encodeComponent(statementText(person, t));
    if (digits.isEmpty) {
      await _launchUrl('https://wa.me/?text=$text');
    } else {
      await _launchUrl('https://wa.me/91$digits?text=$text');
    }
  }

  Future<void> _copyStatement(Person person) async {
    await Clipboard.setData(ClipboardData(text: statementText(person, t)));
    _snack(t('hisaabCopyHoGaya'));
  }

  Future<void> _deletePerson(Person person) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('${person.name} ${t('deleteKhataTitle')}'),
        content: Text(
          '${t('deleteKhataBody')} (${person.transactions.length} ${t('entriesWord')}) ${t('deleteHoJayenge')}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t('delete')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _people = _people.where((p) => p.id != person.id).toList());
    await _save();
    _snack('${person.name} ${t('khataDeleteHoGaya')}');
  }

  @override
  Widget build(BuildContext context) {
    final summary = _summary;
    final visible = _visible;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _topBar(),
                    if (_update != null) _updateBanner(),
                    const SizedBox(height: 14),
                    _summaryCard(summary),
                    const SizedBox(height: 14),
                    _searchField(),
                    const SizedBox(height: 10),
                    _filterRow(),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ),
            if (_loading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
            if (!_loading && _people.isEmpty)
              SliverToBoxAdapter(child: _emptyAll()),
            if (!_loading && _people.isNotEmpty && visible.isEmpty)
              SliverToBoxAdapter(
                child: _query.trim().isEmpty ? _emptyFilter() : _emptySearch(),
              ),
            if (!_loading && visible.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 110),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final person = visible[index];
                    return _personTile(person);
                  }, childCount: visible.length),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addPerson,
        backgroundColor: kBrand,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_rounded),
        label: Text(t('nayaKhata')),
      ),
    );
  }

  Widget _topBar() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [kBrandDark, Color(0xFF17806A)],
            ),
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color: kBrandDark.withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Text('📒', style: TextStyle(fontSize: 20)),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t('appName'), style: displayStyle(size: 24, height: 1)),
              Text(
                t('tagline'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: kMuted,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: kSoft,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            t('noLoginFree'),
            style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          tooltip: t('settings'),
          icon: const Icon(Icons.settings_rounded, color: kMuted),
          onPressed: _openSettings,
        ),
      ],
    );
  }

  Widget _summaryCard(KhataSummary summary) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF082F27), kBrandDark, Color(0xFF10604D)],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('totalHisab'),
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.8,
              color: Color(0xFFF0C48C),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🟢 ${t('lenaHai')}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFA9C8BC),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      money(summary.totalLena),
                      style: displayStyle(
                        size: 26,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      '${summary.lenaCount} ${t('logCount')}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFFA9C8BC),
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 64, color: Colors.white24),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🔴 ${t('denaHai')}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFF0B8A8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      money(summary.totalDena),
                      style: displayStyle(
                        size: 26,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      '${summary.denaCount} ${t('logCount')}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFFA9C8BC),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Colors.white24),
          const SizedBox(height: 10),
          Text(
            summary.settledCount > 0
                ? '✅ ${summary.settledCount} ka hisab barabar hai'
                : 'Koi khata barabar nahi hai — sab pending',
            style: const TextStyle(fontSize: 11, color: Color(0xFFCFE3DA)),
          ),
        ],
      ),
    );
  }

  Widget _searchField() {
    return TextField(
      onChanged: (v) => setState(() => _query = v),
      decoration: InputDecoration(
        hintText: t('searchHint'),
        prefixIcon: const Icon(Icons.search_rounded, color: kMuted),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: () => setState(() => _query = ''),
              ),
      ),
    );
  }

  Widget _filterRow() {
    final items = <(KhataFilter, String)>[
      (KhataFilter.all, t('filterAll')),
      (KhataFilter.lena, t('filterLena')),
      (KhataFilter.dena, t('filterDena')),
      (KhataFilter.settled, t('filterBarabar')),
    ];
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final (f, label) in items)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _filter = f),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _filter == f ? kBrandDark : kPaper,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: _filter == f ? kBrandDark : kLine,
                    ),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: _filter == f ? Colors.white : kInk,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _personTile(Person person) {
    final bal = person.balance;
    final color = balanceColor(bal);
    final label = balanceText(bal);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: kPaper,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        onTap: () => _openPerson(person),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: kSoft,
          child: Text(
            initialsOf(person.name),
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: kBrandDark,
            ),
          ),
        ),
        title: Text(
          person.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          person.phone.isEmpty
              ? '${person.transactions.length} hisaab'
              : '${person.phone} • ${person.transactions.length} hisaab',
          style: const TextStyle(fontSize: 11, color: kMuted),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  bal == 0 ? 'Barabar' : money(person.absBalance),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                Text(label, style: TextStyle(fontSize: 9.5, color: color)),
              ],
            ),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'edit') {
                  _editPerson(person);
                } else if (v == 'whatsapp') {
                  _whatsappPerson(person);
                } else if (v == 'call') {
                  _callPerson(person);
                } else if (v == 'copy') {
                  _copyStatement(person);
                } else if (v == 'delete') {
                  _deletePerson(person);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text(t('editNamePhone'))),
                PopupMenuItem(value: 'call', child: Text(t('callMenu'))),
                PopupMenuItem(
                  value: 'whatsapp',
                  child: Text(t('whatsappMenu')),
                ),
                PopupMenuItem(value: 'copy', child: Text(t('copyHisaab'))),
                PopupMenuItem(value: 'delete', child: Text(t('deleteKhata'))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyAll() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 0),
      child: Column(
        children: [
          const Text('📒', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 14),
          Text(
            t('noKhataYet'),
            style: displayStyle(size: 22),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            t('emptyAllBody'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5, color: kMuted, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _emptyFilter() {
    final label = switch (_filter) {
      KhataFilter.lena => t('lenaHai'),
      KhataFilter.dena => t('denaHai'),
      KhataFilter.settled => t('barabar'),
      KhataFilter.all => t('filterAll'),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 50, 24, 0),
      child: Column(
        children: [
          const Text('📭', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 12),
          Text(
            '${t('emptyFilterBody')} ($label)',
            style: displayStyle(size: 20),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            t('emptyFilterBody'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: kMuted),
          ),
        ],
      ),
    );
  }

  Widget _emptySearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 0),
      child: Column(
        children: [
          const Text('🔍', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 12),
          Text(
            '"$_query" ${t('notFoundSuffix')}',
            style: displayStyle(size: 20),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            t('emptySearchBody'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: kMuted),
          ),
        ],
      ),
    );
  }
}
