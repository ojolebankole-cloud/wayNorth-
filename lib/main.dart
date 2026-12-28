import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const WayNorthApp());

const Color ink = Color(0xFF151515);
const Color grey = Color(0xFF858585);
const Color pale = Color(0xFFF4F4F3);
const Color coral = Color(0xFFF07865);
const Color coralSoft = Color(0xFFFFE8E2);
const Color green = Color(0xFF69C879);
const Color white = Colors.white;
const String avatarRoot = 'assets/images/WAYNORTH_Bible_Avatar_Library/';

class WayNorthApp extends StatelessWidget {
  const WayNorthApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'WAY/NORTH',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: pale,
      colorScheme: ColorScheme.fromSeed(seedColor: coral, surface: pale),
      fontFamily: 'Arial',
    ),
    home: const WayNorthHome(),
  );
}

class BiblicalCharacter {
  final String name, role, path, age, ageReference, testament;
  const BiblicalCharacter({
    required this.name, required this.role, required this.path,
    required this.age, required this.ageReference, required this.testament,
  });
  factory BiblicalCharacter.fromJson(Map<String,dynamic> j) => BiblicalCharacter(
    name: j['name'] ?? '', role: j['role'] ?? '', path: j['path'] ?? '',
    age: j['age'] ?? 'Not recorded in Scripture',
    ageReference: j['ageReference'] ?? '', testament: j['testament'] ?? '',
  );
  String get ageLine => age == 'Not recorded in Scripture'
      ? 'Age not recorded in Scripture'
      : 'Lifespan: $age${ageReference.isNotEmpty ? ' · $ageReference' : ''}';
}

class WayNorthHome extends StatefulWidget {
  const WayNorthHome({super.key});
  @override
  State<WayNorthHome> createState() => _WayNorthHomeState();
}

class _WayNorthHomeState extends State<WayNorthHome> with TickerProviderStateMixin {
  List<BiblicalCharacter> _characters = [];
  int _selectedCharacter = 0;
  int _desktopNav = 2;
  int _mobileNav = 1;
  late final AnimationController _roll = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 680));
  late final AnimationController _portrait = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 850));
  late final AnimationController _ambient = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 5200))..repeat();
  late final AnimationController _portraitInteraction = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 760));
  late final AnimationController _earthInteraction = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 980));
  BiblicalCharacter? get character =>
      _characters.isEmpty ? null : _characters[_selectedCharacter];

  @override
  void initState() {
    super.initState();
    _loadCharacters();
  }

  Future<void> _loadCharacters() async {
    try {
      final raw = await rootBundle.loadString(
        '${avatarRoot}character_catalog.json');
      final data = (jsonDecode(raw) as List).cast<Map<String,dynamic>>();
      final loaded = data.map(BiblicalCharacter.fromJson).toList();
      // The first character in the dashboard is Adam, matching the current study sequence.
      loaded.sort((a,b) {
        if (a.name == 'Adam' && b.name != 'Adam') return -1;
        if (b.name == 'Adam' && a.name != 'Adam') return 1;
        return a.name.compareTo(b.name);
      });
      if (mounted) setState(() => _characters = loaded);
      _portrait.forward();
    } catch (_) {
      // The layout remains usable if the catalogue is temporarily unavailable.
    }
  }

  @override
  void dispose() {
    _roll.dispose(); _portrait.dispose(); _ambient.dispose();
    _portraitInteraction.dispose(); _earthInteraction.dispose();
    super.dispose();
  }

  void _animateNav() => _roll.forward(from: 0);

  void _openCharacterPicker() {
    if (_characters.isEmpty) return;
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: const Color(0xFFF8F8F6),
        insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: SizedBox(
          width: 680, height: 620,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22,20,16,14),
              child: Row(children: [
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('YOUR CHARACTER', style: TextStyle(fontSize:10,
                      letterSpacing:2, fontWeight:FontWeight.w700, color:grey)),
                    SizedBox(height:5),
                    Text('Choose your companion', style: TextStyle(fontSize:22,
                      fontWeight:FontWeight.w700, color:ink)),
                  ])),
                IconButton(onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close_rounded)),
              ]),
            ),
            Expanded(child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(18,4,18,20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, crossAxisSpacing: 12, mainAxisSpacing: 12,
                childAspectRatio: .78),
              itemCount: _characters.length,
              itemBuilder: (context,index) {
                final c = _characters[index];
                final active = index == _selectedCharacter;
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    setState(() => _selectedCharacter = index);
                    _portrait.forward(from: 0);
                    _animateNav();
                    Navigator.pop(dialogContext);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: active ? coralSoft : white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: active ? coral : const Color(0xFFECECEA))),
                    child: Column(children: [
                      Expanded(child: Image.asset('$avatarRoot${c.path}',
                        fit: BoxFit.contain, errorBuilder: (_,__,___) =>
                          const Icon(Icons.person, size:54, color:grey))),
                      const SizedBox(height:5),
                      Text(c.name, maxLines:1, overflow:TextOverflow.ellipsis,
                        style: const TextStyle(fontSize:13, fontWeight:FontWeight.w700,color:ink)),
                      Text(c.role, maxLines:1, overflow:TextOverflow.ellipsis,
                        style: const TextStyle(fontSize:9,color:grey)),
                      if (active) const Icon(Icons.check_circle, color:coral,size:16),
                    ]),
                  ),
                );
              },
            )),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final desktop = constraints.maxWidth >= 850;
    return Scaffold(
      body: SafeArea(
        child: Stack(children: [
          Positioned.fill(child: desktop ? _desktopDashboard() : _mobileDashboard()),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: desktop ? 18 : 10),
              child: _NavigationDeck(
                desktop: desktop,
                selected: desktop ? _desktopNav : _mobileNav,
                roll: _roll,
                onTap: (index) {
                  setState(() {
                    if (desktop) {
                      _desktopNav = index;
                    } else {
                      _mobileNav = index;
                    }
                  });
                  _animateNav();
                  if (desktop && index == 3) {
                    _openCharacterPicker();
                  }
                },
              ),
            ),
          ),
        ]),
      ),
    );
  });

  Widget _desktopDashboard() => Padding(
    padding: const EdgeInsets.fromLTRB(30,18,30,96),
    child: Column(children: [
      _TopBar(desktop:true, onProfile:_openCharacterPicker),
      const SizedBox(height:20),
      Expanded(child: LayoutBuilder(builder:(context, constraints) =>
        SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(children:[
            SizedBox(height:constraints.maxHeight,
              child:Row(crossAxisAlignment:CrossAxisAlignment.stretch, children:[
                Expanded(flex:57, child:Column(
                  crossAxisAlignment:CrossAxisAlignment.start, children:[
                    const Text('YOUR BIBLE JOURNEY', style:TextStyle(fontSize:10,
                      letterSpacing:2.2,fontWeight:FontWeight.w700,color:grey)),
                    const SizedBox(height:5),
                    const Text('Stay close to the Word.', style:TextStyle(
                      fontSize:29,height:1.05,fontWeight:FontWeight.w700,color:ink)),
                    const SizedBox(height:16),
                    Expanded(flex:6, child:_StudyPulseCard(animation:_ambient)),
                    const SizedBox(height:12),
                    Expanded(flex:4, child:Row(children:[
                      Expanded(child:_LibraryCard(animation:_ambient,interaction:_earthInteraction)),
                      const SizedBox(width:12),
                      Expanded(child:_ScriptureSlideshowCard()),
                    ])),
                  ])),
                const SizedBox(width:16),
                Expanded(flex:43, child:_DesktopCharacterPanel(
                  character:character, portrait:_portrait, interaction:_portraitInteraction,
                  animation:_ambient, onChoose:_openCharacterPicker)),
              ])),
            const SizedBox(height:22),
            const SizedBox(height:224, child:_BibleVerseCarousel()),
            const SizedBox(height:24),
          ]),
        ))),
    ]),
  );

  Widget _mobileDashboard() => CustomScrollView(
    physics: const BouncingScrollPhysics(),
    slivers:[
      // The mobile reference begins directly with the weekday strip beneath
      // the system status area; unlike desktop, it has no branded top toolbar.
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(18,20,18,0),
        child:_WeekStrip())),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(18,18,18,0),
        child:_ModeSelector())),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(16,0,16,0),
        child: Column(children:[
          const SizedBox(height:10),
          const Text('183', style:TextStyle(fontSize:78,height:1.02,
            letterSpacing:-4,fontWeight:FontWeight.w500,color:ink)),
          const Text('Biblical characters to explore', style:TextStyle(
            fontSize:16,color:ink,fontWeight:FontWeight.w500)),
          const SizedBox(height:18),
          Row(children:[
            Expanded(child:_MobileMetricCard(icon:Icons.menu_book_rounded,
              title:'Books of the Bible',value:'66')),
            const SizedBox(width:10),
            Expanded(child:_MobileMetricCard(icon:Icons.auto_stories_rounded,
              title:'Avatar portraits',value:'${_characters.length}')),
          ]),
        ]),
      )),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(18,24,18,10),
        child: const Text('Daily discoveries',style:TextStyle(
          fontSize:18,fontWeight:FontWeight.w700,color:ink)))),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(16,0,16,0),
        child: Row(children:[
          Expanded(child:SizedBox(height:194,child:_DailyReadingCard())),
          const SizedBox(width:10),
          Expanded(child:SizedBox(height:194,child:_DailyCharacterCard(
            character:character,onTap:_openCharacterPicker))),
        ]),
      )),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(16,12,16,10),
        child:SizedBox(height:128,child:_MobileBottomCard(character:character,
          onTap:_openCharacterPicker)))),
      const SliverToBoxAdapter(child:Padding(
        padding:EdgeInsets.fromLTRB(16,12,16,108),
        child:SizedBox(height:220,child:_BibleVerseCarousel()))),
    ],
  );
}

class _TopBar extends StatelessWidget {
  final bool desktop; final VoidCallback onProfile;
  const _TopBar({required this.desktop,required this.onProfile});
  @override
  Widget build(BuildContext context) => Row(children:[
    ClipRRect(borderRadius:BorderRadius.circular(50),
      child:Image.asset('assets/brand/waynorth_compass_logo.png',
        width:desktop?34:31,height:desktop?34:31,fit:BoxFit.cover)),
    const SizedBox(width:8),
    const Text('WAY/NORTH',style:TextStyle(fontSize:12,
      fontWeight:FontWeight.w800,letterSpacing:1.2,color:ink)),
    const Spacer(),
    if (desktop) Container(width:250,height:38,
      padding:const EdgeInsets.symmetric(horizontal:12),
      decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(20)),
      child:const Row(children:[Icon(Icons.search,size:15,color:grey),
        SizedBox(width:7),Text('Search Scripture',style:TextStyle(fontSize:10,color:grey))])),
    if (desktop) const SizedBox(width:12),
    _TopIcon(icon:Icons.notifications_none_rounded),
    const SizedBox(width:8),
    _TopIcon(icon:Icons.more_horiz_rounded),
    const SizedBox(width:8),
    GestureDetector(onTap:onProfile,child:const CircleAvatar(
      radius:15,backgroundColor:Color(0xFFE6E4E1),
      child:Icon(Icons.person_outline_rounded,size:17,color:ink))),
  ]);
}

class _TopIcon extends StatelessWidget {
  final IconData icon; const _TopIcon({required this.icon});
  @override
  Widget build(BuildContext context)=>Container(width:30,height:30,
    decoration:const BoxDecoration(color:white,shape:BoxShape.circle),
    child:Icon(icon,size:16,color:ink));
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip();
  @override
  Widget build(BuildContext context) {
    const days=[('Mon','10'),('Tue','11'),('Wed','12'),('Thu','13'),('Fri','14')];
    return Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,
      children:List.generate(days.length,(i){
        final selected=i==2;
        return Column(children:[
          Text(days[i].$1,style:TextStyle(fontSize:13,
            color:selected?ink:const Color(0xFF9A9A9A),
            fontWeight:selected?FontWeight.w700:FontWeight.w400)),
          const SizedBox(height:2),
          Text(days[i].$2,style:TextStyle(fontSize:selected?29:25,
            color:selected?ink:const Color(0xFF777777),
            fontWeight:selected?FontWeight.w500:FontWeight.w300)),
        ]);
      }));
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector();
  @override
  Widget build(BuildContext context)=>Center(child:Container(
    padding:const EdgeInsets.all(4),
    decoration:BoxDecoration(color:const Color(0xFFEDEDEB),
      borderRadius:BorderRadius.circular(30)),
    child:Row(mainAxisSize:MainAxisSize.min,children:[
      const Padding(padding:EdgeInsets.symmetric(horizontal:15,vertical:8),
        child:Text('Reading',style:TextStyle(fontSize:13,color:grey))),
      Container(padding:const EdgeInsets.symmetric(horizontal:17,vertical:9),
        decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(24),
          boxShadow:[BoxShadow(color:Colors.black.withOpacity(.04),blurRadius:8)]),
        child:const Text('Study',style:TextStyle(fontSize:13,
          color:ink,fontWeight:FontWeight.w700))),
    ]),
  ));
}

class _MobileMetricCard extends StatelessWidget {
  final IconData icon; final String title,value;
  const _MobileMetricCard({required this.icon,required this.title,required this.value});
  @override
  Widget build(BuildContext context)=>Container(
    height:130,padding:const EdgeInsets.all(14),
    decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(25),
      boxShadow:[BoxShadow(color:Colors.black.withOpacity(.025),blurRadius:12)]),
    child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
      Icon(icon,size:23,color:const Color(0xFF555555)),
      const SizedBox(height:12),
      Text(title,style:const TextStyle(fontSize:12,color:grey)),
      const SizedBox(height:3),
      Text(value,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w700,color:ink)),
    ]),
  );
}

class _DailyReadingCard extends StatelessWidget {
  @override
  Widget build(BuildContext context)=>_SoftCard(child:Column(
    crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Row(children:[Text('Reading',style:TextStyle(fontSize:14,
        fontWeight:FontWeight.w700,color:ink)),Spacer(),
        Text('—',style:TextStyle(fontSize:12,color:grey))]),
      const SizedBox(height:7),
      const Row(children:[Icon(Icons.circle,size:7,color:green),
        SizedBox(width:5),Expanded(child:Text('Ready when you are',
          maxLines:1,overflow:TextOverflow.ellipsis,
          style:TextStyle(fontSize:10,color:grey)))]),
      const SizedBox(height:5),
      const Text('Begin today',style:TextStyle(fontSize:24,
        letterSpacing:-1,fontWeight:FontWeight.w500,color:ink)),
      const Spacer(),
      SizedBox(height:45,child:CustomPaint(
        painter:MiniBarPainter(values:[.25,.48,.34,.72,.42,.6,.35,.8,.54,.7]),
        child:const SizedBox.expand())),
    ],
  ));
}

class _DailyCharacterCard extends StatelessWidget {
  final BiblicalCharacter? character; final VoidCallback onTap;
  const _DailyCharacterCard({required this.character,required this.onTap});
  @override
  Widget build(BuildContext context)=>InkWell(onTap:onTap,borderRadius:BorderRadius.circular(25),
    child:_SoftCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Character focus',style:TextStyle(fontSize:14,
        fontWeight:FontWeight.w700,color:ink)),
      const SizedBox(height:8),
      Expanded(child:Row(children:[
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,
          mainAxisAlignment:MainAxisAlignment.center,children:[
            Text(character?.name??'Adam',maxLines:1,
              overflow:TextOverflow.ellipsis,
              style:const TextStyle(fontSize:18,
                fontWeight:FontWeight.w700,color:ink)),
            const SizedBox(height:2),
            Text(character?.role??'First man',maxLines:1,
              overflow:TextOverflow.ellipsis,
              style:const TextStyle(fontSize:10,color:grey)),
            const SizedBox(height:4),
            const Text('Change  ↗',style:TextStyle(fontSize:10,
              color:coral,fontWeight:FontWeight.w700)),
          ])),
        if(character!=null)Expanded(child:Image.asset('$avatarRoot${character!.path}',
          fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.person,color:grey))),
      ])),
    ])));
}

class _MobileBottomCard extends StatelessWidget {
  final BiblicalCharacter? character; final VoidCallback onTap;
  const _MobileBottomCard({required this.character,required this.onTap});
  @override
  Widget build(BuildContext context)=>InkWell(onTap:onTap,borderRadius:BorderRadius.circular(24),
    child:Container(padding:const EdgeInsets.all(17),
      decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(24)),
      child:Row(children:[
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,
          mainAxisAlignment:MainAxisAlignment.center,children:[
            const Text('YOUR COMPANION',style:TextStyle(fontSize:9,
              letterSpacing:1.4,fontWeight:FontWeight.w700,color:grey)),
            const SizedBox(height:5),
            Text(character?.name??'Choose a character',style:const TextStyle(
              fontSize:18,fontWeight:FontWeight.w700,color:ink)),
            Text(character?.ageLine??'Explore the biblical character collection',
              maxLines:2,style:const TextStyle(fontSize:10,color:grey)),
          ])),
        const Icon(Icons.arrow_forward_rounded,color:coral,size:21),
      ]),
    ));
}

class _SoftCard extends StatelessWidget {
  final Widget child; const _SoftCard({required this.child});
  @override
  Widget build(BuildContext context)=>Container(
    padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(25),
      boxShadow:[BoxShadow(color:Colors.black.withOpacity(.025),blurRadius:12)]),
    child:child);
}

class _DesktopCharacterPanel extends StatelessWidget {
  final BiblicalCharacter? character;
  final AnimationController portrait;
  final AnimationController interaction;
  final AnimationController animation;
  final VoidCallback onChoose;
  const _DesktopCharacterPanel({required this.character,
    required this.portrait, required this.interaction,
    required this.animation, required this.onChoose});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(26),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.88),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white.withOpacity(.9), width: 1.2),
          boxShadow: [BoxShadow(color: ink.withOpacity(.045), blurRadius: 28,
            offset: const Offset(0, 10))],
        ),
        child: Stack(children: [
          Positioned(left: 22, top: 20, child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('YOUR BIBLICAL COMPANION', style: TextStyle(fontSize: 9,
                letterSpacing: 1.6, fontWeight: FontWeight.w700, color: grey)),
              const SizedBox(height: 7),
              Text(character?.name ?? 'Adam', style: const TextStyle(fontSize: 27,
                fontWeight: FontWeight.w700, color: ink)),
              Text(character?.role ?? 'The first man', style: const TextStyle(fontSize: 10, color: grey)),
            ])),
          Positioned(right: 8, top: 10, child: IconButton(
            onPressed: onChoose, icon: const Icon(Icons.favorite_border, size: 19, color: ink))),
          Positioned(right: -8, top: 54, bottom: 136, width: 440,
            child: AnimatedBuilder(animation: Listenable.merge([portrait, interaction]),
              builder: (context, child) {
                final tap = math.sin(interaction.value * math.pi);
                return Transform.translate(
                  offset: Offset(0, (1 - portrait.value) * 25 - tap * 13),
                  child: Transform.rotate(
                    angle: tap * .035,
                    child: Transform.scale(
                      scale: 1 + tap * .075,
                      child: Opacity(opacity: portrait.value.clamp(0.0, 1.0).toDouble(), child: child),
                    ),
                  ),
                );
              },
              child: character == null ? const SizedBox() : MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => interaction.forward(from: 0),
                  child: Image.asset('$avatarRoot${character!.path}',
                    fit: BoxFit.contain, alignment: Alignment.bottomCenter,
                    errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 160, color: grey)),
                ),
              ),
            )),
          Positioned(left: 20, right: 20, bottom: 15, child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                _Tag(character?.testament ?? 'SCRIPTURE'),
                const SizedBox(width: 7),
                _Tag(character?.age ?? ''),
              ]),
              const SizedBox(height: 9),
              Text(character?.ageLine ?? 'Age details', style: const TextStyle(
                fontSize: 10, color: grey, fontWeight: FontWeight.w600)),
              const SizedBox(height: 9),
              Row(children: [
                Expanded(child: _InfoTile(label: 'STORY', value: character?.name ?? 'Adam',
                  icon: Icons.auto_stories_outlined)),
                const SizedBox(width: 9),
                Expanded(child: _InfoTile(label: 'REFERENCE', value: _referenceFor(character),
                  icon: Icons.menu_book_outlined)),
              ]),
              const SizedBox(height: 8),
              SizedBox(height: 54, child: CustomPaint(
                painter: MiniLinePainter(animation), child: const SizedBox.expand())),
              Align(alignment: Alignment.centerRight, child: TextButton.icon(
                onPressed: onChoose, icon: const Icon(Icons.swap_horiz, size: 15),
                label: const Text('Change character', style: TextStyle(fontSize: 10)),
                style: TextButton.styleFrom(foregroundColor: coral))),
            ])),
        ]),
      ),
    ),
  );

  String _referenceFor(BiblicalCharacter? c) {
    if (c == null) return 'Genesis 1–5';
    const refs = {'Adam':'Genesis 1–5','Eve':'Genesis 2–4','Noah':'Genesis 5–10',
      'Abraham':'Genesis 12–25','Moses':'Exodus–Deuteronomy','David':'1 Samuel 16 – 1 Kings 2',
      'Elijah':'1 Kings 17 – 2 Kings 2','Daniel':'Daniel 1–12','Esther':'Esther 1–10',
      'Ruth':'Ruth 1–4','Paul':'Acts 9–28','Peter':'The Gospels; Acts'};
    return refs[c.name] ?? 'See character study';
  }
}

class _FrostedTile extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  const _FrostedTile({required this.child, this.padding = const EdgeInsets.all(9), this.radius = 14});
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.58),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: Colors.white.withOpacity(.88), width: 1),
          boxShadow: [BoxShadow(color: ink.withOpacity(.035), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: child,
      ),
    ),
  );
}

class _Tag extends StatelessWidget {
  final String text; const _Tag(this.text);
  @override
  Widget build(BuildContext context) => _FrostedTile(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), radius: 14,
    child: Text(text.toUpperCase(), style: const TextStyle(fontSize: 8,
      letterSpacing: .55, fontWeight: FontWeight.w700, color: grey)),
  );
}

class _InfoTile extends StatelessWidget {
  final String label, value; final IconData icon;
  const _InfoTile({required this.label, required this.value, required this.icon});
  @override
  Widget build(BuildContext context) => _FrostedTile(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9), radius: 15,
    child: Row(children: [
      Icon(icon, size: 16, color: grey), const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 7, letterSpacing: 1,
          fontWeight: FontWeight.w700, color: grey)),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: ink)),
      ])),
    ]),
  );
}

class _StudyPulseCard extends StatelessWidget {
  final AnimationController animation;
  const _StudyPulseCard({required this.animation});
  @override
  Widget build(BuildContext context)=>Container(
    padding:const EdgeInsets.all(17),
    decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(22)),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[
        const Text('TODAY’S STUDY',style:TextStyle(fontSize:9,
          letterSpacing:1.5,fontWeight:FontWeight.w700,color:grey)),
        const Spacer(),_smallCircle(Icons.more_horiz),
      ]),
      const SizedBox(height:10),
      Row(children:[
        _StudyStat(label:'PLAN',value:'Genesis 1–2'),
        const SizedBox(width:26),
        _StudyStat(label:'STATUS',value:'Ready to begin'),
        const Spacer(),
        const Text('01',style:TextStyle(fontSize:43,height:1,
          fontWeight:FontWeight.w700,letterSpacing:-2,color:ink)),
        const Text(' / 02',style:TextStyle(fontSize:10,color:grey)),
      ]),
      const Spacer(),
      Row(children:const [
        Icon(Icons.circle,size:6,color:coral),SizedBox(width:5),
        Text('Your reading pathway',style:TextStyle(fontSize:9,color:grey)),
        Spacer(),Text('GENESIS',style:TextStyle(fontSize:8,
          letterSpacing:1,fontWeight:FontWeight.w700,color:grey)),
      ]),
      const SizedBox(height:6),
      Expanded(child:CustomPaint(painter:DottedPulsePainter(animation),
        child:const SizedBox.expand())),
    ]),
  );
}

class _StudyStat extends StatelessWidget {
  final String label,value; const _StudyStat({required this.label,required this.value});
  @override
  Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,
    children:[
      Text(label,style:const TextStyle(fontSize:8,letterSpacing:1,
        fontWeight:FontWeight.w700,color:grey)),
      const SizedBox(height:4),
      Text(value,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w600,color:ink)),
    ]);
}

class _LibraryCard extends StatelessWidget {
  final AnimationController animation;
  final AnimationController interaction;
  const _LibraryCard({required this.animation, required this.interaction});
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.88),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(.9)),
          boxShadow: [BoxShadow(color: ink.withOpacity(.035), blurRadius: 18, offset: const Offset(0, 5))],
        ),
        child: Stack(children: [
          Positioned(right: -9, top: -5, bottom: -24, width: 205,
            child: AnimatedBuilder(animation: Listenable.merge([animation, interaction]),
              builder: (context, child) {
                final tap = math.sin(interaction.value * math.pi);
                final drift = math.sin(animation.value * math.pi * 2);
                return Transform.translate(
                  offset: Offset(0, drift * 4 - tap * 10),
                  child: Transform.rotate(angle: tap * .055 + drift * .012,
                    child: Transform.scale(scale: 1 + tap * .09 + drift * .012, child: child)),
                );
              },
              child: MouseRegion(cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => interaction.forward(from: 0),
                  child: Image.asset('assets/images/earth_globe.webp', fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const SizedBox()),
                ),
              ),
            )),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Text('EXPLORE THE WORLD', style: TextStyle(fontSize: 8,
              letterSpacing: 1.4, fontWeight: FontWeight.w700, color: grey)),
              const Spacer(), _smallCircle(Icons.north_east)]),
            const Spacer(),
            const Icon(Icons.public_rounded, size: 22, color: coral),
            const SizedBox(height: 7),
            const Text('A world made by God', style: TextStyle(fontSize: 15,
              fontWeight: FontWeight.w700, color: ink)),
            const SizedBox(height: 4),
            const SizedBox(width: 205, child: Text('Explore creation, discover places and see the wonders woven through Scripture.',
              maxLines: 2, style: TextStyle(fontSize: 9, height: 1.35, color: grey))),
          ]),
        ]),
      ),
    ),
  );
}


class _JourneySlide {
  final String asset, eyebrow, title, description;
  const _JourneySlide(this.asset, this.eyebrow, this.title, this.description);
}


class _KjvVerse {
  final String text, reference;
  const _KjvVerse(this.text, this.reference);
}

class _BibleVerseCarousel extends StatefulWidget {
  const _BibleVerseCarousel({super.key});
  @override
  State<_BibleVerseCarousel> createState() => _BibleVerseCarouselState();
}

class _BibleVerseCarouselState extends State<_BibleVerseCarousel> {
  static const List<_KjvVerse> _library = [
    _KjvVerse('The LORD is my shepherd; I shall not want.', 'Psalm 23:1'),
    _KjvVerse('I can do all things through Christ which strengtheneth me.', 'Philippians 4:13'),
    _KjvVerse('Be still, and know that I am God.', 'Psalm 46:10'),
    _KjvVerse('The LORD is my light and my salvation; whom shall I fear?', 'Psalm 27:1'),
    _KjvVerse('Trust in the LORD with all thine heart; and lean not unto thine own understanding.', 'Proverbs 3:5'),
    _KjvVerse('For we walk by faith, not by sight.', '2 Corinthians 5:7'),
    _KjvVerse('The name of the LORD is a strong tower: the righteous runneth into it, and is safe.', 'Proverbs 18:10'),
    _KjvVerse('Fear thou not; for I am with thee: be not dismayed; for I am thy God.', 'Isaiah 41:10'),
    _KjvVerse('The joy of the LORD is your strength.', 'Nehemiah 8:10'),
    _KjvVerse('Commit thy way unto the LORD; trust also in him; and he shall bring it to pass.', 'Psalm 37:5'),
    _KjvVerse('Let all your things be done with charity.', '1 Corinthians 16:14'),
    _KjvVerse('Thy word is a lamp unto my feet, and a light unto my path.', 'Psalm 119:105'),
    _KjvVerse('With God all things are possible.', 'Matthew 19:26'),
    _KjvVerse('Casting all your care upon him; for he careth for you.', '1 Peter 5:7'),
    _KjvVerse('This is the day which the LORD hath made; we will rejoice and be glad in it.', 'Psalm 118:24'),
    _KjvVerse('And let the peace of God rule in your hearts.', 'Colossians 3:15'),
    _KjvVerse('The LORD is good, a strong hold in the day of trouble; and he knoweth them that trust in him.', 'Nahum 1:7'),
    _KjvVerse('But they that wait upon the LORD shall renew their strength; they shall mount up with wings as eagles.', 'Isaiah 40:31'),
    _KjvVerse('In all thy ways acknowledge him, and he shall direct thy paths.', 'Proverbs 3:6'),
    _KjvVerse('Let not your heart be troubled: ye believe in God, believe also in me.', 'John 14:1'),
    _KjvVerse('The LORD shall fight for you, and ye shall hold your peace.', 'Exodus 14:14'),
    _KjvVerse('O give thanks unto the LORD; for he is good: for his mercy endureth for ever.', 'Psalm 107:1'),
    _KjvVerse('Be not overcome of evil, but overcome evil with good.', 'Romans 12:21'),
    _KjvVerse('And above all these things put on charity, which is the bond of perfectness.', 'Colossians 3:14'),
    _KjvVerse('For God hath not given us the spirit of fear; but of power, and of love, and of a sound mind.', '2 Timothy 1:7'),
    _KjvVerse('Delight thyself also in the LORD; and he shall give thee the desires of thine heart.', 'Psalm 37:4'),
  ];
  static const List<List<Color>> _gradients = [
    [Color(0xFF183B3A), Color(0xFF39766A), Color(0xFF91A98A)],
    [Color(0xFF282D52), Color(0xFF665C91), Color(0xFFB19AB8)],
    [Color(0xFF713F35), Color(0xFFB56D50), Color(0xFFE0B58A)],
    [Color(0xFF243E5A), Color(0xFF477C9A), Color(0xFF9ABAC0)],
    [Color(0xFF4B344F), Color(0xFF90617D), Color(0xFFD1A5A5)],
    [Color(0xFF394638), Color(0xFF71865B), Color(0xFFB7B68A)],
  ];

  late final PageController _controller = PageController(viewportFraction:.80);
  late List<_KjvVerse> _verses;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _verses = _makeSelection();
  }

  List<_KjvVerse> _makeSelection() {
    final shuffled = List<_KjvVerse>.of(_library)..shuffle(math.Random());
    return shuffled.take(12).toList();
  }

  void _refresh() {
    setState(() {
      _verses = _makeSelection();
      _index = 0;
    });
    if (_controller.hasClients) {
      _controller.jumpToPage(0);
    }
  }

  void _move(int delta) {
    final target = (_index + delta).clamp(0, _verses.length - 1).toInt();
    if (target != _index) {
      _controller.animateToPage(target,
        duration: const Duration(milliseconds:520),
        curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment:CrossAxisAlignment.start,
    children:[
      Row(children:[
        const Expanded(child:Column(
          crossAxisAlignment:CrossAxisAlignment.start,
          children:[
            Text('A WORD FOR YOUR JOURNEY',style:TextStyle(
              fontSize:9,letterSpacing:1.7,fontWeight:FontWeight.w800,color:grey)),
            SizedBox(height:3),
            Text('Let the Word guide you.',style:TextStyle(
              fontSize:18,fontWeight:FontWeight.w700,color:ink)),
          ])),
        IconButton(
          tooltip:'Discover another selection',
          onPressed:_refresh,
          icon:const Icon(Icons.shuffle_rounded,color:coral,size:20)),
        IconButton(
          tooltip:'Previous verse',
          onPressed:()=>_move(-1),
          icon:const Icon(Icons.arrow_back_rounded,color:ink,size:19)),
        IconButton(
          tooltip:'Next verse',
          onPressed:()=>_move(1),
          icon:const Icon(Icons.arrow_forward_rounded,color:ink,size:19)),
      ]),
      const SizedBox(height:9),
      Expanded(child:PageView.builder(
        controller:_controller,
        itemCount:_verses.length,
        padEnds:false,
        physics:const BouncingScrollPhysics(),
        onPageChanged:(i)=>setState(()=>_index=i),
        itemBuilder:(context,index){
          final verse=_verses[index];
          final colors=_gradients[index % _gradients.length];
          return Padding(
            padding:const EdgeInsets.only(right:12,bottom:3),
            child:ClipRRect(
              borderRadius:BorderRadius.circular(23),
              child:DecoratedBox(
                decoration:BoxDecoration(
                  gradient:LinearGradient(
                    begin:Alignment.topLeft,end:Alignment.bottomRight,
                    colors:colors,
                    stops:const [0,.55,1]),
                  boxShadow:[BoxShadow(
                    color:colors.first.withOpacity(.18),
                    blurRadius:15,offset:const Offset(0,6))]),
                child:Stack(children:[
                  Positioned(right:-20,top:-38,
                    child:Container(width:150,height:150,
                      decoration:BoxDecoration(
                        shape:BoxShape.circle,
                        border:Border.all(color:white.withOpacity(.09),width:22)))),
                  Positioned(right:30,bottom:-65,
                    child:Container(width:170,height:170,
                      decoration:BoxDecoration(
                        shape:BoxShape.circle,
                        border:Border.all(color:white.withOpacity(.07),width:28)))),
                  Padding(
                    padding:const EdgeInsets.fromLTRB(22,16,22,15),
                    child:Column(
                      crossAxisAlignment:CrossAxisAlignment.start,
                      children:[
                        Row(children:[
                          const Icon(Icons.auto_stories_rounded,
                            color:Colors.white70,size:15),
                          const SizedBox(width:7),
                          Text('KING JAMES VERSION',
                            style:TextStyle(color:white.withOpacity(.78),
                              fontSize:8,letterSpacing:1.35,fontWeight:FontWeight.w800)),
                          const Spacer(),
                          Text('${index+1}'.padLeft(2,'0'),
                            style:TextStyle(color:white.withOpacity(.55),
                              fontSize:9,fontWeight:FontWeight.w700)),
                        ]),
                        const Spacer(),
                        Text('“${verse.text}”',
                          maxLines:3,overflow:TextOverflow.ellipsis,
                          style:const TextStyle(color:white,fontSize:16,
                            height:1.32,fontWeight:FontWeight.w600,
                            letterSpacing:-.2)),
                        const SizedBox(height:10),
                        Row(children:[
                          Container(width:22,height:2,
                            decoration:BoxDecoration(color:white.withOpacity(.7),
                              borderRadius:BorderRadius.circular(2))),
                          const SizedBox(width:8),
                          Text(verse.reference.toUpperCase(),
                            style:const TextStyle(color:white,fontSize:9,
                              letterSpacing:1.2,fontWeight:FontWeight.w800)),
                        ]),
                      ]),
                  ),
                ]),
              ),
            ),
          );
        },
      )),
      const SizedBox(height:5),
      Row(mainAxisAlignment:MainAxisAlignment.center,children:[
        ...List.generate(_verses.length,(i){
          final active=i==_index;
          return AnimatedContainer(
            duration:const Duration(milliseconds:220),
            curve:Curves.easeOut,
            margin:const EdgeInsets.symmetric(horizontal:2),
            width:active?17:5,height:5,
            decoration:BoxDecoration(
              color:active?coral:ink.withOpacity(.16),
              borderRadius:BorderRadius.circular(8)),
          );
        }),
      ]),
    ],
  );
}

class _ScriptureSlideshowCard extends StatefulWidget {
  const _ScriptureSlideshowCard({super.key});

  @override
  State<_ScriptureSlideshowCard> createState() => _ScriptureSlideshowCardState();
}

class _ScriptureSlideshowCardState extends State<_ScriptureSlideshowCard> {
  static const List<_JourneySlide> _slides = [
    _JourneySlide('pexels-caleboquendo-13169935.webp', 'WORSHIP & PRAISE',
      'A heart lifted in worship', 'Make room for gratitude, praise and a deeper awareness of God.'),
    _JourneySlide('pexels-caleboquendo-15689008.webp', 'GATHER TOGETHER',
      'Faith grows in community', 'Discover the beauty of worshipping, learning and growing together.'),
    _JourneySlide('pexels-caleboquendo-15689010.webp', 'WORSHIP & PRAISE',
      'Lift your eyes heavenward', 'Let every day become an invitation to draw closer to the Lord.'),
    _JourneySlide('pexels-caleboquendo-34611898.webp', 'A MOMENT OF PRAISE',
      'Bring your whole heart', 'Come as you are, and let praise shape the atmosphere around you.'),
    _JourneySlide('pexels-caleboquendo-34612562.webp', 'WORSHIP & PRAISE',
      'Find strength in His presence', 'Pause, reflect and remember the One who walks beside you.'),
    _JourneySlide('pexels-caleboquendo-39006371.webp', 'PRAYER & DEVOTION',
      'Make space for stillness', 'A quiet moment with God can bring fresh perspective to your day.'),
    _JourneySlide('pexels-chris-liu-753004655-23021427.webp', 'SCRIPTURE & REFLECTION',
      'Let the Word take root', 'Return to Scripture and discover wisdom for the journey ahead.'),
    _JourneySlide('pexels-ivan-s-8955515.webp', 'FAITH IN EVERYDAY LIFE',
      'Keep your eyes on the cross', 'Remember the hope at the centre of the Christian story.'),
    _JourneySlide('pexels-jibarofoto-2258251.webp', 'PRAYER & DEVOTION',
      'A moment to listen', 'Slow down, open the Word and make room for a thoughtful prayer.'),
    _JourneySlide('pexels-juliano-couto-1542707-10916607.webp', 'THE HOPE OF THE CROSS',
      'Love that changes everything', 'Reflect on the sacrifice that gives the Christian faith its hope.'),
    _JourneySlide('pexels-leonardmandala-15485208.webp', 'WALKING WITH GOD',
      'Carry faith into the everyday', 'Small reminders of faith can keep your heart anchored through the day.'),
    _JourneySlide('pexels-olivia-3216244-20221486.webp', 'THE WAY OF FAITH',
      'Choose the path of hope', 'Let the example of Jesus guide the choices you make today.'),
    _JourneySlide('pexels-orbabz-1963304473-34338550.webp', 'TIME IN THE WORD',
      'Return to the living Word', 'Read slowly, reflect honestly and let Scripture speak into your life.'),
    _JourneySlide('pexels-rodolfoclix-1615776.webp', 'PRAYER & TRUST',
      'Be still and trust', 'Bring your questions, hopes and worries to God in prayer.'),
    _JourneySlide('pexels-savya-kapudasi-3245617-16583746.webp', 'A QUIET MOMENT',
      'Let faith steady your steps', 'Find a little quiet to reflect on what matters most.'),
    _JourneySlide('pexels-tara-winstead-8383444.webp', 'PRAYER & DEVOTION',
      'Begin with a simple prayer', 'A sincere prayer is a beautiful place to begin again.'),
    _JourneySlide('pexels-tara-winstead-8383493.webp', 'PRAYER & DEVOTION',
      'Make prayer part of your rhythm', 'Create a daily moment to give thanks, seek wisdom and grow.'),
    _JourneySlide('pexels-tima-miroshnichenko-5206036.webp', 'SCRIPTURE & REFLECTION',
      'Read with an open heart', 'Let each passage invite you to reflect, learn and respond.'),
    _JourneySlide('pexels-vladimirsrajber-18290579.webp', 'THE HOPE OF CHRIST',
      'A light that never fades', 'The hope of Christ remains, even when the road feels uncertain.'),
    _JourneySlide('pexels-yfnphilip-8735581.webp', 'GROW IN THE WORD',
      'Build your life on truth', 'Keep discovering the story, wisdom and promises found in Scripture.'),
  ];

  late final PageController _pageController = PageController();
  Timer? _timer;
  int _index = 0;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _startSlideshow();
  }

  void _startSlideshow() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 6500), (_) {
      if (!mounted || _hovered || !_pageController.hasClients) return;
      final next = (_index + 1) % _slides.length;
      _pageController.animateToPage(next,
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOutCubic);
    });
  }

  void _goTo(int index) {
    _pageController.animateToPage(index,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    cursor: SystemMouseCursors.click,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(fit: StackFit.expand, children: [
        PageView.builder(
          controller: _pageController,
          itemCount: _slides.length,
          onPageChanged: (value) => setState(() => _index = value),
          itemBuilder: (context, index) {
            final slide = _slides[index];
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _goTo((index + 1) % _slides.length),
              child: Stack(fit: StackFit.expand, children: [
                Image.asset('assets/images/journey_slideshow/${slide.asset}',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: const Color(0xFF343A3D))),
                // A restrained warm/coral colour wash blends the photography into
                // WAY/NORTH's palette while keeping the original image recognisable.
                DecoratedBox(decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight, end: Alignment.bottomLeft,
                    colors: [
                      const Color(0xFF17212A).withOpacity(.12),
                      const Color(0xFF222326).withOpacity(.24),
                      const Color(0xFF171719).withOpacity(.88),
                    ],
                    stops: const [0, .38, 1],
                  ),
                )),
                DecoratedBox(decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [coral.withOpacity(.22), Colors.transparent,
                      const Color(0xFF17212A).withOpacity(.10)],
                  ),
                )),
                Padding(
                  padding: const EdgeInsets.fromLTRB(17, 15, 17, 17),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.19),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(.32)),
                        ),
                        child: Text(slide.eyebrow,
                          style: const TextStyle(fontSize: 7, letterSpacing: 1.1,
                            fontWeight: FontWeight.w800, color: white)),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(color: Colors.black.withOpacity(.22),
                          borderRadius: BorderRadius.circular(20)),
                        child: Text('${(index + 1).toString().padLeft(2, '0')} / ${_slides.length}',
                          style: const TextStyle(fontSize: 8, color: white,
                            fontWeight: FontWeight.w700)),
                      ),
                    ]),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 450),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(begin: const Offset(0, .10), end: Offset.zero)
                            .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                          child: child,
                        ),
                      ),
                      child: Column(
                        key: ValueKey(index),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(slide.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 17, height: 1.08,
                              letterSpacing: -.35, fontWeight: FontWeight.w800, color: white)),
                          const SizedBox(height: 6),
                          Text(slide.description, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 9, height: 1.4,
                              color: white.withOpacity(.88), fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 13),
                    Row(children: [
                      ...List.generate(_slides.length, (dot) {
                        final active = dot == _index;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _goTo(dot),
                          child: Padding(
                            padding: const EdgeInsets.only(right: 5, top: 4, bottom: 4),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              width: active ? 17 : 5, height: 5,
                              decoration: BoxDecoration(
                                color: active ? coral : white.withOpacity(.62),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        );
                      }),
                      const Spacer(),
                      Icon(Icons.arrow_forward_rounded, size: 14,
                        color: white.withOpacity(.9)),
                    ]),
                  ]),
                ),
              ]),
            );
          },
        ),
        // Soft edge highlight gives the photographic card a refined glass-like finish.
        IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(.40), width: 1),
        ))),
      ]),
    ),
  );
}

class _ResumeCard extends StatelessWidget {
  @override
  Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(color:Colors.white.withOpacity(.86),borderRadius:BorderRadius.circular(20),
      border:Border.all(color:Colors.white.withOpacity(.9)),
      boxShadow:[BoxShadow(color:ink.withOpacity(.035),blurRadius:16,offset:const Offset(0,5))]),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('CONTINUE EXPLORING',style:TextStyle(fontSize:8,
        letterSpacing:1.2,fontWeight:FontWeight.w700,color:grey)),
      const Spacer(),
      const Text('The story of Adam',style:TextStyle(fontSize:15,
        fontWeight:FontWeight.w700,color:ink)),
      const SizedBox(height:4),
      const Text('Creation · The garden · The fall',style:TextStyle(fontSize:9,color:grey)),
      const Spacer(),
      const Text('Open character study  →',style:TextStyle(fontSize:9,
        color:coral,fontWeight:FontWeight.w700)),
    ]));
}

Widget _smallCircle(IconData icon)=>Container(width:25,height:25,
  decoration:const BoxDecoration(color:Color(0xFFF5F5F3),shape:BoxShape.circle),
  child:Icon(icon,size:13,color:grey));

class _NavigationDeck extends StatelessWidget {
  final bool desktop; final int selected; final AnimationController roll;
  final ValueChanged<int> onTap;
  const _NavigationDeck({required this.desktop,required this.selected,
    required this.roll,required this.onTap});
  @override
  Widget build(BuildContext context) {
    final entries=desktop
      ? const [(Icons.calendar_month_rounded,'Journey'),
        (Icons.menu_book_rounded,'Bible'),(Icons.home_rounded,'Home'),
        (Icons.people_alt_rounded,'People'),(Icons.person_rounded,'Profile')]
      : const [(Icons.calendar_month_outlined,'Journey'),
        (Icons.home_rounded,'Home'),(Icons.person_outline_rounded,'Profile')];
    if (!desktop) {
      return Container(
        padding:const EdgeInsets.symmetric(horizontal:10,vertical:8),
        decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(36),
          boxShadow:[BoxShadow(color:Colors.black.withOpacity(.15),blurRadius:24,offset:const Offset(0,9))]),
        child:Row(mainAxisSize:MainAxisSize.min,children:List.generate(entries.length,(i)=>
          _navItem(entries[i].$1,entries[i].$2,i==selected,()=>onTap(i),false))));
    }
    return AnimatedBuilder(animation:roll,builder:(context,child){
      final lift=math.sin(roll.value*math.pi)*-3.0;
      return Transform.translate(offset:Offset(0,lift),child:ClipRRect(
        borderRadius:BorderRadius.circular(42),
        child:BackdropFilter(filter:ui.ImageFilter.blur(sigmaX:18,sigmaY:18),
          child:Container(
            padding:const EdgeInsets.symmetric(horizontal:15,vertical:9),
            decoration:BoxDecoration(color:const Color(0xF7FFFFFF),
              borderRadius:BorderRadius.circular(42),
              border:Border.all(color:Colors.white.withOpacity(.9),width:1),
              boxShadow:[BoxShadow(color:Colors.black.withOpacity(.17),blurRadius:34,offset:const Offset(0,12)),
                BoxShadow(color:Colors.white.withOpacity(.8),blurRadius:2,offset:const Offset(0,-1))]),
            child:Row(mainAxisSize:MainAxisSize.min,children:List.generate(entries.length,(i)=>
              _navItem(entries[i].$1,entries[i].$2,i==selected,()=>onTap(i),true))),
          ))));
    });
  }

  Widget _navItem(IconData icon,String label,bool active,VoidCallback tap,bool desktopItem)=>
    GestureDetector(onTap:tap,behavior:HitTestBehavior.opaque,
      child:AnimatedContainer(duration:const Duration(milliseconds:300),curve:Curves.easeOutCubic,
        width:desktopItem?65:54,height:desktopItem?61:50,
        margin:EdgeInsets.symmetric(horizontal:desktopItem?1:3),
        child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
          AnimatedContainer(duration:const Duration(milliseconds:300),curve:Curves.easeOutBack,
            width:active?(desktopItem?43:38):(desktopItem?38:34),
            height:active?(desktopItem?43:38):(desktopItem?38:34),
            decoration:BoxDecoration(color:active?(desktopItem?ink:coral):Colors.transparent,
              shape:BoxShape.circle,
              boxShadow:active&&desktopItem?[BoxShadow(color:ink.withOpacity(.18),blurRadius:12,offset:const Offset(0,4))]:[]),
            child:Icon(icon,size:active?21:19,color:active?white:const Color(0xFF454545))),
          if(desktopItem) ...[
            const SizedBox(height:2),
            Text(active?label:'',style:const TextStyle(fontSize:7,height:1,
              color:ink,fontWeight:FontWeight.w700)),
          ],
        ])));
}

class MiniBarPainter extends CustomPainter {
  final List<double> values; MiniBarPainter({required this.values});
  @override
  void paint(Canvas canvas,Size size){
    final p=Paint()..color=coral.withOpacity(.85)..strokeCap=StrokeCap.round..strokeWidth=5;
    final step=size.width/(values.length+1);
    for(var i=0;i<values.length;i++){
      final x=step*(i+1), h=values[i]*size.height;
      canvas.drawLine(Offset(x,size.height),Offset(x,size.height-h),p);
      canvas.drawCircle(Offset(x,size.height-h),2.8,p);
    }
  }
  @override bool shouldRepaint(covariant MiniBarPainter old)=>false;
}

class MiniLinePainter extends CustomPainter {
  final Animation<double> animation;
  MiniLinePainter(this.animation):super(repaint:animation);
  @override
  void paint(Canvas canvas,Size size){
    final p=Paint()..color=coral.withOpacity(.82)..style=PaintingStyle.stroke
      ..strokeWidth=2.2..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
    final path=Path();
    const vals=[.58,.56,.6,.54,.62,.34,.72,.82,.58,.62,.49,.55,.53,.59,.57,.45,.65,.27,.9,.72,.57,.6,.54];
    final phase=animation.value*math.pi*2;
    for(var i=0;i<vals.length;i++){
      final x=i/(vals.length-1)*size.width;
      final drift=math.sin(phase+i*.62)*.035;
      final y=size.height*(1-(vals[i]+drift).clamp(.12,.94).toDouble());
      if(i==0)path.moveTo(x,y);else path.lineTo(x,y);
    }
    canvas.drawPath(path,p);
  }
  @override bool shouldRepaint(covariant MiniLinePainter old)=>old.animation!=animation;
}

class DottedPulsePainter extends CustomPainter {
  final Animation<double> animation;
  DottedPulsePainter(this.animation):super(repaint:animation);
  @override
  void paint(Canvas canvas,Size size){
    final p=Paint()..color=coral.withOpacity(.78)..style=PaintingStyle.fill;
    const n=112;
    final phase=animation.value*math.pi*2;
    for(var i=0;i<n;i++){
      final x=i/(n-1)*size.width;
      final base=(math.sin(i*.31+phase*.22)*.22+
        math.sin(i*.105- phase*.35)*.20+math.cos(i*.71+phase*.18)*.09).abs();
      final height=.17+base;
      for(var j=0;j<6;j++){
        final level=(j+1)/7;
        if(level<height){
          final y=size.height-(j+1)*(size.height/7);
          final radius=(j==0?1.65:1.35);
          canvas.drawCircle(Offset(x,y),radius,p);
        }
      }
    }
  }
  @override bool shouldRepaint(covariant DottedPulsePainter old)=>old.animation!=animation;
}

