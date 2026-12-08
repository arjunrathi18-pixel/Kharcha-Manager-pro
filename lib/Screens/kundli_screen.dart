import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../helpers.dart';
import '../kundli_astro.dart';
import '../kundli_ephemeris.dart';
import '../kundli_eph_store.dart';
import '../kundli_engine.dart';
import '../kundli_yogas.dart';
import '../kundli_profile.dart';
import '../kundli_texts_core.dart';
import '../kundli_texts_read.dart';
import '../kundli_texts_yoga.dart';
import '../kundli_chart_painter.dart';

class KundliScreen extends StatefulWidget {
  final KundliProfile profile;
  final String lang;

  const KundliScreen({super.key, required this.profile, required this.lang});

  @override
  State<KundliScreen> createState() => _KundliScreenState();
}

class _KundliScreenState extends State<KundliScreen> {
  late String lang;
  Ephemeris? eph;
  Kundli? k;
  String? error;
  bool north = true;
  int chartPick = 0; // index into _chartOptions
  List<YogaResult> yogas = [];
  List<DashaPeriod> mahas = [];

  // the charts that can be shown; a number is a divisional chart, -1 Moon chart, -2 Chalit
  static const List<int> _chartOptions = [1, -1, 9, 10, -2, 2, 3, 4, 7, 12, 16, 20, 24, 27, 30, 40, 45, 60];

  @override
  void initState() {
    super.initState();
    lang = widget.lang;
    _load();
  }

  String t(String key) => ui(key, lang);

  Future<void> _load() async {
    try {
      final e = await EphemerisStore.load();
      final b = widget.profile.toBirth();
      if (!e.covers(b.jdUt)) {
        if (mounted) setState(() => error = t('out_of_range'));
        return;
      }
      final kk = computeKundli(e, b);
      if (!mounted) return;
      setState(() {
        eph = e;
        k = kk;
        yogas = detectYogas(kk);
        mahas = mahaDashas(kk);
      });
    } catch (_) {
      if (mounted) setState(() => error = t('load_failed'));
    }
  }

  /* ---------- small helpers ---------- */

  String _deg(double d) {
    final whole = d.floor();
    final min = ((d - whole) * 60).floor();
    return '$whole° ${min.toString().padLeft(2, '0')}′';
  }

  DateTime _local(double jd) => dateTimeFromJd(jd).add(Duration(minutes: (widget.profile.tzHours * 60).round()));
  String _date(double jd) => DateFormat('d MMM yyyy').format(_local(jd));
  double get _nowJd => jdFromUtc(DateTime.now().toUtc());

  Widget _card(String? title, List<Widget> children, {Color? tint}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: tint,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: goldColor)),
              ),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 118, child: Text(label, style: const TextStyle(fontSize: 12.5, color: Colors.grey))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  Widget _para(String text) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(text, style: const TextStyle(fontSize: 13, height: 1.5)),
      );

  Widget _chip(String text, {Color? color}) {
    final c = color ?? goldColor;
    return Container(
      margin: const EdgeInsets.only(right: 6, top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(10), border: Border.all(color: c.withOpacity(0.5))),
      child: Text(text, style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w600)),
    );
  }

  Widget _langButton(String code, String label) {
    final on = lang == code;
    return TextButton(
      onPressed: () => setState(() => lang = code),
      child: Text(label, style: TextStyle(color: on ? goldColor : Colors.grey, fontWeight: on ? FontWeight.bold : FontWeight.normal)),
    );
  }

  /* ---------- SUMMARY ---------- */

  Widget _summary(Kundli kk) {
    final b = widget.profile;
    final moon = kk.planet(pMoon);
    final sun = kk.planet(pSun);
    final pc = panchangAtBirth(kk);
    final nowJd = _nowJd;
    final maha = periodAt(mahas, nowJd);
    DashaPeriod? antar;
    DashaPeriod? praty;
    if (maha != null) {
      antar = periodAt(subDashas(maha), nowJd);
      if (antar != null) praty = periodAt(subDashas(antar), nowJd);
    }
    final doshas = yogas.where((y) => y.kind == 'dosha').toList();
    final phases = saturnPhases(eph!, kk.moonSign, nowJd - 400, nowJd + 400);
    SaturnPhase? active;
    for (final p in phases) {
      if (nowJd >= p.startJd && nowJd < p.endJd) active = p;
    }
    final birthLocal = DateTime(b.year, b.month, b.day, b.hour, b.minute);

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _card(t('kundli'), [
          _row(t('name'), b.name),
          _row(t('birth_date'), DateFormat('d MMM yyyy, hh:mm a').format(birthLocal)),
          _row(t('birth_place'), '${b.place}  (${b.lat.toStringAsFixed(2)}, ${b.lon.toStringAsFixed(2)})'),
          _row(t('timezone'), 'UTC ${b.tzHours >= 0 ? '+' : ''}${b.tzHours}'),
          _row(t('ayanamsa'), _deg(lahiriMeanAyanamsa(kk.jdUt))),
        ]),
        _card('${t('lagna')}: ${signShort[kk.lagnaSign].of(lang)} ${_deg(kk.lagnaDeg)}', [
          _row(t('nakshatra'), '${nakshatraNames[kk.lagnaNakshatra].of(lang)} - ${t('pada')} ${kk.lagnaPada}'),
          _para(ascendantReading[kk.lagnaSign].of(lang)),
        ]),
        _card('${t('moon_sign')}: ${signShort[kk.moonSign].of(lang)} ${_deg(moon.degInSign)}', [
          _row(t('nakshatra'), '${nakshatraNames[moon.nakshatra].of(lang)} - ${t('pada')} ${moon.pada}'),
          _row(t('dasha_lord'), planetNames[nakshatraLord(moon.nakshatra)].of(lang)),
          _para(moonSignReading[kk.moonSign].of(lang)),
          _para(nakshatraReading[moon.nakshatra].of(lang)),
        ]),
        _card('${t('sun_sign')}: ${signShort[sun.sign].of(lang)} ${_deg(sun.degInSign)}', [
          _row(t('house'), '${kk.houseOf(pSun)}'),
          _para(planetInHouse(pSun, kk.houseOf(pSun), dignityOf(sun), false, false, lang)),
        ]),
        _card(t('panchang_birth'), [
          _row(t('tithi'), '${tithiName(pc.tithi).of(lang)} (${pc.shukla ? t('shukla') : t('krishna')})'),
          _row(t('vaar'), weekdayNames[pc.vaar].of(lang)),
          _row(t('nakshatra'), '${nakshatraNames[pc.nakshatra].of(lang)} - ${t('pada')} ${moon.pada}'),
          _row(t('yoga'), yogaNames27[pc.yoga - 1].of(lang)),
          _row(t('karana'), karanaName(pc.karana).of(lang).toString()),
        ]),
        if (maha != null)
          _card('${t('running_now')}', [
            _row(t('mahadasha'), '${planetNames[maha.lord].of(lang)}  (${_date(maha.startJd)} - ${_date(maha.endJd)})'),
            if (antar != null) _row(t('antardasha'), '${planetNames[antar.lord].of(lang)}  (${_date(antar.startJd)} - ${_date(antar.endJd)})'),
            if (praty != null) _row(t('pratyantar'), '${planetNames[praty.lord].of(lang)}  (${_date(praty.startJd)} - ${_date(praty.endJd)})'),
            _para(dashaLordTheme[maha.lord].of(lang)),
          ]),
        _card(t('tab_yogas'), [
          if (doshas.isEmpty) Text(t('none_found'), style: const TextStyle(fontSize: 12.5, color: Colors.grey)),
          Wrap(children: [for (final y in doshas) _chip(yogaText(y, lang).title, color: expenseColor)]),
          const SizedBox(height: 6),
          Wrap(children: [for (final y in yogas.where((y) => y.kind == 'yoga').take(8)) _chip(yogaText(y, lang).title)]),
        ]),
        _card(t('sade_sati'), [
          Text(active == null ? t('sade_none_now') : t(active.kind), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          if (active != null) _para('${_date(active.startJd)} - ${_date(active.endJd)}'),
        ]),
        Text(t('disclaimer'), style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.4)),
        const SizedBox(height: 4),
        Text(t('accuracy'), style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.4)),
        const SizedBox(height: 20),
      ],
    );
  }

  /* ---------- CHARTS ---------- */

  ChartView _viewFor(Kundli kk, int pick) {
    if (pick == -1) return moonChart(kk);
    if (pick == -2) {
      final ch = chalitHouses(kk);
      return ChartView(kk.lagnaSign, [for (final h in ch) (kk.lagnaSign + h - 1) % 12]);
    }
    return vargaChart(kk, pick);
  }

  String _chartTitle(int pick) {
    if (pick == 1) return t('chart_lagna');
    if (pick == -1) return t('chart_moon');
    if (pick == -2) return t('chart_chalit');
    return vargaNames[pick]!.of(lang);
  }

  Widget _charts(Kundli kk) {
    final pick = _chartOptions[chartPick];
    final view = _viewFor(kk, pick);
    final retro = <int>{for (final p in kk.planets) if (p.retro && p.id < pRahu) p.id};
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Row(
          children: [
            ChoiceChip(label: Text(t('north_style')), selected: north, onSelected: (_) => setState(() => north = true)),
            const SizedBox(width: 8),
            ChoiceChip(label: Text(t('south_style')), selected: !north, onSelected: (_) => setState(() => north = false)),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          children: [
            for (var i = 0; i < _chartOptions.length; i++)
              ChoiceChip(
                label: Text(_chartOptions[i] == -1
                    ? t('chart_moon')
                    : _chartOptions[i] == -2
                        ? t('chart_chalit')
                        : _chartOptions[i] == 1
                            ? 'D1'
                            : 'D${_chartOptions[i]}',
                    style: const TextStyle(fontSize: 12)),
                selected: chartPick == i,
                onSelected: (_) => setState(() => chartPick = i),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(_chartTitle(pick), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: goldColor)),
        const SizedBox(height: 10),
        AspectRatio(
          aspectRatio: 1,
          child: CustomPaint(
            painter: KundliChartPainter(
              view: view,
              north: north,
              lang: lang,
              retro: retro,
              lineColor: scheme.onSurface.withOpacity(0.55),
              textColor: scheme.onSurface,
              accent: goldColor,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text('* ${t('retro')}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 10),
        _card(t('tab_planets'), [
          for (final p in kk.planets)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(width: 90, child: Text(planetNames[p.id].of(lang).split(' ').first, style: const TextStyle(fontSize: 12.5))),
                  Expanded(child: Text('${signShort[view.planetSigns[p.id]].of(lang)}  -  ${t('house')} ${view.houseOfSign(view.planetSigns[p.id])}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600))),
                ],
              ),
            ),
        ]),
        Text(t('disclaimer'), style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.4)),
        const SizedBox(height: 20),
      ],
    );
  }

  /* ---------- PLANETS ---------- */

  Widget _planets(Kundli kk) {
    final dignityLabels = {
      'exalted': dignityNames[0],
      'moolatrikona': dignityNames[1],
      'own': dignityNames[2],
      'friend': dignityNames[3],
      'neutral': dignityNames[4],
      'enemy': dignityNames[5],
      'debilitated': dignityNames[6],
    };
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        for (final p in kk.planets)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              title: Text('${planetNames[p.id].of(lang)}', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                '${signShort[p.sign].of(lang)} ${_deg(p.degInSign)}  -  ${t('house')} ${kk.houseOf(p.id)}',
                style: const TextStyle(fontSize: 12),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  children: [
                    if (dignityOf(p).isNotEmpty) _chip(dignityLabels[dignityOf(p)]!.of(lang), color: dignityOf(p) == 'debilitated' || dignityOf(p) == 'enemy' ? expenseColor : incomeColor),
                    if (p.retro && p.id < pRahu) _chip(t('retro'), color: Colors.orange),
                    if (isCombust(kk, p.id)) _chip(t('combust'), color: Colors.orange),
                  ],
                ),
                const SizedBox(height: 6),
                _row(t('nakshatra'), '${nakshatraNames[p.nakshatra].of(lang)} - ${t('pada')} ${p.pada}'),
                if (p.id < pRahu && kk.housesRuledBy(p.id).isNotEmpty)
                  _row(t('rules_houses'), kk.housesRuledBy(p.id).join(', ')),
                _para(planetInHouse(p.id, kk.houseOf(p.id), dignityOf(p), p.retro, isCombust(kk, p.id), lang)),
              ],
            ),
          ),
        const SizedBox(height: 20),
      ],
    );
  }

  /* ---------- DASHA ---------- */

  Widget _periodTile(DashaPeriod d, Kundli kk, double nowJd, {bool top = false}) {
    final running = nowJd >= d.startJd && nowJd < d.endJd;
    final ageStart = ((d.startJd - kk.jdUt) / yearDays).floor();
    final title = '${planetNames[d.lord].of(lang)} ${top ? t('mahadasha') : d.level == 2 ? t('antardasha') : t('pratyantar')}';
    final subtitle = '${_date(d.startJd)} - ${_date(d.endJd)}${top ? '   (${t('age')} ${ageStart < 0 ? 0 : ageStart})' : ''}';
    final head = Row(
      children: [
        Expanded(child: Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: top ? 14 : 13))),
        if (running) _chip(t('running_now'), color: incomeColor),
      ],
    );
    if (d.level >= 3) {
      return ListTile(dense: true, title: head, subtitle: Text(subtitle, style: const TextStyle(fontSize: 11.5)));
    }
    final subs = subDashas(d);
    return ExpansionTile(
      initiallyExpanded: running && top,
      tilePadding: EdgeInsets.symmetric(horizontal: top ? 14 : 10),
      title: head,
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11.5)),
      childrenPadding: EdgeInsets.only(left: top ? 8 : 6, right: 4, bottom: 8),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (top)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Text(
              '${dashaLordTheme[d.lord].of(lang)} ${planetInHouseShort(kk, d.lord)}',
              style: const TextStyle(fontSize: 12.5, height: 1.45),
            ),
          ),
        for (final s in subs) _periodTile(s, kk, nowJd),
      ],
    );
  }

  String planetInHouseShort(Kundli kk, int planet) {
    final h = kk.houseOf(planet);
    final hi = lang == 'hi';
    return hi
        ? '${planetNames[planet].hi} आपकी कुंडली में ${houseOrdinal[h - 1].hi} भाव (${houseThemes[h - 1].hi}) में है, इसलिए इस दशा का असर इन्हीं क्षेत्रों में सबसे अधिक दिखता है।'
        : '${planetNames[planet].en} sits in your ${houseOrdinal[h - 1].en} house (${houseThemes[h - 1].en}), so the effects of this period show most in these areas.';
  }

  Widget _dasha(Kundli kk) {
    final nowJd = _nowJd;
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Text(t('vimshottari_note'), style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 8),
        for (final d in mahas)
          Card(margin: const EdgeInsets.only(bottom: 10), child: _periodTile(d, kk, nowJd, top: true)),
        const SizedBox(height: 20),
      ],
    );
  }

  /* ---------- YOGAS ---------- */

  Widget _yogaCard(YogaResult y) {
    final tx = yogaText(y, lang);
    final dosha = y.kind == 'dosha';
    final color = dosha ? expenseColor : incomeColor;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(dosha ? Icons.warning_amber_rounded : Icons.auto_awesome, size: 18, color: color),
                const SizedBox(width: 8),
                Expanded(child: Text(tx.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: color))),
              ],
            ),
            _para(tx.body),
            if (tx.remedy.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('${t('remedy')}: ${tx.remedy}', style: const TextStyle(fontSize: 12, color: Colors.grey, height: 1.45)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _yogasTab(Kundli kk) {
    final good = yogas.where((y) => y.kind == 'yoga').toList();
    final bad = yogas.where((y) => y.kind == 'dosha').toList();
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Text('${t('yogas_found')} (${good.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 8),
        if (good.isEmpty) Text(t('none_found'), style: const TextStyle(color: Colors.grey)),
        for (final y in good) _yogaCard(y),
        const SizedBox(height: 10),
        Text('${t('doshas_found')} (${bad.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 8),
        if (bad.isEmpty) Text(t('none_found'), style: const TextStyle(color: Colors.grey)),
        for (final y in bad) _yogaCard(y),
        const SizedBox(height: 10),
        Text(t('disclaimer'), style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.4)),
        const SizedBox(height: 20),
      ],
    );
  }

  /* ---------- TRANSIT ---------- */

  Widget _transit(Kundli kk) {
    final nowJd = _nowJd;
    final sky = transitPlanets(eph!, nowJd);
    final phases = saturnPhases(eph!, kk.moonSign, kk.jdUt, kk.jdUt + 36525.0 * 0.95)
        .where((p) => p.endJd > kk.jdUt)
        .toList();
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _card('${t('today_sky')} - ${DateFormat('d MMM yyyy').format(DateTime.now())}', [
          for (final p in sky)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(width: 80, child: Text(planetNames[p.id].of(lang).split(' ').first, style: const TextStyle(fontSize: 12.5))),
                  Expanded(
                    child: Text(
                      '${signShort[p.sign].of(lang)} ${_deg(p.degInSign)}${p.retro && p.id < pRahu ? '  (${t('retro')})' : ''}',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text('${t('from_moon')}: ${(p.sign - kk.moonSign + 12) % 12 + 1}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ),
        ]),
        _card(t('sade_sati'), [
          if (phases.isEmpty) Text(t('none_found'), style: const TextStyle(color: Colors.grey)),
          for (final p in phases)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (nowJd >= p.startJd && nowJd < p.endJd ? goldColor : Colors.grey).withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: nowJd >= p.startJd && nowJd < p.endJd ? goldColor : Colors.transparent),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t(p.kind), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('${_date(p.startJd)} - ${_date(p.endJd)}', style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
                ],
              ),
            ),
        ]),
        Text(t('disclaimer'), style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.4)),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final kk = k;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.profile.name),
        actions: [_langButton('en', 'EN'), _langButton('hi', 'हिं')],
      ),
      body: error != null
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(error!, textAlign: TextAlign.center, style: const TextStyle(color: expenseColor))))
          : kk == null
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const CircularProgressIndicator(), const SizedBox(height: 12), Text(t('loading'))]))
              : DefaultTabController(
                  length: 6,
                  child: Column(
                    children: [
                      TabBar(
                        isScrollable: true,
                        tabs: [
                          Tab(text: t('tab_summary')),
                          Tab(text: t('tab_chart')),
                          Tab(text: t('tab_planets')),
                          Tab(text: t('tab_dasha')),
                          Tab(text: t('tab_yogas')),
                          Tab(text: t('tab_transit')),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _summary(kk),
                            _charts(kk),
                            _planets(kk),
                            _dasha(kk),
                            _yogasTab(kk),
                            _transit(kk),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
